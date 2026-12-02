# Changelog

## Unreleased

The command line (`--output-file-url`, `--input-file-url`, `--package-directory`, `--verbose`), the input and output
JSON and the `PackageGeneratorModels` API are unchanged.

### Breaking

- None for users. The toolchain floor stays Swift 6.2 (Xcode 26), macOS 13. For contributors, `Architecture/` moves
  from `swift-tools-version` 6.0 to 6.2, which its new compiler settings need.

### Changed

- Every first-party target (the CLI, `PackageGeneratorCore`, `PackageGeneratorModels`, the tests, `Benchmarks/` and
  `Architecture/`) builds in the Swift 6 language mode with strict memory safety (SE-0458), `ExistentialAny`
  (SE-0335), `InternalImportsByDefault` (SE-0409), `MemberImportVisibility` (SE-0444) and warnings as errors.
- `ImportRegion` reads a file through a bounds-checked `Span<UInt8>` (SE-0447) instead of an `UnsafeBufferPointer`.
  The only unsafe code left on the scan path is the `String.withUTF8` borrow that feeds the span and swift-syntax's
  `Parser.parse`, in `SwiftFileParser.imports(inSource:)`, with its safety invariant written next to it.
- `--verbose` progress goes through `StandardError.write(_:)` (`FileHandle.standardError`) instead of
  `fputs(…, stderr)`. The bytes written are the same.
- The `Resources` folder is found with a resource value instead of `fileExists(atPath:isDirectory:)`; a symlink to a
  folder still counts.
- `MockLogSink` keeps its entries in an `OSAllocatedUnfairLock` and is `Sendable` without `@unchecked`.
