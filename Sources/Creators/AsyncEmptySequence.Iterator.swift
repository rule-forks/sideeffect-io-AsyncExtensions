extension AsyncEmptySequence {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        @concurrent
        public func next() async -> Element? {
            nil
        }
    }
}
