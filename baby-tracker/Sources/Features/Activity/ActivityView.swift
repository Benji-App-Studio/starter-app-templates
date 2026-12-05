import SwiftData
import SwiftUI

/// The dashboard: trial banner, profile switcher, one card per tracked activity, and Edit Activities.
struct ActivityView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Baby.createdAt) private var babies: [Baby]
    @Query(sort: \LogEntry.start, order: .reverse) private var entries: [LogEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var route: LogRoute?
    @State private var choosing: CardKind?
    @State private var editsActivities = false
    @State private var showsPlans = false
    @State private var addsChild = false
    @State private var path: [ActivityDestination] = []

    private var profile: Profile {
        Profile.resolve(model.selectedProfile, babies: babies, tracksPostpartum: model.tracksPostpartum)
    }

    private var cards: [CardKind] { model.visibleCards(parent: profile.isParent) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    TrialBanner { path.append(.trial) }
                        .animation(Motion.card, value: model.trialStartedAt)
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
            EditActivitiesSheet(parent: profile.isParent)
        }
        .sheet(isPresented: $showsPlans) { PlansView() }
        .sheet(isPresented: $addsChild) { ChildEditor(baby: nil) }
        .confirmationDialog(choosing?.title ?? "", isPresented: choosingBinding, titleVisibility: .visible) {
            ForEach(chooserKinds) { kind in
                Button(kind.title) { route = .new(kind, profile.id) }
            }
            Button("Cancel", role: .cancel) {}
        }
        .sensoryFeedback(.selection, trigger: profile.id)
    }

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
                      reminders: { path.append(.reminders) }, editActivities: { editsActivities = true })
        ForEach(cards) { card in
            ActivityCard(
                card: card,
                entries: entries(for: card),
                locked: model.isReadOnly,
                add: { add(card) },
                open: { route = .edit($0) },
                push: { path.append($0) }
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
            Label("Edit Activities", systemImage: "slider.horizontal.3")
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.minTap)
                .background(Theme.surface, in: .capsule)
                .overlay { Capsule().strokeBorder(Theme.hairline) }
        }
        .buttonStyle(PressStyle())
        .padding(.top, Theme.Spacing.xs)
    }

    private var choosingBinding: Binding<Bool> {
        $choosing.isPresent
    }

    private var chooserKinds: [LogKind] {
        guard let choosing else { return [] }
        return choosing.activities.filter { model.isOn($0) && $0 != .milestones }.map(\.kind)
    }

    private func entries(for card: CardKind) -> [LogEntry] {
        let kinds = card.activities.filter { model.isOn($0) }.map(\.kind)
        let id = profile.id
        return entries.filter { $0.profileID == id && kinds.contains($0.kind) }
    }

    private func add(_ card: CardKind) {
        guard model.canLog else {
            showsPlans = true
            return
        }
        let kinds = card.activities.filter { model.isOn($0) && $0 != .milestones }.map(\.kind)
        if kinds.count > 1 {
            choosing = card
        } else if let kind = kinds.first {
            route = .new(kind, profile.id)
        } else if card == .growth {
            path.append(.milestones)
        }
    }
}
