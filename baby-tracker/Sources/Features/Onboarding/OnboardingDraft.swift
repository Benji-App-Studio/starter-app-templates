import Observation
import SwiftData

/// Answers held until the last step, when the babies are saved. Settings answers go straight to `AppModel`.
@Observable
final class OnboardingDraft {
    var step: OnboardingStep = .welcome
    var isBorn: Bool?
    var babies: [BabyFormState] = [BabyFormState()]
    var wantsPostpartum: Bool?
    var showsRelationship = false

    var babiesValid: Bool { babies.allSatisfy(\.isValid) }

    func next(model: AppModel) -> OnboardingStep? {
        switch step {
        case .postpartum where wantsPostpartum == false: .notifications
        case .letter: nil
        default: OnboardingStep(rawValue: step.rawValue + 1)
        }
    }

    func previous(model: AppModel) -> OnboardingStep? {
        switch step {
        case .welcome: nil
        case .notifications where !model.tracksPostpartum: .postpartum
        default: OnboardingStep(rawValue: step.rawValue - 1)
        }
    }

    func setArrival(_ born: Bool) {
        isBorn = born
        for index in babies.indices {
            babies[index].isBorn = born
            babies[index].fitDate()
        }
    }

    func addBaby() {
        babies.append(BabyFormState(isBorn: isBorn ?? true))
    }

    func finish(model: AppModel, context: ModelContext) {
        model.parentName = model.parentName.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved = babies.filter(\.isValid).map { $0.makeBaby() }
        saved.forEach(context.insert)
        try? context.save()
        model.selectedProfile = saved.first?.id
        model.onboardingDone = true
    }
}
