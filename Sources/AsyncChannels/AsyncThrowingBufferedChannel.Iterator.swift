extension AsyncThrowingBufferedChannel {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        @inlinable
        init(channel: AsyncThrowingBufferedChannel<Element, Failure>) { self.channel = channel }

        @usableFromInline
        let channel: AsyncThrowingBufferedChannel<Element, Failure>
    }
}

extension AsyncThrowingBufferedChannel.Iterator {
    @concurrent
    @inlinable
    public func next() async throws -> Element? {
        try await self.channel.next()
    }
}
