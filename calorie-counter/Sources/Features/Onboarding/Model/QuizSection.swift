import SwiftUI

/// The four chapters of the quiz. Each owns the chip, its progress segment and the tint a selected
/// card and the section's interstitials take.
enum QuizSection: Int, CaseIterable {
    case profile, environment, habits, needs

    var title: String {
        switch self {
        case .profile: "Goal & profile"
        case .environment: "Your environment"
        case .habits: "Your habits & behaviour"
        case .needs: "Your needs"
        }
    }

    /// Chip and progress fill.
    var color: Color {
        switch self {
        case .profile: Color(light: 0xE8604F, dark: 0xF47A6E)
        case .environment: Color(light: 0x4E9A47, dark: 0x74C26C)
        case .habits: Color(light: 0x3E9FD6, dark: 0x7CC6F2)
        case .needs: Color(light: 0x7A5CC7, dark: 0xA88CEB)
        }
    }

    /// Selected cards and feedback sheets.
    var selected: Color {
        switch self {
        case .profile: Color(light: 0xFDE8E4, dark: 0x3D2428)
        case .environment: Color(light: 0xE5F1E0, dark: 0x1F2E1F)
        case .habits: Color(light: 0xE6F4FC, dark: 0x172630)
        case .needs: Color(light: 0xEEE8FB, dark: 0x271F3A)
        }
    }

    /// Full-screen interstitial backgrounds.
    var tint: Color {
        switch self {
        case .profile: Color(light: 0xFFF1EC, dark: 0x2A1C21)
        case .environment: Color(light: 0xEAF2E4, dark: 0x1B261C)
        case .habits: Color(light: 0xEEF8FD, dark: 0x16212A)
        case .needs: Color(light: 0xF2EEFC, dark: 0x211B31)
        }
    }
}
