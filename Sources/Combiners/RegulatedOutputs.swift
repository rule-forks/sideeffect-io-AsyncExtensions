public import Lock

@usableFromInline
final class RegulatedOutputs<Output>: Sendable {
    @usableFromInline let line = BufferedLine<RegulatedElement<Output>, Never>()
    // SAFETY: the tasks of the bases and a cancellation handler reach these from synchronous code, so no actor can hold them; two values change together, which an atomic cannot do.
    @usableFromInline let state: Lock<(running: Int, isClosed: Bool)>

    @inlinable
    init(running: Int) { self.state = Lock((running: running, isClosed: false)) }
}

extension RegulatedOutputs {
    @usableFromInline
    var isClosed: Bool { self.state.withLock { $0.isClosed } }

    @inlinable
    func send(_ element: RegulatedElement<Output>) { self.line.send(element) }

    @inlinable
    func finish() { self.line.end(.finished) }

    @inlinable
    func next() async -> RegulatedElement<Output>? { await self.line.next(onSuspend: nil) }

    @inlinable
    func close() { self.state.withLock { $0.isClosed = true } }

    @inlinable
    func endBase() -> Bool {
        self.state.withLock { state in
            state.running -= 1
            return state.running == 0
        }
    }
}
