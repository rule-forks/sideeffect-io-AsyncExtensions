@usableFromInline
struct CurrentHistory<Element: Sendable>: History {
    @usableFromInline
    var element: Element

    @inlinable
    init(element: Element) { self.element = element }
}

extension CurrentHistory {

    @usableFromInline
    var elements: [Element] { [self.element] }

    @inlinable
    mutating func keep(_ element: Element) { self.element = element }

    @inlinable
    mutating func end() {}
}
