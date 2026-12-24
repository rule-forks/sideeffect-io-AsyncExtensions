import AsyncExtensions
import Testing

private struct Stop: Error, Equatable {}

private final class Unsendable {
    let value: Int
    init(_ value: Int) { self.value = value }
}

@Suite struct `AsyncMergeSequence Tests` {

    @Test func `an error comes after what its base sent before, once, and then nothing comes`() async throws {
        let failing = AsyncThrowingBufferedChannel<Int, any Error>()
        let open = AsyncThrowingBufferedChannel<Int, any Error>()
        failing.send(1)
        failing.send(2)
        failing.fail(Stop())
        var iterator = merge(failing, open).makeAsyncIterator()
        #expect(try await iterator.next() == 1)
        #expect(try await iterator.next() == 2)
        await #expect(throws: Stop()) { try await iterator.next() }
        open.send(3)
        #expect(try await iterator.next() == nil)
    }

    @Test func `elements that are not Sendable are merged`() async {
        let bases = (0..<4).map { base in AsyncLazySequence((0..<3).map { Unsendable(base * 3 + $0) }) }
        var got: [Int] = []
        for await element in AsyncMergeSequence(bases) { got.append(element.value) }
        #expect(got.sorted() == Array(0..<12))
    }

    @Test func `no base gives an end`() async {
        for await _ in AsyncMergeSequence<AsyncEmptySequence<Int>>([]) { Issue.record("no base has an element") }
    }
}
