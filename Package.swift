// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "MiniLexer",
    products: [
        .library(
            name: "MiniLexer",
            targets: ["MiniLexer"]
        ),
        .library(
            name: "TypeLexing",
            targets: ["TypeLexing"]
        )
    ],
    targets: [
        .target(
            name: "MiniLexer",
            dependencies: []
        ),
        .target(
            name: "TypeLexing",
            dependencies: ["MiniLexer"]
        ),
        .target(
            name: "URLParseSample",
            dependencies: ["MiniLexer", "TypeLexing"]
        ),
        .testTarget(
            name: "MiniLexerTests",
            dependencies: ["MiniLexer"]
        ),
        .testTarget(
            name: "TypeLexingTests",
            dependencies: ["MiniLexer", "TypeLexing"]
        ),
        .testTarget(
            name: "URLParseSampleTests",
            dependencies: ["URLParseSample", "MiniLexer"]
        ),
    ],
    swiftLanguageModes: [.v6]
)
