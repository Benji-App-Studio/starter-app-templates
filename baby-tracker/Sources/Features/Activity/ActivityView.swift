import SwiftData
import SwiftUI

/// The dashboard: the trial strip pinned on top, the profile header, one card per tracked activity,
/// and Edit Activities.
struct ActivityView: View {
    /// Switches the app to History, for entries older than a card lists.
    var openHistory: (() -> Void)?
    @Environment(AppModel.self) private var model
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \LogEntry.start, order: .reverse) private var entries: [LogEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var route: LogRoute?
    @State private var editsActivities = false
    @State private var showsSummary = false
    @State private var showsPlans = false
    @State private var addsChild = false
    @State private var path: [ActivityDestination] = []

    private var profile: Profile {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum)
    }

    private var cards: [CardKind] { model.visibleCards(parent: profile.isParent) }

    private var profileName: String {
        switch profile {
        case .baby(let baby): baby.name
        case .parent: model.parentName
        }
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    if hasNoProfile {
                        noProfile
                    } else {
                        dashboard
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.card, value: cards)
                .animation(Motion.step, value: profile.id)
            }
            .background(Theme.background)
            // The trial strip stays pinned while cards scroll, and the oat (or apricot) fill runs up behind
            // the status bar so nothing scrolls visibly under the Dynamic Island.
            .safeAreaInset(edge: .top, spacing: 0) { topBar }
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: ActivityDestination.self) { destination in
                switch destination {
                case .growth(let metric): GrowthChartView(metric: metric, profileID: profile.id)
                case .milestones: MilestonesView(profile: profile)
                case .health(let kind): HealthListView(kind: kind, profileID: profile.id)
                case .trial: TrialDetailsView()
                case .reminders: RemindersView()
                }
            }
        }
        .sheet(item: $route) { route in
            LogSheet(draft: route.draft)
        }
        .sheet(isPresented: $editsActivities) {
            EditActivitiesSheet(parent: profile.isParent, profileName: profileName)
        }
        .sheet(isPresented: $showsSummary) { SummarySheet(profileID: profile.id) }
        .sheet(isPresented: $showsPlans) { PlansView() }
        .sheet(isPresented: $addsChild) { ChildEditor(baby: nil) }
        .sensoryFeedback(.selection, trigger: profile.id)
    }

    private var topBar: some View {
        VStack(spacing: 0) {
            TrialBanner { path.append(.trial) }
            Theme.background.frame(height: 1)
        }
        .frame(maxWidth: .infinity)
        .background(showsTrialStrip ? Theme.apricotSoft : Theme.background, ignoresSafeAreaEdges: .top)
        .animation(Motion.card, value: model.trialStartedAt)
        .animation(Motion.card, value: model.entitled)
    }

    /// Matches TrialBanner's own rule, so the fill behind the status bar is the strip's apricot when it shows.
    private var showsTrialStrip: Bool { !model.entitled && model.trialStartedAt != nil }

    /// Every child was removed and postpartum tracking is off, so there is nobody to log for.
    private var hasNoProfile: Bool { babies.isEmpty && !model.tracksPostpartum }

    private var noProfile: some View {
        VStack(spacing: Theme.Spacing.lg) {
            EmptyNote(icon: "art-mark", title: "Who are we tracking?",
                      message: "Add a child to start logging feeds, sleep and diapers again.")
            PrimaryButton(title: "Add Child") { addsChild = true }
        }
        .padding(.top, Theme.Spacing.section)
        .transition(.opacity)
    }

    @ViewBuilder
    private var dashboard: some View {
        ProfileHeader(profile: profile, babies: babies, addChild: { addsChild = true },
                      summary: { showsSummary = true },
                      reminders: { path.append(.reminders) }, editActivities: { editsActivities = true })
        ForEach(cards) { card in
            ActivityCard(
                card: card,
                entries: entries(for: card),
                locked: model.isReadOnly,
                choices: choices(for: card),
                add: { add(card, kind: $0) },
                open: { route = .edit($0) },
                push: { path.append($0) },
                openHistory: openHistory
            )
            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
        }
        if cards.isEmpty {
            EmptyNote(icon: "art-mark", title: "Nothing to track yet",
                      message: "Turn on the activities you want to track and they'll appear here.")
        }
        Button {
            editsActivities = true
        } label: {
            Text("Edit Activities")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.minTap)
                .background(Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.ink.opacity(0.75), lineWidth: 1) }
        }
        .buttonStyle(PressStyle())
        .padding(.top, Theme.Spacing.xs)
    }

    /// The kinds a card's "+" can start. Growth's "+" adds a measurement; Milestones has its own screen.
    private func choices(for card: CardKind) -> [LogKind] {
        card.activities.filter { model.isOn($0) && $0 != .milestones }.map(\.kind)
    }

    private func entries(for card: CardKind) -> [LogEntry] {
        let kinds = card.activities.filter { model.isOn($0) }.map(\.kind)
        let id = profile.id
        return entries.filter { $0.profileID == id && kinds.contains($0.kind) }
    }

    private func add(_ card: CardKind, kind: LogKind?) {
        guard model.canLog else {
            showsPlans = true
            return
        }
        if let kind {
            route = .new(kind, profile.id)
        } else if let only = choices(for: card).first {
            route = .new(only, profile.id)
        } else if card == .growth {
            path.append(.milestones)
        }
    }
}
