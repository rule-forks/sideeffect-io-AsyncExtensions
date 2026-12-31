#if (os(macOS) || os(Linux)) && !DEBUG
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
#endif
