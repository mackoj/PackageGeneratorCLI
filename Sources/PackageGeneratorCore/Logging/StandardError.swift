import Foundation

/// Human progress on stderr, for `--verbose`.
///
/// `FileHandle.standardError` replaces `fputs(…, stderr)`, whose `FILE` pointer is an unsafe construct under strict
/// memory safety (SE-0458). Both write the same bytes, unbuffered, and ignore a failed write.
package enum StandardError {
  /// Writes `message` to stderr as is: the caller adds the prefix and the newline.
  package static func write(_ message: String) {
    try? FileHandle.standardError.write(contentsOf: Data(message.utf8))
  }
}
