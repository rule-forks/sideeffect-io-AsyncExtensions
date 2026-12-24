struct SubjectState<Channel: SubjectChannel, Kept: History>: Sendable where Kept.Element == Channel.Element {
    var terminalState: Termination<Channel.Ending>?
    var history: Kept
    var channels: [Int: Channel] = [:]
    var ids = 0
    var deliveries = Deliveries()

    init(history: Kept) { self.history = history }
}
