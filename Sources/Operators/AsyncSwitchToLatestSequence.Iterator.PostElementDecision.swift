extension AsyncSwitchToLatestSequence.Iterator {

    enum PostElementDecision {
        case returnElement(Result<Element, any Swift.Error>)

        case returnError(Result<Element, any Swift.Error>)

        case returnFinish

        case pass
    }
}
