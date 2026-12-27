#if (os(macOS) || os(Linux)) && !DEBUG
    import AsyncExtensions
    import Benchmark
    import Testing

    extension Allocations {
        @Test
        func `A sequence is shared`() {
            let base = Ones.endless
            let subject = AsyncThrowingPassthroughSubject<Int, any Error>()
            Self.record("AsyncSequence.share()", expected: 6) {
                Benchmark.consume(base.share())
            }
            Self.record("AsyncSequence.multicast(_:)", expected: 4) {
                Benchmark.consume(base.multicast(subject))
            }
            Self.record("AsyncMulticastSequence.init(_:subject:)", expected: 4) {
                Benchmark.consume(AsyncMulticastSequence(base, subject: subject))
            }
        }

        @Test
        func `A multicast sequence is connected and read`() {
            let sequence = AsyncMulticastSequence(Ones.endless, subject: AsyncThrowingPassthroughSubject<Int, any Error>())
            var iterator = sequence.makeAsyncIterator()
            Self.record("AsyncMulticastSequence.connect()", expected: 4) {
                sequence.connect()
            }
            Self.record("AsyncMulticastSequence.autoconnect()", expected: 0) {
                Benchmark.consume(sequence.autoconnect())
            }
            Self.record("AsyncMulticastSequence.makeAsyncIterator()", expected: 11) {
                Benchmark.consume(sequence.makeAsyncIterator())
            }
            Self.settled("AsyncMulticastSequence.Iterator.next()", expected: 9) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }
    }
#endif
