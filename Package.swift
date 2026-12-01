// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-3339",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "RFC 3339", targets: ["RFC 3339"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/standard-library-extensions",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["Serializer"]
        ),
        .package(
            url: "https://github.com/rule-codes/time",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/ascii", branch: "main", traits: ["Parser", "Serializer"]),
        .package(url: "https://github.com/rule-codes/calendar", branch: "main"),
        .package(url: "https://github.com/rule-codes/calendar-gregorian", branch: "main"),
    ],
    targets: [
        .target(
            name: "RFC 3339",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(
                    name: "Standard Library Extensions",
                    package: "standard-library-extensions"
                ),
                .product(name: "Binary", package: "binary"),
                .product(name: "Time", package: "time"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar-gregorian"),
            ]
        ),
        .testTarget(
            name: "RFC 3339 Tests",
            dependencies: [
                .target(name: "RFC 3339"),
                .product(name: "Binary", package: "binary"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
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
