/// The readers of one run and the events that are theirs; the events of a sender go to `sender`.
func run(
    _ script: Script,
    in world: World,
    reader: (Int) -> Reader,
    sender: (Script.Event, Int) -> Void,
    release: () -> Void
) -> String {
    var readers: [Reader] = []
    for (step, (event, at)) in script.events.enumerated() {
        switch event {
        case .open:
            if readers.count < 4 { readers.append(reader(readers.count)) }
        case .read:
            if !readers.isEmpty { readers[at % readers.count].read() }
        case .cancel:
            if !readers.isEmpty { readers[at % readers.count].cancel() }
        case .look:
            if !readers.isEmpty, let look = readers[at % readers.count].look, !readers[at % readers.count].isReading {
                world.say(at % readers.count, "holds elements: \(look())")
            } else {
                sender(event, step)
            }
        default:
            sender(event, step)
        }
        world.settle(step)
    }
    let end = script.events.count
    for reader in readers { world.note(reader.waits) }
    // Every read is asked to end, so that one that does not answer cancellation shows.
    for reader in readers where reader.isReading { reader.cancel() }
    world.settle(end)
    for reader in readers where reader.isReading { world.note("\(reader.waits) after cancellation") }
    release()
    world.settle(end + 1)
    // One reader after the other, so that the order in which readers of one channel take what is left is fixed.
    for (number, reader) in readers.enumerated() { reader.drain(end + 2 + number) }
    return world.text
}

final class Held<Iterator: AsyncIteratorProtocol> {
    var iterator: Iterator

    init(_ iterator: Iterator) { self.iterator = iterator }
}

func code(_ error: any Error) -> String {
    (error as? Stop).map { "Stop \($0.code)" } ?? "\(type(of: error))"
}
