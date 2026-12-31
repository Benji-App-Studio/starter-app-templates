import SwiftData
import SwiftUI

/// Body weight: the trend against the target, then every weigh-in, newest first. Swipe one to delete.
struct BodyWeightView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \BodyWeightEntry.date) private var entries: [BodyWeightEntry]
    @State private var showsLog = false
    @State private var pendingDelete: BodyWeightEntry?
    @State private var confirmsDelete = false
    @State private var saves = 0

    var body: some View {
        let profile = model.profile
        let newestFirst = Array(entries.reversed())
        List {
            Section {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    summary(profile: profile)
                    if entries.count >= 2 {
                        BodyWeightChart(entries: entries, targetKg: profile.targetKg, units: model.units)
                    }
                    PrimaryButton(title: "Log weight", systemImage: "plus") { showsLog = true }
                }
                .padding(Theme.Spacing.md)
                .cardBackground(radius: Theme.Radius.hero)
                .plainListRow()
            }
            Section {
                if newestFirst.isEmpty {
                    EmptyState(
                        mark: .plates,
                        title: "No weigh-ins yet",
                        message: "Log your weight now and then. Ranks and calorie targets follow the newest one."
                    )
                    .padding(Theme.Spacing.md)
                    .cardBackground()
                    .plainListRow()
                } else {
                    ForEach(Array(newestFirst.enumerated()), id: \.element.persistentModelID) { offset, entry in
                        WeighInRow(entry: entry, previousKg: offset + 1 < newestFirst.count ? newestFirst[offset + 1].kg : nil,
                                   units: model.units)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button { pendingDelete = entry; confirmsDelete = true } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .tint(Theme.danger)
                            }
                            .plainListRow()
                    }
                }
            } header: {
                Text("Weigh-ins")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                    .plainListRow()
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .animation(Motion.step, value: entries.count)
        .navigationTitle("Body weight")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsLog) {
            WeighInSheet(startKg: Bodyweight.current(entries, profile: profile), latestDate: entries.last?.date) { saves += 1 }
        }
        .confirmationDialog("Delete this weigh-in?", isPresented: $confirmsDelete, titleVisibility: .visible, presenting: pendingDelete) { entry in
            Button("Delete", role: .destructive) { delete(entry) }
            Button("Cancel", role: .cancel) { pendingDelete = nil }
        } message: { entry in
            Text("\(Formats.weight(entry.kg, model.units)) on \(Formats.shortDate(entry.date)). This cannot be undone.")
        }
        .sensoryFeedback(.success, trigger: saves)
        .sensoryFeedback(.warning, trigger: confirmsDelete) { _, new in new }
    }

    private func summary(profile: Profile) -> some View {
        let current = Bodyweight.current(entries, profile: profile)
        let toGo = profile.targetKg - current
        return HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
                Text("Now")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text(Formats.weight(current, model.units))
                    .font(Theme.Typeface.numeralMedium)
                    .foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
            }
            Spacer()
            VStack(alignment: .trailing, spacing: Theme.Spacing.hair) {
                Text("Target \(Formats.weight(profile.targetKg, model.units))")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                Text(abs(toGo) < 0.25 ? "Right on it" : "\(Formats.weightGap(current, profile.targetKg, model.units)) to \(toGo > 0 ? "gain" : "lose")")
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.gold)
                    .contentTransition(.numericText())
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func delete(_ entry: BodyWeightEntry) {
        pendingDelete = nil
        context.delete(entry)
        try? context.save()
        let remaining = entries.filter { $0.persistentModelID != entry.persistentModelID }
        if let newest = remaining.last {
            model.setAnswer(String(newest.kg), for: ProfileKey.weightKg)
        }
    }
}
