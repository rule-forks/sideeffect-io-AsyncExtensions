struct NewestHistory<Element: Sendable>: History {
    var size: UInt
    var elements: [Element] = []

    init(size: UInt) { self.size = size }
}

extension NewestHistory {

    mutating func keep(_ element: Element) {
        guard self.size > 0 else { return }
        if self.elements.count >= self.size { self.elements.removeFirst() }
        self.elements.append(element)
    }

    mutating func end() {
        self.elements.removeAll()
        self.size = 0
    }
}
