import SwiftUI

/// The ring at the top of onboarding, as a 24-hour dial with midnight at twelve o'clock. Its arc
/// is the fasting window: the experience answer sets its length, the last-meal answer turns it to
/// start at that hour, and on the last step it turns gold once the plan is built.
struct OnboardingDial: View {
    let stepID: String
    let answers: [String: String]
    let isBuilt: Bool

    private var plan: FastingProtocol {
        FastingProtocol.with(id: FastingPreferences.protocolID(forExperience: answers["experience"]))
    }

    private var startHour: Int { FastingPreferences.startHour(forLastMeal: answers["lastMeal"]) }
    private var isWaitingForPlan: Bool { stepID == "experience" && answers["experience"] == nil }
    private var isReady: Bool { stepID == "plan" && isBuilt }

    private var start: Date { FastCalendar.time(hour: startHour, minute: 0) }
    private var eatingStarts: Date { start.addingTimeInterval(TimeInterval(plan.fastHours) * 3600) }

    var body: some View {
        FastingRing(
            tickCount: 24,
            arcStart: Double(startHour) / 24,
            arcLength: isWaitingForPlan ? 0 : Double(plan.fastHours) / 24,
            reached: isReady,
            markerPosition: nil,
            stroke: Theme.Ring.compactStroke
        ) {
            VStack(spacing: Theme.Spacing.xxs) {
                Text(value)
                    .font(Theme.Typeface.fact)
                    .monospacedDigit()
                    .foregroundStyle(Theme.ink)
                Text(detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(isReady ? Theme.gold : Theme.muted)
            }
            .lineLimit(1)
            // "8:00 PM" is wide in Sora; it shrinks rather than touch the arc.
            .minimumScaleFactor(0.45)
            .contentTransition(.opacity)
            .animation(Motion.step, value: value)
            .animation(Motion.step, value: detail)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        }
        .accessibilityElement(children: .combine)
    }

    private var value: String {
        if isWaitingForPlan { return "24h" }
        return stepID == "lastMeal" ? FastFormat.time(start) : plan.id
    }

    private var detail: String {
        if isWaitingForPlan { return "pick a plan" }
        switch stepID {
        case "lastMeal": return "to \(FastFormat.time(eatingStarts))"
        case "plan": return isBuilt ? "ready" : "your plan"
        default: return "\(plan.fastHours) of 24 hours"
        }
    }
}
