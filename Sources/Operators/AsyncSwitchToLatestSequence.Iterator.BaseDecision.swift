extension AsyncSwitchToLatestSequence.Iterator {

    enum BaseDecision {
        case resumeNext(CheckedContinuation<Task<ChildValue?, Never>?, Never>, Task<ChildValue?, Never>?)

        case cancelPreviousChildTask(Task<ChildValue?, Never>?)

        case stop
    }
}
