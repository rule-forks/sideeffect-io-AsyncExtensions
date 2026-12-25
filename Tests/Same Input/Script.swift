/// One input: the events of a run, and what the sequences of the run are made with.
struct Script {
    enum Event {
        case send
        case finish
        case fail(Int)
        case open
        case read
        case cancel
        case look
    }

    /// The bound of the replay subjects.
    let bound: UInt
    /// The sources of merge and zip, each by whether it ends when its read is cancelled.
    let sources: [Bool]
    /// Each event with the reader or the source it is for.
    let events: [(event: Event, at: Int)]

    init(_ random: inout Random) {
        bound = UInt(random.number(0...3))
        let count = random.number(1...4)
        sources = (0..<count).map { _ in random.chance(80) }
        let ends = random.number(0...6)
        let opens = (0..<random.number(0...3)).map { _ in (event: Event.open, at: 0) }
        events = opens + (0..<random.number(4...60)).map { _ in
            let event: Event
            switch random.number(1...100) {
            case 1...34: event = .send
            case 35...64: event = .read
            case 65...76: event = .open
            case 77...85: event = .cancel
            case 86...91: event = .look
            default:
                if random.number(1...12) > ends {
                    event = .send
                } else {
                    event = random.chance(50) ? .finish : .fail(random.number(1...3))
                }
            }
            return (event, random.number(0...3))
        }
    }

    var text: String {
        let steps = events.map { "\($0.event)@\($0.at)" }.joined(separator: " ")
        return "bound \(bound), sources that heed cancellation \(sources): \(steps)"
    }
}

struct Stop: Error {
    let code: Int
}
