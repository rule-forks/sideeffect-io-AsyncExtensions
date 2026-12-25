@usableFromInline
protocol SubjectCore: AnyObject, Sendable {
    associatedtype Channel: SubjectChannel
    associatedtype Kept: History where Kept.Element == Channel.Element

    var state: ManagedCriticalState<SubjectState<Channel, Kept>> { get }
}

extension SubjectCore {
    @inlinable
    func accept(_ element: Channel.Element) {
        let shouldDrain = self.state.withCriticalRegion { state in
            guard state.terminalState == nil else { return false }
            state.history.keep(element)
            let channels = Array(state.channels.values)
            return state.deliveries.enqueue {
                for channel in channels { channel.send(element) }
            }
        }
        if shouldDrain { self.drainDeliveries() }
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
    func subscribe() -> SubjectSubscription<Channel> {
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
        return SubjectSubscription(channel: channel) { [state] in
            guard let id else { return }
            state.withCriticalRegion { state in
                state.channels[id] = nil
            }
        }
    }
}
