extension AsyncWithLatestFrom2Sequence.Iterator {

    struct OthersState {
        var other1State: Other1State

        var other2State: Other2State
    }
}

extension AsyncWithLatestFrom2Sequence.Iterator.OthersState {
    static var idle: Self {
        Self(other1State: .idle, other2State: .idle)
    }
}
