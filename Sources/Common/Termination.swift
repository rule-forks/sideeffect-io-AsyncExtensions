public enum Termination<Failure: Swift.Error>: Sendable {
    case finished
    case failure(Failure)
}

extension Termination {

    var isFinished: Bool {
        if case .finished = self {
            return true
        }
        return false
    }
}
