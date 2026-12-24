struct RegulatedBases<Output>: Sendable {

    private let isClosed = ManagedCriticalState(false)
    private let outputs: Outputs
    private let request: @Sendable () -> Void
    private let task: Task<Void, Never>

    @diagnose(SendableMetatypes, as: ignored, reason: "The original's API does not ask that the base conforms outside every actor.")
    init<Base: AsyncSequence>(
        _ bases: [Base],
        forward: @escaping @Sendable (Int, RegulatedElement<Base.Element>, Outputs) -> Void
    ) {
        let outputs = Outputs()
        let regulators = bases.enumerated().map { index, base in
            Regulator(base) { element in forward(index, element, outputs) }
        }
        self.outputs = outputs
        self.request = {
            for regulator in regulators { regulator.requestNextRegulatedElement() }
        }
        self.task = Task {
            await withTaskGroup(of: Void.self) { group in
                for regulator in regulators {
                    group.addTask { await regulator.iterate() }
                }
            }
        }
    }
}

extension RegulatedBases {
    func next() async -> Result<Output, any Swift.Error>? {
        await withTaskCancellationHandler {
            self.request()
            guard case .element(let result) = await self.outputs.next(), !self.isClosed.criticalState else {
                self.close()
                return nil
            }
            if case .failure = result { self.close() }
            return result
        } onCancel: {
            self.close()
        }
    }

    private func close() {
        self.isClosed.apply(criticalState: true)
        self.outputs.finish()
        self.task.cancel()
    }
}

extension RegulatedBases {
    typealias Outputs = AsyncBufferedChannel<RegulatedElement<Output>>
}
