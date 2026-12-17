import Foundation

/// The four lists a record picks from. Each list is the person's own: they can reorder it, add to it
/// and hide items they never use.
enum ItemKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case symptom, trigger, medication, relief

    var id: String { rawValue }

    /// Plural name for lists and settings.
    var title: String {
        switch self {
        case .symptom: "Symptoms"
        case .trigger: "Possible triggers"
        case .medication: "Medication"
        case .relief: "Other things you tried"
        }
    }

    /// The question at the top of the log step.
    var question: String {
        switch self {
        case .symptom: "Anything else you noticed?"
        case .trigger: "What happened before it started?"
        case .medication: "Did you take anything?"
        case .relief: "What else did you try?"
        }
    }

    var hint: String {
        switch self {
        case .symptom: "Pick all that apply."
        case .trigger: "Pick anything that might be linked. Patterns show up over time."
        case .medication: "Tap to add a dose. Tap again to change it."
        case .relief: "You can rate how each one went on the next screen."
        }
    }

    /// The tile that means "nothing on this list", and clears the others.
    var exclusiveTitle: String {
        switch self {
        case .symptom: "None"
        case .trigger: "No idea"
        case .medication: "No medication"
        case .relief: "Nothing"
        }
    }

    /// The illustration on the "None" tile.
    var exclusiveArt: String {
        switch self {
        case .symptom: "item-none-symptom"
        case .trigger: "item-none-trigger"
        case .medication: "item-none-medication"
        case .relief: "item-none-relief"
        }
    }

    var exclusiveSymbol: String {
        switch self {
        case .symptom: "circle.slash"
        case .trigger: "questionmark"
        case .medication: "circle.slash"
        case .relief: "circle.slash"
        }
    }

    /// Singular word for the add sheet, e.g. "Add a symptom".
    var singular: String {
        switch self {
        case .symptom: "symptom"
        case .trigger: "trigger"
        case .medication: "medication"
        case .relief: "thing you tried"
        }
    }

    var defaultSymbol: String {
        switch self {
        case .symptom: "waveform.path"
        case .trigger: "bolt"
        case .medication: "pills"
        case .relief: "leaf"
        }
    }
}
