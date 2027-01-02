# sideeffect-io-AsyncExtensions

A fork of [sideeffect-io/AsyncExtensions](https://github.com/sideeffect-io/AsyncExtensions) 0.7.0: its API over rule.codes' packages. Not affiliated with sideeffect-io.

The original is the work of sideeffect-io, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Thibault Wittemberg's [AsyncExtensions](https://github.com/sideeffect-io/AsyncExtensions) 0.7, over rule.codes.

Code that is written against the original builds against this package when its manifest changes the lines below. The module is still `AsyncExtensions`, and the original's own tests pass against it.

| The original's name | What gives it here |
|---|---|
| `AsyncBufferedChannel`, `AsyncThrowingBufferedChannel` | `Async.Channel` of rule.codes' [async](https://github.com/rule-codes/async), without a bound, with its receiver shared by all readers |
| `AsyncPassthroughSubject`, `AsyncCurrentValueSubject`, `AsyncReplaySubject` and their throwing forms, `Streamed` | the original's order of delivery, written once for all six, over one such channel per reader; what waits for delivery stands in rule.codes' [deque](https://github.com/rule-codes/deque) |
| `merge` | one reader task for each sequence, as in the original, that hands its elements over through such a channel |
| `zip` | one reader task for each sequence, as in the original, that fills one row behind a lock |
| `multicast`, `share`, `switchToLatest`, `flatMapLatest`, `withLatest(from:)` | the original's code |
| `AsyncJustSequence`, `AsyncThrowingJustSequence`, `AsyncFailSequence`, `AsyncEmptySequence`, `AsyncLazySequence`, `AsyncBufferedTimerSequence` | the original's code |
| `scan`, `prepend`, `handleEvents`, `mapToResult`, `assign`, `collect`, `eraseToAnyAsyncSequence` | the original's code |
| `AsyncStream.pipe`, `AsyncThrowingStream.pipe` | the standard library's `makeStream` |

All shared state is behind the lock of rule.codes' [lock](https://github.com/rule-codes/lock). The library does not take swift-collections; only the tests bring it in, through swift-async-algorithms.

rule.codes has operators of its own in [async-sequence](https://github.com/rule-codes/async-sequence), and this package does not use them, because their rules differ from the original's. Theirs end a read only after every source has stopped, and need Sendable elements. The original ends a cancelled read at once, also where a source does not answer the cancellation, and merges any element.

```swift
// The original
.package(url: "https://github.com/sideeffect-io/AsyncExtensions.git", from: "0.7.0")
.product(name: "AsyncExtensions", package: "AsyncExtensions")

// This fork
.package(url: "https://github.com/rule-forks/sideeffect-io-AsyncExtensions", branch: "main")
.product(name: "AsyncExtensions", package: "sideeffect-io-AsyncExtensions")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. A target that takes the original by the name `"AsyncExtensions"` alone also changes to `.product(…)` as above: SwiftPM accepts the short name only where the package has the product's name.

Where another dependency still takes the original, the root package also sets a mirror, with the original's URL exactly as that dependency writes it, `.git` included:

```sh
swift package config set-mirror --original https://github.com/sideeffect-io/AsyncExtensions.git --mirror https://github.com/rule-forks/sideeffect-io-AsyncExtensions
```

This works for a dependency that writes `.product(name: "AsyncExtensions", package: "AsyncExtensions")`. It does not work for one that writes `"AsyncExtensions"` alone, because SwiftPM then finds no package of that name; that dependency must change its manifest first. Without a mirror SwiftPM refuses two packages with the same module.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27.

`Tests` holds the original's tests, unchanged, and one test that its author added after 0.7. They read some of the original's internal names, so this package keeps those names, among them `ManagedCriticalState` and `Awaiting`. Its own tests are in `Tests/Fork`. `Tests/Same Input` is a program that `rule codes fork input` builds over the original and over this package: it gives both the same events, made from a seed, and compares what each reader gets (`rule codes fork input --help`). It compares what the original promises: not the order between readers that one send of a subject reaches, and, where two sources of `zip` hold their ending before a read starts, only that one of those endings comes. The tests take swift-async-algorithms 1.0, the version that the original's lock file names. From 1.1 on that library has a `flatMapLatest` of its own, which `AsyncFlatMapLatestLifetimeTests` then calls in place of this one, and the test fails for the original too. A project that takes this package does not take that dependency.

No rule.codes package depends on this one.

## Notice

The names, the tests and the code marked above as the original's are AsyncCommunity's, under the MIT licence in `LICENSE-MIT`.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
