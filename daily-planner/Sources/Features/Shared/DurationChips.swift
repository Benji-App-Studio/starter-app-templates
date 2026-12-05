import SwiftUI

/// 1, 15, 30, 45 minutes, 1 and 1.5 hours, and "More…" for anything else.
struct DurationChips: View {
    @Binding var duration: Int
    var color: Color
    let onMore: () -> Void

    static let presets = [1, 15, 30, 45, 60, 90]

    var body: some View {
        let custom = !Self.presets.contains(duration)
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(Self.presets, id: \.self) { minutes in
                    ChoiceChip(title: minutes == 1 ? "1m" : DurationText.short(minutes),
                               isSelected: duration == minutes, color: color) {
                        duration = minutes
                    }
                    .accessibilityLabel(DurationText.long(minutes))
                }
                ChoiceChip(title: custom ? DurationText.short(duration) : "More…", isSelected: custom,
                           color: color, action: onMore)
                    .accessibilityLabel(custom ? DurationText.long(duration) : "Other duration")
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
        .sensoryFeedback(.selection, trigger: duration)
    }
}
