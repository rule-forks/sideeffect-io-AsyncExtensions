extension AsyncThrowingJustSequence {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        let factory: @Sendable @concurrent () async throws -> Element?

        let isConsumed = ManagedCriticalState<Bool>(false)

        @concurrent
        public mutating func next() async throws -> Element? {
            guard !Task.isCancelled else { return nil }

            let shouldEarlyReturn = self.isConsumed.withCriticalRegion { isConsumed -> Bool in
                if !isConsumed {
                    isConsumed = true
                    return false
                }
                return true
            }

            if shouldEarlyReturn { return nil }

            return try await self.factory()
        }
    }
}
