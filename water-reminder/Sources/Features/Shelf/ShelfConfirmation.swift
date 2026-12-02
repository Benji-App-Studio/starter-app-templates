import SwiftUI

/// "Added 250 ml" or "Removed 250 ml", with Undo. Shown in the shelf for a few seconds; a tap on
/// the message brings the cups straight back for another pour.
struct ShelfConfirmation: View {
    let change: DrinkChange
    let unit: VolumeUnit
    let onUndo: () -> Void
    let onDone: () -> Void

    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @AccessibilityFocusState private var undoFocused: Bool

    private var message: String {
        let amount = Volume.amount(change.amountMl, in: unit)
        return switch change.kind {
        case .added: "Added \(amount)"
        case .removed: "Removed \(amount)"
        }
    }

    private var undoLabel: String {
        let amount = Volume.amount(change.amountMl, in: unit)
        return switch change.kind {
        case .added: "Undo adding \(amount)"
        case .removed: "Undo removing \(amount)"
        }
    }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button(action: onDone) {
                HStack(spacing: Theme.Spacing.sm) {
                    Image(systemName: change.kind == .added ? "drop.fill" : "drop")
                        .foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                    Text(message)
                        .font(Theme.Typeface.subheadline.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(Theme.Scale.figure)
                    Spacer(minLength: Theme.Spacing.xs)
                }
                .frame(minHeight: Theme.Size.hit)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityHint("Shows the cups again")
            Button("Undo", action: onUndo)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.accentInk)
                .frame(minWidth: Theme.Size.hit, minHeight: Theme.Size.hit)
                .contentShape(.rect)
                .accessibilityLabel(undoLabel)
                .accessibilityFocused($undoFocused)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .accessibilityElement(children: .contain)
        // The cup that was tapped (or the removed row) is gone, so VoiceOver lands on Undo,
        // which says what it takes back.
        .task(id: change.id) {
            guard voiceOver else { return }
            undoFocused = true
        }
    }
}
