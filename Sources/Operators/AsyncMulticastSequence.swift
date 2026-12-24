extension AsyncSequence {
    public func multicast<S: AsyncSubject>(_ subject: S) -> AsyncMulticastSequence<Self, S>
    where S.Element == Element, S.Failure == any Swift.Error {
        AsyncMulticastSequence(self, subject: subject)
    }
}

public final class AsyncMulticastSequence<Base: AsyncSequence, Subject: AsyncSubject>: AsyncSequence, Sendable
where Base.Element == Subject.Element, Subject.Failure == any Swift.Error, Base.AsyncIterator: Sendable {
    let upstream: SharedUpstream<Base.AsyncIterator, Subject>

    let connectedGate = AsyncReplaySubject<Void>(bufferSize: 1)

    let isConnected = ManagedCriticalState<Bool>(false)

    public init(_ base: Base, subject: Subject) {
        self.upstream = SharedUpstream(base.makeAsyncIterator(), subject: subject)
    }
}

extension AsyncMulticastSequence {
    public typealias Element = Base.Element
    public typealias AsyncIterator = Iterator

    var state: ManagedCriticalState<SharedUpstream<Base.AsyncIterator, Subject>.State> { self.upstream.state }

    public func autoconnect() -> Self {
        self.isConnected.apply(criticalState: true)
        return self
    }

    public func connect() {
        self.isConnected.apply(criticalState: true)
        self.connectedGate.send(())
    }

    func requestNext() {
        guard let iterator = self.upstream.claim() else { return }
        Task { [upstream] in await upstream.pull(iterator) }
    }

    public func makeAsyncIterator() -> AsyncIterator {
        return Iterator(
            asyncMulticastSequence: self,
            subjectIterator: self.upstream.subject.makeAsyncIterator(),
            connectedGateIterator: self.connectedGate.makeAsyncIterator(),
            isConnected: self.isConnected
        )
    }
}
