extension AsyncSequence {
    @concurrent
    public func assign<Root>(to keyPath: ReferenceWritableKeyPath<Root, Self.Element>, on object: Root) async throws {
        for try await element in self {
            object[keyPath: keyPath] = element
        }
    }
}

extension AsyncSequence {
    @concurrent
    public func collect(_ block: @concurrent (Element) async throws -> Void) async rethrows {
        for try await element in self {
            try await block(element)
        }
    }

    @concurrent
    public func collect() async rethrows -> [Element] {
        var elements = [Element]()
        for try await element in self {
            elements.append(element)
        }
        return elements
    }
}

extension AsyncSequence {
    public func flatMapLatest<OutputAsyncSequence: AsyncSequence>(
        _ transform: @Sendable @concurrent @escaping (Element) async -> OutputAsyncSequence
    ) -> AsyncSwitchToLatestSequence<AsyncMapSequence<Self, OutputAsyncSequence>> {
        self.map(transform).switchToLatest()
    }

    public func flatMapLatest<OutputAsyncSequence: AsyncSequence>(
        _ transform: @Sendable @concurrent @escaping (Element) async throws -> OutputAsyncSequence
    ) -> AsyncSwitchToLatestSequence<AsyncThrowingMapSequence<Self, OutputAsyncSequence>> {
        self.map(transform).switchToLatest()
    }

    @_disfavoredOverload
    public func flatMapLatest<Output>(
        _ transform: @Sendable @concurrent @escaping (Element) async throws -> Output
    ) -> AsyncSwitchToLatestSequence<AsyncThrowingMapSequence<Self, AsyncThrowingJustSequence<Output>>> where Element: Sendable {
        self.map { element in AsyncThrowingJustSequence { try await transform(element) } }.switchToLatest()
    }

    @_disfavoredOverload
    public func flatMapLatest<Output>(
        _ transform: @Sendable @concurrent @escaping (Element) async -> Output
    ) -> AsyncSwitchToLatestSequence<AsyncMapSequence<Self, AsyncJustSequence<Output>>> where Element: Sendable {
        self.map { element in AsyncJustSequence<Output> { await transform(element) } }.switchToLatest()
    }
}
