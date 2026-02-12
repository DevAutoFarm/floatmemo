// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "FloatMemo",
    platforms: [
        .macOS(.v14)
    ],
    dependencies: [
        .package(url: "https://github.com/gonzalezreal/swift-markdown-ui", from: "2.4.0"),
        .package(url: "https://github.com/raspu/Highlightr", from: "2.2.1"),
    ],
    targets: [
        .executableTarget(
            name: "FloatMemo",
            dependencies: [
                .product(name: "MarkdownUI", package: "swift-markdown-ui"),
                "Highlightr",
            ],
            path: "Sources/FloatMemo"
        ),
        .testTarget(
            name: "FloatMemoTests",
            dependencies: ["FloatMemo"],
            path: "Tests/FloatMemoTests"
        ),
    ]
)
