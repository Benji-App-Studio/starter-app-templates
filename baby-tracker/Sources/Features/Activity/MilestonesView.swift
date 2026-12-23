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
            VStack(spacing: 0) {
                ForEach(MilestonesConfig.ages, id: \.self) { age in
                    ageSection(age)
                }
                Text(MilestonesConfig.source + " Every child develops at their own pace; talk to your pediatrician if you have concerns.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.top, Theme.Spacing.lg)
            }
            .padding(.bottom, Theme.Spacing.section)
        }
        .background(Theme.background)
        .navigationTitle("Milestones")
        .navigationSubtitle(babyName)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $route) { LogSheet(draft: $0.draft) }
        .sheet(isPresented: $showsPlans) { PlansView() }
        .sensoryFeedback(.success, trigger: checked)
        .onAppear { if open == nil { open = currentAge } }
    }

    private var babyName: String {
        if case .baby(let baby) = profile { return baby.name }
        return ""
    }

    /// The age group the baby is in or coming up to.
    private var currentAge: Int {
        guard let birthDate else { return MilestonesConfig.ages[0] }
        let months = Calendar.current.dateComponents([.month], from: birthDate, to: .now).month ?? 0
        return MilestonesConfig.ages.first { $0 >= months } ?? MilestonesConfig.ages.last ?? 2
    }

    /// An age row ("9 months", the count reached, a chevron) and, when open, its milestones in CDC order.
    private func ageSection(_ age: Int) -> some View {
        let items = MilestonesConfig.items(months: age)
        let done = items.filter { item in entries.contains { $0.title == item.id } }.count
        return VStack(spacing: 0) {
            Button {
                withAnimation(Motion.card) { open = open == age ? nil : age }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(MilestonesConfig.ageTitle(age))
                        .font(Theme.Typeface.headline.weight(.regular))
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    if done > 0 {
                        Text("\(done) of \(items.count)")
                            .font(Theme.Typeface.callout.monospacedDigit())
                            .foregroundStyle(Theme.secondary)
                            .contentTransition(.numericText())
                    }
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .rotationEffect(.degrees(open == age ? 180 : 0))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .frame(minHeight: Theme.Size.row)
                .background(Theme.surface)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .overlay(alignment: .bottom) { Rectangle().fill(Theme.hairline).frame(height: 1) }
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue("\(done) of \(items.count) reached, \(open == age ? "expanded" : "collapsed")")

            if open == age {
                VStack(spacing: 0) {
                    ForEach(MilestoneArea.allCases, id: \.self) { area in
                        ForEach(items.filter { $0.area == area }) { item in
                            MilestoneRow(item: item, entry: entries.first { $0.title == item.id }, birthDate: birthDate,
                                         toggle: { toggle(item) }, open: { entry in route = .edit(entry) })
                        }
                    }
                }
                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
            }
        }
        .clipped()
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
