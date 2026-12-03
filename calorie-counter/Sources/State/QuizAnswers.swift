import Foundation

/// The quiz answers, stored as text keyed by step id so they persist in UserDefaults. Multi-select
/// answers join their option ids with "|". Typed accessors below are what the rest of the app reads.
struct QuizAnswers: Equatable {
    var values: [String: String]

    init(_ values: [String: String] = [:]) {
        self.values = values
    }

    subscript(id: String) -> String? {
        get { values[id] }
        set { values[id] = newValue }
    }

    func selections(_ id: String) -> Set<String> {
        guard let raw = values[id], !raw.isEmpty else { return [] }
        return Set(raw.split(separator: "|").map(String.init))
    }

    mutating func setSelections(_ id: String, _ ids: Set<String>) {
        values[id] = ids.sorted().joined(separator: "|")
    }

    var name: String { values["name"]?.trimmingCharacters(in: .whitespaces) ?? "" }
    /// The name for copy, or a friendly stand-in when the person skipped it.
    var displayName: String { name.isEmpty ? "friend" : name }
    var goal: Goal { values["goal"].flatMap(Goal.init) ?? .lose }
    var gender: String? { values["gender"] }
    var age: Int? { values["age"].flatMap(Int.init) }
    var heightCm: Double? { values["height"].flatMap(Double.init) }
    var weightKg: Double? { values["weight"].flatMap(Double.init) }
    var targetKg: Double? { values["target"].flatMap(Double.init) }
    /// 0 slowly, 1 in the middle, 2 as fast as possible.
    var pace: Int { values["pace"].flatMap(Int.init) ?? 1 }
    var imperial: Bool { values["units"] == "imperial" }
    var eventDate: Date? { values["eventDate"].flatMap(Double.init).map(Date.init(timeIntervalSince1970:)) }

    func weightText(_ kg: Double) -> String { Units.weight(kg, imperial: imperial) }

    /// "Women at 26", "Men at 31", "People at 40", or "People like you" when age is unknown.
    var cohort: String {
        let group = switch gender {
        case "female": "Women"
        case "male": "Men"
        default: "People"
        }
        guard let age else { return "\(group) like you" }
        return "\(group) at \(age)"
    }
}
