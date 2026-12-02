import Foundation

/// One set as a block in a row's set blocks: planned and not done, done this week, done in an
/// earlier week, or a personal record.
enum SetBlock: Hashable {
    case planned, done, past, record
}
