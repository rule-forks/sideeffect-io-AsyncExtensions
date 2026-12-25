/// A base of merge and zip that the script feeds. Each element it was fed waits in it until it is asked for.
final class Source: AsyncSequence, @unchecked Sendable {
    typealias Element = Int

    enum Fed {
        case element(Int)
        case end
        case failure(Int)
    }

    /// How many elements were fed before the ending, and what a read of zip gives for that ending.
    private(set) var elements = 0
    private(set) var ending: String?
    private var fed: [Fed] = []
    private var isOver = false
    private var waiting: CheckedContinuation<Void, Never>?
    private let heeds: Bool

    init(heeds: Bool) { self.heeds = heeds }

    func feed(_ item: Fed) {
        switch item {
        case .element where ending == nil: elements += 1
        case .end where ending == nil: ending = "end"
        case .failure(let code) where ending == nil: ending = "throws Stop \(code)"
        default: break
        }
        fed.append(item)
        wake()
    }

    private func wake() {
        let waiting = waiting
        self.waiting = nil
        waiting?.resume()
    }

    func makeAsyncIterator() -> Iterator { Iterator(source: self) }

    struct Iterator: AsyncIteratorProtocol {
        let source: Source

        mutating func next() async throws -> Int? {
            try await source.next()
        }
    }

    private func next() async throws -> Int? {
        while !isOver {
            if heeds, Task.isCancelled { return nil }
            if !fed.isEmpty {
                switch fed.removeFirst() {
                case .element(let element): return element
                case .end: isOver = true
                case .failure(let code):
                    isOver = true
                    throw Stop(code: code)
                }
                continue
            }
            await withTaskCancellationHandler {
                await withCheckedContinuation { continuation in
                    if heeds, Task.isCancelled { continuation.resume() } else { waiting = continuation }
                }
            } onCancel: {
                if heeds { wake() }
            }
        }
        return nil
    }
}
