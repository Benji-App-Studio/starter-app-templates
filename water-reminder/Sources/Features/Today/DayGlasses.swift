import SwiftUI

/// The day's goal as glasses standing on the sill, "About 9 glasses of 250 ml", filling one after another
/// as you drink, so even an empty day shows the whole plan. Rows hold at most eight glasses (they fit
/// 320 pt) and are balanced, so 9 glasses stand as 5 and 4, never 8 and 1. VoiceOver hears the line
/// above them ("About 9 glasses of 250 ml, 3 full"); the glasses themselves are a picture of it.
struct DayGlasses: View {
    let plan: GlassPlan
    let unit: VolumeUnit

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The glasses split into balanced rows, as index ranges.
    private var rows: [Range<Int>] {
        let rowCount = (plan.count + Theme.Size.dayGlassesPerRow - 1) / Theme.Size.dayGlassesPerRow
        let perRow = (plan.count + rowCount - 1) / rowCount
        return stride(from: 0, to: plan.count, by: perRow).map { $0..<min(plan.count, $0 + perRow) }
    }

    private var title: String {
        "About \(plan.count) glasses of \(Volume.amount(Volume.glassMl, in: unit))"
    }

    private var count: String {
        guard plan.totalMl >= plan.goalMl else { return "\(plan.fullCount) full" }
        return plan.overMl >= Volume.overNoticeMl
            ? "All full, \(Volume.amount(plan.overMl, in: unit)) over"
            : "All full"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            SectionHeader(title: title, detail: count, detailIsAccent: plan.totalMl >= plan.goalMl)

            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                ForEach(rows, id: \.lowerBound) { row in
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
                            ForEach(row, id: \.self) { index in
                                StillGlass(level: plan.fill(at: index))
                                    .frame(width: Theme.Size.dayGlass)
                            }
                        }
                        Capsule()
                            .fill(Theme.hairline)
                            .frame(height: Theme.Stroke.sill)
                    }
                }
            }
            // Under Reduce Motion a glass shows its new level at once instead of filling up.
            .animation(reduceMotion ? nil : Motion.pour, value: plan.totalMl)
            .accessibilityHidden(true)
        }
    }
}
