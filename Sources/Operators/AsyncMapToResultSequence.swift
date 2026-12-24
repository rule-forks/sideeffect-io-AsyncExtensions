extension AsyncSequence {

    public func mapToResult() -> AsyncMapToResultSequence<Self> {
        AsyncMapToResultSequence(base: self)
    }
}

public struct AsyncMapToResultSequence<Base: AsyncSequence>: AsyncSequence {
    let base: Base
}

extension AsyncMapToResultSequence {
    public typealias Element = Result<Base.Element, any Swift.Error>
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> Iterator {
        Iterator(
            base: self.base.makeAsyncIterator()
        )
    }
}

extension AsyncMapToResultSequence: Sendable where Base: Sendable {}
