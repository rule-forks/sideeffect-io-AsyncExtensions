extension AsyncMapToResultSequence {

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.AsyncIterator

        @concurrent
        public mutating func next() async -> Element? {
            do {
                guard let element = try await base.next() else { return nil }
                return .success(element)
            } catch {
                return .failure(error)
            }
        }
    }
}
extension AsyncMapToResultSequence.Iterator: Sendable where Base.AsyncIterator: Sendable {}
