#if (os(macOS) || os(Linux)) && !DEBUG
    import AsyncExtensions
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `The latest elements make their iterators`() {
            let base = Ones.endless
            let other = Ones(count: 1)
            Self.record("AsyncWithLatestFromSequence.Iterator.init(base:other:)", expected: 1) {
                Benchmark.consume(AsyncWithLatestFromSequence<Ones, Ones>.Iterator(base: base.makeAsyncIterator(), other: other))
            }
            Self.record("AsyncWithLatestFrom2Sequence.Iterator.init(base:other1:other2:)", expected: 2) {
                Benchmark.consume(AsyncWithLatestFrom2Sequence<Ones, Ones, Ones>.Iterator(base: base.makeAsyncIterator(), other1: other, other2: other))
            }
        }

        @Test
        func `The latest element of another sequence is read`() {
            let sequence = Ones.endless.withLatest(from: Ones(count: 1))
            var iterator = sequence.makeAsyncIterator()
            Self.settled("AsyncWithLatestFromSequence.makeAsyncIterator()", expected: 8) {
                var iterator = sequence.makeAsyncIterator()
                Benchmark.consume(await iterator.next())
            }
            Self.settled("AsyncWithLatestFromSequence.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test
        func `The latest elements of two other sequences are read`() {
            let sequence = Ones.endless.withLatest(from: Ones(count: 1), Ones(count: 1))
            var iterator = sequence.makeAsyncIterator()
            Self.settled("AsyncWithLatestFrom2Sequence.makeAsyncIterator()", expected: 9) {
                var iterator = sequence.makeAsyncIterator()
                Benchmark.consume(await iterator.next())
            }
            Self.settled("AsyncWithLatestFrom2Sequence.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test
        func `Zipped sequences are read`() async {
            let ended = zip(Ones.none, Ones.none)
            let iterator = zip(Ones.endless, Ones.endless).makeAsyncIterator()
            // WHY: the tasks of the bases race the reader, and a path the process takes for the first time allocates what later runs do not.
            for _ in 0..<64 { Benchmark.consume(await ended.makeAsyncIterator().next()) }
            Self.settled("AsyncZipSequence.makeAsyncIterator()", expected: 10) {
                Benchmark.consume(await ended.makeAsyncIterator().next())
            }
            Self.settled("AsyncZipSequence.Iterator.next()", expected: 11) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test
        func `Merged sequences are read`() async {
            let ended = merge(Ones.none, Ones.none)
            // WHY: the tasks of the bases race the reader, and a path the process takes for the first time allocates what later runs do not.
            for _ in 0..<64 {
                var iterator = ended.makeAsyncIterator()
                Benchmark.consume(await iterator.next())
            }
            Self.settled("AsyncMergeSequence.makeAsyncIterator()", expected: 17) {
                var iterator = ended.makeAsyncIterator()
                Benchmark.consume(await iterator.next())
            }
        }
    }
#endif
