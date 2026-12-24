public final class AsyncBufferedChannel<Element: Sendable>: AsyncSequence, Sendable {

    private let line = BufferedLine<Element, Never>()

    public init() {}
}

extension AsyncBufferedChannel {
    public typealias AsyncIterator = Iterator

    typealias Awaiting = AsyncExtensions.Awaiting

    var state: BufferedState { self.line.state }

    var hasBufferedElements: Bool { self.line.isReady }

    public func send(_ element: Element) {
        self.line.send(element)
    }

    public func finish() {
        self.line.end(.finished)
    }

    func next(onSuspend: (() -> Void)? = nil) async -> Element? {
        await self.line.next(onSuspend: onSuspend)
    }

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(channel: self)
    }
}

extension AsyncBufferedChannel: SubjectChannel {
    func end(_ termination: Termination<Never>) { self.line.end(termination) }
}

extension AsyncBufferedChannel {
    public typealias Element = Element
}
