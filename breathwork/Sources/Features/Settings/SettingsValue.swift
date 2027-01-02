import SwiftUI

/// A row that only says something.
struct SettingsValue: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title)
            Spacer(minLength: Theme.Spacing.xs)
            Text(value).foregroundStyle(Theme.secondary)
        }
        .frame(minHeight: Theme.Size.tap)
        .accessibilityElement(children: .combine)
    }
}
