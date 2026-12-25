@usableFromInline
struct NoHistory<Element: Sendable>: History {
    @inlinable
    init() {}
}

extension NoHistory {
    @usableFromInline
    var elements: [Element] { [] }

    @inlinable
    mutating func keep(_ element: Element) {}

    @inlinable
    mutating func end() {}
}
