@usableFromInline
struct Readers<Channel: SubjectChannel>: Sendable {
    @usableFromInline
    var values: [Channel] = []

    @inlinable
    init() {}
}

extension Readers {
    @usableFromInline
    var count: Int { self.values.count }

    @inlinable
    mutating func remove(_ reader: Channel) {
        guard let index = self.values.firstIndex(where: { $0 === reader }) else { return }
        self.values.remove(at: index)
    }
}
