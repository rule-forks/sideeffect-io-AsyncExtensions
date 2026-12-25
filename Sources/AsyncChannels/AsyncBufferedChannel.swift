public final class AsyncBufferedChannel<Element: Sendable>: AsyncSequence, Sendable {

    @usableFromInline let line = BufferedLine<Element, Never>()

    @inlinable
    public init() {}
}

extension AsyncBufferedChannel {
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
    public func finish() {
        self.line.end(.finished)
    }

    @inlinable
    func next(onSuspend: (() -> Void)? = nil) async -> Element? {
        await self.line.next(onSuspend: onSuspend)
    }

    @inlinable
    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(channel: self)
    }
}

extension AsyncBufferedChannel: SubjectChannel {
    @inlinable
    func end(_ termination: Termination<Never>) { self.line.end(termination) }
}

extension AsyncBufferedChannel {
    public typealias Element = Element
}
