import SwiftUI

/// The pages from the welcome to the weight question.
struct OnboardingIntroContent: View {
    @Environment(AppModel.self) private var model
    let step: OnboardingStep
    @Bindable var flow: OnboardingFlow
    let onNext: () -> Void

    var body: some View {
        switch step {
        case .welcome: WelcomeStep()
        case .featureRanks, .featureBody, .featurePlan, .featureAllInOne: FeatureStep(step: step)
        case .hello: SpeechPage(text: OnboardingConfig.hello, pose: .wave)
        case .intro: SpeechPage(text: OnboardingConfig.intro, pose: .thumbs)
        case .name: NameStep(flow: flow, onSubmit: onNext)
        case .experience: ExperienceStep()
        case .goal: QuestionChoiceStep(question: OnboardingConfig.goal)
        case .rightPlace:
            ReassurePage(title: OnboardingConfig.rightPlaceTitle,
                         line: OnboardingConfig.rightPlaceLines[model.profile.goal] ?? "",
                         tip: OnboardingConfig.rightPlaceTip)
        case .commit: CommitStep(onDone: flow.advance)
        case .welcomeSplash: SplashStep(onDone: flow.advance)
        case .attribution: QuestionChoiceStep(question: OnboardingConfig.attribution)
        case .otherApps: SquareQuestionStep(question: OnboardingConfig.otherApps)
        case .goodHands: GoodHandsStep()
        case .sex: SexStep()
        case .age: AgeStep(flow: flow)
        case .height: HeightStep(flow: flow)
        default: WeightStep(flow: flow)
        }
    }
}
