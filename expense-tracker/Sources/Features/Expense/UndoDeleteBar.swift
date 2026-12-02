import SwiftUI

/// "Coffee, $4.75 deleted ........ Undo": a ruled line at the foot of the page for a few seconds
/// after an expense is deleted. With VoiceOver on it stays until it is used or the next delete.
struct UndoDeleteBar: View {
    let deleted: DeletedExpense
    let currency: String
    let onUndo: () -> Void
    let onExpire: () -> Void

    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

    /// Long enough to read the line and reach the button.
    private static let visibleFor = Duration.seconds(6)

    var body: some View {
        VStack(spacing: 0) {
            Rule()
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: "trash")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(width: Theme.Size.leadingColumn)
                    .accessibilityHidden(true)
                Text("\(deleted.title), \(Money.format(deleted.amountCents, currency: currency)) deleted")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.ink)
                    .monospacedDigit()
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button(action: onUndo) {
                    Text("Undo")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityHint("Puts the expense back")
            }
            .padding(.vertical, Theme.Spacing.xxs)
        }
        .task(id: deleted.id) {
            AccessibilityNotification.Announcement("\(deleted.title) deleted. Undo is available.").post()
            guard !voiceOverEnabled else { return }
            try? await Task.sleep(for: Self.visibleFor)
            if !Task.isCancelled { onExpire() }
        }
    }
}
