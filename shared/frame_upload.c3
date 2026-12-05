module sample_frame_upload;

import gpu;

faultdef FRAME_UPLOAD_FULL;

const usz FRAME_UPLOAD_SLOT_COUNT = 2;

struct FrameUploadSlot {
    gpu::GpuAllocation allocation;
    gpu::GpuSpan       span;
    gpu::CompletionPoint completion;
}

struct FrameUploadRing {
    gpu::Device device;
    FrameUploadSlot[FRAME_UPLOAD_SLOT_COUNT] slots;
    usz slot_capacity;
    uint next_slot;
    ulong generation;
    bool active;
}

struct FrameUploadBatch {
    FrameUploadRing* ring;
    uint slot_index;
    usz cursor;
    ulong generation;
}

<*
 @require device != null && device.is_valid() : "device must be a live device"
 @require slot_capacity > 0 : "slot_capacity must be greater than 0"
*>
fn FrameUploadRing? create_frame_upload_ring(
    gpu::Device* device,
    usz slot_capacity,
    gpu::QueueRoles access,
    ZString debug_name,
) {
    FrameUploadRing ring = {
        .device        = *device,
        .slot_capacity = slot_capacity,
    };
    defer catch {
        for (uint i = 0; i < FRAME_UPLOAD_SLOT_COUNT; i++) {
            if (ring.slots[i].allocation.is_valid()) {
                (void)gpu::free_allocation(&ring.device, &ring.slots[i].allocation);
            }
        }
    };

    gpu::AllocationDesc desc = {
        .size         = slot_capacity,
        .alignment    = 16,
        .memory_class = gpu::MemoryClass.CPU_WRITE,
        .access       = access,
        .debug_name   = debug_name,
    };
    for (uint i = 0; i < FRAME_UPLOAD_SLOT_COUNT; i++) {
        ring.slots[i].allocation = gpu::allocate_memory(&ring.device, &desc)!;
        ring.slots[i].span = gpu::get_allocation_span(
            &ring.device,
            ring.slots[i].allocation,
        );
    }
    return ring;
}

<* @require ring != null && ring.device.is_valid() : "ring must be a live ring" *>
fn void? destroy_frame_upload_ring(FrameUploadRing* ring) {
    if (ring.active) return gpu::INVALID_RESOURCE_STATE~;

    for (uint i = 0; i < FRAME_UPLOAD_SLOT_COUNT; i++) {
        if (ring.slots[i].completion.is_valid()) {
            gpu::wait_completion(ring.slots[i].completion)!;
            ring.slots[i].completion = gpu::COMPLETION_POINT_INVALID;
        }
    }
    for (uint i = 0; i < FRAME_UPLOAD_SLOT_COUNT; i++) {
        if (ring.slots[i].allocation.is_valid()) {
            gpu::free_allocation(&ring.device, &ring.slots[i].allocation)!;
        }
    }
    *ring = {};
}

<* @require ring != null && ring.device.is_valid() : "ring must be a live ring" *>
fn FrameUploadBatch? begin_frame_upload(FrameUploadRing* ring) {
    if (ring.active) return gpu::INVALID_RESOURCE_STATE~;

    FrameUploadSlot* slot = &ring.slots[ring.next_slot];
    if (slot.completion.is_valid()) {
        gpu::wait_completion(slot.completion)!;
        slot.completion = gpu::COMPLETION_POINT_INVALID;
    }
    return claim_frame_upload_batch(ring);
}

<*
 @require is_current_batch(batch) : "batch must be the open batch of its ring"
 @require size > 0 : "size must be greater than 0"
 @require alignment > 0 && (alignment & (alignment - 1)) == 0 : "alignment must be a power of two"
*>
fn gpu::GpuSpan? alloc_frame_upload(
    FrameUploadBatch* batch,
    usz size,
    usz alignment,
) {
    usz offset = reserve_frame_upload_offset(
        cursor:    &batch.cursor,
        capacity:  batch.ring.slot_capacity,
        size:      size,
        alignment: alignment,
    )!;
    return batch.ring.slots[batch.slot_index].span.subspan(offset, size);
}

<* Flush after the final batch write and before its consuming submit.
 @require is_current_batch(batch) : "batch must be the open batch of its ring"
 @require batch.cursor > 0 : "the batch must hold at least one allocation"
*>
fn void? flush_frame_upload(FrameUploadBatch* batch) {
    gpu::GpuSpan used = batch.ring.slots[batch.slot_index].span.subspan(0, batch.cursor);
    return gpu::flush_mapped_span(&batch.ring.device, used);
}

<* Retire with the exact completion returned by the submission that consumes
   every span allocated from this batch.
 @require is_current_batch(batch) : "batch must be the open batch of its ring"
 @require completion.is_valid() && completion.device == batch.ring.device : "completion must come from the ring's device"
*>
fn void retire_frame_upload(
    FrameUploadBatch* batch,
    gpu::CompletionPoint completion,
) {
    FrameUploadRing* ring = batch.ring;
    ring.slots[batch.slot_index].completion = completion;
    ring.next_slot = (batch.slot_index + 1) % (uint)FRAME_UPLOAD_SLOT_COUNT;
    ring.active = false;
    *batch = {};
}

<* Cancel a batch whose spans have not been submitted for GPU use.
 @require is_current_batch(batch) : "batch must be the open batch of its ring"
*>
fn void cancel_frame_upload(FrameUploadBatch* batch) {
    batch.ring.active = false;
    *batch = {};
}

fn FrameUploadBatch? claim_frame_upload_batch(FrameUploadRing* ring) @private {
    if (ring == null || ring.active) return gpu::INVALID_RESOURCE_STATE~;
    ring.generation = ring.generation == ulong::max ? 1 : ring.generation + 1;
    ring.active = true;
    return {
        .ring       = ring,
        .slot_index = ring.next_slot,
        .generation = ring.generation,
    };
}

fn bool is_current_batch(FrameUploadBatch* batch) @private {
    if (batch == null || batch.ring == null) return false;
    FrameUploadRing* ring = batch.ring;
    return ring.device.is_valid() && ring.active
        && batch.slot_index == ring.next_slot
        && batch.generation == ring.generation;
}

<*
 @require cursor != null : "cursor must not be null"
 @require size > 0 : "size must be greater than 0"
 @require alignment > 0 && (alignment & (alignment - 1)) == 0 : "alignment must be a power of two"
*>
fn usz? reserve_frame_upload_offset(
    usz* cursor,
    usz capacity,
    usz size,
    usz alignment,
) @private {
    usz mask = alignment - 1;
    if (*cursor > usz::max - mask) return FRAME_UPLOAD_FULL~;
    usz offset = (*cursor + mask) & ~mask;
    if (offset > capacity || size > capacity - offset) {
        return FRAME_UPLOAD_FULL~;
    }
    *cursor = offset + size;
    return offset;
}
