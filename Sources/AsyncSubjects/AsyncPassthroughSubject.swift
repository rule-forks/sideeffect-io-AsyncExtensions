public final class AsyncPassthroughSubject<Element: Sendable>: AsyncSubject {

    let state: ManagedCriticalState<SubjectState<AsyncBufferedChannel<Element>, NoHistory<Element>>>

    public init() {
        self.state = ManagedCriticalState(SubjectState(history: NoHistory()))
    }
}

extension AsyncPassthroughSubject {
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

extension AsyncPassthroughSubject: SubjectCore {}

extension AsyncPassthroughSubject {
    public typealias Element = Element
}
