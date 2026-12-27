extension AsyncPassthroughSubject {

    public struct Iterator: AsyncSubjectIterator {
        @inlinable
        init(subscription: SubjectSubscription<AsyncBufferedChannel<Element>, NoHistory<Element>>) { self.subscription = subscription }

        @usableFromInline
        let subscription: SubjectSubscription<AsyncBufferedChannel<Element>, NoHistory<Element>>
    }
}

extension AsyncPassthroughSubject.Iterator {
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
