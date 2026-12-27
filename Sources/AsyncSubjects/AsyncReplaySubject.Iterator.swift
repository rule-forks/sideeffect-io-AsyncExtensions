extension AsyncReplaySubject {

    public struct Iterator: AsyncSubjectIterator {
        @usableFromInline
        let subscription: SubjectSubscription<AsyncBufferedChannel<Element>, NewestHistory<Element>>

        @inlinable
        init(subscription: SubjectSubscription<AsyncBufferedChannel<Element>, NewestHistory<Element>>) { self.subscription = subscription }
    }
}

extension AsyncReplaySubject.Iterator {
    public var hasBufferedElements: Bool { self.subscription.channel.hasBufferedElements }

    @concurrent
    @inlinable
    public mutating func next() async -> Element? {
        await withTaskCancellationHandler { [subscription] in
            await subscription.channel.next()
        } onCancel: { [subscription] in
            subscription.unregister()
        }
    }
}
