public final class AsyncThrowingBufferedChannel<Element, Failure: Swift.Error>: AsyncSequence, Sendable where Element: Sendable {

    @usableFromInline let line = BufferedLine<Element, Failure>()

    @inlinable
    public init() {}
}

extension AsyncThrowingBufferedChannel {
    public typealias AsyncIterator = Iterator

    @usableFromInline
    typealias Awaiting = AsyncExtensions.Awaiting

    @usableFromInline
    var state: BufferedState { self.line.state }

    @usableFromInline
    var hasBufferedElements: Bool { self.line.isReady }

    @inlinable
    public func send(_ element: Element) {
        self.line.send(element)
    }

    @inlinable
    public func fail(_ error: Failure) where Failure == any Swift.Error {
        self.line.end(.failure(error))
    }

    @inlinable
    public func finish() {
        self.line.end(.finished)
    }

    @inlinable
    func next(onSuspend: (() -> Void)? = nil) async throws -> Element? {
        try await self.line.next(onSuspend: onSuspend)
    }

    @inlinable
    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(channel: self)
    }
}

extension AsyncThrowingBufferedChannel: SubjectChannel {
    @inlinable
    func end(_ termination: Termination<Failure>) { self.line.end(termination) }
}

extension AsyncThrowingBufferedChannel {
    public typealias Element = Element
}
