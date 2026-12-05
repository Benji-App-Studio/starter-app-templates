import Foundation

/// The lists a non-coder can edit: onboarding choices and everything the day editor offers.
/// Ids are stored in logs, so change titles freely but keep ids once people have data.
enum CycleConfig {
    /// "Bothered by the following symptoms (PMS) around your period?" The first option clears the others.
    static let pmsOptions: [Option] = [
        Option(id: "none", title: "None of these"),
        Option(id: "cramps", title: "Cramps"),
        Option(id: "acne", title: "Acne"),
        Option(id: "tender", title: "Tender breasts"),
        Option(id: "fatigue", title: "Fatigue"),
        Option(id: "headache", title: "Headache"),
        Option(id: "backache", title: "Backaches"),
        Option(id: "bloating", title: "Bloating"),
    ]

    static let flows: [Option] = [
        Option(id: "1", title: "Light", symbol: "drop"),
        Option(id: "2", title: "Medium", symbol: "drop.halffull"),
        Option(id: "3", title: "Heavy", symbol: "drop.fill"),
        Option(id: "4", title: "Very heavy", symbol: "drop.triangle.fill"),
    ]

    static let moods: [Option] = [
        Option(id: "happy", title: "Happy", symbol: "face.smiling"),
        Option(id: "calm", title: "Calm", symbol: "leaf"),
        Option(id: "energetic", title: "Energetic", symbol: "bolt"),
        Option(id: "inlove", title: "In love", symbol: "heart"),
        Option(id: "tired", title: "Exhausted", symbol: "battery.25percent"),
        Option(id: "sad", title: "Sad", symbol: "cloud.rain"),
        Option(id: "irritable", title: "Irritable", symbol: "flame"),
        Option(id: "anxious", title: "Anxious", symbol: "wind"),
        Option(id: "emotional", title: "Emotional", symbol: "drop.circle"),
    ]

    static let sexLife: [Option] = [
        Option(id: "none", title: "Didn't have"),
        Option(id: "protected", title: "Protected sex"),
        Option(id: "unprotected", title: "Unprotected sex"),
        Option(id: "highdrive", title: "High sex drive"),
        Option(id: "lowdrive", title: "Low sex drive"),
    ]

    /// The full symptom list, grouped as in the reference's "Add symptom" screen.
    static let symptomGroups: [SymptomGroup] = [
        SymptomGroup(title: "Head", symptoms: [
            Symptom(id: "headache", title: "Headache", symbol: "brain.head.profile"),
            Symptom(id: "migraine", title: "Migraine", symbol: "bolt.heart"),
            Symptom(id: "dizziness", title: "Dizziness", symbol: "tornado"),
            Symptom(id: "acne", title: "Acne", symbol: "circle.dotted"),
        ]),
        SymptomGroup(title: "Body", symptoms: [
            Symptom(id: "tender", title: "Tender breasts", symbol: "heart.circle"),
            Symptom(id: "backache", title: "Backache", symbol: "figure.walk"),
            Symptom(id: "bodyache", title: "Body aches", symbol: "figure.stand"),
            Symptom(id: "fatigue", title: "Fatigue", symbol: "bed.double"),
            Symptom(id: "hotflash", title: "Hot flashes", symbol: "thermometer.sun"),
        ]),
        SymptomGroup(title: "Belly", symptoms: [
            Symptom(id: "cramps", title: "Cramps", symbol: "circle.hexagongrid"),
            Symptom(id: "bloating", title: "Bloating", symbol: "balloon"),
            Symptom(id: "nausea", title: "Nausea", symbol: "waveform.path"),
            Symptom(id: "constipation", title: "Constipation", symbol: "minus.circle"),
            Symptom(id: "diarrhea", title: "Diarrhea", symbol: "plus.circle"),
            Symptom(id: "cravings", title: "Cravings", symbol: "fork.knife"),
            Symptom(id: "ovulationpain", title: "Ovulation pain", symbol: "sparkle"),
        ]),
        SymptomGroup(title: "Discharge", symptoms: [
            Symptom(id: "dry", title: "Dry", symbol: "sun.max"),
            Symptom(id: "sticky", title: "Sticky", symbol: "drop"),
            Symptom(id: "creamy", title: "Creamy", symbol: "cloud"),
            Symptom(id: "eggwhite", title: "Egg white", symbol: "oval"),
            Symptom(id: "spotting", title: "Spotting", symbol: "smallcircle.filled.circle"),
        ]),
        SymptomGroup(title: "Mind", symptoms: [
            Symptom(id: "stress", title: "Stress", symbol: "exclamationmark.bubble"),
            Symptom(id: "insomnia", title: "Insomnia", symbol: "moon.zzz"),
            Symptom(id: "moodswings", title: "Mood swings", symbol: "arrow.up.arrow.down"),
            Symptom(id: "lowfocus", title: "Low focus", symbol: "eye.slash"),
        ]),
    ]

    static let allSymptoms: [Symptom] = symptomGroups.flatMap(\.symptoms)

    static func symptom(_ id: String) -> Symptom? {
        allSymptoms.first { $0.id == id }
    }

    static func title(of id: String, in options: [Option]) -> String {
        options.first { $0.id == id }?.title ?? id
    }

    /// Water is logged in glasses of this size.
    static let glassMilliliters = 250
    static let waterGoalGlasses = 8
}
