public struct AnyAsyncIterator<Element>: AsyncIteratorProtocol {

    private let nextClosure: @concurrent () async throws -> Element?

    public init<Base: AsyncIteratorProtocol>(base: Base) where Base.Element == Element {
        var mutableBase = base
        self.nextClosure = { try await mutableBase.next() }
    }
}

extension AnyAsyncIterator {
    public typealias Element = Element

    @concurrent
    public mutating func next() async throws -> Element? {
        try await self.nextClosure()
    }
}
