public final class AsyncThrowingPassthroughSubject<Element, Failure: Swift.Error>: AsyncSubject where Element: Sendable {

    @usableFromInline
    let state: ManagedCriticalState<SubjectState<AsyncThrowingBufferedChannel<Element, any Swift.Error>, NoHistory<Element>>>

    @inlinable
    public init() {
        self.state = ManagedCriticalState(SubjectState(history: NoHistory()))
    }
}

extension AsyncThrowingPassthroughSubject {
    public typealias AsyncIterator = Iterator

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

extension AsyncThrowingPassthroughSubject: SubjectCore {}

extension AsyncThrowingPassthroughSubject {
    public typealias Element = Element
    public typealias Failure = Failure
}
