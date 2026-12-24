extension AsyncScanSequence {

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.AsyncIterator

        var currentValue: Output

        let nextPartialResult: @Sendable @concurrent (Output, Base.Element) async -> Output

        public init(
            base: Base.AsyncIterator,
            initialResult: Output,
            nextPartialResult: @Sendable @concurrent @escaping (Output, Base.Element) async -> Output
        ) {
            self.base = base
            self.currentValue = initialResult
            self.nextPartialResult = nextPartialResult
        }
    }
}

extension AsyncScanSequence.Iterator {
    @concurrent
    public mutating func next() async rethrows -> Output? {
        let nextUpstreamValue = try await self.base.next()
        guard let nonNilNextUpstreamValue = nextUpstreamValue else { return nil }
        self.currentValue = await self.nextPartialResult(self.currentValue, nonNilNextUpstreamValue)
        return self.currentValue
    }
}

extension AsyncScanSequence.Iterator: Sendable where Base.AsyncIterator: Sendable, Output: Sendable {}
