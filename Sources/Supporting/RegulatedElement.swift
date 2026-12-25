@usableFromInline
enum RegulatedElement<Element> {
    case termination
    case element(result: Result<Element, any Swift.Error>)
}

// SAFETY: an element goes from the task of the base that made it to the one consumer, and the task does not touch it again; the original's API asks no base for Sendable elements.
extension RegulatedElement: @unchecked Sendable {}
