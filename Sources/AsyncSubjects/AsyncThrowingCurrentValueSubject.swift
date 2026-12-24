public final class AsyncThrowingCurrentValueSubject<Element, Failure: Swift.Error>: AsyncSubject where Element: Sendable {

    let state: ManagedCriticalState<SubjectState<AsyncThrowingBufferedChannel<Element, any Swift.Error>, CurrentHistory<Element>>>

    public init(_ element: Element) {
        self.state = ManagedCriticalState(SubjectState(history: CurrentHistory(element: element)))
    }
}

extension AsyncThrowingCurrentValueSubject {
    public typealias AsyncIterator = Iterator

    public var value: Element {
        get { self.state.criticalState.history.element }
        set { self.send(newValue) }
    }

    public func send(_ element: Element) {
        self.accept(element)
    }

    public func send(_ termination: Termination<Failure>) {
        switch termination {
        case .finished: self.terminate(.finished)
        case .failure(let error): self.terminate(.failure(error))
        }
    }

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(subscription: self.subscribe())
    }
}

extension AsyncThrowingCurrentValueSubject: SubjectCore {}

extension AsyncThrowingCurrentValueSubject {
    public typealias Element = Element
    public typealias Failure = Failure
}
