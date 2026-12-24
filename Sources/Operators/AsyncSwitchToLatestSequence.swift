extension AsyncSequence where Element: AsyncSequence {
    public func switchToLatest() -> AsyncSwitchToLatestSequence<Self> where Self.Element.Element: Sendable {
        AsyncSwitchToLatestSequence<Self>(self)
    }
}

public struct AsyncSwitchToLatestSequence<Base: AsyncSequence>: AsyncSequence
where Base.Element: AsyncSequence, Base: Sendable, Base.Element.Element: Sendable, Base.Element.AsyncIterator: Sendable {
    let base: Base

    init(_ base: Base) {
        self.base = base
    }
}

extension AsyncSwitchToLatestSequence {
    public typealias Element = Base.Element.Element
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> Iterator {
        Iterator(self.base)
    }
}

extension AsyncSwitchToLatestSequence: Sendable where Base: Sendable {}
