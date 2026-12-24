extension AsyncStream {
    public static func pipe(
        bufferingPolicy: AsyncStream<Element>.Continuation.BufferingPolicy = .unbounded
    ) -> (AsyncStream<Element>.Continuation, AsyncStream<Element>) {
        let (stream, continuation) = AsyncStream.makeStream(of: Element.self, bufferingPolicy: bufferingPolicy)
        return (continuation, stream)
    }
}

extension AsyncThrowingStream {
    public static func pipe(
        bufferingPolicy: AsyncThrowingStream<Element, any Swift.Error>.Continuation.BufferingPolicy = .unbounded
    ) -> (AsyncThrowingStream<Element, any Swift.Error>.Continuation, AsyncThrowingStream<Element, any Swift.Error>) {
        let (stream, continuation) = AsyncThrowingStream<Element, any Swift.Error>.makeStream(of: Element.self, throwing: (any Swift.Error).self, bufferingPolicy: bufferingPolicy)
        return (continuation, stream)
    }
}
