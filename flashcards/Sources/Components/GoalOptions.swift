import SwiftUI

/// The daily goals to choose from, each with a stack of cards that is as high as the goal.
struct GoalOptions: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var goal: Int

    private static let goals: [(count: Int, name: String)] = [
        (5, "Easy"), (10, "Steady"), (20, "Serious"), (30, "Intense"), (50, "Exam week"),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ForEach(Self.goals, id: \.count) { option in
                let isSelected = goal == option.count
                Button {
                    goal = option.count
                } label: {
                    let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                        : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
                    layout {
                        if !typeSize.isAccessibilitySize { stack(option.count, isSelected: isSelected) }
                        Text("\(option.count) cards")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                        Text(option.name)
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(isSelected ? Theme.accent : Theme.secondary)
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
                    .background(isSelected ? Theme.accentSoft : Theme.field, in: .rect(cornerRadius: Theme.Radius.row))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.row).strokeBorder(Theme.accent, lineWidth: isSelected ? 2 : 0)
                    }
                    .contentShape(.rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .animation(Motion.quick, value: goal)
        .haptic(.selection, trigger: goal)
    }

    private func stack(_ count: Int, isSelected: Bool) -> some View {
        let layers = [5: 1, 10: 2, 20: 4, 30: 6, 50: 9][count] ?? 1
        return VStack(spacing: 1) {
            ForEach(0..<layers, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 1)
                    .fill(isSelected ? Theme.accent : Theme.muted.opacity(0.6))
                    .frame(width: 26, height: 2.6)
            }
        }
        .frame(width: 34, height: 34, alignment: .bottom)
        .accessibilityHidden(true)
    }
}
