// swift-tools-version: 6.2

import PackageDescription

let package = Package(
    name: "SereinMac",
    platforms: [
        .macOS(.v15),
    ],
    dependencies: [
        .package(url: "https://github.com/SereinLife/Serein.git", branch: "main"),
    ],
    targets: [
        .executableTarget(
            name: "SereinMac",
            dependencies: [
                .product(name: "SereinCore", package: "Serein"),
            ],
            path: "SereinMac/Sources",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .unsafeFlags([
                    "-strict-concurrency=complete",
                    "-enable-actor-data-race-checks",
                ]),
            ]
        ),
    ]
)
