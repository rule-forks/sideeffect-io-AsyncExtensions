public import Async_Continuation
public import Lock

@usableFromInline
struct Demand: ~Copyable, Sendable {
    // SAFETY: a base asks and is asked from two tasks and a cancellation handler, all synchronous; a continuation is stored, which an atomic cannot hold.
    @usableFromInline let state = Lock(State.idle)

    @inlinable
    init() {}
}

extension Demand {
    @inlinable
    func isAwaited() async -> Bool {
        await unsafe withUnsafeContinuation { suspended in
            let continuation = unsafe Async.Continuation(suspended)
            let answer = self.state.withLock { state -> Bool? in
                switch state {
                case .idle:
                    state = .suspended(continuation)
                    return nil

                case .suspended, .finished: return false
                case .active: return true
                }
            }
            if let answer { continuation.resume(returning: answer) }
        }
    }

    @inlinable
    func request() {
        let continuation = self.state.withLock { state -> Async.Continuation<Bool>? in
            switch state {
            case .suspended(let continuation):
                state = .active
                return continuation

            case .idle:
                state = .active
                return nil

            case .active, .finished: return nil
            }
        }
        continuation?.resume(returning: true)
    }

    @inlinable
    func satisfy() {
        self.state.withLock { state in
            if case .active = state { state = .idle }
        }
    }

    @inlinable
    func finish() {
        let continuation = self.state.withLock { state -> Async.Continuation<Bool>? in
            defer { state = .finished }
            guard case .suspended(let continuation) = state else { return nil }
            return continuation
        }
        continuation?.resume(returning: false)
    }
}
