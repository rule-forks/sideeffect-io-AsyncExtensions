extension AsyncFailSequence {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        var error: (any Swift.Error)?

        @concurrent
        public mutating func next() async throws -> Element? {
            guard !Task.isCancelled else { return nil }

            guard let error = self.error else {
                return nil
            }

            self.error = nil
            throw error
        }
    }
}
