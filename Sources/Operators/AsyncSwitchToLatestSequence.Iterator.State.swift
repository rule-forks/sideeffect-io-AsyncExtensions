extension AsyncSwitchToLatestSequence.Iterator {

    struct State {
        var childTask: Task<ChildValue?, Never>?

        var base: BaseState
    }
}

extension AsyncSwitchToLatestSequence.Iterator.State {
    static var initial: Self {
        Self(childTask: nil, base: .notStarted)
    }
}
