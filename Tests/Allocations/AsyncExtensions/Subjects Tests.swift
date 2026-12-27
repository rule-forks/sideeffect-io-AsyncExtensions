#if (os(macOS) || os(Linux)) && !DEBUG
    import AsyncExtensions
    import Benchmark
    import Testing

    extension Allocations {
        @Test(.timeLimit(.minutes(1)))
        func `A current value subject gives a waiting element`() async {
            let subject = AsyncCurrentValueSubject<Int>(0)
            var iterator = subject.makeAsyncIterator()
            for element in 0..<4 { subject.send(element) }
            await Self.record("AsyncCurrentValueSubject.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A passthrough subject gives a waiting element`() async {
            let subject = AsyncPassthroughSubject<Int>()
            var iterator = subject.makeAsyncIterator()
            for element in 0..<4 { subject.send(element) }
            await Self.record("AsyncPassthroughSubject.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A replay subject gives a waiting element`() async {
            let subject = AsyncReplaySubject<Int>(bufferSize: 4)
            var iterator = subject.makeAsyncIterator()
            for element in 0..<4 { subject.send(element) }
            await Self.record("AsyncReplaySubject.Iterator.next()", expected: 1) {
                Benchmark.consume(await iterator.next())
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A throwing current value subject gives a waiting element`() async {
            let subject = AsyncThrowingCurrentValueSubject<Int, any Error>(0)
            var iterator = subject.makeAsyncIterator()
            for element in 0..<4 { subject.send(element) }
            await Self.record("AsyncThrowingCurrentValueSubject.Iterator.next()", expected: 1) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A throwing passthrough subject gives a waiting element`() async {
            let subject = AsyncThrowingPassthroughSubject<Int, any Error>()
            var iterator = subject.makeAsyncIterator()
            for element in 0..<4 { subject.send(element) }
            await Self.record("AsyncThrowingPassthroughSubject.Iterator.next()", expected: 1) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `A throwing replay subject gives a waiting element`() async {
            let subject = AsyncThrowingReplaySubject<Int, any Error>(bufferSize: 4)
            var iterator = subject.makeAsyncIterator()
            for element in 0..<4 { subject.send(element) }
            await Self.record("AsyncThrowingReplaySubject.Iterator.next()", expected: 1) {
                do { Benchmark.consume(try await iterator.next()) } catch { Benchmark.consume(error) }
            }
        }

        @Test
        func `A current value subject with a reader finishes`() {
            let subjects = (0..<4).map { _ in AsyncCurrentValueSubject<Int>(0) }
            let readers = subjects.map { $0.makeAsyncIterator() }
            var open = subjects.makeIterator()
            Self.record("AsyncCurrentValueSubject.send(_: Termination<Failure>)", expected: 5) {
                open.next()?.send(.finished)
            }
            Benchmark.consume(readers)
        }

        @Test
        func `A passthrough subject with a reader finishes`() {
            let subjects = (0..<4).map { _ in AsyncPassthroughSubject<Int>() }
            let readers = subjects.map { $0.makeAsyncIterator() }
            var open = subjects.makeIterator()
            Self.record("AsyncPassthroughSubject.send(_: Termination<Failure>)", expected: 4) {
                open.next()?.send(.finished)
            }
            Benchmark.consume(readers)
        }

        @Test
        func `A replay subject with a reader finishes`() {
            let subjects = (0..<4).map { _ in AsyncReplaySubject<Int>(bufferSize: 4) }
            let readers = subjects.map { $0.makeAsyncIterator() }
            var open = subjects.makeIterator()
            Self.record("AsyncReplaySubject.send(_: Termination<Failure>)", expected: 4) {
                open.next()?.send(.finished)
            }
            Benchmark.consume(readers)
        }
    }
#endif
