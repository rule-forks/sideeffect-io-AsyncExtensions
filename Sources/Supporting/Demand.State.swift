extension Demand {
    enum State {
        case idle

        case suspended(CheckedContinuation<Bool, Never>)

        case active

        case finished
    }
}
