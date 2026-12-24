extension AsyncSwitchToLatestSequence.Iterator {

    enum ChildValue: Sendable {
        case element(Base.Element.AsyncIterator?, Result<Element?, any Swift.Error>)

        case cancelled
    }
}
