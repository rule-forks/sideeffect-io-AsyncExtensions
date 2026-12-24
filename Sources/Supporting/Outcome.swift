@rethrows
protocol Outcome {
    associatedtype Value
    func get() throws -> Value
}

extension Outcome {
    func reached() rethrows -> Value { try self.get() }
}

extension Result: Outcome {}
