public func merge<Base: AsyncSequence>(
    _ bases: Base...
) -> AsyncMergeSequence<Base> {
    AsyncMergeSequence(bases)
}

public struct AsyncMergeSequence<Base: AsyncSequence>: AsyncSequence {
    let bases: [Base]

    public init(_ bases: [Base]) {
        self.bases = bases
    }
}

extension AsyncMergeSequence {
    public typealias Element = Base.Element
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> Iterator {
        Iterator(
            bases: self.bases
        )
    }
}

extension AsyncMergeSequence: Sendable where Base: Sendable {}
