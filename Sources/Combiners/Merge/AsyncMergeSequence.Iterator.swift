extension AsyncMergeSequence {

    public struct Iterator: AsyncIteratorProtocol {
        @usableFromInline
        let bases: RegulatedBases<Element>?

        @inlinable
        init(bases: [Base]) {
            let remaining = ManagedCriticalState(bases.count)
            self.bases =
                bases.isEmpty
                ? nil
                : RegulatedBases(bases) { _, element, outputs in
                    switch element {
                    case .element(let result):
                        outputs.send(element)
                        if case .failure = result { outputs.finish() }

                    case .termination:
                        let isLast = remaining.withCriticalRegion { remaining in
                            remaining -= 1
                            return remaining == 0
                        }
                        if isLast { outputs.finish() }
                    }
                }
        }

        @concurrent
        @inlinable
        public mutating func next() async rethrows -> Element? {
            try await self.bases?.next()?.reached()
        }
    }
}
