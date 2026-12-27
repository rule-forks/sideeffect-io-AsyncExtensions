public import Async_Continuation
public import Lock

@usableFromInline
final class ZipRows<Base: AsyncSequence & Sendable>: Sendable where Base.Element: Sendable {
    // SAFETY: the tasks of the bases and a cancellation handler reach the row from synchronous code, so no actor can hold it; its values change together, which an atomic cannot do.
    @usableFromInline let state: Lock<State>

    @inlinable
    init(_ bases: [Base]) {
        self.state = Lock(State(count: bases.count))
        let task = Task {
            await withTaskGroup(of: Void.self) { group in
                for (index, base) in bases.enumerated() {
                    group.addTask { await self.read(base, at: index) }
                }
            }
        }
        self.state.withLock { $0.task = task }
    }
}

extension ZipRows {
    @usableFromInline
    typealias Row = Result<[Base.Element], any Swift.Error>

    @inlinable
    func next() async -> Row? {
        await withTaskCancellationHandler {
            await unsafe withUnsafeContinuation { (suspended: UnsafeContinuation<Row?, Never>) in
                let reader = unsafe Async.Continuation(suspended)
                guard let bases = self.state.withLock({ $0.ask(reader) }) else {
                    self.end(nil)
                    reader.resume(returning: nil)
                    return
                }
                for base in bases { base.resume(returning: true) }
            }
        } onCancel: {
            self.end(nil)
        }
    }

    @concurrent
    @inlinable
    func read(_ base: Base, at index: Int) async {
        var iterator = base.makeAsyncIterator()
        var row = 0
        do throws(any Swift.Error) {
            while await self.isAsked(for: row) {
                guard let element = try await iterator.next() else { return self.end(nil) }
                row += 1
                guard let full = self.state.withLock({ $0.fill(index, with: element) }) else { continue }
                full.reader.resume(returning: .success(full.row))
            }
        } catch {
            self.end(.failure(error))
        }
    }

    @inlinable
    func isAsked(for row: Int) async -> Bool {
        await unsafe withUnsafeContinuation { (suspended: UnsafeContinuation<Bool, Never>) in
            let base = unsafe Async.Continuation(suspended)
            let answer = self.state.withLock { state -> Bool? in
                if state.isEnded { return false }
                if state.asked > row { return true }
                state.bases.append(base)
                return nil
            }
            if let answer { base.resume(returning: answer) }
        }
    }

    @inlinable
    func end(_ last: Row?) {
        guard let ended = self.state.withLock({ $0.end() }) else { return }
        ended.reader?.resume(returning: last)
        for base in ended.bases { base.resume(returning: false) }
        ended.task?.cancel()
    }
}
