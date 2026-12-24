extension AsyncJustSequence {

    public struct Iterator: AsyncIteratorProtocol {
        let pendingSource: ManagedCriticalState<Source?>

        init(source: Source) {
            self.pendingSource = ManagedCriticalState(source)
        }

        @concurrent
        public mutating func next() async -> Element? {
            let source = self.pendingSource.withCriticalRegion { pendingSource -> Source? in
                defer { pendingSource = nil }
                return pendingSource
            }
            guard !Task.isCancelled, let source else { return nil }
            switch source {
            case .value(let element):
                return element

            case .factory(let factory):
                let element = await factory()
                return Task.isCancelled ? nil : element
            }
        }
    }
}
extension AsyncJustSequence.Iterator: Sendable where Element: Sendable {}
