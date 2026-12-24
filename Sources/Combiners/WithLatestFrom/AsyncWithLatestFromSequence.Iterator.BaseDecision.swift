extension AsyncWithLatestFromSequence.Iterator {

    enum BaseDecision {
        case pass

        case returnElement(Result<Element, any Swift.Error>)
    }
}
