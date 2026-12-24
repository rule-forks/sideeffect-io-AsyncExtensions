struct Awaiting: Hashable {
    let id: Int
}

extension Awaiting {

    static func placeHolder(id: Int) -> Awaiting { Awaiting(id: id) }
}
