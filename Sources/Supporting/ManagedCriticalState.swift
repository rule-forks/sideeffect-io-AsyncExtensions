public import Lock

@usableFromInline
final class ManagedCriticalState<State> {
    // SAFETY: the original's API is synchronous and is called from any thread, cancellation handlers included, so an actor cannot hold the state; it is of any type, which an atomic cannot hold.
    @usableFromInline let state: Lock<State>

    @inlinable
    init(_ initial: State) {
        // SAFETY: the caller gives the state up here, as the original's callers do; only the lock reaches it afterwards.
        nonisolated(unsafe) let initial = initial
        self.state = unsafe Lock(initial)
    }
}

extension ManagedCriticalState: Sendable where State: Sendable {}

extension ManagedCriticalState {

    @discardableResult
    @inlinable
    func withCriticalRegion<R>(_ critical: (inout State) throws -> R) rethrows -> R {
        try self.state.withLock { state in
            // SAFETY: a result that shares the state with the lock is a copy of a value; what is Sendable is checked where the state is declared.
            nonisolated(unsafe) let result = try critical(&state)
            return unsafe result
        }
    }

    @inlinable
    func apply(criticalState newState: State) {
        self.withCriticalRegion { $0 = newState }
    }

    @inlinable
    var criticalState: State {
        self.withCriticalRegion { $0 }
    }
}
