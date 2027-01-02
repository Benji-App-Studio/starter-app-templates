import SwiftUI

/// The sky behind the line: morning at the top of the page, night at the bottom.
enum Sky {
    private struct Hour {
        let minute: Double
        let light: UInt32
        let dark: UInt32
    }

    private static let hours: [Hour] = [
        Hour(minute: 0, light: 0x262B5E, dark: 0x0E1024),
        Hour(minute: 270, light: 0x5A5C99, dark: 0x17193A),
        Hour(minute: 345, light: 0xF7D9C9, dark: 0x3A2C3F),
        Hour(minute: 450, light: 0xFBE9CF, dark: 0x332F42),
        Hour(minute: 600, light: 0xDCEEF6, dark: 0x1D2F47),
        Hour(minute: 870, light: 0xCFE7F5, dark: 0x1B2E49),
        Hour(minute: 1050, light: 0xFBE3C6, dark: 0x3B3044),
        Hour(minute: 1170, light: 0xF4CFCB, dark: 0x392A45),
        Hour(minute: 1260, light: 0xCDBFE2, dark: 0x272347),
        Hour(minute: 1335, light: 0x454886, dark: 0x171A3A),
        Hour(minute: 1440, light: 0x262B5E, dark: 0x0E1024),
    ]

    static func color(at minute: Int) -> Color {
        let steady = steady(minute)
        return Color(light: blend(at: steady, \.light), dark: blend(at: steady, \.dark))
    }

    /// Words on the bare sky: dark by day, pale at night.
    static func ink(at minute: Int) -> Color {
        Color(light: isNight(minute) ? 0xF6F1E4 : 0x23274A, dark: 0xF1EEF8)
    }

    static func isNight(_ minute: Int) -> Bool {
        let value = wrapped(minute)
        return value >= 1300 || value < 290
    }

    /// At dusk and dawn there is a purple on which neither dark nor pale words can be read. The sky
    /// steps over it.
    private static func steady(_ minute: Int) -> Int {
        let value = wrapped(minute)
        switch value {
        case 262..<290: return 262
        case 290..<315: return 315
        case 1283..<1300: return 1283
        case 1300..<1322: return 1322
        default: return value
        }
    }

    private static func wrapped(_ minute: Int) -> Int { ((minute % 1440) + 1440) % 1440 }

    private static func blend(at minute: Int, _ look: KeyPath<Hour, UInt32>) -> UInt32 {
        let value = Double(wrapped(minute))
        guard let next = hours.firstIndex(where: { $0.minute > value }), next > 0 else { return hours[0][keyPath: look] }
        let from = hours[next - 1], to = hours[next]
        let part = (value - from.minute) / (to.minute - from.minute)
        func channel(_ shift: UInt32) -> UInt32 {
            let a = Double((from[keyPath: look] >> shift) & 0xFF), b = Double((to[keyPath: look] >> shift) & 0xFF)
            return UInt32((a + (b - a) * part).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }
}
