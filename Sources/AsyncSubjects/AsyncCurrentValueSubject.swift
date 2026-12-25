public final class AsyncCurrentValueSubject<Element>: AsyncSubject where Element: Sendable {

    @usableFromInline
    let state: ManagedCriticalState<SubjectState<AsyncBufferedChannel<Element>, CurrentHistory<Element>>>

    @inlinable
    public init(_ element: Element) {
        self.state = ManagedCriticalState(SubjectState(history: CurrentHistory(element: element)))
    }
}

extension AsyncCurrentValueSubject {
    public typealias Failure = Never
    public typealias AsyncIterator = Iterator

    @inlinable
    public var value: Element {
        get { self.state.criticalState.history.element }
        set { self.send(newValue) }
    }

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

extension AsyncCurrentValueSubject: SubjectCore {}

extension AsyncCurrentValueSubject {
    public typealias Element = Element
}
