public import Buffer
public import Buffer_Ring
public import Buffer_Sharing
public import Deque
public import Memory
public import Storage
import Store

@usableFromInline
struct Deliveries: Sendable {
    @usableFromInline var pending: Deque<Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<@Sendable () -> Void>>.Ring>.Shared> = Deque()
    @usableFromInline var isDraining = false
}

extension Deliveries {
    @inlinable
    mutating func enqueue(_ delivery: @escaping @Sendable () -> Void) -> Bool {
        self.pending.push(delivery, to: .back)
        guard !self.isDraining else { return false }
        self.isDraining = true
        return true
    }

    @inlinable
    mutating func next() -> (@Sendable () -> Void)? {
        guard let delivery = self.pending.take(from: .front) else {
            self.isDraining = false
            return nil
        }
        return delivery
    }
}
