public import Async_Channel
public import Lock

@usableFromInline
struct BufferedLine<Element: Sendable, Failure: Swift.Error>: ~Copyable, Sendable {
    // SAFETY: send, finish and fail are synchronous in the original's API, so an actor cannot hold the sender; an end consumes it, which an atomic cannot do.
    @usableFromInline let sender: Lock<Async.Channel<Element, Failure>.Sender?>
    @usableFromInline let receiver: Async.Channel<Element, Failure>.Receiver.Shared

    @inlinable
    init() {
        let ends = Async.Channel<Element, Failure>.unbounded()
        self.receiver = ends.receiver.share()
        self.sender = Lock(ends.sender)
    }
}

extension BufferedLine {
    @usableFromInline
    var isReady: Bool { self.receiver.isReady }

    @inlinable
    var state: BufferedState {
        let isAwaited = self.sender.withLock { $0?.isAwaited }
        return BufferedState(criticalState: isAwaited == true ? .awaiting : self.isReady ? .ready : .idle)
    }

    @inlinable
    func send(_ element: Element) {
        self.sender.withLock { sender in
            _ = sender?.push(element)
        }
    }

    @inlinable
    func end(_ termination: Termination<Failure>) {
        guard let sender = self.sender.withLock({ $0.take() }) else { return }
        switch termination {
        case .finished: sender.finish()
        case .failure(let error): sender.fail(error)
        }
    }

    @inlinable
    func next(onSuspend: (() -> Void)?) async throws(Failure) -> Element? {
        if let onSuspend, !Task.isCancelled, !self.isReady { onSuspend() }
        do throws(Async.Channel<Element, Failure>.Interruption) {
            return try await self.receiver.next()
        } catch {
            switch error {
            case .failed(let failure): throw failure
            case .cancelled, .cut: return nil
            }
        }
    }
}
