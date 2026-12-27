// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "sideeffect-io-AsyncExtensions",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "AsyncExtensions", targets: ["AsyncExtensions"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-async-algorithms", .upToNextMinor(from: "1.0.0")),
        .package(url: "https://github.com/rule-codes/async", branch: "main", traits: ["Deque"]),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Ring", "Sharing"]),
        .package(url: "https://github.com/rule-codes/deque", branch: "main"),
        .package(url: "https://github.com/rule-codes/lock", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/storage", branch: "main"),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
    ],
    targets: [
        .target(
            name: "AsyncExtensions",
            dependencies: [
                .product(name: "Async Channel", package: "async"),
                .product(name: "Async Continuation", package: "async"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
                .product(name: "Deque", package: "deque"),
                .product(name: "Lock", package: "lock"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Store", package: "store"),
            ],
            path: "Sources",
            swiftSettings: [.swiftLanguageMode(.v5), .enableUpcomingFeature("StrictConcurrency")]
        ),
        .testTarget(
            name: "AsyncExtensionsTests",
            dependencies: [
                .target(name: "AsyncExtensions"),
                .product(name: "AsyncAlgorithms", package: "swift-async-algorithms"),
            ],
            path: "Tests",
            exclude: ["Allocations", "Fork", "Same Input"],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "AsyncExtensions Fork Tests",
            dependencies: [
                .target(name: "AsyncExtensions")
            ],
            path: "Tests/Fork"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
