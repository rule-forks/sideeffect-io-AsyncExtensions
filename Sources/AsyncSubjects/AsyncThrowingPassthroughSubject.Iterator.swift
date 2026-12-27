extension AsyncThrowingPassthroughSubject {

    public struct Iterator: AsyncSubjectIterator {
        @usableFromInline
        let subscription: SubjectSubscription<AsyncThrowingBufferedChannel<Element, any Swift.Error>, NoHistory<Element>>

        @inlinable
        init(subscription: SubjectSubscription<AsyncThrowingBufferedChannel<Element, any Swift.Error>, NoHistory<Element>>) { self.subscription = subscription }
    }
}

extension AsyncThrowingPassthroughSubject.Iterator {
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
