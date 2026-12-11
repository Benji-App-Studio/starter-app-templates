import Foundation

/// The reference's nine steps, in order. The launch quote comes before them and is not counted.
enum OnboardingStep: Int, CaseIterable {
    case welcome, privacy, name, newcomer, reasons, focus, benefits, reminders, ready

    /// Welcome has no progress bar; the other eight fill it.
    var progress: Double {
        Double(rawValue) / Double(Self.allCases.count - 1)
    }

    var previous: OnboardingStep? { OnboardingStep(rawValue: rawValue - 1) }
    var next: OnboardingStep? { OnboardingStep(rawValue: rawValue + 1) }
}
