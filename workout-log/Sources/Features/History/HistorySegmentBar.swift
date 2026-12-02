import SwiftUI

/// Workouts or Records: two cells on a steel track with their counts, the chosen one raised onto
/// the table surface. Each cell is a button that VoiceOver reads as selected or not.
struct HistorySegmentBar: View {
    @Binding var segment: HistorySegment
    let workoutCount: Int
    let recordCount: Int

    var body: some View {
        HStack(spacing: Theme.Spacing.xxs) {
            ForEach(HistorySegment.allCases) { item in
                let isSelected = item == segment
                Button { segment = item } label: {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(item.rawValue)
                            .font(Theme.Typeface.button)
                            .foregroundStyle(isSelected ? Theme.ink : Theme.muted)
                        Text(count(item), format: .number)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(isSelected ? Theme.accent : Theme.muted)
                            .monospacedDigit()
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(Theme.Fit.label)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    .background(isSelected ? Theme.surface : .clear, in: .rect(cornerRadius: Theme.Radius.small))
                    .overlay {
                        if isSelected {
                            RoundedRectangle(cornerRadius: Theme.Radius.small)
                                .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(item.rawValue)
                .accessibilityValue("\(count(item))")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(Theme.Spacing.xxs)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.table))
        .animation(Motion.quick, value: segment)
    }

    private func count(_ item: HistorySegment) -> Int {
        item == .workouts ? workoutCount : recordCount
    }
}
