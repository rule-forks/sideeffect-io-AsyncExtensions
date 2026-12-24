import AsyncExtensions
import Testing

private struct Stop: Error, Equatable {}

@Suite struct `AsyncBufferedChannel Tests` {

    @Test func `each element reaches exactly one of several readers`() async {
        let channel = AsyncBufferedChannel<Int>()
        for element in 0..<300 { channel.send(element) }
        channel.finish()
        channel.send(300)
        let got = await withTaskGroup(of: [Int].self) { group in
            for _ in 0..<3 {
                group.addTask {
                    var own: [Int] = []
                    for await element in channel { own.append(element) }
                    return own
                }
            }
            return await group.reduce(into: []) { $0 += $1 }
        }
        #expect(got.sorted() == Array(0..<300))
    }

    @Test func `a failure comes after the held elements, and again for each later read`() async throws {
        let channel = AsyncThrowingBufferedChannel<Int, any Error>()
        channel.send(1)
        channel.fail(Stop())
        channel.finish()
        let iterator = channel.makeAsyncIterator()
        #expect(try await iterator.next() == 1)
        await #expect(throws: Stop()) { try await iterator.next() }
        await #expect(throws: Stop()) { try await iterator.next() }
    }
}
