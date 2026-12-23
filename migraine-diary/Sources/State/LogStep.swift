import Foundation

/// The screens of the log flow, in order. Time and pain are always shown; the rest can be turned off
/// in Profile › Recording screens.
enum LogStep: String, CaseIterable, Identifiable, Sendable {
    case time, pain, location, symptoms, triggers, medication, reliefs, notes

    var id: String { rawValue }

    var title: String {
        switch self {
        case .time: "Time"
        case .pain: "Pain"
        case .location: "Where it hurts"
        case .symptoms: "Symptoms"
        case .triggers: "Possible triggers"
        case .medication: "Medication"
        case .reliefs: "Other things you tried"
        case .notes: "Notes"
        }
    }

    var symbol: String {
        switch self {
        case .time: "clock"
        case .pain: "gauge.with.dots.needle.50percent"
        case .location: "person.crop.circle"
        case .symptoms: "waveform.path"
        case .triggers: "bolt"
        case .medication: "pills"
        case .reliefs: "leaf"
        case .notes: "note.text"
        }
    }

    var canHide: Bool { self != .time && self != .pain }

    /// The list a grid step picks from.
    var itemKind: ItemKind? {
        switch self {
        case .symptoms: .symptom
        case .triggers: .trigger
        case .medication: .medication
        case .reliefs: .relief
        default: nil
        }
    }
}
