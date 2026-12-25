import Foundation

/// Every trophy the app can award. Each has art and exactly one place in the code that unlocks it.
nonisolated enum Trophy: String, CaseIterable, Identifiable, Sendable {
    case freshStart, winningTrial, royal, firstCheckIn, motivatedStrong, firstBreath
    case firstRead, curiousExplorer, shareExperience, stayAlert, firstChallenge, piggy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .freshStart: "A fresh start"
        case .winningTrial: "The winning trial"
        case .royal: "Royalty"
        case .firstCheckIn: "Checked in"
        case .motivatedStrong: "Motivated and strong"
        case .firstBreath: "First breath"
        case .firstRead: "First read"
        case .curiousExplorer: "Curious explorer"
        case .shareExperience: "Share your experience"
        case .stayAlert: "Stay alert"
        case .firstChallenge: "Challenge accepted"
        case .piggy: "Piggy bank"
        }
    }

    /// "You won this trophy by…"
    var reason: String {
        switch self {
        case .freshStart: "committing to quitting smoking. Congratulations!"
        case .winningTrial: "starting your Premium trial."
        case .royal: "wearing the crown on your avatar."
        case .firstCheckIn: "completing your first daily check-in."
        case .motivatedStrong: "overcoming your first craving."
        case .firstBreath: "finishing your first breathing exercise."
        case .firstRead: "reading your first article."
        case .curiousExplorer: "reading \(ProgramConfig.explorerArticles) articles."
        case .shareExperience: "writing your first post in the Circle."
        case .stayAlert: "turning on your daily reminder."
        case .firstChallenge: "setting your first challenge."
        case .piggy: "saving your first \(Int(ProgramConfig.piggyTarget)) in your currency by not buying cigarettes."
        }
    }

    var art: Art {
        switch self {
        case .freshStart: .trophySprout
        case .winningTrial: .trophyTicket
        case .royal: .trophyCrown
        case .firstCheckIn: .trophyCalendar
        case .motivatedStrong: .trophyShield
        case .firstBreath: .trophyWind
        case .firstRead: .trophyBook
        case .curiousExplorer: .trophyBooks
        case .shareExperience: .trophyBubble
        case .stayAlert: .trophySun
        case .firstChallenge: .trophyFlag
        case .piggy: .trophyPiggy
        }
    }
}
