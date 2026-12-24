extension AsyncSequence {
    public func scan<Output>(
        _ initialResult: Output,
        _ nextPartialResult: @Sendable @concurrent @escaping (Output, Element) async -> Output
    ) -> AsyncScanSequence<Self, Output> {
        AsyncScanSequence(self, initialResult: initialResult, nextPartialResult: nextPartialResult)
    }
}

public struct AsyncScanSequence<Base: AsyncSequence, Output>: AsyncSequence {
    var base: Base

    var initialResult: Output

    let nextPartialResult: @Sendable @concurrent (Output, Base.Element) async -> Output

    public init(
        _ base: Base,
        initialResult: Output,
        nextPartialResult: @Sendable @concurrent @escaping (Output, Base.Element) async -> Output
    ) {
        self.base = base
        self.initialResult = initialResult
        self.nextPartialResult = nextPartialResult
    }
}

extension AsyncScanSequence {
    public typealias Element = Output
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(
            base: self.base.makeAsyncIterator(),
            initialResult: self.initialResult,
            nextPartialResult: self.nextPartialResult
        )
    }
}

extension AsyncScanSequence: Sendable where Base: Sendable, Output: Sendable {}
