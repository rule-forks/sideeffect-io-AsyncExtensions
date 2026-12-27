@usableFromInline
protocol SubjectCore: AnyObject, Sendable {
    associatedtype Channel: SubjectChannel
    associatedtype Kept: History where Kept.Element == Channel.Element

    var state: ManagedCriticalState<SubjectState<Channel, Kept>> { get }
}

extension SubjectCore {
    @inlinable
    func accept(_ element: Channel.Element) {
        let direct = self.state.withCriticalRegion { state -> [Channel]? in
            guard state.terminalState == nil else { return nil }
            state.history.keep(element)
            let channels = state.channels.values
            guard state.deliveries.isDraining else {
                state.deliveries.isDraining = true
                return channels
            }
            _ = state.deliveries.enqueue {
                for reader in channels { reader.send(element) }
            }
            return nil
        }
        guard let direct else { return }
        for reader in direct { reader.send(element) }
        self.drainDeliveries()
    }

    @inlinable
    func terminate(_ termination: Termination<Channel.Ending>) {
        let shouldDrain = self.state.withCriticalRegion { state in
            guard state.terminalState == nil else { return false }
            state.terminalState = termination
            state.history.end()
            let channels = state.channels.values
            state.channels.values = []
            return state.deliveries.enqueue {
                for reader in channels { reader.end(termination) }
            }
        }
        if shouldDrain { self.drainDeliveries() }
    }

    @inlinable
    func drainDeliveries() {
        while let delivery = self.state.withCriticalRegion({ $0.deliveries.next() }) { delivery() }
    }

    @inlinable
    func subscribe() -> SubjectSubscription<Channel, Kept> {
        let channel = Channel()
        let isRead = self.state.withCriticalRegion { state in
            if let termination = state.terminalState {
                channel.end(termination)
                return false
            }
            for element in state.history.elements { channel.send(element) }
            state.channels.values.append(channel)
            return true
        }
        return SubjectSubscription(channel: channel, state: isRead ? self.state : nil)
    }
}
