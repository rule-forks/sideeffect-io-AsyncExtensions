public final class AsyncPassthroughSubject<Element: Sendable>: AsyncSubject {

    @usableFromInline
    let state: ManagedCriticalState<SubjectState<AsyncBufferedChannel<Element>, NoHistory<Element>>>

    @inlinable
    public init() {
        self.state = ManagedCriticalState(SubjectState(history: NoHistory()))
    }
}

extension AsyncPassthroughSubject {
    public typealias Failure = Never
    public typealias AsyncIterator = Iterator

    @inlinable
    public func send(_ element: Element) {
        self.accept(element)
    }

    @inlinable
    public func send(_ termination: Termination<Failure>) {
        self.terminate(termination)
    }

    @inlinable
    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(subscription: self.subscribe())
    }
}

extension AsyncPassthroughSubject: SubjectCore {}

extension AsyncPassthroughSubject {
    public typealias Element = Element
}
