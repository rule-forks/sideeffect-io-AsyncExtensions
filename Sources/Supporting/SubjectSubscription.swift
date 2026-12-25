@usableFromInline
final class SubjectSubscription<Channel: SubjectChannel>: Sendable {
    @usableFromInline
    let channel: Channel
    @usableFromInline
    let unregister: @Sendable () -> Void

    @inlinable
    init(channel: Channel, unregister: @escaping @Sendable () -> Void) {
        self.channel = channel
        self.unregister = unregister
    }

    @inlinable
    deinit { self.unregister() }
}
