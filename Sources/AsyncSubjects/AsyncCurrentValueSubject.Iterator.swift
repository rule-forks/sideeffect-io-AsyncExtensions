extension AsyncCurrentValueSubject {

    public struct Iterator: AsyncSubjectIterator {
        let subscription: SubjectSubscription<AsyncBufferedChannel<Element>>
    }
}

extension AsyncCurrentValueSubject.Iterator {
    public var hasBufferedElements: Bool { self.subscription.channel.hasBufferedElements }

    @concurrent
    public mutating func next() async -> Element? {
        await withTaskCancellationHandler { [subscription] in
            await subscription.channel.next()
        } onCancel: { [subscription] in
            subscription.unregister()
        }
    }
}
