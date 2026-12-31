import SwiftUI

/// The avatar chapter and the goal pages up to the potential chart.
struct OnboardingProfileContent: View {
    let step: OnboardingStep
    @Bindable var flow: OnboardingFlow

    var body: some View {
        switch step {
        case .journeyOne: SpeechPage(text: OnboardingConfig.journeyOne, pose: .flex)
        case .journeyTwo: SpeechPage(text: OnboardingConfig.journeyTwo, pose: .cheer)
        case .avatarMeet:
            AvatarShowcaseStep(bubble: OnboardingConfig.avatarMeetBubble, title: OnboardingConfig.avatarMeetTitle,
                               place: OnboardingConfig.avatarShowcase[.avatarMeet] ?? 0)
        case .avatarReflect:
            AvatarShowcaseStep(bubble: OnboardingConfig.avatarReflectBubble, title: OnboardingConfig.avatarReflectTitle,
                               place: OnboardingConfig.avatarShowcase[.avatarReflect] ?? 0)
        case .avatarOwn:
            AvatarShowcaseStep(bubble: OnboardingConfig.avatarOwnBubble, title: OnboardingConfig.avatarOwnTitle,
                               place: OnboardingConfig.avatarShowcase[.avatarOwn] ?? 0)
        case .avatarPick: AvatarPickStep()
        case .lookingGood: LookingGoodStep()
        case .targetWeight: TargetWeightStep(flow: flow)
        case .realistic: RealisticStep()
        case .pace: PaceStep(flow: flow)
        case .blockers: QuestionChoiceStep(question: OnboardingConfig.blockers)
        case .gotYou:
            ReassurePage(title: OnboardingConfig.gotYouTitle, line: OnboardingConfig.gotYouLine,
                         tip: OnboardingConfig.gotYouTip)
        case .diet: QuestionChoiceStep(question: OnboardingConfig.diet)
        default: PotentialStep()
        }
    }
}
