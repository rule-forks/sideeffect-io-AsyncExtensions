extension AsyncSequence {
    public func withLatest<Other: AsyncSequence>(
        from other: Other
    ) -> AsyncWithLatestFromSequence<Self, Other> {
        AsyncWithLatestFromSequence(self, other)
    }
}

public struct AsyncWithLatestFromSequence<Base: AsyncSequence, Other: AsyncSequence>: AsyncSequence
where Other: Sendable, Other.Element: Sendable {
    let base: Base

    let other: Other

    var onBaseElement: (@Sendable (Base.Element) -> Void)?

    var onOtherElement: (@Sendable (Other.Element?) -> Void)?

    init(_ base: Base, _ other: Other) {
        self.base = base
        self.other = other
    }
}

extension AsyncWithLatestFromSequence {
    public typealias Element = (Base.Element, Other.Element)
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> Iterator {
        var iterator = Iterator(
            base: self.base.makeAsyncIterator(),
            other: self.other
        )
        iterator.onBaseElement = onBaseElement
        iterator.onOtherElement = onOtherElement
        iterator.startOther()
        return iterator
    }
}

extension AsyncWithLatestFromSequence: Sendable where Base: Sendable {}
