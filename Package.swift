// swift-tools-version: 6.2
import PackageDescription

let package = Package(
  name: "PackageGeneratorCLI",
  platforms: [
    .macOS(.v13),
  ],
  products: [
    .executable(name: "package-generator-cli", targets: ["PackageGeneratorCLI"]),
    .library(name: "PackageGeneratorModels", targets: ["PackageGeneratorModels"]),
    // The scanner behind the CLI, a library so `Benchmarks/` can measure it. Not a stable API.
    .library(name: "PackageGeneratorCore", targets: ["PackageGeneratorCore"]),
  ],
  dependencies: [
    .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.1.4"),
    .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
  ],
  targets: [
    .target(
      name: "PackageGeneratorModels",
      swiftSettings: strictSettings
    ),
    .target(
      name: "PackageGeneratorCore",
      dependencies: [
        "PackageGeneratorModels",
        .product(name: "SwiftParser", package: "swift-syntax"),
        .product(name: "SwiftSyntax", package: "swift-syntax"),
      ],
      swiftSettings: strictSettings
    ),
    .executableTarget(
      name: "PackageGeneratorCLI",
      dependencies: [
        "PackageGeneratorCore",
        "PackageGeneratorModels",
        .product(name: "ArgumentParser", package: "swift-argument-parser"),
      ],
      swiftSettings: strictSettings
    ),
    .testTarget(
      name: "PackageGeneratorCLITests",
      dependencies: [
        "PackageGeneratorCore",
        .product(name: "SwiftParser", package: "swift-syntax"),
        .product(name: "SwiftSyntax", package: "swift-syntax"),
      ],
      swiftSettings: strictSettings
    ),
  ],
  swiftLanguageModes: [.v6],
)

/// Swift 6.2 settings for every first-party target: strict memory safety (SE-0458), `any` on existentials
/// (SE-0335), imports internal unless marked `public` (SE-0409), member lookup only through modules the file imports
/// (SE-0444), and every warning an error (SE-0480).
var strictSettings: [SwiftSetting] {
  [
    .strictMemorySafety(),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("InternalImportsByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
    .treatAllWarnings(as: .error),
  ]
}
