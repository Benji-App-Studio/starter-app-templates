import SwiftUI

/// Today's prompt on a butter-yellow page. Tapping it starts an entry that answers it.
struct TodayPromptCard: View {
    let prompt: String
    let write: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: write) {
            HStack(alignment: .bottom, spacing: Theme.Spacing.sm) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("TODAY'S PROMPT")
                        .font(Theme.Typeface.label)
                        .tracking(1)
                        .foregroundStyle(Theme.secondary)
                    Text(prompt)
                        .font(Theme.Typeface.prompt)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Label("Write about it", systemImage: "pencil.line")
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                        .padding(.top, Theme.Spacing.xxs)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize {
                    ArtImage("icon-journal")
                        .frame(width: 64, height: 64)
                }
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.Pastel.butter, in: .rect(cornerRadius: Theme.Radius.card))
            .contentShape(.rect(cornerRadius: Theme.Radius.card))
        }
        .buttonStyle(PressStyle(scale: 0.98))
        .accessibilityHint("Starts a new entry with this prompt")
    }
}
