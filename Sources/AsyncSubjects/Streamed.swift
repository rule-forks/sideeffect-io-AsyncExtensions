@propertyWrapper
public struct Streamed<Element> where Element: Sendable {
    @usableFromInline
    let currentValue: AsyncCurrentValueSubject<Element>

    @inlinable
    public init(wrappedValue: Element) {
        self.currentValue = AsyncCurrentValueSubject<Element>(wrappedValue)
        self.wrappedValue = wrappedValue
    }

    public var wrappedValue: Element {
        willSet {
            self.currentValue.value = newValue
        }
    }

    @inlinable
    public var projectedValue: AnyAsyncSequence<Element> {
        self.currentValue.eraseToAnyAsyncSequence()
    }
}

extension Streamed: Sendable where Element: Sendable {}
