import SwiftUI

/// 1, 3, 5 or 10 minutes, side by side.
struct LengthPicker: View {
    @Binding var minutes: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(Catalog.durations, id: \.self) { length in
                let isOn = minutes == length
                Button { minutes = length } label: {
                    Text("\(length)")
                        .font(Theme.Typeface.headline.monospacedDigit())
                        .foregroundStyle(isOn ? Theme.page : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .background(isOn ? Theme.ink : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.chip))
                        .contentShape(.rect)
                }
                .buttonStyle(PressStyle(scale: 0.95))
                .accessibilityLabel(Formats.minutes(length))
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
            Text("min").font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .animation(Motion.quick, value: minutes)
        .sensoryFeedback(.selection, trigger: minutes)
    }
}
