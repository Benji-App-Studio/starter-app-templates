import SwiftUI

/// The light in Noa's studio. The app follows the real time of day, so the room you open in the
/// evening is an evening room. Each one is a picture in the asset catalog, `room-<hour>`, with every
/// object in the same place, so one can melt into another.
enum RoomHour: String, CaseIterable {
    case morning, day, evening, night

    init(at date: Date, calendar: Calendar = .current) {
        switch calendar.component(.hour, from: date) {
        case 5..<11: self = .morning
        case 11..<17: self = .day
        case 17..<21: self = .evening
        default: self = .night
        }
    }

    var picture: String { "room-\(rawValue)" }

    /// The one colour the floor becomes at the bottom of the picture, so the room can go on below it.
    var floor: Color {
        switch self {
        case .morning: Color(light: 0xEDC6A7, dark: 0xEDC6A7)
        case .day: Color(light: 0xDDCDC0, dark: 0xDDCDC0)
        case .evening: Color(light: 0x9C5450, dark: 0x9C5450)
        case .night: Color(light: 0x3F2C37, dark: 0x3F2C37)
        }
    }

    /// True when words on the floor have to be light.
    var isDim: Bool { self == .evening || self == .night }

    var greeting: String {
        switch self {
        case .morning: "Good morning"
        case .day: "Good afternoon"
        case .evening, .night: "Good evening"
        }
    }

    // MARK: Words and buttons that stand on the floor

    var ink: Color { isDim ? Theme.Player.ink : Color(light: 0x2B1B33, dark: 0x2B1B33) }
    var secondary: Color { isDim ? Color(light: 0xEBDDE6, dark: 0xEBDDE6) : Color(light: 0x55405C, dark: 0x55405C) }
    var button: Color { isDim ? Theme.Player.ink : Color(light: 0x6B3479, dark: 0x6B3479) }
    var onButton: Color { isDim ? Color(light: 0x2B1B33, dark: 0x2B1B33) : .white }
}
