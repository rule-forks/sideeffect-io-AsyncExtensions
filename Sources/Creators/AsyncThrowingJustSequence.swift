public struct AsyncThrowingJustSequence<Element>: AsyncSequence, Sendable {

    let factory: @Sendable @concurrent () async throws -> Element?

    public init(_ element: Element?) where Element: Sendable {
        self.factory = { element }
    }

    public init(factory: @Sendable @concurrent @escaping () async throws -> Element?) {
        self.factory = factory
    }
}

extension AsyncThrowingJustSequence {
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(factory: self.factory)
    }
}

extension AsyncThrowingJustSequence {
    public typealias Element = Element
}
