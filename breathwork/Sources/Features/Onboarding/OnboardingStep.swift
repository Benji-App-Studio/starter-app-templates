/// The 14 onboarding steps, in the reference's order. Step 6 replaces the reference's tracking
/// prompt with a local check-in; the reference's account step (after its paywall) is gone.
enum OnboardingStep: Int, CaseIterable {
    case welcome, essential, shallow, fewMinutes, unwind, checkIn, goals, chart,
         breathTest, score, dayTime, notifications, building, plan

    var button: String {
        switch self {
        case .welcome: "Get started"
        case .chart: "Let's go"
        case .breathTest: "Start the test"
        case .score: "Save and continue"
        case .notifications: "Turn on reminders"
        case .building: "Building your plan"
        case .plan: "Start breathing"
        default: "Continue"
        }
    }
}
