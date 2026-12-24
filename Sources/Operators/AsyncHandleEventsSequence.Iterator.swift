extension AsyncHandleEventsSequence {

    public struct Iterator: AsyncIteratorProtocol {
        var base: Base.AsyncIterator

        let onStart: (@Sendable @concurrent () async -> Void)?

        let onElement: (@Sendable @concurrent (Base.Element) async -> Void)?

        let onCancel: (@Sendable @concurrent () async -> Void)?

        let onFinish: (@Sendable @concurrent (Termination<any Swift.Error>) async -> Void)?

        let onStartExecuted = ManagedCriticalState<Bool>(false)

        public init(
            base: Base.AsyncIterator,
            onStart: (@Sendable @concurrent () async -> Void)?,
            onElement: (@Sendable @concurrent (Base.Element) async -> Void)?,
            onCancel: (@Sendable @concurrent () async -> Void)?,
            onFinish: (@Sendable @concurrent (Termination<any Swift.Error>) async -> Void)?
        ) {
            self.base = base
            self.onStart = onStart
            self.onElement = onElement
            self.onCancel = onCancel
            self.onFinish = onFinish
        }

        @concurrent
        public mutating func next() async rethrows -> Element? {
            guard !Task.isCancelled else {
                await self.onCancel?()
                return nil
            }

            let shouldCallOnStart = self.onStartExecuted.withCriticalRegion { onStartExecuted -> Bool in
                if !onStartExecuted {
                    onStartExecuted = true
                    return true
                }
                return false
            }

            if shouldCallOnStart {
                await self.onStart?()
            }

            do {
                let nextElement = try await self.base.next()

                if let element = nextElement {
                    await self.onElement?(element)
                } else {
                    if Task.isCancelled {
                        await self.onCancel?()
                    } else {
                        await self.onFinish?(.finished)
                    }
                }

                return nextElement
            } catch let error as CancellationError {
                await self.onCancel?()
                throw error
            } catch {
                await self.onFinish?(.failure(error))
                throw error
            }
        }
    }
}
extension AsyncHandleEventsSequence.Iterator: Sendable where Base.AsyncIterator: Sendable {}
