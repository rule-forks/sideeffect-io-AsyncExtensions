struct NoHistory<Element: Sendable>: History {
}

extension NoHistory {
    var elements: [Element] { [] }

    mutating func keep(_ element: Element) {}

    mutating func end() {}
}
