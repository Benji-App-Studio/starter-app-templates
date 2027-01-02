import SwiftData
import SwiftUI

/// Five short pages that string the first line. What is chosen here is on the line afterwards.
struct FirstRunView: View {
    enum Page: Int, CaseIterable {
        case welcome, ends, size, things, alerts
    }

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = Page.welcome
    @State private var goesOn = true
    @State private var travel: CGFloat = 0
    @State private var wake = 7 * 60
    @State private var bed = 23 * 60
    @State private var limit = 6 * 60
    @State private var picks: [TaskDraft] = []
    @State private var asking = false

    var body: some View {
        VStack(spacing: 0) {
            if page != .welcome { top }
            ZStack {
                switch page {
                case .welcome: WelcomePage().transition(pull)
                case .ends: EndsPage(wake: $wake, bed: $bed).transition(pull)
                case .size: SizePage(limit: $limit).transition(pull)
                case .things: ThingsPage(picks: $picks, day: firstDay, today: model.today, wake: wake, bed: bed).transition(pull)
                case .alerts: AlertsPage(sample: picks.first).transition(pull)
                }
            }
            .frame(maxHeight: .infinity)
            .clipped()
            buttons
        }
        .background {
            LinearGradient(colors: [Sky.color(at: 430), Sky.color(at: 640)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
        }
        .sensoryFeedback(.selection, trigger: page)
        .onAppear {
            wake = model.wakeMinute
            bed = model.bedMinute
            limit = model.dayLimit
        }
    }

    private var top: some View {
        HStack(spacing: Theme.Spacing.xs) {
            Button { go(-1) } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Back")
            ProgressLine(done: page.rawValue, of: Page.allCases.count - 1, travel: travel)
        }
        .padding(.leading, Theme.Spacing.xs)
        .padding(.trailing, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
    }

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            switch page {
            case .welcome: PrimaryButton(title: "String my line") { go(1) }
            case .ends, .size: PrimaryButton(title: "Next") { go(1) }
            case .things:
                PrimaryButton(title: picks.isEmpty ? "Nothing yet" : picks.count == 1 ? "Hang 1 thing" : "Hang \(picks.count) things") { go(1) }
            case .alerts:
                PrimaryButton(title: "Yes, remind me", isWorking: asking) { finish(asks: true) }
                Button("No, thank you") { finish(asks: false) }
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target)
                    .contentShape(.rect)
                    .disabled(asking)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.vertical, Theme.Spacing.sm)
    }

    private var pull: AnyTransition {
        reduceMotion ? .opacity : .asymmetric(insertion: .move(edge: goesOn ? .trailing : .leading),
                                              removal: .move(edge: goesOn ? .leading : .trailing))
    }

    private func go(_ step: Int) {
        guard let next = Page(rawValue: page.rawValue + step) else { return }
        goesOn = step > 0
        withAnimation(reduceMotion ? Motion.still : Motion.pull) {
            page = next
            if !reduceMotion { travel += CGFloat(step) * 300 }
        }
    }

    /// In the last two hours of the day the first line is the one of tomorrow.
    private var firstDay: Date {
        PlanDay.minute(of: model.now, on: model.today) > bed - 120 ? PlanDay.adding(1, to: model.today) : model.today
    }

    private func finish(asks: Bool) {
        asking = true
        Task {
            if asks { _ = await Reminders.requestPermission() }
            let day = firstDay
            model.wakeMinute = wake
            model.bedMinute = bed
            model.dayLimit = limit
            model.defaultAlerts = asks ? [.atStart] : []
            // With another bedtime "today" may have become tomorrow since these were chosen.
            for index in picks.indices where picks[index].day < day { picks[index].day = day }
            FirstLine.create(in: context, today: model.today, wake: wake, bed: bed,
                             picks: picks, alerts: asks ? [.atStart] : [])
            model.tick()
            model.selectedDay = day
            model.onboardingDone = true
        }
    }
}
