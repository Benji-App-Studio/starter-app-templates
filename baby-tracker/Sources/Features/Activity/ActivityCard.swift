import SwiftUI

/// One dashboard card: a tinted band with the serif title and the "+" sitting on its lower edge, then the
/// latest entry with a big statement, and today's entries behind Show More. Growth and Health hold links.
struct ActivityCard: View {
    let card: CardKind
    /// This card's entries for the current profile, newest first.
    let entries: [LogEntry]
    let locked: Bool
    /// The kinds the "+" offers. More than one opens a small chooser under the "+".
    let choices: [LogKind]
    /// Start a new entry: a picked kind, or nil to let the dashboard decide.
    let add: (LogKind?) -> Void
    let open: (LogEntry) -> Void
    let push: (ActivityDestination) -> Void
    /// Switches to History for entries older than the ones listed; nil hides that row.
    var openHistory: (() -> Void)?
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var expanded = false
    @State private var choosing = false
    @State private var picked: LogKind?

    private var running: LogEntry? { entries.first { $0.isRunning } }
    private var logged: [LogEntry] { entries.filter { !$0.isRunning && $0.kind != .milestone } }
    private var latest: LogEntry? { logged.first }
    /// Every entry from today, the latest included, the way the reference lists them under Show More.
    private var today: [LogEntry] { logged.filter { Calendar.current.isDateInToday($0.start) } }
    private var hasOlder: Bool { logged.count > today.count }

    var body: some View {
        VStack(spacing: 0) {
            header
                .zIndex(1)
            if card.isLinkCard {
                links
            } else {
                content
            }
        }
        .cardSurface(radius: Theme.Radius.control)
        .animation(Motion.card, value: running?.id)
        .animation(Motion.step, value: latest?.id)
        .sensoryFeedback(.selection, trigger: expanded)
    }

    // MARK: Header

    private var header: some View {
        Text(card.title)
            .font(Theme.Typeface.cardTitle)
            .foregroundStyle(Theme.ink)
            .lineLimit(2)
            .accessibilityAddTraits(.isHeader)
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, 64)
            .padding(.vertical, Theme.Spacing.xs)
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .background(card.tint)
            .overlay(alignment: .bottomTrailing) {
                action
                    .padding(.trailing, Theme.Spacing.sm)
                    .alignmentGuide(.bottom) { $0[VerticalAlignment.center] }
            }
    }

    @ViewBuilder
    private var action: some View {
        if let running {
            TimerCircle(label: "\(running.kind.title) timer running") { open(running) }
                .transition(.scale.combined(with: .opacity))
        } else {
            PlusCircle(locked: locked, label: "Add \(card.title)") {
                if !locked && choices.count > 1 { choosing = true } else { add(nil) }
            }
            .popover(isPresented: $choosing, attachmentAnchor: .rect(.bounds), arrowEdge: .top) {
                KindChooser(kinds: choices) { kind in
                    picked = kind
                    choosing = false
                }
                // Open the log sheet only once the chooser has gone, so the two presentations never overlap.
                .onDisappear {
                    if let kind = picked {
                        picked = nil
                        add(kind)
                    }
                }
            }
            .transition(.scale.combined(with: .opacity))
        }
    }

    // MARK: Body

    @ViewBuilder
    private var content: some View {
        Group {
            if let running {
                RunningTimerRow(entry: running) { open(running) }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else if let latest {
                Button { open(latest) } label: { LatestSummary(card: card, entry: latest) }
                    .buttonStyle(.plain)
                    .id(latest.id)
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            } else {
                empty
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, card.usesCompactLatest && latest != nil && running == nil ? 26 : 30)
        .padding(.bottom, card.usesCompactLatest && latest != nil && running == nil ? Theme.Spacing.sm : 26)
        if latest != nil {
            footer
        }
    }

    private var empty: some View {
        HStack(spacing: Theme.Spacing.md) {
            ArtIcon(name: card.icon, size: 48)
            Text(card.emptyText)
                .font(Theme.Typeface.rowLabel)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var footer: some View {
        CardRule()
        if card.usesCompactLatest {
            // A first or a journal entry reads on its own; the rest live in History, as "Show All" in the reference.
            if let openHistory {
                CardFooterRow(title: "Show All", symbol: "chevron.right", action: openHistory)
            }
        } else {
            expandable
        }
    }

    @ViewBuilder
    private var expandable: some View {
        CardFooterRow(title: expanded ? "Show Less" : "Show More", symbol: expanded ? "chevron.up" : "chevron.down") {
            withAnimation(Motion.card) { expanded.toggle() }
        }
        .accessibilityValue(expanded ? "Expanded" : "Collapsed")
        if expanded {
            VStack(spacing: 0) {
                let measures = today.map { EntryMeasure.make($0, unit: model.volumeUnit) }
                ForEach(Array(today.enumerated()), id: \.element.id) { index, entry in
                    CardRule()
                    let measure = measures[index]
                    CardEntryRow(entry: entry, tint: entry.kind.barColor,
                                 fraction: measure.map { fraction($0, among: measures) },
                                 measure: measure?.label) { open(entry) }
                }
                if let openHistory, hasOlder {
                    CardRule()
                    CardFooterRow(title: olderTitle, symbol: "chevron.right", action: openHistory)
                }
            }
            .transition(Motion.rowTransition(reduceMotion: reduceMotion))
        }
    }

    private var olderTitle: String {
        guard let earliest = today.last else { return "Earlier entries" }
        return "Entries before \(Format.time(earliest.start))"
    }

    private func fraction(_ measure: EntryMeasure, among all: [EntryMeasure?]) -> Double {
        let top = all.compactMap { $0 }.filter { $0.scale == measure.scale }.map(\.amount).max() ?? 0
        return top > 0 ? measure.amount / top : 0
    }

    // MARK: Growth and Health

    private var links: some View {
        VStack(spacing: 0) {
            switch card {
            case .growth:
                if model.isOn(.growth) {
                    ForEach(Array(GrowthMetric.allCases.enumerated()), id: \.element) { index, metric in
                        if index > 0 { CardRule() }
                        let last = entries.first { metric.value($0) != nil }
                        LinkRow(icon: metric.icon, title: metric.title,
                                detail: last.map { Format.day($0.start) },
                                value: last.flatMap(metric.value).map(metric.format)) { push(.growth(metric)) }
                    }
                }
                if model.isOn(.milestones) {
                    if model.isOn(.growth) { CardRule() }
                    let reached = entries.filter { $0.kind == .milestone }
                    LinkRow(icon: "icon-milestones", title: "Milestones",
                            detail: reached.first.map { Format.day($0.start) },
                            value: reached.isEmpty ? nil : "\(reached.count) reached") { push(.milestones) }
                }
            default:
                if model.isOn(.medical) {
                    healthRow(.medical, icon: "icon-medical", title: "Medical")
                }
                if model.isOn(.vaccines) {
                    if model.isOn(.medical) { CardRule() }
                    healthRow(.vaccine, icon: "icon-vaccine", title: "Vaccine")
                }
            }
        }
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.xxs)
    }

    private func healthRow(_ kind: LogKind, icon: String, title: String) -> some View {
        let list = entries.filter { $0.kind == kind }
        return LinkRow(icon: icon, title: title,
                       detail: list.first.map { Format.dayTime($0.start) },
                       value: list.isEmpty ? nil : "\(list.count) logged") { push(.health(kind)) }
    }
}
