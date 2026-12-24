#if swift(>=5.7)
    public protocol AsyncSubjectable<Element>: AnyObject, AsyncSequence, Sendable where AsyncIterator: AsyncSubjectIterator {
        func send(_ element: Element)
    }

    public protocol AsyncSubjectTerminable {
        associatedtype Failure: Swift.Error

        func send(_ termination: Termination<Failure>)
    }

    public typealias AsyncSubject = AsyncSubjectable & AsyncSubjectTerminable
#else
    public protocol AsyncSubject: AnyObject, AsyncSequence, Sendable where AsyncIterator: AsyncSubjectIterator {
        associatedtype Failure: Swift.Error

        func send(_ element: Element)
        func send(_ termination: Termination<Failure>)
    }
#endif

public protocol AsyncSubjectIterator: AsyncIteratorProtocol, Sendable {
    var hasBufferedElements: Bool { get }
}
