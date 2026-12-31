import Observation
import SwiftData

/// Answers held until the last step, when the babies are saved. Settings answers go straight to `AppModel`.
@Observable
final class OnboardingDraft {
    private(set) var step = OnboardingStep.welcome
    /// False while the person steps back; the words then leave and come the other way.
    private(set) var movesOn = true
    /// True on a step whose small nest follows a large one.
    private(set) var nestShrinks = false
    private(set) var isBorn = true
    var babies: [BabyFormState] = [BabyFormState()]

    var babiesValid: Bool { babies.allSatisfy(\.isValid) }

    func goOn(model: AppModel) {
        let next: OnboardingStep? = step == .postpartum && !model.tracksPostpartum ? .notifications : OnboardingStep(rawValue: step.rawValue + 1)
        guard let next else { return }
        go(to: next, on: true)
    }

    func goBack(model: AppModel) {
        let previous: OnboardingStep? = step == .notifications && !model.tracksPostpartum ? .postpartum : OnboardingStep(rawValue: step.rawValue - 1)
        guard let previous else { return }
        go(to: previous, on: false)
    }

    private func go(to other: OnboardingStep, on: Bool) {
        movesOn = on
        nestShrinks = step.hasLargeNest && !other.hasLargeNest
        step = other
    }

    func setArrival(_ born: Bool) {
        isBorn = born
        for index in babies.indices {
            babies[index].isBorn = born
            babies[index].fitDate()
        }
    }

    func addBaby() { babies.append(BabyFormState(isBorn: isBorn)) }

    func finish(model: AppModel, context: ModelContext) {
        model.parentName = model.parentName.trimmingCharacters(in: .whitespacesAndNewlines)
        let saved = babies.filter(\.isValid).map { $0.makeBaby() }
        saved.forEach(context.insert)
        try? context.save()
        model.selectedProfile = saved.first?.id
        model.onboardingDone = true
    }
}
