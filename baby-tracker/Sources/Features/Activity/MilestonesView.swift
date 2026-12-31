import SwiftData
import SwiftUI

/// CDC milestones grouped by age, opened like an accordion. Check one off to save the day it happened.
struct MilestonesView: View {
    let profile: Profile
    @Environment(AppModel.self) private var model
    @Environment(Navigator.self) private var navigator
    @Environment(\.modelContext) private var context
    @Query private var entries: [LogEntry]
    @State private var open: Int?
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
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.Spacing.xxs)
                    .padding(.top, Theme.Spacing.sm)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .navigationTitle("Milestones")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.success, trigger: checked)
        .onAppear { if open == nil { open = currentAge } }
    }

    /// The age group the baby is in or coming up to.
    private var currentAge: Int {
        guard let birthDate else { return MilestonesConfig.ages[0] }
        let months = Calendar.current.dateComponents([.month], from: birthDate, to: model.today).month ?? 0
        return MilestonesConfig.ages.first { $0 >= months } ?? MilestonesConfig.ages.last ?? 2
    }

    /// An age with the count reached and, when open, its milestones in CDC order, all on one card.
    private func ageSection(_ age: Int) -> some View {
        let items = MilestonesConfig.items(months: age)
        let done = items.filter { reached($0) != nil }.count
        return FormGroup {
            Button {
                withAnimation(Motion.card) { open = open == age ? nil : age }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    RowStack {
                        Text(MilestonesConfig.ageTitle(age))
                            .font(Theme.Typeface.cardTitle)
                            .foregroundStyle(Theme.ink)
                    } value: {
                        if done > 0 {
                            Text("\(done) of \(items.count)")
                                .font(Theme.Typeface.callout.monospacedDigit())
                                .foregroundStyle(Theme.secondary)
                                .contentTransition(.numericText())
                        }
                    }
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .rotationEffect(.degrees(open == age ? 180 : 0))
                }
                .padding(.horizontal, Theme.Spacing.lg)
                .frame(minHeight: Theme.Size.row)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue("\(done) of \(items.count) reached, \(open == age ? "expanded" : "collapsed")")
            if open == age {
                ForEach(MilestoneArea.allCases, id: \.self) { area in
                    ForEach(items.filter { $0.area == area }) { item in
                        MilestoneRow(item: item, entry: reached(item), birthDate: birthDate,
                                     toggle: { toggle(item) }, open: { entry in navigator.edit(entry) })
                    }
                }
            }
        }
    }

    private func reached(_ item: Milestone) -> LogEntry? { entries.first { $0.milestoneID == item.id } }

    private func toggle(_ item: Milestone) {
        guard model.canLog else {
            navigator.sheet = .plans
            return
        }
        if let existing = reached(item) {
            LogBook.delete(existing, context: context, model: model)
        } else {
            let entry = LogEntry(kind: .milestone, profileID: profile.id)
            entry.title = item.id
            context.insert(entry)
            checked += 1
            try? context.save()
            LogBook.settle(entry, context: context, model: model)
        }
    }
}
