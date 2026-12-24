import AsyncExtensions
import Testing

private struct Stop: Error, Equatable {}

@Suite struct `AsyncSubject Tests` {

    @Test func `a late reader of an ended subject gets the end and no history`() async {
        let current = AsyncThrowingCurrentValueSubject<Int, Stop>(1)
        let replay = AsyncThrowingReplaySubject<Int, Stop>(bufferSize: 2)
        current.send(2)
        replay.send(2)
        current.send(.failure(Stop()))
        replay.send(.failure(Stop()))
        current.send(3)
        var fromCurrent = current.makeAsyncIterator()
        var fromReplay = replay.makeAsyncIterator()
        await #expect(throws: Stop()) { try await fromCurrent.next() }
        await #expect(throws: Stop()) { try await fromReplay.next() }
        #expect(current.value == 2)
    }

    @Test func `a reader from before the end gets what was sent and then the end`() async {
        let replay = AsyncReplaySubject<Int>(bufferSize: 2)
        for element in 1...3 { replay.send(element) }
        var iterator = replay.makeAsyncIterator()
        replay.send(4)
        replay.send(.finished)
        var got: [Int] = []
        while let element = await iterator.next() { got.append(element) }
        #expect(got == [2, 3, 4])
        #expect(iterator.hasBufferedElements)
    }
}
