import AsyncExtensions

/// merge and zip over sources that the script feeds, with one reader.
enum Combiners {
    static func merged(_ script: Script) -> String {
        let world = World()
        let sources = script.sources.map(Source.init(heeds:))
        let held = Held(AsyncMergeSequence(sources).makeAsyncIterator())
        return run(script, world, sources) {
            do { return try await held.iterator.next().map { "=\($0)" } ?? "end" } catch { return "throws \(code(error))" }
        }
    }

    static func zipped(_ script: Script) -> String {
        let world = World()
        // zip takes at least two bases.
        let sources = (script.sources.count < 2 ? script.sources + [true] : script.sources).map(Source.init(heeds:))
        let zipped =
            switch sources.count {
            case 2: zip(sources[0], sources[1])
            case 3: zip(sources[0], sources[1], sources[2])
            default: zip(sources[0], sources[1], sources[2], sources[3])
            }
        let iterator = zipped.makeAsyncIterator()
        var rows = 0
        return run(script, world, sources) {
            // Where two bases or more hold their ending at the next row before the read starts, the original resumes them
            // at once, and whichever runs first ends the zip: it promises one of those endings, and that is compared.
            let tied = sources.filter { $0.elements == rows }.compactMap(\.ending)
            let got: String
            do { got = try await iterator.next().map { "=\($0)" } ?? "end" } catch { got = "throws \(code(error))" }
            if got.hasPrefix("=") { rows += 1 }
            return tied.count > 1 && tied.contains(got) ? "one of \(tied.sorted())" : got
        }
    }

    private static func run(_ script: Script, _ world: World, _ sources: [Source], next: @escaping () async -> String) -> String {
        let consumer = Reader(0, in: world, next: next)
        for (step, (event, at)) in script.events.enumerated() {
            let source = sources[at % sources.count]
            switch event {
            case .send: source.feed(.element(step))
            case .finish: source.feed(.end)
            case .fail(let code): source.feed(.failure(code))
            case .read, .open: consumer.read()
            case .cancel: consumer.cancel()
            case .look: break
            }
            world.settle(step)
        }
        let end = script.events.count
        world.note(consumer.waits)
        if consumer.isReading { consumer.cancel() }
        world.settle(end)
        if consumer.isReading { world.note("\(consumer.waits) after cancellation") }
        for source in sources { source.feed(.end) }
        world.settle(end + 1)
        consumer.drain(end + 2)
        return world.text
    }
}
