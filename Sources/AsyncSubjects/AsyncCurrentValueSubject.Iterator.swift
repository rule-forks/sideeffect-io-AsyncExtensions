extension AsyncCurrentValueSubject {

    public struct Iterator: AsyncSubjectIterator {
        @usableFromInline
        let subscription: SubjectSubscription<AsyncBufferedChannel<Element>, CurrentHistory<Element>>

        @inlinable
        init(subscription: SubjectSubscription<AsyncBufferedChannel<Element>, CurrentHistory<Element>>) { self.subscription = subscription }
    }
}

extension AsyncCurrentValueSubject.Iterator {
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
