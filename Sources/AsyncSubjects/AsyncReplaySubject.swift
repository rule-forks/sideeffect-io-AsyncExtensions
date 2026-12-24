public final class AsyncReplaySubject<Element>: AsyncSubject where Element: Sendable {

    let state: ManagedCriticalState<SubjectState<AsyncBufferedChannel<Element>, NewestHistory<Element>>>

    public init(bufferSize: UInt) {
        self.state = ManagedCriticalState(SubjectState(history: NewestHistory(size: bufferSize)))
    }
}

extension AsyncReplaySubject {
    public typealias Failure = Never
    public typealias AsyncIterator = Iterator

    public func send(_ element: Element) {
        self.accept(element)
    }

    public func send(_ termination: Termination<Failure>) {
        self.terminate(termination)
    }

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(subscription: self.subscribe())
    }
}

extension AsyncReplaySubject: SubjectCore {}

extension AsyncReplaySubject {
    public typealias Element = Element
}
