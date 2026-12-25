@usableFromInline
struct NewestHistory<Element: Sendable>: History {
    @usableFromInline
    var size: UInt
    @usableFromInline
    var elements: [Element] = []

    @inlinable
    init(size: UInt) { self.size = size }
}

extension NewestHistory {

    @inlinable
    mutating func keep(_ element: Element) {
        guard self.size > 0 else { return }
        if self.elements.count >= self.size { self.elements.removeFirst() }
        self.elements.append(element)
    }

    @inlinable
    mutating func end() {
        self.elements.removeAll()
        self.size = 0
    }
}
