import SwiftUI

/// "0/3" in a small accent capsule, with a check once everything is done.
struct CountChip: View {
    let done: Int
    let total: Int
    var tint: Color = Theme.accent

    var body: some View {
        HStack(spacing: 2) {
            if done >= total { Image(systemName: "checkmark").font(.system(size: 9, weight: .heavy)) }
            Text("\(done)/\(total)").monospacedDigit()
        }
        .font(Theme.Typeface.caption2)
        .foregroundStyle(.white)
        .padding(.horizontal, Theme.Spacing.xs)
        .frame(minHeight: 22)
        .background(tint, in: .capsule)
    }
}
