extension AsyncSwitchToLatestSequence.Iterator {

    enum NextDecision {
        case immediatelyResume(Task<ChildValue?, Never>?)

        case suspend
    }
}
