extension AsyncWithLatestFrom2Sequence.Iterator {

    enum Other2State {
        case idle

        case element(Result<Other2.Element, any Swift.Error>)
    }
}
