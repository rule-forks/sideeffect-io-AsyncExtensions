#if (os(macOS) || os(Linux)) && !DEBUG
    import AsyncExtensions
    import Benchmark
    import Testing

    private final class Assigned {
        var value = 0
    }

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `Any sequence is read`() async {
            let base = Ones.endless
            let sequence = AnyAsyncSequence(base)
            var iterator = sequence.makeAsyncIterator()
            Self.record("AnyAsyncIterator.init(base:)", expected: 2) {
                Benchmark.consume(AnyAsyncIterator(base: base.makeAsyncIterator()))
            }
            Self.record("AnyAsyncSequence.makeAsyncIterator()", expected: 2) {
                Benchmark.consume(sequence.makeAsyncIterator())
            }
            await Self.record("AnyAsyncIterator.next()", expected: 0) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Elements are assigned`() async {
            let base = Ones(count: 3)
            let assigned = Assigned()
            await Self.record("AsyncSequence.assign(to:on:)", expected: 4) {
                do { try await base.assign(to: \.value, on: assigned) } catch { Benchmark.consume(error) }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A failure is read`() async {
            let sequence = AsyncFailSequence<Int>(CancellationError())
            let unread = sequence.makeAsyncIterator()
            Self.record("AsyncFailSequence.makeAsyncIterator()", expected: 0) {
                Benchmark.consume(sequence.makeAsyncIterator())
            }
            await Self.record("AsyncFailSequence.Iterator.next()", expected: 0) {
                var iterator = unread
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Results are read`() async {
            let sequence = Ones.endless.mapToResult()
            var iterator = sequence.makeAsyncIterator()
            Self.record("AsyncMapToResultSequence.makeAsyncIterator()", expected: 0) {
                Benchmark.consume(sequence.makeAsyncIterator())
            }
            await Self.record("AsyncMapToResultSequence.Iterator.next()", expected: 0) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `An element is prepended`() async {
            let base = Ones.endless
            let sequence = AsyncPrependSequence(base, prependElement: 1)
            var iterator = sequence.makeAsyncIterator()
            Self.record("AsyncPrependSequence.init(_:prependElement:)", expected: 0) {
                Benchmark.consume(AsyncPrependSequence(base, prependElement: 1))
            }
            Self.record("AsyncPrependSequence.Iterator.init(base:prependElement:)", expected: 0) {
                Benchmark.consume(AsyncPrependSequence<Ones>.Iterator(base: base.makeAsyncIterator(), prependElement: { 1 }))
            }
            Self.record("AsyncPrependSequence.makeAsyncIterator()", expected: 0) {
                Benchmark.consume(sequence.makeAsyncIterator())
            }
            await Self.record("AsyncPrependSequence.Iterator.next()", expected: 0) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test
        func `Events and scans make their iterators`() {
            let base = Ones.endless
            Self.record("AsyncHandleEventsSequence.Iterator.init(base:onStart:onElement:onCancel:onFinish:)", expected: 1) {
                Benchmark.consume(
                    AsyncHandleEventsSequence<Ones>.Iterator(
                        base: base.makeAsyncIterator(),
                        onStart: {},
                        onElement: { _ in },
                        onCancel: {},
                        onFinish: { _ in }
                    )
                )
            }
            Self.record("AsyncScanSequence.Iterator.init(base:initialResult:nextPartialResult:)", expected: 0) {
                Benchmark.consume(AsyncScanSequence<Ones, Int>.Iterator(base: base.makeAsyncIterator(), initialResult: 0, nextPartialResult: { _, element in element }))
            }
        }

        @Test
        func `The latest sequence is read`() {
            let base = AsyncLazySequence([Ones.endless])
            let sequence = base.switchToLatest()
            var iterator = sequence.makeAsyncIterator()
            Self.record("AsyncSequence.switchToLatest()", expected: 0) {
                Benchmark.consume(base.switchToLatest())
            }
            Self.record("AsyncSwitchToLatestSequence.makeAsyncIterator()", expected: 1) {
                Benchmark.consume(sequence.makeAsyncIterator())
            }
            Self.settled("AsyncSwitchToLatestSequence.Iterator.next()", expected: 7) {
                Benchmark.consume(await iterator.next())
            }
        }
    }
#endif
