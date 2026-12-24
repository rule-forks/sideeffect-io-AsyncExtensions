extension AsyncSequence {
    public func eraseToAnyAsyncSequence() -> AnyAsyncSequence<Element> where Self: Sendable {
        AnyAsyncSequence(self)
    }
}

public struct AnyAsyncSequence<Element>: AsyncSequence {

    private let makeAsyncIteratorClosure: @Sendable () -> AsyncIterator

    public init<Base: AsyncSequence>(_ base: Base) where Base.Element == Element, Base: Sendable {
        self.makeAsyncIteratorClosure = { AnyAsyncIterator(base: base.makeAsyncIterator()) }
    }
}

extension AnyAsyncSequence: Sendable {}

extension AnyAsyncSequence {
    public typealias AsyncIterator = AnyAsyncIterator<Element>

    public func makeAsyncIterator() -> AsyncIterator {
        self.makeAsyncIteratorClosure()
    }
}
