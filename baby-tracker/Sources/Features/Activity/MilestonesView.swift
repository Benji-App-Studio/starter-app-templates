import SwiftData
import SwiftUI

/// CDC milestones grouped by age, opened like an accordion. Check one off to save the day it happened.
struct MilestonesView: View {
    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query private var entries: [LogEntry]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var open: Int?
    @State private var route: LogRoute?
    @State private var showsPlans = false
    @State private var checked = 0

    init(profile: Profile) {
        self.profile = profile
        let id = profile.id
        let raw = LogKind.milestone.rawValue
        _entries = Query(filter: #Predicate<LogEntry> { $0.profileID == id && $0.kindRaw == raw })
    }

    private var birthDate: Date? {
        if case .baby(let baby) = profile { return baby.birthDate }
        return nil
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(MilestonesConfig.ages, id: \.self) { age in
                    ageSection(age)
                }
                Text(MilestonesConfig.source + " Every child develops at their own pace; talk to your pediatrician if you have concerns.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, Theme.Spacing.sm)
            }
            .padding(Theme.Spacing.gutter)
        }
        .background(Theme.background)
        .navigationTitle("Milestones")
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
        .sheet(isPresented: $showsPlans) { PlansView() }
        .sensoryFeedback(.success, trigger: checked)
        .onAppear { if open == nil { open = currentAge } }
    }

    /// The age group the baby is in or coming up to.
    private var currentAge: Int {
        guard let birthDate else { return MilestonesConfig.ages[0] }
        let months = Calendar.current.dateComponents([.month], from: birthDate, to: .now).month ?? 0
        return MilestonesConfig.ages.first { $0 >= months } ?? MilestonesConfig.ages.last ?? 2
    }

    private func ageSection(_ age: Int) -> some View {
        let items = MilestonesConfig.items(months: age)
        let done = items.filter { item in entries.contains { $0.title == item.id } }.count
        return VStack(spacing: 0) {
            Button {
                withAnimation(Motion.card) { open = open == age ? nil : age }
            } label: {
                HStack {
                    Text(MilestonesConfig.ageTitle(age))
                        .font(Theme.Typeface.cardTitle)
                    Spacer()
                    Text("\(done)/\(items.count)")
                        .font(Theme.Typeface.callout.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                        .contentTransition(.numericText())
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.bold))
                        .rotationEffect(.degrees(open == age ? 180 : 0))
                }
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: 56)
                .background(Theme.Tint.growth)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)

            if open == age {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(MilestoneArea.allCases, id: \.self) { area in
                        let areaItems = items.filter { $0.area == area }
                        if !areaItems.isEmpty {
                            Text(area.title)
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.secondary)
                                .padding(.top, Theme.Spacing.md)
                                .padding(.horizontal, Theme.Spacing.md)
                            ForEach(areaItems) { item in
                                MilestoneRow(item: item, entry: entries.first { $0.title == item.id }, birthDate: birthDate,
                                             toggle: { toggle(item) }, open: { entry in route = .edit(entry) })
                            }
                        }
                    }
                }
                .padding(.bottom, Theme.Spacing.sm)
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .cardSurface()
    }

    private func toggle(_ item: Milestone) {
        guard model.canLog else {
            showsPlans = true
            return
        }
        if let existing = entries.first(where: { $0.title == item.id }) {
            context.delete(existing)
        } else {
            let entry = LogEntry(kind: .milestone, profileID: profile.id)
            entry.title = item.id
            context.insert(entry)
            checked += 1
        }
        try? context.save()
    }
}
