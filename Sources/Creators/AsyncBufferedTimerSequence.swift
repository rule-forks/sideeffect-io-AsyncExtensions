public import Dispatch
public import Foundation

extension DispatchTimeInterval {
    fileprivate var nanoseconds: UInt64 {
        switch self {
        case .nanoseconds(let value) where value >= 0: return UInt64(value)
        case .microseconds(let value) where value >= 0: return UInt64(value) * 1000
        case .milliseconds(let value) where value >= 0: return UInt64(value) * 1_000_000
        case .seconds(let value) where value >= 0: return UInt64(value) * 1_000_000_000
        case .never: return .zero
        default: return .zero
        }
    }
}

public struct AsyncBufferedTimerSequence: AsyncSequence {
    let priority: TaskPriority?

    let interval: DispatchTimeInterval

    public init(priority: TaskPriority? = nil, every interval: DispatchTimeInterval) {
        self.priority = priority
        self.interval = interval
    }
}

extension AsyncBufferedTimerSequence {
    public typealias Element = Date
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(priority: self.priority, interval: self.interval)
    }

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        let asyncChannel: AsyncBufferedChannel<Date>

        var iterator: AsyncBufferedChannel<Date>.Iterator

        let task: Task<Void, Never>

        init(priority: TaskPriority?, interval: DispatchTimeInterval) {
            self.asyncChannel = AsyncBufferedChannel()
            self.iterator = self.asyncChannel.makeAsyncIterator()
            self.task = Task(priority: priority) { [asyncChannel] in
                while !Task.isCancelled {
                    asyncChannel.send(Date())
                    try? await Task.sleep(nanoseconds: interval.nanoseconds)
                }
                asyncChannel.finish()
            }
        }

        @concurrent
        public mutating func next() async -> Element? {
            await withTaskCancellationHandler {
                guard !Task.isCancelled else { return nil }
                return await iterator.next()
            } onCancel: { [task] in
                task.cancel()
            }
        }
    }
}
