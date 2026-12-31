import Foundation
import Observation

/// Where the onboarding is and the values of the controls that only save on Next (rulers, wheels,
/// the name field). Choices from option lists save straight into `AppModel.answers`.
@Observable
final class OnboardingFlow {
    private(set) var step: OnboardingStep = .welcome
    /// Which way the pages turn.
    private(set) var isForward = true
    var name = ""
    var age = Profile.defaults.age
    var heightCm = Profile.defaults.heightCm
    var weightKg = Profile.defaults.weightKg
    var targetKg = Profile.defaults.targetKg
    var paceWeeks = Profile.defaults.paceWeeks
    var reminderMinutes = Profile.defaults.reminderMinutes
    /// Height shown in centimetres instead of feet and inches.
    var heightMetric = false
    /// Frequency answered as specific weekdays instead of a count.
    var specificDays = false
    /// True while the notification request is open.
    var isWorking = false
    private var loaded = false

    private let steps = OnboardingStep.allCases

    /// Picks up earlier answers once, so a relaunch mid-onboarding keeps them.
    func load(_ profile: Profile, units: WeightUnit) {
        guard !loaded else { return }
        loaded = true
        name = profile.name
        age = profile.age
        heightCm = profile.heightCm
        weightKg = profile.weightKg
        targetKg = profile.targetKg
        paceWeeks = OnboardingConfig.paceWeeks.contains(profile.paceWeeks) ? profile.paceWeeks : Profile.defaults.paceWeeks
        reminderMinutes = profile.reminderMinutes
        heightMetric = units == .kg
        specificDays = !profile.specificDays.isEmpty
    }

    /// The name as it will be kept; empty when nothing but spaces was typed.
    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// The profile with the unsaved drafts applied, for live cards (BMI, pace, plan).
    func draft(_ profile: Profile) -> Profile {
        var profile = profile
        profile.age = age
        profile.heightCm = heightCm
        profile.weightKg = weightKg
        profile.targetKg = targetKg
        profile.paceWeeks = paceWeeks
        return profile
    }

    func advance() {
        guard let index = steps.firstIndex(of: step), index + 1 < steps.count else { return }
        isForward = true
        step = steps[index + 1]
    }

    func back() {
        guard var index = steps.firstIndex(of: step) else { return }
        repeat {
            index -= 1
        } while index > 0 && steps[index].isAutomatic
        guard index >= 0 else { return }
        isForward = false
        step = steps[index]
    }

    /// Skip on the feature tour jumps straight to Kip's hello.
    func skipTour() {
        isForward = true
        step = .hello
    }

    /// Saves the drafts that belong to the current step.
    func save(into model: AppModel) {
        switch step {
        case .name:
            model.setAnswer(trimmedName, for: ProfileKey.name)
        case .age:
            model.setAnswer(String(age), for: ProfileKey.age)
        case .height:
            model.setAnswer(Self.text(heightCm), for: ProfileKey.heightCm)
        case .weight:
            model.setAnswer(Self.text(weightKg), for: ProfileKey.weightKg)
            if model.answer(ProfileKey.targetKg) == nil {
                targetKg = model.profile.targetKg
            }
        case .targetWeight:
            model.setAnswer(Self.text(targetKg), for: ProfileKey.targetKg)
        case .pace:
            model.setAnswer(String(paceWeeks), for: ProfileKey.paceWeeks)
        case .notifications:
            model.setAnswer(String(reminderMinutes), for: ProfileKey.reminderMinutes)
        default:
            break
        }
    }

    /// Plain decimal text to one place ("72.5"), never locale formatted, so `Profile` can parse it.
    static func text(_ value: Double) -> String {
        let rounded = (value * 10).rounded() / 10
        return rounded == rounded.rounded() ? String(Int(rounded)) : String(rounded)
    }
}
