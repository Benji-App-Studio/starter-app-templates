import Foundation

/// A bundled article in the Guides tab. Plain text sections so a non-coder can edit them in `GuidesConfig`.
struct Guide: Identifiable, Hashable, Sendable {
    let id: String
    let category: GuideCategory
    let title: String
    let summary: String
    let art: String
    let minutes: Int
    let sections: [GuideSection]
}
