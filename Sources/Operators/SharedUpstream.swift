final class SharedUpstream<Iterator: AsyncIteratorProtocol & Sendable, Subject: AsyncSubject>
where Iterator.Element == Subject.Element, Subject.Failure == any Swift.Error {
    let state: ManagedCriticalState<State>

    let subject: Subject

    init(_ iterator: Iterator, subject: Subject) {
        self.state = ManagedCriticalState(.available(iterator))
        self.subject = subject
    }
}

// SAFETY: the iterator is behind a lock and the subject is Sendable; the check fails only on the metatype of the iterator, whose conformance the original's API does not ask to be free of an actor.
extension SharedUpstream: @unchecked Sendable {}

extension SharedUpstream {
    func claim() -> Iterator? {
        self.state.withCriticalRegion { state in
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
        self.state.withCriticalRegion { state in
            switch result {
            case .success(.some(let element)): self.subject.send(element)
            case .success(.none): self.subject.send(.finished)
            case .failure(let error): self.subject.send(.failure(error))
            }
            state = .available(iterator)
        }
    }
}
