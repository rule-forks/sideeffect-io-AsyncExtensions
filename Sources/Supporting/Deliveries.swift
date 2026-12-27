public import Buffer
public import Buffer_Ring
public import Buffer_Sharing
public import Deque
public import Memory
public import Storage
import Store

@usableFromInline
struct Deliveries: Sendable {
    @usableFromInline var first: (@Sendable () -> Void)?
    @usableFromInline var pending: Deque<Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<@Sendable () -> Void>>.Ring>.Shared>?
    @usableFromInline var isDraining = false
}

extension Deliveries {
    @inlinable
    mutating func enqueue(_ delivery: @escaping @Sendable () -> Void) -> Bool {
        guard self.isDraining else {
            self.isDraining = true
            self.first = delivery
            return true
        }
        if self.pending == nil { self.pending = Deque() }
        self.pending?.push(delivery, to: .back)
        return false
    }

    @inlinable
    mutating func next() -> (@Sendable () -> Void)? {
        if let delivery = self.first {
            self.first = nil
            return delivery
        }
        guard let delivery = self.pending?.take(from: .front) else {
            self.isDraining = false
            return nil
        }
        return delivery
    }
}
