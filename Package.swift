// swift-tools-version: 5.9
// This Package.swift is provided as an alternative build method.
// The primary build method is via the Xcode project (StatementSheet.xcodeproj).
// Open StatementSheet.xcodeproj in Xcode to build and run.

import PackageDescription

let package = Package(
    name: "StatementSheet",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "StatementSheet",
            targets: ["StatementSheet"]
        ),
    ],
    targets: [
        .target(
            name: "StatementSheet",
            path: "StatementSheet",
            exclude: ["Resources/Assets.xcassets"],
            resources: []
        ),
    ]
)
