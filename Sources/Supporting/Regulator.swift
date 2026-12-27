@usableFromInline
final class Regulator<Base: AsyncSequence> {
    @usableFromInline let base: Base
    @usableFromInline let demand = Demand()
    @usableFromInline let onNextRegulatedElement: @Sendable (RegulatedElement<Base.Element>) -> Void

    @inlinable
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
    @diagnose(SendableMetatypes, as: ignored, reason: "The cancellation handler reaches the demand alone, which is Sendable; the original's API asks no base to conform outside every actor.")
    @inlinable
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
        } onCancel: {
            self.demand.finish()
        }
    }

    @inlinable
    func requestNextRegulatedElement() { self.demand.request() }
}
