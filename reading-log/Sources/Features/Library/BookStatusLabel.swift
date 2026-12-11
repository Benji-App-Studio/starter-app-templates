import SwiftUI

/// A book's status as a small icon and word, in the colour that status always has.
struct BookStatusLabel: View {
    let status: BookStatus

    private var tint: ThemeColor {
        switch status {
        case .toRead: Theme.muted
        case .reading: Theme.accent
        case .finished: Theme.forest
        case .abandoned: Theme.danger
        }
    }

    var body: some View {
        Label(status.title, systemImage: status.symbol)
            .font(Theme.Typeface.label)
            .foregroundStyle(tint)
    }
}
