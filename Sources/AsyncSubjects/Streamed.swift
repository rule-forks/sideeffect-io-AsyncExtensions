@propertyWrapper
public struct Streamed<Element> where Element: Sendable {
    let currentValue: AsyncCurrentValueSubject<Element>

    public init(wrappedValue: Element) {
        self.currentValue = AsyncCurrentValueSubject<Element>(wrappedValue)
        self.wrappedValue = wrappedValue
    }

    public var wrappedValue: Element {
        willSet {
            self.currentValue.value = newValue
        }
    }

    public var projectedValue: AnyAsyncSequence<Element> {
        self.currentValue.eraseToAnyAsyncSequence()
    }
}

extension Streamed: Sendable where Element: Sendable {}
