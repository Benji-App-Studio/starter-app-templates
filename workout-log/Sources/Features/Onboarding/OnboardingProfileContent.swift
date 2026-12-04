import SwiftUI

/// The avatar chapter and the goal pages up to the potential chart.
struct OnboardingProfileContent: View {
    @Bindable var flow: OnboardingFlow

    var body: some View {
        switch flow.step {
        case .journeyOne: SpeechPage(text: OnboardingConfig.journeyOne)
        case .journeyTwo: SpeechPage(text: OnboardingConfig.journeyTwo, pose: .cheer)
        case .avatarMeet:
            AvatarShowcaseStep(bubble: OnboardingConfig.avatarMeetBubble, title: OnboardingConfig.avatarMeetTitle,
                               avatar: OnboardingConfig.avatarShowcase[.avatarMeet] ?? 1)
        case .avatarReflect:
            AvatarShowcaseStep(bubble: OnboardingConfig.avatarReflectBubble, title: OnboardingConfig.avatarReflectTitle,
                               avatar: OnboardingConfig.avatarShowcase[.avatarReflect] ?? 1)
        case .avatarOwn:
            AvatarShowcaseStep(bubble: OnboardingConfig.avatarOwnBubble, title: OnboardingConfig.avatarOwnTitle,
                               avatar: OnboardingConfig.avatarShowcase[.avatarOwn] ?? 1)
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
