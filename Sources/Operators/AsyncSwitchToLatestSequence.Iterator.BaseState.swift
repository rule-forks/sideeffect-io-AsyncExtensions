internal import Async_Continuation

extension AsyncSwitchToLatestSequence.Iterator {
    enum BaseState {
        case notStarted

        case idle

        case waitingForChildIterator(Async.Continuation<Task<ChildValue?, Never>?>)

        case newChildIteratorAvailable(Result<Base.Element.AsyncIterator, any Swift.Error>)

        case processingChildIterator(Result<Base.Element.AsyncIterator, any Swift.Error>)

        case finished(Result<Base.Element.AsyncIterator, any Swift.Error>?)

        case failed(any Swift.Error)

        case cancelled
    }
}

extension AsyncSwitchToLatestSequence.Iterator.BaseState {
    var isCancelled: Bool {
        if case .cancelled = self {
            return true
        }
        return false
    }

    var isFinished: Bool {
        if case .finished = self {
            return true
        }
        return false
    }

    var isNewAvailableChildIterator: Bool {
        if case .newChildIteratorAvailable = self {
            return true
        }
        return false
    }

    var childIterator: Result<Base.Element.AsyncIterator, any Swift.Error>? {
        switch self {
        case .newChildIteratorAvailable(let childIterator),
            .processingChildIterator(let childIterator):
            return childIterator

        case .finished(let childIterator):
            return childIterator

        case .failed(let error):
            return .failure(error)

        default:
            return nil
        }
    }
}
