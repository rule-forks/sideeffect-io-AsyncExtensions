@usableFromInline
struct RegulatedBases<Output>: Sendable {

    @usableFromInline let isClosed = ManagedCriticalState(false)
    @usableFromInline let outputs: Outputs
    @usableFromInline let request: @Sendable () -> Void
    @usableFromInline let task: Task<Void, Never>

    @diagnose(SendableMetatypes, as: ignored, reason: "The original's API does not ask that the base conforms outside every actor.")
    @inlinable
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
    @inlinable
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

    @usableFromInline func close() {
        self.isClosed.apply(criticalState: true)
        self.outputs.finish()
        self.task.cancel()
    }
}

extension RegulatedBases {
    @usableFromInline
    typealias Outputs = AsyncBufferedChannel<RegulatedElement<Output>>
}
