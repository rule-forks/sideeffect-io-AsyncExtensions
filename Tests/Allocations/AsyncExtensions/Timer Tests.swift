#if (os(macOS) || os(Linux)) && !DEBUG
    import AsyncExtensions
    import Benchmark
    import Dispatch
    import Testing

    extension Allocations {
        private static func end(_ iterator: AsyncBufferedTimerSequence.Iterator) async {
            var iterator = iterator
            Benchmark.consume(await iterator.next())
            await Task { [iterator] in
                var cancelled = iterator
                withUnsafeCurrentTask { task in unsafe task?.cancel() }
                Benchmark.consume(await cancelled.next())
            }.value
            while let date = await iterator.next() { Benchmark.consume(date) }
        }

        @Test
        func `A timer is made`() {
            Self.record("AsyncBufferedTimerSequence.init(priority:every:)", expected: 0) {
                Benchmark.consume(AsyncBufferedTimerSequence(priority: nil, every: .seconds(3600)))
            }
        }

        @Test
        func `A timer runs until its reader is cancelled`() async {
            let timer = AsyncBufferedTimerSequence(every: .seconds(3600))
            // WHY: the timer's task races its reader, and a path the process takes for the first time allocates what later runs do not.
            for _ in 0..<64 { await Self.end(timer.makeAsyncIterator()) }
            Self.settled("AsyncBufferedTimerSequence.makeAsyncIterator()", expected: 19) {
                await Self.end(timer.makeAsyncIterator())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A stopped timer gives no date`() async {
            var iterator = AsyncBufferedTimerSequence(every: .seconds(3600)).makeAsyncIterator()
            await Self.end(iterator)
            await Self.record("AsyncBufferedTimerSequence.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }
    }
#endif
