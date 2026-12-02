import SwiftUI

/// Every day, Weekdays, Weekends as chips; the matching one is outlined in the accent.
struct DayPresetButtons: View {
    @Binding var days: Set<Int>

    var body: some View {
        ForEach(DayPreset.all) { preset in
            let isSelected = days == preset.days
            Button(preset.label) { days = preset.days }
                .font(Theme.Typeface.captionStrong)
                .lineLimit(1)
                .fixedSize()
                .foregroundStyle(isSelected ? Theme.accent : Theme.ink)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(isSelected ? Theme.accentTint : Theme.sunken, in: .capsule)
                .overlay {
                    Capsule().strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: Theme.Line.mark)
                }
                .buttonStyle(PressStyle())
                .accessibilityAddTraits(isSelected ? .isSelected : [])
        }
    }
}
