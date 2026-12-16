import SwiftUI

/// One of today's entries inside an expanded card: art, time and title, then a thin bar with its
/// duration or amount, drawn against the largest one in the card.
struct CardEntryRow: View {
    let entry: LogEntry
    let tint: Color
    /// 0...1 share of the largest value in this card, or nil when the entry has nothing to measure.
    let fraction: Double?
    let measure: String?
    let open: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    private var timeText: String {
        if entry.kind.isSleep, let end = entry.end { return "\(Format.time(entry.start))–\(Format.time(end))" }
        return Format.time(entry.start)
    }

    /// A word that adds to the time ("Breast Milk", "Breakfast"); empty when the bar already says it all.
    private var titleText: String {
        switch entry.kind {
        case .breastfeed, .pump, .sleep, .parentSleep: ""
        case .bottle: entry.subtype.flatMap(MilkKind.init)?.title ?? ""
        case .solids, .nutrition: entry.subtype.flatMap(Meal.init)?.title ?? EntrySummary.title(entry)
        default: EntrySummary.title(entry)
        }
    }

    /// Detail for kinds that have no bar (a diaper, a meal's foods).
    private var detailText: String? {
        guard fraction == nil else { return nil }
        let detail = EntrySummary.detail(entry, unit: model.volumeUnit)
        return detail.isEmpty ? nil : detail
    }

    var body: some View {
        Button(action: open) {
            HStack(spacing: Theme.Spacing.sm) {
                ArtIcon(name: entry.kind.icon, size: 30)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(timeText)
                            .font(Theme.Typeface.body.monospacedDigit())
                            .foregroundStyle(Theme.ink)
                        if !titleText.isEmpty {
                            Text(titleText)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(1)
                        }
                    }
                    if let fraction {
                        HStack(spacing: Theme.Spacing.xs) {
                            GeometryReader { proxy in
                                Capsule()
                                    .fill(tint)
                                    .frame(width: max(6, proxy.size.width * (shown ? fraction : 0)), height: 4)
                                    .frame(maxHeight: .infinity, alignment: .center)
                            }
                            .frame(width: 120, height: 8)
                            if let measure {
                                Text(measure)
                                    .font(Theme.Typeface.caption.monospacedDigit())
                                    .foregroundStyle(Theme.ink)
                            }
                        }
                    } else if let detailText {
                        Text(detailText)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: Theme.Spacing.xs)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.secondary)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.row)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the entry")
        .onAppear {
            withAnimation(Motion.respecting(reduceMotion, Motion.fill)) { shown = true }
            if reduceMotion { shown = true }
        }
    }
}
