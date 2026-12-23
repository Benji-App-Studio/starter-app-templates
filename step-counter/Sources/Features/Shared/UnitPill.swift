import SwiftUI

/// Two small capsules, like kg | lb, that switch the unit system from inside a body row.
struct UnitPill: View {
    let metric: String
    let imperial: String
    @Binding var units: UnitSystem

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            option(metric, .metric)
            option(imperial, .imperial)
        }
        .dynamicTypeSize(...Theme.TypeCap.glyph)
        .sensoryFeedback(.selection, trigger: units)
    }

    private func option(_ title: String, _ system: UnitSystem) -> some View {
        let isOn = units == system
        return Button {
            withAnimation(Motion.quick) { units = system }
        } label: {
            Text(title)
                .font(Theme.Typeface.micro)
                .foregroundStyle(isOn ? Theme.onAccent : Theme.secondary)
                .padding(.horizontal, Theme.Spacing.xs)
                .frame(minWidth: Theme.Size.unitPill, minHeight: Theme.Size.unitPillHeight)
                .background(isOn ? Theme.accent : Theme.raised, in: .capsule)
                .frame(minHeight: Theme.Size.tap)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(system == .metric ? "Metric, \(title)" : "Imperial, \(title)")
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}
