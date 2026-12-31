import SwiftData
import SwiftUI

/// The onboarding: welcome, feature tour, the questions in three chapters, the plan and the
/// nutrition intro. The parts of each page slide on like plates; Back turns them the other way and keeps
/// every answer.
struct OnboardingView: View {
    @Environment(AppModel.self) private var model
    @Environment(PurchaseStore.self) private var store
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flow = OnboardingFlow()
    @State private var notice: Notice?

    var body: some View {
        let step = flow.step
        TurningPages(step: step, isForward: flow.isForward) { step in
            OnboardingStepContent(step: step, flow: flow, onNext: next)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            header(step)
                .frame(height: Theme.Size.tapTarget)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if step.hasDock {
                dock(step)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
            }
        }
        .background { SpotlightBackdrop() }
        .animation(Motion.reduced(Motion.dockUp, reduceMotion: reduceMotion), value: step.hasDock)
        .noticeAlert($notice)
        .onAppear { flow.load(model.profile, units: model.units) }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Stands still while the pages turn; empty on the pages without a way back.
    @ViewBuilder private func header(_ step: OnboardingStep) -> some View {
        if let page = OnboardingStep.tour.firstIndex(of: step) {
            TourSegments(count: OnboardingStep.tour.count, current: page)
        } else if step.showsHeader {
            OnboardingHeader(progress: step.progress, showsProgress: step.showsProgress, onBack: flow.back)
        } else {
            Color.clear
        }
    }

    @ViewBuilder private func dock(_ step: OnboardingStep) -> some View {
        switch step {
        case .welcome:
            OnboardingDock(title: step.dockTitle, linkTitle: OnboardingConfig.restore, linkAbove: false,
                           onLink: restore, action: next)
        case _ where OnboardingStep.tour.contains(step):
            OnboardingDock(title: step.dockTitle, linkTitle: OnboardingConfig.skip, onLink: flow.skipTour, action: next)
        case .notifications:
            OnboardingDock(title: OnboardingConfig.remindMe(at: reminderTime), isLoading: flow.isWorking,
                           linkTitle: OnboardingConfig.maybeLater, onLink: skipReminders, action: enableReminders)
        case .nutritionRings:
            OnboardingDock(title: step.dockTitle, action: finish)
        default:
            OnboardingDock(title: step.dockTitle, isEnabled: canContinue(step), action: next)
        }
    }

    /// NEXT stays disabled until the page has its answer.
    private func canContinue(_ step: OnboardingStep) -> Bool {
        switch step {
        case .name:
            !flow.trimmedName.isEmpty
        case .experience, .goal, .attribution, .otherApps, .sex, .diet, .location, .duration, .avatarPick:
            model.answer(answerKey(step)) != nil
        case .blockers:
            !OnboardingAnswers.list(model.answer(ProfileKey.blockers)).isEmpty
        case .lastMuscles:
            !OnboardingAnswers.list(model.answer(ProfileKey.lastMuscles)).isEmpty
        case .frequency:
            flow.specificDays
                ? !OnboardingAnswers.list(model.answer(ProfileKey.specificDays)).isEmpty
                : model.answer(ProfileKey.daysPerWeek) != nil
        default:
            true
        }
    }

    private func answerKey(_ step: OnboardingStep) -> String {
        switch step {
        case .experience: ProfileKey.experience
        case .goal: ProfileKey.goal
        case .attribution: ProfileKey.attribution
        case .otherApps: ProfileKey.otherApps
        case .sex: ProfileKey.sex
        case .diet: ProfileKey.diet
        case .location: ProfileKey.location
        case .duration: ProfileKey.durationMinutes
        default: ProfileKey.avatar
        }
    }

    private var reminderTime: String {
        let minutes = flow.reminderMinutes
        let date = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }

    /// Also the keyboard's Return, so it checks the answer too.
    private func next() {
        guard canContinue(flow.step) else { return }
        flow.save(into: model)
        flow.advance()
    }

    private func restore() {
        Task { notice = await store.restore() }
    }

    private func skipReminders() {
        flow.save(into: model)
        model.remindersOn = false
        flow.advance()
    }

    private func enableReminders() {
        flow.save(into: model)
        flow.isWorking = true
        Task {
            let granted = await Reminders.requestAuthorization()
            if granted {
                let profile = model.profile
                let days = profile.specificDays.isEmpty
                    ? OnboardingConfig.defaultDays[profile.daysPerWeek] ?? []
                    : profile.specificDays
                await Reminders.scheduleWorkoutPreviews(weekdays: days, minutes: profile.reminderMinutes,
                                                        name: profile.name)
            }
            model.remindersOn = granted
            flow.isWorking = false
            flow.advance()
        }
    }

    /// Logs today's weight once and opens the app.
    private func finish() {
        guard !model.onboardingDone else { return }
        modelContext.insert(BodyWeightEntry(kg: model.profile.weightKg))
        model.onboardingDone = true
    }
}
