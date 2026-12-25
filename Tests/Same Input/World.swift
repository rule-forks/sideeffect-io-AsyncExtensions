import Foundation

/// Runs every task of a script on this one thread, in the order in which each was made ready, so that the same events give
/// the same order on every run. `settle` returns once no task can go on.
final class World {
    private typealias Original = @convention(thin) (UnownedJob) -> Void
    private typealias Hook = @convention(thin) (UnownedJob, Original) -> Void

    nonisolated(unsafe) private static var ready: [UnownedJob] = []

    private static let hook: Void = {
        let process = dlopen(nil, RTLD_NOW)
        guard let symbol = dlsym(process, "swift_task_enqueueGlobal_hook") else { fatalError("no hook of the global executor") }
        symbol.assumingMemoryBound(to: Hook?.self).pointee = { job, _ in World.ready.append(job) }
    }()

    /// What happened since the last step, each with the reader it happened to.
    private var happened: [(reader: Int, what: String)] = []
    private var lines: [String] = []

    init() {
        _ = Self.hook
    }

    func say(_ reader: Int, _ what: String) {
        happened.append((reader, what))
    }

    /// Runs what is ready, and writes down what the step did. The order between readers inside one step is not compared:
    /// a subject of the original gives one element to its readers in the order of a dictionary.
    func settle(_ step: Int) {
        var next = 0
        while next < Self.ready.count, next < 100_000 {
            let job = Self.ready[next]
            next += 1
            MainActor.assumeIsolated { job.runSynchronously(on: MainActor.sharedUnownedExecutor) }
        }
        if next < Self.ready.count { happened.append((-1, "does not come to rest")) }
        Self.ready.removeAll()
        for (_, one) in happened.enumerated().sorted(by: { ($0.element.reader, $0.offset) < ($1.element.reader, $1.offset) }) {
            lines.append("\(step):r\(one.reader) \(one.what)")
        }
        happened.removeAll()
    }

    func note(_ text: String) {
        lines.append(text)
    }

    var text: String { lines.joined(separator: "; ") }
}

/// One reader of a sequence: at most one read of it runs at a time.
final class Reader: @unchecked Sendable {
    private let number: Int
    private let world: World
    private let next: () async -> String
    let look: (() -> Bool)?
    private var task: Task<Void, Never>?
    private(set) var isReading = false
    private(set) var gaveElement = false

    init(_ number: Int, in world: World, look: (() -> Bool)? = nil, next: @escaping () async -> String) {
        self.number = number
        self.world = world
        self.look = look
        self.next = next
    }

    /// Starts a read, in a task that is cancelled already where `cancelled` says so.
    func read(cancelled: Bool = false) {
        guard !isReading else { return }
        isReading = true
        let task = Task { [self] in
            let got = await next()
            isReading = false
            gaveElement = got.hasPrefix("=")
            world.say(number, got + (cancelled ? " (cancelled before the read)" : ""))
        }
        if cancelled { task.cancel() }
        self.task = task
    }

    /// Cancels the read that waits; without one, reads in a task that is cancelled already.
    func cancel() {
        guard isReading else { return read(cancelled: true) }
        world.say(number, "cancel")
        task?.cancel()
    }

    /// Reads until the reader is given no element, so that all it still holds is compared.
    func drain(_ step: Int) {
        repeat {
            read()
            world.settle(step)
        } while !isReading && gaveElement
    }

    var waits: String { isReading ? "r\(number) still waits" : "r\(number) is at rest" }
}
