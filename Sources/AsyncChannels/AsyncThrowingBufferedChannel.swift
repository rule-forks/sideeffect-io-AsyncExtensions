public final class AsyncThrowingBufferedChannel<Element, Failure: Swift.Error>: AsyncSequence, Sendable where Element: Sendable {

    private let line = BufferedLine<Element, Failure>()

    public init() {}
}

extension AsyncThrowingBufferedChannel {
    public typealias AsyncIterator = Iterator

    typealias Awaiting = AsyncExtensions.Awaiting

    var state: BufferedState { self.line.state }

    var hasBufferedElements: Bool { self.line.isReady }

    public func send(_ element: Element) {
        self.line.send(element)
    }

    public func fail(_ error: Failure) where Failure == any Swift.Error {
        self.line.end(.failure(error))
    }

    public func finish() {
        self.line.end(.finished)
    }

    func next(onSuspend: (() -> Void)? = nil) async throws -> Element? {
        try await self.line.next(onSuspend: onSuspend)
    }

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(channel: self)
    }
}

extension AsyncThrowingBufferedChannel: SubjectChannel {
    func end(_ termination: Termination<Failure>) { self.line.end(termination) }
}

extension AsyncThrowingBufferedChannel {
    public typealias Element = Element
}
