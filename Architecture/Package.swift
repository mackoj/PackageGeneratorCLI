// swift-tools-version: 6.2
import PackageDescription

// PackageGeneratorCLI's mechanical rules (CODING_STANDARDS.md) as tests, written with swift-llm-check.
// Test-only, so the CLI never builds it and its dependencies are unaffected.
// Run from the repository root: `swift test --package-path Architecture`.
let package = Package(
    name: "Architecture",
    platforms: [.macOS(.v14)],
    dependencies: [
        .package(url: "https://github.com/mackoj/swift-llm-check.git", from: "0.5.0"),
        .package(url: "https://github.com/swiftlang/swift-syntax.git", "601.0.0"..<"700.0.0"),
    ],
    targets: [
        .testTarget(
            name: "ArchitectureTests",
            dependencies: [
                .product(name: "LLMCheck", package: "swift-llm-check"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
            ],
            swiftSettings: strictSettings
        )
    ],
    swiftLanguageModes: [.v6]
)

/// The root package's settings (see its `Package.swift`): strict memory safety (SE-0458), ExistentialAny (SE-0335),
/// InternalImportsByDefault (SE-0409), MemberImportVisibility (SE-0444) and warnings as errors (SE-0480).
var strictSettings: [SwiftSetting] {
    [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .treatAllWarnings(as: .error),
    ]
}
