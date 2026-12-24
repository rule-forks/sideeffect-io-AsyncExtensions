extension AsyncJustSequence {

    enum Source {
        case value(Element?)

        case factory(@Sendable @concurrent () async -> Element?)
    }
}
extension AsyncJustSequence.Source: Sendable where Element: Sendable {}
