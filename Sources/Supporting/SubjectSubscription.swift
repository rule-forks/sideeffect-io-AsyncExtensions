@usableFromInline
final class SubjectSubscription<Channel: SubjectChannel, Kept: History>: Sendable where Kept.Element == Channel.Element {
    @usableFromInline
    let channel: Channel
    @usableFromInline
    let state: ManagedCriticalState<SubjectState<Channel, Kept>>?

    @inlinable
    init(channel: Channel, state: ManagedCriticalState<SubjectState<Channel, Kept>>?) {
        self.channel = channel
        self.state = state
    }

    @inlinable
    deinit { self.unregister() }
}

extension SubjectSubscription {
    @inlinable
    func unregister() {
        self.state?.withCriticalRegion { $0.channels.remove(self.channel) }
    }
}
