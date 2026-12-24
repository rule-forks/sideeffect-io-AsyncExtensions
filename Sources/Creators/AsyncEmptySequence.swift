public struct AsyncEmptySequence<Element>: AsyncSequence, Sendable {

    public init() {}
}

extension AsyncEmptySequence {
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator()
    }
}

extension AsyncEmptySequence {
    public typealias Element = Element
}
