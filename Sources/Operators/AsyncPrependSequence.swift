extension AsyncSequence {
    public func prepend(_ element: @Sendable @autoclosure @escaping () -> Element) -> AsyncPrependSequence<Self> {
        AsyncPrependSequence(self, prependElement: element())
    }
}

public struct AsyncPrependSequence<Base: AsyncSequence>: AsyncSequence {
    private var base: Base
    private var prependElement: @Sendable () -> Element

    public init(
        _ base: Base,
        prependElement: @Sendable @autoclosure @escaping () -> Element
    ) {
        self.base = base
        self.prependElement = prependElement
    }
}

extension AsyncPrependSequence {
    public typealias Element = Base.Element
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(
            base: self.base.makeAsyncIterator(),
            prependElement: self.prependElement
        )
    }

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.AsyncIterator

        var prependElement: @Sendable () -> Element

        var hasBeenDelivered = false

        public init(
            base: Base.AsyncIterator,
            prependElement: @Sendable @escaping () -> Element
        ) {
            self.base = base
            self.prependElement = prependElement
        }

        @concurrent
        public mutating func next() async throws -> Element? {
            guard !Task.isCancelled else { return nil }

            if !self.hasBeenDelivered {
                self.hasBeenDelivered = true
                return prependElement()
            }

            return try await self.base.next()
        }
    }
}

extension AsyncPrependSequence: Sendable where Base: Sendable {}
