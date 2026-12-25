@usableFromInline
protocol SubjectChannel<Element>: AnyObject, Sendable {
    associatedtype Element: Sendable
    associatedtype Ending: Swift.Error

    init()

    func send(_ element: Element)

    func end(_ termination: Termination<Ending>)
}
