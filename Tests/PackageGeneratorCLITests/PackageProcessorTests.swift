import Foundation
import PackageGeneratorCore
import PackageGeneratorModels
import Testing

/// `PackageProcessor` reports the first `Resources` folder of a target. It reads a resource value instead of
/// `fileExists(atPath:isDirectory:)`, whose out-pointer is unsafe under strict memory safety: a folder, a symlink to
/// one and a file named `Resources` must give the same answers as before.
struct PackageProcessorTests {
  enum Layout: String, CaseIterable, Sendable {
    case folder, symlinkToFolder, file, none
  }

  @Test(arguments: Layout.allCases)
  func reportsTheResourcesFolder(layout: Layout) async throws {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent("PackageProcessorTests-\(UUID().uuidString)")
    defer { try? FileManager.default.removeItem(at: root) }
    let target = root.appendingPathComponent("Sources/Feature")
    try FileManager.default.createDirectory(at: target, withIntermediateDirectories: true)
    try Data("import Foundation\nimport Feature\n".utf8).write(to: target.appendingPathComponent("Feature.swift"))
    let resources = target.appendingPathComponent("Resources")
    switch layout {
    case .folder:
      try FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
    case .symlinkToFolder:
      let shared = root.appendingPathComponent("Shared")
      try FileManager.default.createDirectory(at: shared, withIntermediateDirectories: true)
      try FileManager.default.createSymbolicLink(at: resources, withDestinationURL: shared)
    case .file:
      try Data("{}".utf8).write(to: resources)
    case .none:
      break
    }
    let json = #"[{"target": {"path": "\#(target.path)", "name": "Feature"}}]"#
    let input = try JSONDecoder().decode([PackageInformation].self, from: Data(json.utf8))

    let packages = try await PackageProcessor(packageRoot: root).process(input)

    let package = try #require(packages.first)
    #expect(package.dependencies == ["Foundation"])
    #expect(package.path == "Sources/Feature")
    switch layout {
    // The suffix, not the whole path: the enumerator reports the temporary directory as `/private/var/…` and the
    // target as `/var/…`, so the path is not made relative to the target there.
    case .folder, .symlinkToFolder: #expect(package.resources?.hasSuffix("Sources/Feature/Resources") == true)
    case .file, .none: #expect(package.resources == nil)
    }
  }
}
