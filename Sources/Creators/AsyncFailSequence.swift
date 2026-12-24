public struct AsyncFailSequence<Element>: AsyncSequence, Sendable {

    let error: any Swift.Error

    public init<Failure: Swift.Error>(_ error: Failure) {
        self.error = error
    }
}

extension AsyncFailSequence {
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(error: self.error)
    }
}

extension AsyncFailSequence {
    public typealias Element = Element
}
