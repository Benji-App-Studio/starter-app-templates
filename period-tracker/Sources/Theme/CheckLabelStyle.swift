import SwiftUI

/// A label whose icon is a small pink check, for lists of benefits.
struct CheckLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
            configuration.icon
                .font(.footnote.weight(.bold))
                .foregroundStyle(Theme.accent)
            configuration.title
        }
    }
}
