@inlinable
public func zip<Base: AsyncSequence>(_ bases: Base...) -> AsyncZipSequence<Base> {
    AsyncZipSequence(bases)
}

public struct AsyncZipSequence<Base: AsyncSequence>: AsyncSequence
where Base: Sendable, Base.Element: Sendable {
    @usableFromInline
    let bases: [Base]

    @inlinable
    init(_ bases: [Base]) {
        self.bases = bases
    }
}

extension AsyncZipSequence {
    public typealias Element = [Base.Element]
    public typealias AsyncIterator = Iterator

    @inlinable
    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(bases)
    }
}
