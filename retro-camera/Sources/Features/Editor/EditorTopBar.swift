import SwiftUI

/// Close, Save mix and Save to roll. A lock marks what needs Pro.
struct EditorTopBar: View {
    let entitled: Bool
    let needsPro: Bool
    let isSaving: Bool
    let canSave: Bool
    let hasChanges: Bool
    /// The photo has no print in the roll yet.
    let isNew: Bool
    let onClose: () -> Void
    let onSaveMix: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack {
            CloseButton(hasChanges: hasChanges, question: "Discard your changes?",
                        message: isNew ? "This photo is not in your roll yet." : "The print in your roll stays as it was.",
                        onClose: onClose)
            Spacer()
            Button(action: onSaveMix) {
                Label("Save mix", systemImage: entitled ? "square.stack.3d.up" : "lock.fill")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.Darkroom.ink)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: 36)
                    .overlay(Capsule().strokeBorder(Theme.Darkroom.accent, lineWidth: 1.5))
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(entitled ? "Save as a mix" : "Save as a mix, needs Pro")
            Spacer()
            Button(action: onSave) {
                ZStack {
                    if isSaving {
                        ProgressView().tint(Theme.Darkroom.paperInk)
                    } else {
                        Image(systemName: "arrow.down.to.line")
                            .font(.body.weight(.bold))
                            .foregroundStyle(Theme.Darkroom.paperInk)
                    }
                }
                .frame(width: 36, height: 36)
                .background(Theme.Darkroom.paper, in: .circle)
                .overlay(alignment: .topTrailing) {
                    if needsPro { ProBadge().scaleEffect(0.75).offset(x: 5, y: -5) }
                }
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .disabled(isSaving || !canSave)
            .accessibilityLabel(needsPro ? "Save to roll, needs Pro" : "Save to roll")
        }
        .padding(.horizontal, Theme.Spacing.discGutter)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
