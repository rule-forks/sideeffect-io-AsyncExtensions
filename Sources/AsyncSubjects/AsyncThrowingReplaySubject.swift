public final class AsyncThrowingReplaySubject<Element, Failure: Swift.Error>: AsyncSubject where Element: Sendable {

    @usableFromInline
    let state: ManagedCriticalState<SubjectState<AsyncThrowingBufferedChannel<Element, any Swift.Error>, NewestHistory<Element>>>

    @inlinable
    public init(bufferSize: UInt) {
        self.state = ManagedCriticalState(SubjectState(history: NewestHistory(size: bufferSize)))
    }
}

extension AsyncThrowingReplaySubject {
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

extension AsyncThrowingReplaySubject: SubjectCore {}

extension AsyncThrowingReplaySubject {
    public typealias Element = Element
    public typealias Failure = Failure
}
