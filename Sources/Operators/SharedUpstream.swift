internal import Lock

final class SharedUpstream<Iterator: AsyncIteratorProtocol & Sendable, Subject: AsyncSubject>
where Iterator.Element == Subject.Element, Subject.Failure == any Swift.Error {
    // SAFETY: the original's API connects, pulls and sends from synchronous code, so no actor can hold the iterator; it is of any type, which an atomic cannot hold.
    let state: Lock<State>

    let subject: Subject

    init(_ iterator: Iterator, subject: Subject) {
        self.state = Lock(.available(iterator))
        self.subject = subject
    }
}

// SAFETY: the iterator is behind a lock and the subject is Sendable; the check fails only on the metatype of the iterator, whose conformance the original's API does not ask to be free of an actor.
extension SharedUpstream: @unchecked Sendable {}

extension SharedUpstream {
    func withCriticalRegion<R: Sendable>(_ critical: (inout State) -> R) -> R { unsafe self.state.unchecked(critical) }

    func claim() -> Iterator? {
        self.withCriticalRegion { state in
            guard case .available(let iterator) = state else { return nil }
            state = .busy
            return iterator
        }
    }

    func pull(_ iterator: Iterator) async {
        var iterator = iterator
        let result: Result<Iterator.Element?, any Swift.Error>
        do {
            result = .success(try await iterator.next())
        } catch {
            result = .failure(error)
        }
        self.withCriticalRegion { state in
            switch result {
            case .success(.some(let element)): self.subject.send(element)
            case .success(.none): self.subject.send(.finished)
            case .failure(let error): self.subject.send(.failure(error))
            }
            state = .available(iterator)
        }
    }
}
