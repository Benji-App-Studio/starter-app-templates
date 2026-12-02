import SwiftUI

/// The year being shown, with a step back and (until this year) a step forward.
struct YearSwitcher: View {
    @Binding var year: Int
    let currentYear: Int

    var body: some View {
        HStack(spacing: 0) {
            Button("Previous year", systemImage: "chevron.left") { year -= 1 }
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            Text(String(year))
                .font(Theme.Typeface.label)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(year)))
            Button("Next year", systemImage: "chevron.right") { year += 1 }
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .disabled(year >= currentYear)
        }
        .labelStyle(.iconOnly)
        .font(Theme.Typeface.label)
        .foregroundStyle(Theme.secondary)
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: year)
    }
}
