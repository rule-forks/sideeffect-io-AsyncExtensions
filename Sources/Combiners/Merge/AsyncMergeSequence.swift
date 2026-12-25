@inlinable
public func merge<Base: AsyncSequence>(
    _ bases: Base...
) -> AsyncMergeSequence<Base> {
    AsyncMergeSequence(bases)
}

public struct AsyncMergeSequence<Base: AsyncSequence>: AsyncSequence {
    @usableFromInline
    let bases: [Base]

    @inlinable
    public init(_ bases: [Base]) {
        self.bases = bases
    }
}

extension AsyncMergeSequence {
    public typealias Element = Base.Element
    public typealias AsyncIterator = Iterator

    @inlinable
    public func makeAsyncIterator() -> Iterator {
        Iterator(
            bases: self.bases
        )
    }
}

extension AsyncMergeSequence: Sendable where Base: Sendable {}
