public final class AsyncThrowingCurrentValueSubject<Element, Failure: Swift.Error>: AsyncSubject where Element: Sendable {

    @usableFromInline
    let state: ManagedCriticalState<SubjectState<AsyncThrowingBufferedChannel<Element, any Swift.Error>, CurrentHistory<Element>>>

    @inlinable
    public init(_ element: Element) {
        self.state = ManagedCriticalState(SubjectState(history: CurrentHistory(element: element)))
    }
}

extension AsyncThrowingCurrentValueSubject {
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
        switch termination {
        case .finished: self.terminate(.finished)
        case .failure(let error): self.terminate(.failure(error))
        }
    }

    @inlinable
    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(subscription: self.subscribe())
    }
}

extension AsyncThrowingCurrentValueSubject: SubjectCore {}

extension AsyncThrowingCurrentValueSubject {
    public typealias Element = Element
    public typealias Failure = Failure
}
