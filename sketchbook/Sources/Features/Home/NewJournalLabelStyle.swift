import SwiftUI

/// Icon and title, or the icon alone when large text leaves no room for the title.
struct NewJournalLabelStyle: LabelStyle {
    let compact: Bool

    func makeBody(configuration: Configuration) -> some View {
        if compact {
            configuration.icon
        } else {
            HStack(spacing: Theme.Spacing.xs) {
                configuration.icon
                configuration.title
            }
        }
    }
}
