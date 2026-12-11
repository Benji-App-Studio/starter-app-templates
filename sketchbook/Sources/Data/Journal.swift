import Foundation
import SwiftData

/// A notebook of pages on the Home shelf.
@Model
final class Journal {
    var id: UUID
    var title: String
    var createdAt: Date
    var updatedAt: Date
    /// Asset name of the cover art, e.g. `cover-hills` or `workbook-florals`.
    var coverID: String
    /// 0xRRGGBB of the cloth band down the spine.
    var bandHex: Int
    /// Ruling for new pages in this journal.
    var templateRaw: String
    /// Hidden behind the four-digit code.
    var isPrivate: Bool
    /// Order on the shelf, lowest first.
    var sortIndex: Int
    var kindRaw: String
    /// The workbook this journal was made from, if any.
    var workbookID: String?
    @Relationship(deleteRule: .cascade, inverse: \Page.journal)
    var pages: [Page] = []

    init(
        title: String,
        coverID: String,
        bandHex: UInt32,
        template: PageTemplate = .plain,
        kind: JournalKind = .user,
        sortIndex: Int = 0,
        workbookID: String? = nil,
        createdAt: Date = .now
    ) {
        id = UUID()
        self.title = title
        self.createdAt = createdAt
        updatedAt = createdAt
        self.coverID = coverID
        self.bandHex = Int(bandHex)
        templateRaw = template.rawValue
        isPrivate = false
        self.sortIndex = sortIndex
        kindRaw = kind.rawValue
        self.workbookID = workbookID
    }

    var kind: JournalKind { JournalKind(rawValue: kindRaw) ?? .user }

    var template: PageTemplate {
        get { PageTemplate(rawValue: templateRaw) ?? .plain }
        set { templateRaw = newValue.rawValue }
    }

    var band: UInt32 {
        get { UInt32(truncatingIfNeeded: bandHex) }
        set { bandHex = Int(newValue) }
    }

    var sortedPages: [Page] { pages.sorted { $0.index < $1.index } }
}
