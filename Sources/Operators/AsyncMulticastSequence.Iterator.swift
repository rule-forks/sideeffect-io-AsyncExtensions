import Synchronization

extension AsyncMulticastSequence {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        let asyncMulticastSequence: AsyncMulticastSequence<Base, Subject>

        var subjectIterator: Subject.AsyncIterator

        var connectedGateIterator: AsyncReplaySubject<Void>.AsyncIterator

        @concurrent
        public mutating func next() async rethrows -> Element? {
            guard !Task.isCancelled else { return nil }

            if !self.asyncMulticastSequence.isConnected.load(ordering: .acquiring) {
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
