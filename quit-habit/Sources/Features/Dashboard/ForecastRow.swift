import SwiftUI

struct ForecastRow: View {
    let title: String
    let value: String
    var showsDivider = true

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).font(Theme.Typeface.label).foregroundStyle(Theme.secondary)
                Spacer(minLength: Theme.Spacing.sm)
                Text(value).font(Theme.Typeface.labelStrong).foregroundStyle(Theme.ink).monospacedDigit()
            }
            .padding(.horizontal, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.settingsRow)
            if showsDivider {
                Theme.hairline.frame(height: Theme.Stroke.hairline)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
