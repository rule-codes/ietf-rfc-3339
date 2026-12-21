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
        .library(name: "IETF RFC 3339", targets: ["IETF RFC 3339"]),
        .library(
            name: "IETF RFC 3339 Standard Library Integration",
            targets: ["IETF RFC 3339 Standard Library Integration"]
        ),
        .library(name: "IETF RFC 3339 ISO 8601", targets: ["IETF RFC 3339 ISO 8601"]),
        .library(name: "IETF RFC 3339 RFC 5322", targets: ["IETF RFC 3339 RFC 5322"]),
    ],
    traits: [
        .trait(name: "ISO_8601", description: "Conversions between RFC 3339 and ISO 8601 date-times"),
        .trait(name: "RFC_5322", description: "Conversions between RFC 3339 and RFC 5322 date-times"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-8601", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: ["Gregorian"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 3339",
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
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "Cardinal", package: "cardinal"),
            ]
        ),
        .target(
            name: "IETF RFC 3339 Standard Library Integration",
            dependencies: [
                .target(name: "IETF RFC 3339")
            ]
        ),
        .target(
            name: "IETF RFC 3339 ISO 8601",
            dependencies: [
                .target(name: "IETF RFC 3339"),
                .product(name: "ISO 8601", package: "iso-8601", condition: .when(traits: ["ISO_8601"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["ISO_8601"])),
                .product(name: "Calendar", package: "calendar", condition: .when(traits: ["ISO_8601"])),
                .product(name: "Calendar Gregorian", package: "calendar", condition: .when(traits: ["ISO_8601"])),
            ]
        ),
        .target(
            name: "IETF RFC 3339 RFC 5322",
            dependencies: [
                .target(name: "IETF RFC 3339"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322", condition: .when(traits: ["RFC_5322"])),
                .product(name: "Time", package: "time", condition: .when(traits: ["RFC_5322"])),
                .product(name: "Calendar", package: "calendar", condition: .when(traits: ["RFC_5322"])),
                .product(name: "Calendar Gregorian", package: "calendar", condition: .when(traits: ["RFC_5322"])),
            ]
        ),
        .testTarget(
            name: "IETF RFC 3339 ISO 8601 Tests",
            dependencies: [
                .target(name: "IETF RFC 3339 ISO 8601"),
                .target(name: "IETF RFC 3339"),
                .product(name: "ISO 8601", package: "iso-8601"),
                .product(name: "Time", package: "time"),
                .product(name: "Calendar Gregorian", package: "calendar"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 3339 RFC 5322 Tests",
            dependencies: [
                .target(name: "IETF RFC 3339 RFC 5322"),
                .target(name: "IETF RFC 3339"),
                .product(name: "IETF RFC 5322", package: "ietf-rfc-5322"),
                .product(name: "Time", package: "time"),
                .product(name: "Calendar Gregorian", package: "calendar"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 3339 Standard Library Integration Tests",
            dependencies: [
                .target(name: "IETF RFC 3339"),
                .target(name: "IETF RFC 3339 Standard Library Integration"),
                .product(name: "Time", package: "time"),
                .product(name: "Calendar Gregorian", package: "calendar"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 3339 Tests",
            dependencies: [
                .target(name: "IETF RFC 3339"),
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
