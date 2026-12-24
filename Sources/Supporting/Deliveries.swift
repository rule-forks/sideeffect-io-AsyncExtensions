import Buffer
import Buffer_Ring
import Buffer_Sharing
import Deque
import Memory
import Storage
import Store

struct Deliveries: Sendable {
    private var pending: Deque<Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<@Sendable () -> Void>>.Ring>.Shared> = Deque()
    private var isDraining = false
}

extension Deliveries {
    mutating func enqueue(_ delivery: @escaping @Sendable () -> Void) -> Bool {
        self.pending.push(delivery, to: .back)
        guard !self.isDraining else { return false }
        self.isDraining = true
        return true
    }

    mutating func next() -> (@Sendable () -> Void)? {
        guard let delivery = self.pending.take(from: .front) else {
            self.isDraining = false
            return nil
        }
        return delivery
    }
}
