final class SubjectSubscription<Channel: SubjectChannel>: Sendable {
    let channel: Channel
    let unregister: @Sendable () -> Void

    init(channel: Channel, unregister: @escaping @Sendable () -> Void) {
        self.channel = channel
        self.unregister = unregister
    }

    deinit { self.unregister() }
}
