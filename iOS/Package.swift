// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "ChatApp",
    platforms: [
        .iOS(.v16)
    ],
    products: [
        .library(
            name: "ChatApp",
            targets: ["ChatApp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/supabase/supabase-swift.git", from: "2.0.0"),
        .package(url: "https://github.com/gonzalezreal/MarkdownUI", from: "2.0.0"),
        .package(url: "https://github.com/apple/swift-charts", from: "1.0.0")
    ],
    targets: [
        .target(
            name: "ChatApp",
            dependencies: [
                .product(name: "Supabase", package: "supabase-swift"),
                .product(name: "MarkdownUI", package: "MarkdownUI"),
                .product(name: "Charts", package: "swift-charts")
            ]),
        .testTarget(
            name: "ChatAppTests",
            dependencies: ["ChatApp"]),
    ]
)