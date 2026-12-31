import Foundation

/// The first questions, read and answered by step, so one screen can ask all of them.
extension AppModel {
    func options(for step: OnboardingStep) -> [AnswerOption] {
        switch step {
        case .goal: MainGoal.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .startFocus: StartFocus.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .familiarity: Familiarity.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .flexibility: Flexibility.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .routine: DailyRoutine.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .exercise: ExerciseFrequency.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .preferences: FitnessPreference.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .sleep: SleepHours.allCases.map { AnswerOption(id: $0.id, title: $0.title, art: $0.art) }
        case .welcome, .firstStretch, .plan: []
        }
    }

    func chosen(for step: OnboardingStep) -> Set<String> {
        let single: String? = switch step {
        case .goal: goal?.id
        case .startFocus: startFocus?.id
        case .familiarity: familiarity?.id
        case .flexibility: flexibility?.id
        case .routine: routine?.id
        case .exercise: exercise?.id
        case .sleep: sleep?.id
        case .preferences, .welcome, .firstStretch, .plan: nil
        }
        return step == .preferences ? Set(preferences.map(\.id)) : Set([single].compactMap(\.self))
    }

    func choose(_ id: String, for step: OnboardingStep) {
        switch step {
        case .goal: goal = MainGoal(rawValue: id)
        case .startFocus: startFocus = StartFocus(rawValue: id)
        case .familiarity: familiarity = Familiarity(rawValue: id)
        case .flexibility: flexibility = Flexibility(rawValue: id)
        case .routine: routine = DailyRoutine(rawValue: id)
        case .exercise: exercise = ExerciseFrequency(rawValue: id)
        case .preferences: FitnessPreference(rawValue: id).map { preferences.formSymmetricDifference([$0]) }
        case .sleep: sleep = SleepHours(rawValue: id)
        case .welcome, .firstStretch, .plan: break
        }
    }

    /// What Noa says to the answer you gave.
    func reply(to step: OnboardingStep?) -> String? {
        switch step {
        case .welcome: "Hi, I'm Noa. Tell me about you."
        case .goal: goal?.reply
        case .startFocus: startFocus?.reply
        case .familiarity: familiarity?.reply
        case .flexibility: flexibility?.reply
        case .routine: routine?.reply
        case .exercise: exercise?.reply
        case .preferences: preferences.isEmpty ? nil : "You will find classes for that on Home."
        default: nil
        }
    }
}
