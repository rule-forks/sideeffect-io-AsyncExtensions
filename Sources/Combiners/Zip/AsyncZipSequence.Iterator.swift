extension AsyncZipSequence {

    public struct Iterator: AsyncIteratorProtocol {
        @usableFromInline
        let bases: RegulatedBases<Element>

        @inlinable
        init(_ bases: [Base]) {
            let count = bases.count
            let row = ManagedCriticalState<[Int: Base.Element]>([:])
            self.bases = RegulatedBases(bases) { index, element, outputs in
                switch element {
                case .element(.success(let value)):
                    let full = row.withCriticalRegion { row -> [Int: Base.Element]? in
                        row[index] = value
                        guard row.count == count else { return nil }
                        defer { row = [:] }
                        return row
                    }
                    if let full { outputs.send(.element(result: .success((0..<count).compactMap { full[$0] }))) }

                case .element(.failure(let error)):
                    outputs.send(.element(result: .failure(error)))
                    outputs.finish()

                case .termination: outputs.finish()
                }
            }
        }

        @concurrent
        @inlinable
        public func next() async rethrows -> Element? {
            try await self.bases.next()?.reached()
        }
    }
}
