import Foundation

/// The onboarding answers, typed, with sensible defaults for anything skipped.
struct Profile: Sendable {
    var name: String
    var experience: String
    var goal: FitnessGoal
    var sex: Sex
    var age: Int
    var heightCm: Double
    var weightKg: Double
    var targetKg: Double
    var paceWeeks: Int
    /// 1…6, the avatar art `avatar-N`.
    var avatar: Int
    var diet: String
    var location: String
    var equipment: [String]
    var lastMuscles: [MuscleGroup]
    var durationMinutes: Int
    var daysPerWeek: Int
    var specificDays: [Int]
    var reminderMinutes: Int

    static let defaults = Profile(
        name: "", experience: "beginner", goal: .buildMuscle, sex: .male, age: 28, heightCm: 175,
        weightKg: 75, targetKg: 70, paceWeeks: 12, avatar: 1, diet: "classic", location: "large-gym",
        equipment: [], lastMuscles: [], durationMinutes: 45, daysPerWeek: 3, specificDays: [], reminderMinutes: 9 * 60
    )

    var displayName: String { name.isEmpty ? "Lifter" : name }
    var avatarAsset: String { "avatar-\(avatar)" }
    var trainsInGym: Bool { location == "large-gym" || location == "small-gym" }

    init(name: String, experience: String, goal: FitnessGoal, sex: Sex, age: Int, heightCm: Double, weightKg: Double,
         targetKg: Double, paceWeeks: Int, avatar: Int, diet: String, location: String, equipment: [String],
         lastMuscles: [MuscleGroup], durationMinutes: Int, daysPerWeek: Int, specificDays: [Int], reminderMinutes: Int) {
        self.name = name
        self.experience = experience
        self.goal = goal
        self.sex = sex
        self.age = age
        self.heightCm = heightCm
        self.weightKg = weightKg
        self.targetKg = targetKg
        self.paceWeeks = paceWeeks
        self.avatar = avatar
        self.diet = diet
        self.location = location
        self.equipment = equipment
        self.lastMuscles = lastMuscles
        self.durationMinutes = durationMinutes
        self.daysPerWeek = daysPerWeek
        self.specificDays = specificDays
        self.reminderMinutes = reminderMinutes
    }

    init(answers: [String: String]) {
        let base = Profile.defaults
        func number(_ key: String) -> Double? { answers[key].flatMap(Double.init) }
        func list(_ key: String) -> [String] {
            (answers[key] ?? "").split(separator: ",").map(String.init).filter { !$0.isEmpty }
        }
        let days = list(ProfileKey.specificDays).compactMap(Int.init)
        let goal = answers[ProfileKey.goal].flatMap(FitnessGoal.init) ?? base.goal
        let sex = answers[ProfileKey.sex].flatMap(Sex.init) ?? base.sex
        self.init(
            name: answers[ProfileKey.name] ?? base.name,
            experience: answers[ProfileKey.experience] ?? base.experience,
            goal: goal,
            sex: sex,
            age: number(ProfileKey.age).map(Int.init) ?? base.age,
            heightCm: number(ProfileKey.heightCm) ?? base.heightCm,
            weightKg: number(ProfileKey.weightKg) ?? base.weightKg,
            targetKg: number(ProfileKey.targetKg) ?? number(ProfileKey.weightKg).map { $0 + goal.defaultTargetOffsetKg } ?? base.targetKg,
            paceWeeks: number(ProfileKey.paceWeeks).map(Int.init) ?? base.paceWeeks,
            avatar: number(ProfileKey.avatar).map(Int.init) ?? OnboardingConfig.avatars(for: sex).first ?? base.avatar,
            diet: answers[ProfileKey.diet] ?? base.diet,
            location: answers[ProfileKey.location] ?? base.location,
            equipment: list(ProfileKey.equipment),
            lastMuscles: list(ProfileKey.lastMuscles).compactMap(MuscleGroup.init),
            durationMinutes: number(ProfileKey.durationMinutes).map(Int.init) ?? base.durationMinutes,
            daysPerWeek: days.isEmpty ? (number(ProfileKey.daysPerWeek).map(Int.init) ?? base.daysPerWeek) : days.count,
            specificDays: days,
            reminderMinutes: number(ProfileKey.reminderMinutes).map(Int.init) ?? base.reminderMinutes
        )
    }
}
