import SwiftUI

/// "Ask us a question" opens Mail to the support address set in App.xcconfig. The app has no
/// expert on call, so the card does not promise one.
struct ExpertCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                Image(systemName: "questionmark.bubble")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Theme.mint)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Ask us a question").font(Theme.Typeface.labelStrong).foregroundStyle(Theme.ink)
                    Text("Send us an email. We read every one and answer.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "envelope").foregroundStyle(Theme.secondary)
            }
            .card()
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
