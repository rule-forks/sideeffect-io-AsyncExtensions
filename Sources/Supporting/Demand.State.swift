public import Async_Continuation

extension Demand {
    @usableFromInline
    enum State: Sendable {
        case idle

        case suspended(Async.Continuation<Bool>)

        case active

        case finished
    }
}
