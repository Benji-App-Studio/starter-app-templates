import SwiftUI

/// "By continuing you agree to our Terms and Privacy Policy", with both as links.
struct LegalLinks: View {
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 0) {
            Text("By continuing you agree to our")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
            HStack(spacing: 0) {
                LinkButton(title: "Terms", color: Theme.ink) { openURL(AppConfig.termsURL) }
                Text("and")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                LinkButton(title: "Privacy Policy", color: Theme.ink) { openURL(AppConfig.privacyURL) }
            }
        }
    }
}
