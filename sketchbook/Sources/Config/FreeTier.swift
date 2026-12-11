import Foundation

/// What works without a subscription. Pro unlocks everything else.
enum FreeTier {
    /// Journals a free person can make. Start Here and workbooks do not count.
    static let journalLimit = 3
    static let tools: Set<DrawingTool> = [.eraser, .pencil, .pen, .marker, .felt]
    static let workbookIDs: Set<String> = ["florals", "shapes"]
}
