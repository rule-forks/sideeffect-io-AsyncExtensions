import AsyncExtensions

/// Several readers of one channel: each element goes to one of them.
enum Channels {
    static func plain(_ script: Script) -> String {
        let world = World()
        let channel = AsyncBufferedChannel<Int>()
        return run(script, in: world) { number in
            let iterator = channel.makeAsyncIterator()
            return Reader(number, in: world) { await iterator.next().map { "=\($0)" } ?? "end" }
        } sender: { event, step in
            switch event {
            case .send: channel.send(step)
            case .finish, .fail: channel.finish()
            default: break
            }
        } release: {
            channel.finish()
        }
    }

    static func throwing(_ script: Script) -> String {
        let world = World()
        let channel = AsyncThrowingBufferedChannel<Int, any Error>()
        return run(script, in: world) { number in
            let iterator = channel.makeAsyncIterator()
            return Reader(number, in: world) {
                do { return try await iterator.next().map { "=\($0)" } ?? "end" } catch { return "throws \(code(error))" }
            }
        } sender: { event, step in
            switch event {
            case .send: channel.send(step)
            case .finish: channel.finish()
            case .fail(let code): channel.fail(Stop(code: code))
            default: break
            }
        } release: {
            channel.finish()
        }
    }
}
