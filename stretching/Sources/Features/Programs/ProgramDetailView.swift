import SwiftData
import SwiftUI

/// A program, in Noa's room: what it is, its mat as far as you are, its days, and your progress photos.
/// Join opens the join sheet; a locked program opens the paywall.
struct ProgramDetailView: View {
    let program: StretchProgram
    @Environment(AppModel.self) private var model
    @Environment(\.now) private var now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var sessions: [ClassSession]
    @State private var start = ClassStart()
    @State private var joining = false
    @State private var showsPaywall = false
    @State private var confirmsLeave = false
    @State private var unrolled = 0.0

    private var completed: Set<Int> { StretchStats(sessions: sessions).completedDays(of: program.id) }
    private var isActive: Bool { model.activeProgramID == program.id }
    private var isUnlocked: Bool { model.isUnlocked(program) }

    var body: some View {
        let hour = RoomHour(at: now)
        RoomPage(art: program.art, hour: hour, start: start, stage: 0.3) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(program.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(hour.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(program.dayCount) days, about \(program.averageMinutes(at: model.level)) min a day")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(hour.secondary)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        } page: {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                Text(program.summary)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    ProgramMat(program: program, completed: completed, height: 72, unrolled: unrolled)
                    Text(completed.isEmpty ? "Each day you finish gives one stripe its full color." : "\(completed.count) of \(program.dayCount) days done")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                }
                .card()
                DayList(program: program, completed: completed)
                ProgressPhotosSection()
                if isActive {
                    Button("Leave this program", role: .destructive) { confirmsLeave = true }
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                }
            }
        }
        .onAppear {
            withAnimation(Motion.animation(Motion.unroll.delay(0.35), reduceMotion: reduceMotion)) { unrolled = 1 }
        }
        .navigationTitle(program.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(removing: .title)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            Group {
                if !isUnlocked {
                    PrimaryButton(title: "Unlock with \(AppConfig.name) Pro") { showsPaywall = true }
                } else if !isActive {
                    PrimaryButton(title: "Join program") { joining = true }
                } else if let next = program.nextDay(after: completed) {
                    NavigationLink(value: ClassRoute(classID: next.classID, programID: program.id, day: next.number)) {
                        Text(completed.isEmpty ? "Go to day 1" : "Continue with day \(next.number)")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Theme.onAccent)
                            .padding(.horizontal, Theme.Spacing.md)
                            .padding(.vertical, Theme.Spacing.xs)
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
            PaywallView(topic: .program(program)) { showsPaywall = false }
        }
        .onChange(of: model.entitled) { _, entitled in
            if entitled { showsPaywall = false }
        }
        .confirmationDialog("Leave \(program.title)?", isPresented: $confirmsLeave, titleVisibility: .visible) {
            Button("Leave program", role: .destructive) {
                model.activeProgramID = nil
            }
        } message: {
            Text("Days you finished stay counted. You can join again any time.")
        }
    }
}
