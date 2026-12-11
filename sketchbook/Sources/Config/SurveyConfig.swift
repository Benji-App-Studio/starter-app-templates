import Foundation

struct SurveyOption: Identifiable, Hashable {
    let id: String
    let label: String
    let symbol: String
}

struct SurveyQuestion: Identifiable, Hashable {
    let id: String
    let title: String
    let options: [SurveyOption]
}

/// The two questions on the Home card. The answers set up a first journal and the default ruling.
enum SurveyConfig {
    static let useQuestion = SurveyQuestion(id: "use", title: "What will you mostly use \(AppConfig.name) for?", options: [
        SurveyOption(id: "personal", label: "Personal life", symbol: "house"),
        SurveyOption(id: "school", label: "School", symbol: "graduationcap"),
        SurveyOption(id: "work", label: "Work", symbol: "briefcase"),
    ])

    static let featureQuestion = SurveyQuestion(id: "feature", title: "Which do you want to do most?", options: [
        SurveyOption(id: "journaling", label: "Journaling", symbol: "book.closed"),
        SurveyOption(id: "notes", label: "Taking notes", symbol: "list.bullet.rectangle"),
        SurveyOption(id: "sketching", label: "Drawing and sketching", symbol: "scribble.variable"),
    ])

    static let questions = [useQuestion, featureQuestion]

    /// The ruling that suits what the person wants to do.
    static func template(feature: String?) -> PageTemplate {
        switch feature {
        case "notes": .lined
        case "journaling": .dots
        default: .plain
        }
    }

    /// Title of the journal the survey makes.
    static func journalTitle(use: String?, feature: String?) -> String {
        switch (use, feature) {
        case ("school", "notes"): "Class Notes"
        case ("work", "notes"): "Meeting Notes"
        case ("work", _): "Work Ideas"
        case ("school", _): "Study Sketches"
        case (_, "journaling"): "Daily Journal"
        case (_, "notes"): "Notes"
        default: "Sketchbook"
        }
    }

    static func cover(feature: String?) -> String {
        switch feature {
        case "notes": "cover-shapes"
        case "journaling": "cover-moon"
        default: "cover-lemons"
        }
    }
}
