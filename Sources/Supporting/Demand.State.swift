extension Demand {
    @usableFromInline
    enum State: Sendable {
        case idle

        case suspended(CheckedContinuation<Bool, Never>)

        case active

        case finished
    }
}
