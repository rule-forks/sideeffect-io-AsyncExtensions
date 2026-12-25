@rethrows
@usableFromInline
protocol Outcome {
    associatedtype Value
    func get() throws -> Value
}

extension Outcome {
    @inlinable
    func reached() rethrows -> Value { try self.get() }
}

extension Result: Outcome {}
