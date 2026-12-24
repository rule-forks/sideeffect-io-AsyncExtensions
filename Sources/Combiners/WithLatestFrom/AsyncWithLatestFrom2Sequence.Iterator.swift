extension AsyncWithLatestFrom2Sequence {

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.AsyncIterator

        let other1: Other1

        let other2: Other2

        let othersState: ManagedCriticalState<OthersState>

        var othersTask: Task<Void, Never>?

        var isTerminated: ManagedCriticalState<Bool>

        var onBaseElement: (@Sendable (Base.Element) -> Void)?

        var onOther1Element: (@Sendable (Other1.Element?) -> Void)?

        var onOther2Element: (@Sendable (Other2.Element?) -> Void)?

        public init(base: Base.AsyncIterator, other1: Other1, other2: Other2) {
            self.base = base
            self.other1 = other1
            self.other2 = other2
            self.othersState = ManagedCriticalState(.idle)
            self.isTerminated = ManagedCriticalState(false)
        }

        @concurrent
        public mutating func next() async rethrows -> Element? {
            let shouldReturnNil = self.isTerminated.withCriticalRegion { $0 }
            guard !shouldReturnNil else { return nil }

            return try await withTaskCancellationHandler { [othersTask, othersState, onBaseElement] in
                do {
                    while true {
                        guard let baseElement = try await base.next() else {
                            isTerminated.withCriticalRegion { isTerminated in
                                isTerminated = true
                            }
                            othersTask?.cancel()
                            return nil
                        }

                        onBaseElement?(baseElement)

                        let decision = othersState.withCriticalRegion { state -> BaseDecision in
                            switch (state.other1State, state.other2State) {
                            case (.idle, _):
                                return .pass

                            case (_, .idle):
                                return .pass

                            case (.element(.success(let other1Element)), .element(.success(let other2Element))):
                                return .returnElement(.success((baseElement, other1Element, other2Element)))

                            case (.element(.failure(let otherError)), _):
                                return .returnElement(.failure(otherError))

                            case (_, .element(.failure(let otherError))):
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
                    isTerminated.withCriticalRegion { isTerminated in
                        isTerminated = true
                    }
                    othersTask?.cancel()
                    throw error
                }
            } onCancel: { [isTerminated, othersTask] in
                isTerminated.withCriticalRegion { isTerminated in
                    isTerminated = true
                }
                othersTask?.cancel()
            }
        }
    }
}

extension AsyncWithLatestFrom2Sequence.Iterator {

    @diagnose(SendableMetatypes, as: ignored, reason: "The original's API does not ask that the base conforms outside every actor.")
    mutating func startOthers() {
        self.othersTask = Task { [othersState, other1, other2, onOther1Element, onOther2Element] in
            await withTaskGroup(of: Void.self) { group in
                group.addTask {
                    do {
                        for try await element in other1 {
                            othersState.withCriticalRegion { state in
                                state.other1State = .element(.success(element))
                            }
                            onOther1Element?(element)
                        }
                    } catch {
                        othersState.withCriticalRegion { state in
                            state.other1State = .element(.failure(error))
                        }
                    }
                }

                group.addTask {
                    do {
                        for try await element in other2 {
                            othersState.withCriticalRegion { state in
                                state.other2State = .element(.success(element))
                            }
                            onOther2Element?(element)
                        }
                    } catch {
                        othersState.withCriticalRegion { state in
                            state.other2State = .element(.failure(error))
                        }
                    }
                }
            }
        }
    }
}
