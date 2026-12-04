import SwiftUI

/// The pages from the welcome to the weight question.
struct OnboardingIntroContent: View {
    @Environment(AppModel.self) private var model
    @Bindable var flow: OnboardingFlow
    let onNext: () -> Void

    var body: some View {
        switch flow.step {
        case .welcome: WelcomeStep()
        case .featureRanks, .featureBody, .featurePlan, .featureAllInOne: FeatureStep(step: flow.step)
        case .hello: SpeechPage(text: OnboardingConfig.hello, pose: .wave)
        case .intro: SpeechPage(text: OnboardingConfig.intro)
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
        case .sex: SquareQuestionStep(question: OnboardingConfig.sex, glyphsAreSymbols: false)
        case .age: AgeStep(flow: flow)
        case .height: HeightStep(flow: flow)
        default: WeightStep(flow: flow)
        }
    }
}
