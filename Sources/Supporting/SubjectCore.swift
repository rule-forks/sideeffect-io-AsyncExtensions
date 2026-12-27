@usableFromInline
protocol SubjectCore: AnyObject, Sendable {
    associatedtype Channel: SubjectChannel
    associatedtype Kept: History where Kept.Element == Channel.Element

    var state: ManagedCriticalState<SubjectState<Channel, Kept>> { get }
}

extension SubjectCore {
    @inlinable
    func accept(_ element: Channel.Element) {
        let direct = self.state.withCriticalRegion { state -> (one: Channel?, many: [Channel])? in
            guard state.terminalState == nil else { return nil }
            state.history.keep(element)
            guard state.deliveries.isDraining else {
                state.deliveries.isDraining = true
                guard state.channels.count > 1 else { return (state.channels.first?.value, []) }
                return (nil, Array(state.channels.values))
            }
            let channels = Array(state.channels.values)
            _ = state.deliveries.enqueue {
                for channel in channels { channel.send(element) }
            }
            return nil
        }
        guard let direct else { return }
        direct.one?.send(element)
        for channel in direct.many { channel.send(element) }
        self.drainDeliveries()
    }

    @inlinable
    func terminate(_ termination: Termination<Channel.Ending>) {
        let shouldDrain = self.state.withCriticalRegion { state in
            guard state.terminalState == nil else { return false }
            state.terminalState = termination
            state.history.end()
            let channels = Array(state.channels.values)
            state.channels.removeAll()
            return state.deliveries.enqueue {
                for channel in channels { channel.end(termination) }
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
        let id = self.state.withCriticalRegion { state -> Int? in
            if let termination = state.terminalState {
                channel.end(termination)
                return nil
            }
            for element in state.history.elements { channel.send(element) }
            state.ids += 1
            state.channels[state.ids] = channel
            return state.ids
        }
        return SubjectSubscription(channel: channel, state: id == nil ? nil : self.state, id: id ?? 0)
    }
}
