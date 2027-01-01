import SwiftUI

/// The terms and the privacy policy, as two links in one line.
struct LegalLine: View {
    var lead: String?
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            if let lead {
                Text(lead).foregroundStyle(Theme.muted)
            }
            TextFitStack(lines: .center, spacing: 0) {
                link("Terms of use") { openURL(AppConfig.termsURL) }
                link("Privacy policy") { openURL(AppConfig.privacyURL) }
            }
        }
        .font(Theme.Typeface.footnote)
    }

    private func link(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .underline()
            .foregroundStyle(Theme.muted)
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.target)
            .contentShape(.rect)
    }
}
