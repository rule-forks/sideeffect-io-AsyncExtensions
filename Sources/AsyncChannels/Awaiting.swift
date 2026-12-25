@usableFromInline
struct Awaiting: Hashable {
    @inlinable
    init(id: Int) { self.id = id }

    @usableFromInline
    let id: Int
}

extension Awaiting {

    @inlinable
    static func placeHolder(id: Int) -> Awaiting { Awaiting(id: id) }
}
