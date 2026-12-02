import SwiftUI

/// A tappable settings row: a symbol and title, an optional line under it, and its value on the right
/// (under the title at accessibility text sizes).
struct SettingsValueRow: View {
    let title: String
    let systemImage: String
    var subtitle: String?
    let value: String
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Button(action: action) {
            Label {
                let layout = dynamicTypeSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xxs))
                    : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                layout {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(title)
                            .foregroundStyle(Theme.ink)
                        if let subtitle {
                            Text(subtitle)
                                .font(Theme.Typeface.subheadline)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    if !dynamicTypeSize.isAccessibilitySize {
                        Spacer(minLength: Theme.Spacing.xs)
                    }
                    Text(value)
                        .monospacedDigit()
                        .foregroundStyle(Theme.secondary)
                }
            } icon: {
                Image(systemName: systemImage)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(.rect)
        }
        .accessibilityElement(children: .combine)
    }
}
