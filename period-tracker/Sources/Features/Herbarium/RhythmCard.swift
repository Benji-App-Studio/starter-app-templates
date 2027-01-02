import SwiftUI

/// The averages, and each of the last cycles as a stem: as high as it was long, red where the bleeding was.
struct RhythmCard: View {
    let book: CycleBook
    @Environment(\.dynamicTypeSize) private var textSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isUp = false

    private var cycles: [CycleBook.Cycle] { Array(book.finished.suffix(6)) }

    var body: some View {
        Card(spacing: Theme.Spacing.md) {
            let layout = textSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.sm)) : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))
            layout {
                fact(book.averageCycle, "Cycle")
                fact(book.averagePeriod, "Period")
            }
            if cycles.count > 1 { stems }
            Text(CycleWords.rhythm(book)).font(Theme.Typeface.note).foregroundStyle(Theme.secondary)
        }
    }

    private func fact(_ days: Int, _ name: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(days.days).font(Theme.Typeface.number).foregroundStyle(Theme.ink)
            Text(book.recentLengths.isEmpty ? "\(name), as you said" : "\(name), on average").font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var stems: some View {
        let high = CGFloat(max(35, cycles.compactMap(\.length).max() ?? 35))
        return HStack(alignment: .bottom, spacing: 0) {
            ForEach(Array(cycles.enumerated()), id: \.element.id) { index, cycle in
                let length = CGFloat(cycle.length ?? 0), tall = 92 * length / high
                VStack(spacing: 5) {
                    Text("\(cycle.length ?? 0)").font(Theme.Typeface.mark).foregroundStyle(Theme.ink)
                    ZStack(alignment: .bottom) {
                        Capsule().fill(Theme.leaf.opacity(0.55)).frame(width: 9, height: tall)
                        Capsule().fill(Theme.rose).frame(width: 9, height: max(9, tall * CGFloat(cycle.periodLength) / max(1, length)))
                    }
                    .scaleEffect(y: isUp || reduceMotion ? 1 : 0.02, anchor: .bottom)
                    .animation(.spring(duration: 0.7, bounce: 0.15).delay(Double(index) * 0.06), value: isUp)
                    Text(cycle.start.text(.dateTime.month(.abbreviated))).font(Theme.Typeface.mark).foregroundStyle(Theme.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .onAppear { isUp = true }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Your last cycles: \(cycles.compactMap(\.length).map(\.days).joined(separator: ", "))")
    }
}
