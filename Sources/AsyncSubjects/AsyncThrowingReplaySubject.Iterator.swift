extension AsyncThrowingReplaySubject {

    public struct Iterator: AsyncSubjectIterator {
        @usableFromInline
        let subscription: SubjectSubscription<AsyncThrowingBufferedChannel<Element, any Swift.Error>, NewestHistory<Element>>

        @inlinable
        init(subscription: SubjectSubscription<AsyncThrowingBufferedChannel<Element, any Swift.Error>, NewestHistory<Element>>) { self.subscription = subscription }
    }
}

extension AsyncThrowingReplaySubject.Iterator {
    public var hasBufferedElements: Bool { self.subscription.channel.hasBufferedElements }

    @concurrent
    @inlinable
    public mutating func next() async throws -> Element? {
        try await withTaskCancellationHandler { [subscription] in
            try await subscription.channel.next()
        } onCancel: { [subscription] in
            subscription.unregister()
        }
    }
}
