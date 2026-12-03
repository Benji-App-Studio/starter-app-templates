import Charts
import SwiftData
import SwiftUI

/// Mood history: a Week or Month line, a donut of how often each mood came up, and every record.
/// The chart and donut are Pro; records are free.
struct MoodsView: View {
    /// Shown as a sheet from Home, it needs its own close button.
    var closable = false

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @State private var range: MoodChartRange = .week
    @State private var logging = false
    @State private var showsPaywall = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 to 1 as the mood line draws in from the left.
    @State private var drawn = 0.0

    private var recent: [MoodEntry] {
        moods.filter { DayMath.daysBetween($0.date, .now) < range.days }
    }

    /// The line shows one point a day, the latest mood logged that day, oldest first.
    private var daily: [MoodEntry] {
        var seen = Set<String>()
        return recent.filter { seen.insert(DayMath.dayKey($0.date)).inserted }.reversed()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.md) {
                if moods.isEmpty {
                    ContentUnavailableView("No moods yet", image: "dot-think", description: Text("Tap the smiley to log how you feel."))
                        .padding(.top, Theme.Spacing.section)
                } else {
                    chartCard
                    donutCard
                    records
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.moodButton + Theme.Spacing.xxl)
        }
        .scrollIndicators(.hidden)
        .background(Theme.background)
        .animation(Motion.unlessReduced(Motion.step, reduceMotion), value: moods.count)
        .fillIn(.moods, progress: $drawn)
        .onChange(of: range) {
            guard !reduceMotion else { return }
            drawn = 0
            withAnimation(Motion.fill) { drawn = 1 }
        }
        .sensoryFeedback(.selection, trigger: range)
        .navigationTitle("Moods")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarVisibility(.visible, for: .navigationBar)
        .overlay(alignment: .bottomTrailing) {
            CircleIconButton(symbol: "plus", label: "Log mood", filled: true, size: Theme.Size.moodButton - Theme.Spacing.xs) { logging = true }
                .padding(Theme.Spacing.gutter)
        }
        .sheet(isPresented: $logging) { MoodPickerSheet() }
        .localPaywall(isPresented: $showsPaywall)
        .toolbar {
            if closable {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
        }
    }

    private var chartCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Picker("Range", selection: $range) {
                ForEach(MoodChartRange.allCases) { Text($0.title).tag($0) }
            }
            .pickerStyle(.segmented)
            Chart(daily) { entry in
                LineMark(x: .value("Day", entry.date, unit: .day), y: .value("Mood", entry.mood.score))
                    .interpolationMethod(.monotone)
                    .foregroundStyle(Theme.accent)
                    .accessibilityHidden(true)
                PointMark(x: .value("Day", entry.date, unit: .day), y: .value("Mood", entry.mood.score))
                    .foregroundStyle(entry.mood.color)
                    .accessibilityLabel(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .accessibilityValue(entry.mood.title)
            }
            .chartYScale(domain: 0...1)
            .chartYAxis {
                AxisMarks(values: [0, 0.5, 1]) { value in
                    AxisGridLine()
                    AxisValueLabel { Text(value.as(Double.self).map { $0 >= 1 ? "Great" : ($0 > 0 ? "Calm" : "Angry") } ?? "") }
                }
            }
            .frame(height: Theme.Size.chartHeight)
            // The line draws in left to right once, and again when the range changes.
            .mask(alignment: .leading) {
                GeometryReader { proxy in
                    Rectangle().frame(width: proxy.size.width * (model.entitled ? drawn : 1))
                }
            }
            .blur(radius: model.entitled ? 0 : 6)
            // VoiceOver reads nothing under the lock either.
            .accessibilityHidden(!model.entitled)
            .overlay { if !model.entitled { unlock } }
        }
        .card()
    }

    private var donutCard: some View {
        let counts = Mood.allCases.map { mood in (mood, recent.filter { $0.mood == mood }.count) }.filter { $0.1 > 0 }
        return HStack(spacing: Theme.Spacing.lg) {
            Chart(counts, id: \.0) { item in
                SectorMark(angle: .value("Count", item.1), innerRadius: .ratio(0.6), angularInset: 2)
                    .foregroundStyle(item.0.color)
                    .accessibilityLabel(item.0.title)
                    .accessibilityValue("\(item.1)")
            }
            .frame(width: Theme.Size.donut, height: Theme.Size.donut)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                ForEach(counts, id: \.0) { item in
                    HStack(spacing: Theme.Spacing.xs) {
                        Image(item.0.asset).resizable().frame(width: Theme.Spacing.lg, height: Theme.Spacing.lg)
                        Text(item.0.title).font(Theme.Typeface.caption).foregroundStyle(Theme.ink)
                        Spacer()
                        Text("\(item.1)").font(Theme.Typeface.captionStrong).monospacedDigit().foregroundStyle(Theme.secondary)
                    }
                }
            }
        }
        .blur(radius: model.entitled ? 0 : 6)
        .accessibilityHidden(!model.entitled)
        .overlay { if !model.entitled { unlock } }
        .card()
    }

    private var unlock: some View {
        Button { showsPaywall = true } label: {
            Label("Unlock with Pro", systemImage: "lock.fill")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.tapTarget)
                .background(Theme.accent, in: .capsule)
        }
        .buttonStyle(PressStyle())
    }

    private var records: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Mood Records").font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
            ForEach(moods) { entry in
                HStack(spacing: Theme.Spacing.sm) {
                    Image(entry.mood.asset).resizable().scaledToFit()
                        .frame(width: Theme.Size.moodFace, height: Theme.Size.moodFace)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(entry.mood.title).font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.ink)
                        Text(entry.date.formatted(date: .abbreviated, time: .shortened))
                            .font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                    Spacer(minLength: 0)
                    let tags = entry.feelings + entry.impacts
                    if let tag = tags.first {
                        // The first reason, and how many more were picked.
                        Text(tags.count > 1 ? "\(tag) +\(tags.count - 1)" : tag)
                            .font(Theme.Typeface.micro)
                            .foregroundStyle(Theme.accent)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(Theme.accentTint, in: .capsule)
                    }
                }
                .card(padding: Theme.Spacing.sm)
                .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                .contextMenu {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        context.delete(entry)
                        try? context.save()
                    }
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}
