extension AsyncSequence {
    public func handleEvents(
        onStart: (@Sendable @concurrent () async -> Void)? = nil,
        onElement: (@Sendable @concurrent (Element) async -> Void)? = nil,
        onCancel: (@Sendable @concurrent () async -> Void)? = nil,
        onFinish: (@Sendable @concurrent (Termination<any Swift.Error>) async -> Void)? = nil
    ) -> AsyncHandleEventsSequence<Self> {
        AsyncHandleEventsSequence(
            self,
            onStart: onStart,
            onElement: onElement,
            onCancel: onCancel,
            onFinish: onFinish
        )
    }
}

public struct AsyncHandleEventsSequence<Base: AsyncSequence>: AsyncSequence {
    var base: Base

    let onStart: (@Sendable @concurrent () async -> Void)?

    let onElement: (@Sendable @concurrent (Base.Element) async -> Void)?

    let onCancel: (@Sendable @concurrent () async -> Void)?

    let onFinish: (@Sendable @concurrent (Termination<any Swift.Error>) async -> Void)?

    public init(
        _ base: Base,
        onStart: (@Sendable @concurrent () async -> Void)?,
        onElement: (@Sendable @concurrent (Base.Element) async -> Void)?,
        onCancel: (@Sendable @concurrent () async -> Void)?,
        onFinish: (@Sendable @concurrent (Termination<any Swift.Error>) async -> Void)?
    ) {
        self.base = base
        self.onStart = onStart
        self.onElement = onElement
        self.onCancel = onCancel
        self.onFinish = onFinish
    }
}

extension AsyncHandleEventsSequence {
    public typealias Element = Base.Element
    public typealias AsyncIterator = Iterator

    public func makeAsyncIterator() -> AsyncIterator {
        Iterator(
            base: self.base.makeAsyncIterator(),
            onStart: self.onStart,
            onElement: self.onElement,
            onCancel: self.onCancel,
            onFinish: self.onFinish
        )
    }
}

extension AsyncHandleEventsSequence: Sendable where Base: Sendable {}
