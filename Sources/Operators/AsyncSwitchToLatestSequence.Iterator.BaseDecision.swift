internal import Async_Continuation

extension AsyncSwitchToLatestSequence.Iterator {

    enum BaseDecision {
        case resumeNext(Async.Continuation<Task<ChildValue?, Never>?>, Task<ChildValue?, Never>?)

        case cancelPreviousChildTask(Task<ChildValue?, Never>?)

        case stop
    }
}
