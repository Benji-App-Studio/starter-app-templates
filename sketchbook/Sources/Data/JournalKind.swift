import Foundation

enum JournalKind: String, Codable {
    /// Made by the person. Counts toward the free limit.
    case user
    /// The bundled how-to journal. Never counts toward the limit.
    case tutorial
    /// Made from a workbook in the Workbooks shelf.
    case workbook
}
