struct CurrentHistory<Element: Sendable>: History {
    var element: Element
}

extension CurrentHistory {

    var elements: [Element] { [self.element] }

    mutating func keep(_ element: Element) { self.element = element }

    mutating func end() {}
}
