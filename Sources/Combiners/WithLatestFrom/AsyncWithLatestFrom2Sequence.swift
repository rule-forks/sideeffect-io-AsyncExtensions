extension AsyncSequence {
    public func withLatest<Other1: AsyncSequence, Other2: AsyncSequence>(
        from other1: Other1,
        _ other2: Other2
    ) -> AsyncWithLatestFrom2Sequence<Self, Other1, Other2> {
        AsyncWithLatestFrom2Sequence(self, other1, other2)
    }
}

public struct AsyncWithLatestFrom2Sequence<Base: AsyncSequence, Other1: AsyncSequence, Other2: AsyncSequence>: AsyncSequence
where Other1: Sendable, Other2: Sendable, Other1.Element: Sendable, Other2.Element: Sendable {
    let base: Base

    let other1: Other1

    let other2: Other2

    var onBaseElement: (@Sendable (Base.Element) -> Void)?

    var onOther1Element: (@Sendable (Other1.Element?) -> Void)?

    var onOther2Element: (@Sendable (Other2.Element?) -> Void)?

    init(_ base: Base, _ other1: Other1, _ other2: Other2) {
        self.base = base
        self.other1 = other1
        self.other2 = other2
    }
}

extension AsyncWithLatestFrom2Sequence {
    public typealias Element = (Base.Element, Other1.Element, Other2.Element)
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> Iterator {
        var iterator = Iterator(
            base: self.base.makeAsyncIterator(),
            other1: self.other1,
            other2: self.other2
        )
        iterator.onBaseElement = onBaseElement
        iterator.onOther1Element = onOther1Element
        iterator.onOther2Element = onOther2Element
        iterator.startOthers()
        return iterator
    }
}

extension AsyncWithLatestFrom2Sequence: Sendable where Base: Sendable {}
