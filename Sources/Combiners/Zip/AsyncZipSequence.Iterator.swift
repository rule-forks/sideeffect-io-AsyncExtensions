extension AsyncZipSequence {

    public struct Iterator: AsyncIteratorProtocol {
        @usableFromInline
        let rows: ZipRows<Base>

        @inlinable
        init(_ bases: [Base]) { self.rows = ZipRows(bases) }
    }
}

extension AsyncZipSequence.Iterator {
    @concurrent
    @inlinable
    public func next() async rethrows -> AsyncZipSequence.Element? {
        try await self.rows.next()?.reached()
    }
}
