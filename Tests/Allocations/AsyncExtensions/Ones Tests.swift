#if (os(macOS) || os(Linux)) && !DEBUG
    import Dispatch

    struct Ones: AsyncSequence, Sendable {
        let count: Int

        struct Iterator: AsyncIteratorProtocol, Sendable {
            var left: Int

            mutating func next() async -> Int? {
                guard self.left > 0 else { return nil }
                self.left -= 1
                return 1
            }
        }

        func makeAsyncIterator() -> Iterator { Iterator(left: self.count) }
    }

    extension Ones {
        static var endless: Ones { Ones(count: .max) }

        static var none: Ones { Ones(count: 0) }
    }

    extension Allocations {
        // WHY: libdispatch keeps the blocks that a thread ran and gives them to what that thread starts next, so a call that starts a task allocates by what ran before it. Blocks that others run empty the store of this thread and fill theirs.
        static func settled(_ call: String, expected: UInt, _ body: () async -> Void) {
            let started = DispatchGroup()
            for _ in 0..<4096 { DispatchQueue.global().async(group: started) {} }
            started.wait()
            Self.record(call, expected: expected, body)
        }
    }
#endif
