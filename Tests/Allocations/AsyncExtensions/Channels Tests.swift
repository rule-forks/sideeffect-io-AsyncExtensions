#if (os(macOS) || os(Linux)) && !DEBUG
    import AsyncExtensions
    import Benchmark
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `A buffered channel gives a waiting element`() async {
            let channel = AsyncBufferedChannel<Int>()
            for element in 0..<4 { channel.send(element) }
            let iterator = channel.makeAsyncIterator()
            await Self.record("AsyncBufferedChannel.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A throwing buffered channel gives a waiting element`() async {
            let channel = AsyncThrowingBufferedChannel<Int, any Error>()
            for element in 0..<4 { channel.send(element) }
            let iterator = channel.makeAsyncIterator()
            await Self.record("AsyncThrowingBufferedChannel.Iterator.next()", expected: 1) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test
        func `A throwing buffered channel fails`() {
            let channels = (0..<4).map { _ in AsyncThrowingBufferedChannel<Int, any Error>() }
            var open = channels.makeIterator()
            Self.record("AsyncThrowingBufferedChannel.fail(_:)", expected: 1) {
                open.next()?.fail(CancellationError())
            }
        }

        @Test
        func `Streams are piped`() {
            Self.record("AsyncStream.pipe(bufferingPolicy:)", expected: 2) {
                Benchmark.consume(AsyncStream<Int>.pipe(bufferingPolicy: .unbounded))
            }
            Self.record("AsyncThrowingStream.pipe(bufferingPolicy:)", expected: 3) {
                Benchmark.consume(AsyncThrowingStream<Int, any Error>.pipe(bufferingPolicy: .unbounded))
            }
        }
    }
#endif
