extension AsyncBufferedChannel {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        let channel: AsyncBufferedChannel<Element>
    }
}

extension AsyncBufferedChannel.Iterator {
    @concurrent
    public func next() async -> Element? {
        await self.channel.next()
    }
}
