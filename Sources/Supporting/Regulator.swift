final class Regulator<Base: AsyncSequence> {
    private let base: Base
    private let demand = Demand()
    private let onNextRegulatedElement: @Sendable (RegulatedElement<Base.Element>) -> Void

    init(
        _ base: Base,
        onNextRegulatedElement: @escaping @Sendable (RegulatedElement<Base.Element>) -> Void
    ) {
        self.base = base
        self.onNextRegulatedElement = onNextRegulatedElement
    }
}

// SAFETY: the base is read once, in the one task that iterates; the rest of the state is behind the lock of the demand. The original's API asks no base to be Sendable.
extension Regulator: @unchecked Sendable {}

extension Regulator {
    @concurrent
    func iterate() async {
        await withTaskCancellationHandler {
            var iterator = self.base.makeAsyncIterator()
            do {
                while await self.demand.isAwaited() {
                    guard let element = try await iterator.next() else {
                        self.demand.finish()
                        self.onNextRegulatedElement(.termination)
                        return
                    }
                    self.demand.satisfy()
                    self.onNextRegulatedElement(.element(result: .success(element)))
                }
            } catch {
                self.demand.finish()
                self.onNextRegulatedElement(.element(result: .failure(error)))
            }
        } onCancel: { [demand] in
            demand.finish()
        }
    }

    func requestNextRegulatedElement() { self.demand.request() }
}
