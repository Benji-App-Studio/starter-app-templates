import SwiftData
import SwiftUI

/// A program: what it is, "N out of M days completed", the day circles, the next classes, and your
/// progress photos. Join opens the join sheet; locked programs open the paywall.
struct ProgramDetailView: View {
    let program: StretchProgram
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var sessions: [ClassSession]
    @State private var joining = false
    @State private var showsPaywall = false
    @State private var confirmsLeave = false

    private var completed: Set<Int> { StretchStats(sessions: sessions).completedDays(of: program.id) }
    private var isActive: Bool { model.activeProgramID == program.id }
    private var isUnlocked: Bool { model.isUnlocked(program) }

    private var nextDays: [ProgramDay] {
        Array(program.days.filter { !completed.contains($0.number) }.prefix(3))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                PoseArt(art: program.art)
                    .frame(height: 220)
                    .overlay(alignment: .topTrailing) { LockBadge(isLocked: !isUnlocked) }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(program.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(program.summary)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                }
                .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("\(completed.count) out of \(program.dayCount) days completed")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    ProgressBar(value: Double(completed.count) / Double(program.dayCount))
                    DayGrid(program: program, completed: completed, isOpen: isUnlocked)
                }
                .card()

                if !nextDays.isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: completed.isEmpty ? "First classes" : "Next classes")
                        ForEach(nextDays, id: \.number) { day in
                            if let item = day.stretchClass {
                                NavigationLink(value: DayRoute(programID: program.id, day: day.number)) {
                                    if typeSize.isAccessibilitySize {
                                        // Stacked so the day, title and length never break mid-word.
                                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                            Text("Day \(day.number) · \(item.minutes(at: model.level)) min")
                                                .font(Theme.Typeface.caption)
                                                .foregroundStyle(Theme.accent)
                                            Text(item.title)
                                                .font(Theme.Typeface.headline)
                                                .foregroundStyle(Theme.ink)
                                        }
                                        .multilineTextAlignment(.leading)
                                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
                                        .contentShape(.rect)
                                    } else {
                                        HStack(spacing: Theme.Spacing.sm) {
                                            Text("Day \(day.number)")
                                                .font(Theme.Typeface.badge)
                                                .foregroundStyle(Theme.accent)
                                                .frame(width: 52, alignment: .leading)
                                            Text(item.title)
                                                .font(Theme.Typeface.headline)
                                                .foregroundStyle(Theme.ink)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                            Text("\(item.minutes(at: model.level)) min")
                                                .font(Theme.Typeface.caption)
                                                .foregroundStyle(Theme.secondary)
                                            Image(systemName: "chevron.right")
                                                .font(.footnote.weight(.bold))
                                                .foregroundStyle(Theme.muted)
                                        }
                                        .frame(minHeight: Theme.Size.tapTarget)
                                        .contentShape(.rect)
                                    }
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                    .card()
                }

                ProgressPhotosSection()

                if isActive {
                    Button(role: .destructive) { confirmsLeave = true } label: {
                        Text("Leave this program")
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .font(Theme.Typeface.callout.weight(.semibold))
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.lg)
        }
        .background(Theme.background)
        .navigationTitle(program.title)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Group {
                if !isUnlocked {
                    PrimaryButton(title: "Unlock with \(AppConfig.name) Pro") { showsPaywall = true }
                } else if !isActive {
                    PrimaryButton(title: "Join program") { joining = true }
                } else if let next = nextDays.first {
                    NavigationLink(value: DayRoute(programID: program.id, day: next.number)) {
                        Text("Continue with day \(next.number)")
                            .font(.headline)
                            .foregroundStyle(Theme.onAccent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                            .background(Theme.accent, in: .rect(cornerRadius: Theme.Radius.control))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            .background(Theme.background)
        }
        .sheet(isPresented: $joining) {
            JoinProgramSheet(program: program) {}
        }
        .sheet(isPresented: $showsPaywall) {
            PaywallView { showsPaywall = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { showsPaywall = false }
        }
        .confirmationDialog("Leave \(program.title)?", isPresented: $confirmsLeave, titleVisibility: .visible) {
            Button("Leave program", role: .destructive) {
                model.activeProgramID = nil
                Task { await Reminders.applyDaily(isOn: model.reminderOn, minutes: model.reminderMinutes, programTitle: nil) }
            }
        } message: {
            Text("Days you finished stay counted. You can join again any time.")
        }
    }
}
