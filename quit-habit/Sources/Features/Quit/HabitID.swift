import Foundation

/// What the person is leaving behind. Stored as the `habit` onboarding answer and in the profile.
nonisolated enum HabitID: String, CaseIterable, Codable, Identifiable {
    case smoking, vaping, drinking, other

    var id: String { rawValue }
    var habit: Habit { Habit.preset(self) }
}
