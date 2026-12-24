public struct AsyncLazySequence<Base: Swift.Sequence>: AsyncSequence {
    private var base: Base

    public init(_ base: Base) {
        self.base = base
    }
}

extension AsyncLazySequence {
    public typealias Element = Base.Element
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(base: self.base.makeIterator())
    }

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.Iterator

        @concurrent
        public mutating func next() async -> Base.Element? {
            guard !Task.isCancelled else { return nil }
            return self.base.next()
        }
    }
}

extension AsyncLazySequence: Sendable where Base: Sendable {}
extension AsyncLazySequence.Iterator: Sendable where Base.Iterator: Sendable {}
