import AsyncExtensions

/// The six subjects: each reader is one subscription.
enum Subjects {
    static func passthrough(_ script: Script) -> String {
        let subject = AsyncPassthroughSubject<Int>()
        return plain(script, subject) { subject.send(.finished) }
    }

    static func current(_ script: Script) -> String {
        let subject = AsyncCurrentValueSubject<Int>(-1)
        return plain(script, subject, value: { "\(subject.value)" }) { subject.send(.finished) }
    }

    static func replay(_ script: Script) -> String {
        let subject = AsyncReplaySubject<Int>(bufferSize: script.bound)
        return plain(script, subject) { subject.send(.finished) }
    }

    static func throwingPassthrough(_ script: Script) -> String {
        let subject = AsyncThrowingPassthroughSubject<Int, any Error>()
        return throwing(script, subject) { subject.send($0) }
    }

    static func throwingCurrent(_ script: Script) -> String {
        let subject = AsyncThrowingCurrentValueSubject<Int, any Error>(-1)
        return throwing(script, subject, value: { "\(subject.value)" }) { subject.send($0) }
    }

    static func throwingReplay(_ script: Script) -> String {
        let subject = AsyncThrowingReplaySubject<Int, any Error>(bufferSize: script.bound)
        return throwing(script, subject) { subject.send($0) }
    }

    private static func plain<Subject: AsyncSubjectable<Int>>(
        _ script: Script,
        _ subject: Subject,
        value: (() -> String)? = nil,
        finish: @escaping () -> Void
    ) -> String {
        throwing(script, subject, value: value) { _ in finish() }
    }

    private static func throwing<Subject: AsyncSubjectable<Int>>(
        _ script: Script,
        _ subject: Subject,
        value: (() -> String)? = nil,
        end: @escaping (Termination<any Error>) -> Void
    ) -> String {
        let world = World()
        return run(script, in: world) { number in
            let held = Held(subject.makeAsyncIterator())
            return Reader(number, in: world, look: { held.iterator.hasBufferedElements }) {
                do { return try await held.iterator.next().map { "=\($0)" } ?? "end" } catch { return "throws \(code(error))" }
            }
        } sender: { event, step in
            switch event {
            case .send: subject.send(step)
            case .finish: end(.finished)
            case .fail(let failure): end(.failure(Stop(code: failure)))
            case .look: if let value { world.note("\(step):value \(value())") }
            default: break
            }
        } release: {
            end(.finished)
        }
    }
}
