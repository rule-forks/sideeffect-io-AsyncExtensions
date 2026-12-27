@usableFromInline
final class SubjectSubscription<Channel: SubjectChannel, Kept: History>: Sendable where Kept.Element == Channel.Element {
    @usableFromInline
    let channel: Channel
    @usableFromInline
    let state: ManagedCriticalState<SubjectState<Channel, Kept>>?
    @usableFromInline
    let id: Int

    @inlinable
    init(channel: Channel, state: ManagedCriticalState<SubjectState<Channel, Kept>>?, id: Int) {
        self.channel = channel
        self.state = state
        self.id = id
    }

    @inlinable
    deinit { self.unregister() }
}

extension SubjectSubscription {
    @inlinable
    func unregister() {
        self.state?.withCriticalRegion { state in
            state.channels[self.id] = nil
        }
    }
}
