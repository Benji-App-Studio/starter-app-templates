import SwiftData
import SwiftUI

/// The profile's day at a glance, opened from the header: one row per kind with its count and totals,
/// for today or the last 24 hours.
struct SummarySheet: View {
    let profileID: UUID
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \LogEntry.start, order: .reverse) private var entries: [LogEntry]
    @State private var range: SummaryRange = .today

    private var rows: [(kind: LogKind, count: Int, detail: String)] {
        let now = Date.now
        let list = entries.filter { $0.profileID == profileID && range.contains($0.start, now: now) }
        return DayStats.summary(list, unit: model.volumeUnit)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            SegmentedPicker(options: [(SummaryRange.today, SummaryRange.today.title),
                                      (SummaryRange.last24Hours, SummaryRange.last24Hours.title)],
                            selection: $range)
                .padding(.horizontal, Theme.Spacing.md)
                .padding(.vertical, Theme.Spacing.sm)
                .background(Theme.surface)
            CardRule()
            ScrollView {
                LazyVStack(spacing: 0) {
                    if rows.isEmpty {
                        EmptyNote(icon: "icon-summary", title: "Nothing logged yet",
                                  message: range == .today ? "Entries you add today will add up here."
                                                           : "Entries from the last 24 hours will add up here.")
                            .padding(.top, Theme.Spacing.section)
                    }
                    ForEach(rows, id: \.kind) { row in
                        SummaryRow(kind: row.kind, count: row.count, lines: lines(row.detail))
                        CardRule()
                    }
                }
                .animation(Motion.card, value: range)
            }
            .background(Theme.surface)
        }
        .background(Theme.surface)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
    }

    private var header: some View {
        ZStack {
            Text("Summary")
                .font(Theme.Typeface.sheetTitle)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.title3.weight(.light))
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.minTap, height: Theme.Size.minTap)
                        .contentShape(.rect)
                }
                .accessibilityLabel("Close")
                Spacer()
            }
        }
        .padding(.horizontal, Theme.Spacing.xs)
        .padding(.top, Theme.Spacing.md)
        .padding(.bottom, Theme.Spacing.sm)
        .background(Theme.raised)
    }

    /// DayStats joins totals with commas; the sheet shows them one per line, as the reference does.
    private func lines(_ detail: String) -> [String] {
        detail.split(separator: ", ").map(String.init).filter { !$0.isEmpty }
    }
}
