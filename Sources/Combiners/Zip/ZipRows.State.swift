public import Async_Continuation

extension ZipRows {
    @usableFromInline
    struct State: Sendable {
        @usableFromInline var task: Task<Void, Never>?
        @usableFromInline var row: [Base.Element?]
        @usableFromInline var filled = 0
        @usableFromInline var asked = 0
        @usableFromInline var bases: [Async.Continuation<Bool>] = []
        @usableFromInline var reader: Async.Continuation<Row?>?
        @usableFromInline var isEnded = false

        @inlinable
        init(count: Int) { self.row = Array(repeating: nil, count: count) }
    }
}

extension ZipRows.State {
    @inlinable
    mutating func ask(_ reader: Async.Continuation<ZipRows.Row?>) -> [Async.Continuation<Bool>]? {
        guard !self.isEnded, self.reader == nil else { return nil }
        self.reader = reader
        self.asked += 1
        defer { self.bases = [] }
        return self.bases
    }

    @inlinable
    mutating func fill(_ index: Int, with element: Base.Element) -> (reader: Async.Continuation<ZipRows.Row?>, row: [Base.Element])? {
        guard !self.isEnded else { return nil }
        self.row[index] = element
        self.filled += 1
        guard self.filled == self.row.count, let reader = self.reader.take() else { return nil }
        self.filled = 0
        var full: [Base.Element] = []
        full.reserveCapacity(self.row.count)
        for index in self.row.indices {
            if let element = self.row[index].take() { full.append(element) }
        }
        return (reader, full)
    }

    @inlinable
    mutating func end() -> Self? {
        guard !self.isEnded else { return nil }
        let ended = self
        self = Self(count: 0)
        self.isEnded = true
        return ended
    }
}
