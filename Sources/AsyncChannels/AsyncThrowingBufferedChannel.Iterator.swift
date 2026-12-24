extension AsyncThrowingBufferedChannel {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        let channel: AsyncThrowingBufferedChannel<Element, Failure>
    }
}

extension AsyncThrowingBufferedChannel.Iterator {
    @concurrent
    public func next() async throws -> Element? {
        try await self.channel.next()
    }
}
