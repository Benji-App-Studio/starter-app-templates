import Foundation

/// With flexibility, sets the starting level.
enum Familiarity: String, AnswerChoice, Codable, Sendable {
    case never, recently, onAndOff, sixMonths, overYear

    var title: String {
        switch self {
        case .never: "I have never stretched"
        case .recently: "I started recently"
        case .onAndOff: "I stretch on and off"
        case .sixMonths: "Regularly for 6+ months"
        case .overYear: "Regularly for over a year"
        }
    }

    /// The pose Noa takes when you choose this.
    var art: String {
        switch self {
        case .never: "noa-knees-to-chest"
        case .recently: "noa-child-pose"
        case .onAndOff: "noa-standing-fold"
        case .sixMonths: "noa-low-lunge"
        case .overYear: "noa-pigeon"
        }
    }

    /// What she says to it.
    var reply: String {
        switch self {
        case .never: "Then this is a good first day."
        case .recently: "Nice, you have already begun."
        case .onAndOff: "That happens. We keep the classes short."
        case .sixMonths: "You know your way around a mat."
        case .overYear: "You will know most of these poses."
        }
    }
}
