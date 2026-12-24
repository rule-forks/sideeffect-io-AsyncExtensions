extension AsyncMulticastSequence {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        let asyncMulticastSequence: AsyncMulticastSequence<Base, Subject>

        var subjectIterator: Subject.AsyncIterator

        var connectedGateIterator: AsyncReplaySubject<Void>.AsyncIterator

        let isConnected: ManagedCriticalState<Bool>

        @concurrent
        public mutating func next() async rethrows -> Element? {
            guard !Task.isCancelled else { return nil }

            let isConnected = self.isConnected.withCriticalRegion { $0 }
            if !isConnected {
                await self.connectedGateIterator.next()
            }
            guard !Task.isCancelled else { return nil }

            if !self.subjectIterator.hasBufferedElements {
                self.asyncMulticastSequence.requestNext()
            }

            return try await self.subjectIterator.next()
        }
    }
}
