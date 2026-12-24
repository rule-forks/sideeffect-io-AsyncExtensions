extension AsyncMergeSequence {

    public struct Iterator: AsyncIteratorProtocol {
        let bases: RegulatedBases<Element>?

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
        public mutating func next() async rethrows -> Element? {
            try await self.bases?.next()?.reached()
        }
    }
}
