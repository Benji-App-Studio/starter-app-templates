import SwiftUI

/// One line of the diary, built from any logged row.
struct DiaryEntry: Identifiable {
    let id: String
    let date: Date
    let title: String
    var detail: String?
    var art: Art?
    var symbol = "circle"
    var tint = Theme.accent
}
