import SwiftUI

/// A nudge at the bottom of Self Care to write a line about today.
struct DiaryCard: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    Text("Body diary")
                        .font(Theme.Typeface.headline)
                    Text("A line a day helps you spot what your cycle does to sleep, mood and energy.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .multilineTextAlignment(.leading)
                }
                .foregroundStyle(Theme.ink)
                Spacer(minLength: 0)
                Mascot(pose: .read, size: Theme.Size.smallArt)
            }
            .card(fill: Theme.violetSoft)
        }
        .buttonStyle(PressStyle())
    }
}
