extension AsyncWithLatestFromSequence.Iterator {
    enum OtherState {
        case idle

        case element(Result<Other.Element, any Swift.Error>)
    }
}
