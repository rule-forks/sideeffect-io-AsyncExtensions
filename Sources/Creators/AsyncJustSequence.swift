public struct AsyncJustSequence<Element>: AsyncSequence {

    let source: Source

    public init(_ element: Element?) {
        self.source = .value(element)
    }

    public init(factory: @Sendable @concurrent @escaping () async -> Element?) {
        self.source = .factory(factory)
    }
}

extension AsyncJustSequence {
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(source: self.source)
    }
}

extension AsyncJustSequence: Sendable where Element: Sendable {}

extension AsyncJustSequence {
    public typealias Element = Element
}
