import SwiftUI

/// A wheel of goals in the person's unit, for Custom goal.
struct CustomGoalSheet: View {
    let initialMl: Int
    let unit: VolumeUnit
    let onSave: (Int) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var ml: Int

    init(initialMl: Int, unit: VolumeUnit, onSave: @escaping (Int) -> Void) {
        self.initialMl = initialMl
        self.unit = unit
        self.onSave = onSave
        _ml = State(initialValue: Self.snap(initialMl))
    }

    private static let step = 50
    private static func snap(_ ml: Int) -> Int { GoalMath.clamp((ml + step / 2) / step * step) }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Text("Custom goal")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .padding(.top, Theme.Spacing.xl)
            Picker("Goal", selection: $ml) {
                ForEach(Array(stride(from: GoalMath.minGoalMl, through: GoalMath.maxGoalMl, by: Self.step)), id: \.self) { value in
                    Text(Volume.amount(value, in: unit)).tag(value)
                }
            }
            .pickerStyle(.wheel)
            .frame(height: 180)
            PillButton(title: "SAVE", expands: true) {
                onSave(ml)
                dismiss()
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, Theme.Spacing.md)
        .background(Theme.background)
        .presentationDetents([.height(380)])
        .presentationCornerRadius(Theme.Radius.sheet)
    }
}
