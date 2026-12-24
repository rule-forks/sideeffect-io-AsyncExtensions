extension AsyncWithLatestFrom2Sequence.Iterator {
    enum Other1State {
        case idle

        case element(Result<Other1.Element, any Swift.Error>)
    }
}
