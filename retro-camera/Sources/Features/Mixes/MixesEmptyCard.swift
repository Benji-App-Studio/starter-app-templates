import SwiftUI

/// Under "Your mixes" while there are none: how to save one, or what Pro adds.
struct MixesEmptyCard: View {
    let entitled: Bool
    let unlock: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(entitled
                 ? "Nothing saved yet. In the editor, tap Save mix at the top."
                 : "Saving your own mixes comes with Pro. Lab mixes without a lock are free on any photo.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if !entitled {
                Button(action: unlock) {
                    Text("See Pro")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 40)
                        .background(Theme.accent, in: .capsule)
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
            }
        }
        .padding(Theme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }
}
