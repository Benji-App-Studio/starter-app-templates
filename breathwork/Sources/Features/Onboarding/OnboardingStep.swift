/// The 14 onboarding steps, in order. Step 6 is a local check-in. There is no account step.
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
