import SwiftUI

/// Back on the left and the four steps as set numbers that check off like the set table's column.
struct OnboardingHeader: View {
    let count: Int
    let index: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Button("Back", systemImage: "chevron.left", action: onBack)
                .labelStyle(.iconOnly)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.rect)
                .opacity(index == 0 ? 0 : 1)
                .disabled(index == 0)
                .animation(Motion.quick, value: index)

            HStack(spacing: Theme.Spacing.xxs) {
                ForEach(0..<count, id: \.self) { item in
                    Text(item + 1, format: .number)
                        .font(Theme.Typeface.badge)
                        .foregroundStyle(item <= index ? Theme.onAccent : Theme.muted)
                        .frame(width: Theme.Size.progressCell, height: Theme.Size.progressCell)
                        .background(item <= index ? Theme.accent : Theme.raised, in: .rect(cornerRadius: Theme.Radius.small))
                }
            }
            .frame(maxWidth: .infinity)
            .animation(Motion.step, value: index)
            .accessibilityElement()
            .accessibilityLabel("Step \(index + 1) of \(count)")

            Color.clear.frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
        }
    }
}
