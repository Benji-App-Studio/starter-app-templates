import SwiftData
import SwiftUI

/// Profile: who you are and your level, the weight card with its chart and history, then links to
/// the fasting plan, statistics and settings.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query private var fasts: [Fast]
    @Query private var logs: [DayLog]
    @Query private var meals: [MealEntry]
    @State private var showsLog = false
    @State private var showsStats = false
    @State private var pendingDelete: WeightEntry?
    @State private var deletes = 0

    private var achievements: Achievements { Achievements(fasts: fasts, logs: logs, meals: meals, profile: model.profile) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    HStack(spacing: Theme.Spacing.md) {
                        Mascot(pose: .star, size: Theme.Size.plate)
                            .background(Theme.hero, in: .circle)
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text(model.profile.name)
                                .font(Theme.Typeface.display)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                            Text(model.entitled ? "PRO member" : "Free plan")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(model.entitled ? Theme.success : Theme.muted)
                        }
                    }
                    LevelCard(achievements: achievements)
                    WeightCard(weights: weights) { showsLog = true }
                    if !weights.isEmpty {
                        SectionHeader(title: "Weigh-ins")
                        VStack(spacing: 0) {
                            ForEach(weights.reversed().prefix(10)) { entry in
                                weightRow(entry)
                            }
                        }
                        .card(padding: Theme.Spacing.xs)
                    }
                    SectionHeader(title: "More")
                    VStack(spacing: 0) {
                        NavigationLink { FastPlanView() } label: { link("Fasting plan", "timer") }
                        Button { showsStats = true } label: { link("Statistics", "chart.bar.fill") }
                        NavigationLink { SettingsView() } label: { link("Settings", "gearshape.fill") }
                    }
                    .buttonStyle(PressStyle())
                    .card(padding: Theme.Spacing.xs)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .statusBarScrim()
            .sensoryFeedback(.impact(weight: .medium), trigger: deletes)
            .animation(Motion.quick, value: weights.count)
            .sheet(isPresented: $showsLog) { LogWeightSheet() }
            .sheet(isPresented: $showsStats) { StatsSheet() }
            .confirmationDialog("Delete this weigh-in?", isPresented: deleteConfirmation, titleVisibility: .visible, presenting: pendingDelete) { entry in
                Button("Delete", role: .destructive) {
                    context.delete(entry)
                    try? context.save()
                    deletes += 1
                }
            }
        }
    }

    private var deleteConfirmation: Binding<Bool> {
        $pendingDelete.isPresent
    }

    private func weightRow(_ entry: WeightEntry) -> some View {
        let stacked = typeSize.isAccessibilitySize
        let text = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout())
        return HStack {
            text {
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                if !stacked { Spacer() }
                Text(Units.weight(entry.kilograms, metric: model.profile.usesMetric))
                    .font(Theme.Typeface.headline.monospacedDigit())
                    .foregroundStyle(Theme.ink)
            }
            if stacked { Spacer() }
            Button("Delete", systemImage: "trash") { pendingDelete = entry }
                .labelStyle(.iconOnly)
                .foregroundStyle(Theme.muted)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .buttonStyle(PressStyle())
        }
        .padding(.leading, Theme.Spacing.sm)
        .frame(minHeight: Theme.Size.tapTarget)
    }

    private func link(_ title: String, _ symbol: String) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            if !typeSize.isAccessibilitySize {
                Image(systemName: symbol)
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.accentSoft, in: .circle)
            }
            Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            Spacer()
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Theme.muted)
        }
        .padding(Theme.Spacing.xs)
        .frame(minHeight: Theme.Size.tapTarget)
        .contentShape(.rect)
    }
}
