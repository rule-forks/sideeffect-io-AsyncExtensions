@usableFromInline
protocol History<Element>: Sendable {
    associatedtype Element: Sendable

    var elements: [Element] { get }

    mutating func keep(_ element: Element)

    mutating func end()
}
