internal import Async_Continuation

extension AsyncSwitchToLatestSequence {

    public struct Iterator: AsyncIteratorProtocol {
        var baseTask: Task<Void, Never>?

        let base: Base

        let state: ManagedCriticalState<State>

        init(_ base: Base) {
            self.state = ManagedCriticalState(.initial)
            self.base = base
        }

        @concurrent
        public mutating func next() async rethrows -> Element? {
            guard !Task.isCancelled else {
                Self.cancel(baseTask: self.baseTask, state: self.state)
                return nil
            }
            self.startBase()

            return try await withTaskCancellationHandler {
                while true {
                    let childTask = await unsafe withUnsafeContinuation { [state] (suspended: UnsafeContinuation<Task<ChildValue?, Never>?, Never>) in
                        let continuation = unsafe Async.Continuation(suspended)
                        let decision = state.withCriticalRegion { state -> NextDecision in
                            switch state.base {
                            case .cancelled:
                                return .immediatelyResume(nil)

                            case .newChildIteratorAvailable(let childIterator):
                                state.base = .processingChildIterator(childIterator)
                                let childTask = Self.makeChildTask(childIterator: childIterator)
                                state.childTask = childTask
                                return .immediatelyResume(childTask)

                            case .processingChildIterator(let childIterator):
                                let childTask = Self.makeChildTask(childIterator: childIterator)
                                state.childTask = childTask
                                return .immediatelyResume(childTask)

                            case .finished(let childIterator):
                                let childTask = Self.makeChildTask(childIterator: childIterator)
                                state.childTask = childTask
                                return .immediatelyResume(childTask)

                            case .failed(let error):
                                let childTask = Self.makeChildTask(childIterator: .failure(error))
                                state.childTask = childTask
                                return .immediatelyResume(childTask)

                            default:
                                state.base = .waitingForChildIterator(continuation)
                                return .suspend
                            }
                        }

                        switch decision {
                        case .suspend:
                            break

                        case .immediatelyResume(let childTask):
                            continuation.resume(returning: childTask)
                        }
                    }

                    let value = await childTask?.value

                    let decision = state.withCriticalRegion { state -> PostElementDecision in
                        state.childTask = nil
                        if state.base.isCancelled {
                            return .returnFinish
                        } else if state.base.isNewAvailableChildIterator {
                            return .pass
                        } else {
                            switch value {
                            case .element(_, .success(nil)) where state.base.isFinished:
                                return .returnFinish

                            case .element(_, .success(nil)) where !state.base.isFinished:
                                state.base = .idle
                                return .pass

                            case .element(_, .failure(let error)):
                                state.base = .failed(error)
                                return .returnError(.failure(error))

                            case .element(.some(let childIterator), .success(.some(let element))) where state.base.isFinished:
                                state.base = .finished(.success(childIterator))
                                return .returnElement(.success(element))

                            case .element(.some(let childIterator), .success(.some(let element))) where !state.base.isFinished:
                                state.base = .processingChildIterator(.success(childIterator))
                                return .returnElement(.success(element))

                            case .cancelled where state.base.childIterator != nil:
                                return .pass

                            default:
                                return .returnFinish
                            }
                        }
                    }

                    switch decision {
                    case .pass:
                        continue

                    case .returnFinish:
                        return nil

                    case .returnError(let error):
                        baseTask?.cancel()
                        return try error.reached()

                    case .returnElement(let element):
                        return try element.reached()
                    }
                }
            } onCancel: { [baseTask, state] in
                Self.cancel(baseTask: baseTask, state: state)
            }
        }
    }
}

extension AsyncSwitchToLatestSequence.Iterator {

    mutating func startBase() {
        let wasBaseAlreadyStarted = self.state.withCriticalRegion { state -> Bool in
            switch state.base {
            case .notStarted:
                state.base = .idle
                return false

            default:
                return true
            }
        }

        guard !wasBaseAlreadyStarted else { return }

        self.baseTask = Task { [base, state] in
            do {
                for try await child in base {
                    guard !Task.isCancelled else { return }
                    let childIterator = child.makeAsyncIterator()
                    let decision = state.withCriticalRegion { state -> BaseDecision in
                        guard !state.base.isCancelled else { return .stop }
                        switch state.base {
                        case .waitingForChildIterator(let continuation):
                            state.base = .processingChildIterator(.success(childIterator))
                            let childTask = Self.makeChildTask(childIterator: .success(childIterator))
                            state.childTask = childTask
                            return .resumeNext(continuation, childTask)

                        default:
                            state.base = .newChildIteratorAvailable(.success(childIterator))
                            return .cancelPreviousChildTask(state.childTask)
                        }
                    }

                    switch decision {
                    case .stop:
                        return

                    case .cancelPreviousChildTask(let task):
                        task?.cancel()

                    case .resumeNext(let continuation, let childTask):
                        continuation.resume(returning: childTask)
                    }
                }

                let decision = state.withCriticalRegion { state -> BaseDecision in
                    guard !state.base.isCancelled else { return .stop }
                    switch state.base {
                    case .waitingForChildIterator(let continuation):
                        state.base = .finished(nil)
                        return .resumeNext(continuation, nil)

                    default:
                        state.base = .finished(state.base.childIterator)
                        return .cancelPreviousChildTask(nil)
                    }
                }

                switch decision {
                case .stop:
                    return

                case .cancelPreviousChildTask:
                    break

                case .resumeNext(let continuation, let childTask):
                    continuation.resume(returning: childTask)
                }
            } catch {
                let decision = state.withCriticalRegion { state -> BaseDecision in
                    guard !state.base.isCancelled else { return .stop }
                    switch state.base {
                    case .waitingForChildIterator(let continuation):
                        state.base = .failed(error)
                        let childTask = Self.makeChildTask(childIterator: .failure(error))
                        state.childTask = childTask
                        return .resumeNext(continuation, childTask)

                    default:
                        state.base = .failed(error)
                        return .cancelPreviousChildTask(state.childTask)
                    }
                }

                switch decision {
                case .stop:
                    return

                case .cancelPreviousChildTask(let task):
                    task?.cancel()

                case .resumeNext(let continuation, let childTask):
                    continuation.resume(returning: childTask)
                }
            }
        }
    }

    static func makeChildTask(childIterator: Result<Base.Element.AsyncIterator, any Swift.Error>?) -> Task<ChildValue?, Never> {
        Task {
            do {
                try Task.checkCancellation()
                guard var iterator = try childIterator?.get() else { return nil }
                let element = try await iterator.next()
                try Task.checkCancellation()
                return .element(iterator, .success(element))
            } catch is CancellationError {
                return .cancelled
            } catch {
                return .element(nil, .failure(error))
            }
        }
    }

    static func cancel(baseTask: Task<Void, Never>?, state: ManagedCriticalState<State>) {
        let cancellation = state.withCriticalRegion {
            state -> (
                continuation: Async.Continuation<Task<ChildValue?, Never>?>?,
                childTask: Task<ChildValue?, Never>?
            ) in
            let continuation: Async.Continuation<Task<ChildValue?, Never>?>?
            if case .waitingForChildIterator(let waiting) = state.base {
                continuation = waiting
            } else {
                continuation = nil
            }
            let childTask = state.childTask
            state.base = .cancelled
            state.childTask = nil
            return (continuation, childTask)
        }

        cancellation.continuation?.resume(returning: nil)
        baseTask?.cancel()
        cancellation.childTask?.cancel()
    }
}
