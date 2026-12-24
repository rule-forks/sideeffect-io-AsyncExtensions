import AsyncExtensions
import Testing

private struct Stop: Error, Equatable {}

@Suite struct `AsyncZipSequence Tests` {

    @Test func `rows keep the order of the bases and end with the shortest`() async {
        let zipped = zip(
            AsyncLazySequence([1, 2, 3]), AsyncLazySequence([10, 20, 30]),
            AsyncLazySequence([100, 200]), AsyncLazySequence([1000, 2000, 3000])
        )
        var rows: [[Int]] = []
        for await row in zipped { rows.append(row) }
        #expect(rows == [[1, 10, 100, 1000], [2, 20, 200, 2000]])
    }

    @Test func `an error comes once, after the rows before it`() async throws {
        let bases = (0..<4).map { _ in AsyncThrowingBufferedChannel<Int, any Error>() }
        for base in bases { base.send(1) }
        bases[2].fail(Stop())
        let iterator = zip(bases[0], bases[1], bases[2], bases[3]).makeAsyncIterator()
        #expect(try await iterator.next() == [1, 1, 1, 1])
        await #expect(throws: Stop()) { try await iterator.next() }
        #expect(try await iterator.next() == nil)
    }

    @Test func `cancellation ends a read although a base does not answer it`() async {
        let release = AsyncBufferedChannel<Void>()
        let asked = AsyncBufferedChannel<Void>()
        let deaf = AsyncJustSequence<Int> {
            asked.send(())
            await Task { _ = await release.makeAsyncIterator().next() }.value
            return 1
        }
        let reading = Task {
            await zip(deaf, deaf, deaf, deaf).makeAsyncIterator().next()
        }
        _ = await asked.makeAsyncIterator().next()
        reading.cancel()
        #expect(await reading.value == nil)
        release.finish()
    }
}
