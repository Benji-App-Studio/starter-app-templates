import SwiftUI

/// The upgrade card free accounts see at the top of Profile.
struct PremiumCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image("emblem-mark")
                    .resizable()
                    .frame(width: 44, height: 44)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Try \(AppConfig.name) Premium")
                        .font(Theme.Typeface.headline)
                    Text("All \(LibraryCategory.all.count) topics, every theme, your own mixes")
                        .font(Theme.Typeface.caption)
                        .opacity(0.85)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .opacity(0.7)
            }
            .foregroundStyle(Theme.onAction)
            .padding(Theme.Spacing.md)
            .background(Theme.action, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .padding(.bottom, Theme.Spacing.sm)
    }
}
