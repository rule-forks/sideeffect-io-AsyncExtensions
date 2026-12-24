extension AsyncWithLatestFromSequence {

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.AsyncIterator

        let other: Other

        let otherState: ManagedCriticalState<OtherState>

        var otherTask: Task<Void, Never>?

        var isTerminated: Bool

        var onBaseElement: (@Sendable (Base.Element) -> Void)?

        var onOtherElement: (@Sendable (Other.Element?) -> Void)?

        public init(base: Base.AsyncIterator, other: Other) {
            self.base = base
            self.other = other
            self.otherState = ManagedCriticalState(.idle)
            self.isTerminated = false
        }

        @concurrent
        public mutating func next() async rethrows -> Element? {
            guard !self.isTerminated else { return nil }

            return try await withTaskCancellationHandler { [otherTask, otherState, onBaseElement] in
                do {
                    while true {
                        guard let baseElement = try await base.next() else {
                            isTerminated = true
                            otherTask?.cancel()
                            return nil
                        }

                        onBaseElement?(baseElement)

                        let decision = otherState.withCriticalRegion { state -> BaseDecision in
                            switch state {
                            case .idle:
                                return .pass

                            case .element(.success(let otherElement)):
                                return .returnElement(.success((baseElement, otherElement)))

                            case .element(.failure(let otherError)):
                                return .returnElement(.failure(otherError))
                            }
                        }

                        switch decision {
                        case .pass:
                            continue

                        case .returnElement(let result):
                            return try result.reached()
                        }
                    }
                } catch {
                    isTerminated = true
                    otherTask?.cancel()
                    throw error
                }
            } onCancel: { [otherTask] in
                otherTask?.cancel()
            }
        }
    }
}

extension AsyncWithLatestFromSequence.Iterator {

    @diagnose(SendableMetatypes, as: ignored, reason: "The original's API does not ask that the base conforms outside every actor.")
    mutating func startOther() {
        self.otherTask = Task { [other, otherState, onOtherElement] in
            do {
                for try await element in other {
                    otherState.withCriticalRegion { state in
                        state = .element(.success(element))
                    }
                    onOtherElement?(element)
                }
            } catch {
                otherState.withCriticalRegion { state in
                    state = .element(.failure(error))
                }
            }
        }
    }
}
