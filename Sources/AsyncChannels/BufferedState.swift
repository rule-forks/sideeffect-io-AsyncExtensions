@usableFromInline
struct BufferedState {
    @inlinable
    init(criticalState: Standing) { self.criticalState = criticalState }

    @usableFromInline
    let criticalState: Standing
}
