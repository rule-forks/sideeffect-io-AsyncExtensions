extension AsyncThrowingCurrentValueSubject {

    public struct Iterator: AsyncSubjectIterator {
        let subscription: SubjectSubscription<AsyncThrowingBufferedChannel<Element, any Swift.Error>>
    }
}

extension AsyncThrowingCurrentValueSubject.Iterator {
    public var hasBufferedElements: Bool { self.subscription.channel.hasBufferedElements }

    @concurrent
    public mutating func next() async throws -> Element? {
        try await withTaskCancellationHandler { [subscription] in
            try await subscription.channel.next()
        } onCancel: { [subscription] in
            subscription.unregister()
        }
    }
}
