import SwiftUI

/// One dashboard card: tinted header with "+", a running timer if there is one, the latest entry,
/// and today's other entries behind Show More. Growth and Health add rows that open their own screens.
struct ActivityCard: View {
    let card: CardKind
    /// This card's entries for the current profile, newest first.
    let entries: [LogEntry]
    let locked: Bool
    let add: () -> Void
    let open: (LogEntry) -> Void
    let push: (ActivityDestination) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false

    private var running: LogEntry? { entries.first { $0.isRunning } }
    private var latest: LogEntry? { entries.first { !$0.isRunning && $0.kind != .milestone } }
    private var earlierToday: [LogEntry] {
        entries.filter { Calendar.current.isDateInToday($0.start) && $0.id != latest?.id && !$0.isRunning && $0.kind != .milestone }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                if let running {
                    RunningTimerRow(entry: running) { open(running) }
                        .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                }
                if let latest {
                    Button { open(latest) } label: { LatestSummary(card: card, entry: latest) }
                        .buttonStyle(.plain)
                        .id(latest.id)
                        .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                } else if running == nil {
                    Text(card.emptyText)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, Theme.Spacing.xxs)
                }
                if expanded {
                    VStack(spacing: 0) {
                        ForEach(earlierToday) { entry in
                            CardEntryRow(entry: entry) { open(entry) }
                        }
                    }
                    .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                }
                if !earlierToday.isEmpty {
                    Button {
                        withAnimation(Motion.card) { expanded.toggle() }
                    } label: {
                        Text(expanded ? "Show Less" : "Show More (\(earlierToday.count) today)")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                            .frame(minHeight: Theme.Size.minTap)
                    }
                }
                extraRows
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
        }
        .cardSurface()
        .animation(Motion.card, value: running?.id)
        .animation(Motion.step, value: latest?.id)
        .sensoryFeedback(.selection, trigger: expanded)
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ArtIcon(name: card.icon, size: 38)
            Text(card.title)
                .font(Theme.Typeface.cardTitle)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Spacer()
            PlusCircle(locked: locked, label: "Add \(card.title)", action: add)
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.trailing, Theme.Spacing.xxs)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(card.tint)
    }

    @ViewBuilder
    private var extraRows: some View {
        switch card {
        case .growth:
            VStack(spacing: 0) {
                if model.isOn(.growth) {
                    ForEach(GrowthMetric.allCases) { metric in
                        LinkRow(title: metric.title, value: entries.lazy.compactMap(metric.value).first.map(metric.format)) {
                            push(.growth(metric))
                        }
                    }
                }
                if model.isOn(.milestones) {
                    LinkRow(title: "Milestones", value: milestoneCount) { push(.milestones) }
                }
            }
        case .health:
            VStack(spacing: 0) {
                if model.isOn(.medical) { LinkRow(title: "Medical", value: count(.medical)) { push(.health(.medical)) } }
                if model.isOn(.vaccines) { LinkRow(title: "Vaccine", value: count(.vaccine)) { push(.health(.vaccine)) } }
            }
        default:
            EmptyView()
        }
    }

    private var milestoneCount: String? {
        let done = entries.filter { $0.kind == .milestone }.count
        return done == 0 ? nil : "\(done) reached"
    }

    private func count(_ kind: LogKind) -> String? {
        let total = entries.filter { $0.kind == kind }.count
        return total == 0 ? nil : "\(total) logged"
    }
}
