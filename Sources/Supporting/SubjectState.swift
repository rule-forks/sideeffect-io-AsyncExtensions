@usableFromInline
struct SubjectState<Channel: SubjectChannel, Kept: History>: Sendable where Kept.Element == Channel.Element {
    @usableFromInline
    var terminalState: Termination<Channel.Ending>?
    @usableFromInline
    var history: Kept
    @usableFromInline
    var channels = Readers<Channel>()
    @usableFromInline
    var deliveries = Deliveries()

    @inlinable
    init(history: Kept) { self.history = history }
}
