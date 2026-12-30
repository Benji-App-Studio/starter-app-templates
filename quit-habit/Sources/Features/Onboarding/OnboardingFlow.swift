import Foundation
import Observation

/// Onboarding's state: the answers so far and the pages visited. Back pops the visited path, so a
/// skipped page is never shown on the way back either.
@Observable
final class OnboardingFlow {
    var draft = UserProfile()
    /// The number questions that were answered. Until then their fields are empty, so a default never
    /// passes for an answer.
    private(set) var entered: Set<OnboardingStep> = []
    private(set) var path: [OnboardingStep] = [.welcome]
    /// Which way the last move went, for the slide direction.
    private(set) var movedForward = true

    var step: OnboardingStep { path.last ?? .welcome }

    init() {
        draft.currencyCode = Currency.local
    }

    /// The share of the questionnaire done, for the thin bar at the top.
    var progress: Double {
        let steps = OnboardingStep.allCases.filter(\.showsProgress)
        guard let index = steps.firstIndex(of: step) else { return 0 }
        return Double(index + 1) / Double(steps.count)
    }

    func advance(now: Date = .now) {
        guard let next = next(after: step, now: now) else { return }
        movedForward = true
        path.append(next)
    }

    func back() {
        guard path.count > 1, step.allowsBack else { return }
        movedForward = false
        path.removeLast()
    }

    /// The branches: "I don't know" skips the date pages; "Stay a non-smoker" only when the quit
    /// date has passed; "last time" only after an earlier attempt.
    func next(after step: OnboardingStep, now: Date) -> OnboardingStep? {
        switch step {
        case .welcome: .chatIntro
        case .chatIntro: .chatProgram
        case .chatProgram: .chatSteps
        case .chatSteps: .chatDuo
        case .chatDuo: .name
        case .name: .identity
        case .identity: .birthYear
        case .birthYear: .reason
        case .reason: .fears
        case .fears: .reassurance
        case .reassurance: .timing
        case .timing: draft.timing?.asksForDate == true ? .quitDate : .startedAge
        case .quitDate: (draft.quitDate ?? .distantFuture) <= now ? .stayQuit : .startedAge
        case .stayQuit: .startedAge
        case .startedAge: .tries
        case .tries: draft.tries?.asksLastChallenge == true ? .lastChallenge : .circle
        case .lastChallenge: .circle
        case .circle: .perDay
        case .perDay: .perPack
        case .perPack: .packCost
        case .packCost: .theme
        case .theme: .keepProgress
        case .keepProgress: .yearValue
        case .yearValue: .freshStart
        case .freshStart: .loader
        case .loader: .paywall
        case .paywall: .winningTrial
        case .winningTrial: nil
        }
    }

    /// Saves a number and goes on.
    func enter(_ step: OnboardingStep, _ change: (inout UserProfile) -> Void) {
        change(&draft)
        entered.insert(step)
        // An answer about age that the new birth year rules out is asked again.
        if let age = draft.startedAge, !startedAges.contains(age) { draft.startedAge = nil }
        advance()
    }

    /// The ages this person can have started at: nobody starts at 50 who is 30 today.
    var startedAges: [StartedAge] {
        guard let birthYear = draft.birthYear else { return StartedAge.allCases }
        let age = Calendar.current.component(.year, from: .now) - birthYear
        return StartedAge.allCases.filter { $0.lowestAge <= age }
    }

    /// Sets the timing and resets the date to that answer's starting point.
    func choose(_ timing: QuitTiming, now: Date = .now) {
        let changed = draft.timing != timing
        draft.timing = timing
        if timing == .unsure {
            draft.quitDate = nil
        } else if changed || draft.quitDate == nil {
            draft.quitDate = timing.defaultDate(now: now)
        }
    }

    /// Picking a fear again removes it; the order picked is the order of the reassurance cards.
    func toggle(_ fear: Fear) {
        if let index = draft.fears.firstIndex(of: fear) {
            draft.fears.remove(at: index)
        } else {
            draft.fears.append(fear)
        }
    }

    var nameIsValid: Bool {
        !draft.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    static let nameLimit = 24

    static func birthYearRange(now: Date = .now) -> ClosedRange<Int> {
        let year = Calendar.current.component(.year, from: now)
        return 1920...(year - 13)
    }
}
