public import Foundation
import SwiftSyntax
import SwiftParser

/// Parses a single Swift source file and extracts its top-level import declarations.
///
/// `SwiftFileParser` is a plain struct with no mutable state.
/// It is `Sendable` and safe to use from any concurrency context.
public struct SwiftFileParser: Sendable {

  public init() {}

  /// Parse a single Swift file and return its extracted (filtered) imports.
  ///
  /// - Parameters:
  ///   - file: Absolute URL to a `.swift` file.
  ///   - targetModuleName: The module that owns this file; self-imports are filtered out.
  /// - Returns: Sorted, deduplicated list of imported module names.
  /// - Throws: `CLIError.ioError` if the file cannot be read; `CancellationError` if the task was cancelled.
  public func parse(file: URL, targetModuleName: String) async throws -> ParseResult {
    try Task.checkCancellation()

    // Only process Swift source files; skip DocC catalogs
    guard file.pathExtension == "swift", !file.path.contains("docc") else {
      return ParseResult(file: file, imports: [], targetModuleName: targetModuleName)
    }

    let source: String
    do {
      source = try String(contentsOf: file, encoding: .utf8)
    } catch {
      throw CLIError.ioError(path: file.path, reason: error.localizedDescription)
    }

    let imports = Self.imports(inSource: source).filter { $0 != targetModuleName }
    return ParseResult(file: file, imports: imports, targetModuleName: targetModuleName)
  }

  /// The modules `source` imports, in order, with duplicates.
  ///
  /// Only the leading part of the file that can hold imports is parsed (see `ImportRegion`): for a typical file,
  /// whose imports are at the top, that is a few lines instead of the whole file.
  package static func imports(inSource source: String) -> [String] {
    var source = source
    // Safety: `bytes` is valid for the closure's duration and nothing escapes it: the span is only read by
    // `ImportRegion`, and `Parser.parse` copies the bytes it keeps into the tree it returns. `length` is at most
    // `bytes.count`, so the rebased slice stays inside the buffer. `withUTF8` is the only spot that borrows the
    // String's storage without a copy on macOS 13 (`String.utf8Span`, SE-0464, needs macOS 26).
    return source.withUTF8 { bytes in
      let length = ImportRegion.length(of: unsafe bytes.span)
      guard length > 0 else { return [] }
      let sourceFile = unsafe Parser.parse(source: UnsafeBufferPointer(rebasing: bytes[..<length]))
      let visitor = GetImportVisitor(viewMode: .all)
      visitor.walk(sourceFile)
      return visitor.drain()
    }
  }
}
