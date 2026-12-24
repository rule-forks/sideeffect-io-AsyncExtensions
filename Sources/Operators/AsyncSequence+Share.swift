extension AsyncSequence {
    public func share() -> AsyncShareSequence<Self> where Self.AsyncIterator: Sendable, Element: Sendable {
        let subject = AsyncThrowingPassthroughSubject<Element, any Swift.Error>()
        return self.multicast(subject).autoconnect()
    }
}

public typealias AsyncShareSequence<S: AsyncSequence> = AsyncMulticastSequence<S, AsyncThrowingPassthroughSubject<S.Element, any Swift.Error>>
