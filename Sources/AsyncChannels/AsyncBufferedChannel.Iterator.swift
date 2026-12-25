extension AsyncBufferedChannel {

    public struct Iterator: AsyncIteratorProtocol, Sendable {
        @inlinable
        init(channel: AsyncBufferedChannel<Element>) { self.channel = channel }

        @usableFromInline
        let channel: AsyncBufferedChannel<Element>
    }
}

extension AsyncBufferedChannel.Iterator {
    @concurrent
    @inlinable
    public func next() async -> Element? {
        await self.channel.next()
    }
}
