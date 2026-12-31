import SwiftUI

/// Achievements on the Activity tab. Some are earned automatically from sessions and photos; the
/// flexibility milestones are reported by the stretcher, since only they can see their split.
enum AchievementKind: String, CaseIterable, Identifiable, Codable, Sendable {
    // Earned
    case firstClass, threeDays, sevenDays, tenClasses, hundredPoints, firstPhoto, programDone, fiftyClasses, everyColor
    // Reported
    case leftSplit, rightSplit, middleSplit, touchToes, palmsFlat, deepSquat

    var id: String { rawValue }

    var isReported: Bool {
        switch self {
        case .leftSplit, .rightSplit, .middleSplit, .touchToes, .palmsFlat, .deepSquat: true
        default: false
        }
    }

    static var reportable: [AchievementKind] { allCases.filter(\.isReported) }
    static var earnable: [AchievementKind] { allCases.filter { !$0.isReported } }

    var title: String {
        switch self {
        case .firstClass: "First class"
        case .threeDays: "Three days in a row"
        case .sevenDays: "A week in a row"
        case .tenClasses: "Ten classes"
        case .hundredPoints: "100 points"
        case .firstPhoto: "First progress photo"
        case .programDone: "Program finished"
        case .fiftyClasses: "Fifty classes"
        case .everyColor: "Every color"
        case .leftSplit: "Left split"
        case .rightSplit: "Right split"
        case .middleSplit: "Middle split"
        case .touchToes: "Touched my toes"
        case .palmsFlat: "Palms flat on the floor"
        case .deepSquat: "Deep squat"
        }
    }

    var detail: String {
        switch self {
        case .firstClass: "Do your first class"
        case .threeDays: "Stretch three days running"
        case .sevenDays: "Stretch seven days running"
        case .tenClasses: "Do ten classes"
        case .hundredPoints: "Earn 100 points"
        case .firstPhoto: "Add a progress photo"
        case .programDone: "Finish every day of a program"
        case .fiftyClasses: "Do fifty classes"
        case .everyColor: "Do a class of each kind"
        default: "Reported by you"
        }
    }

    /// The yarn of its patch.
    var thread: Color {
        switch self {
        case .firstClass, .touchToes: ClassCategory.flexibility.thread
        case .threeDays, .palmsFlat, .fiftyClasses: ClassCategory.mobility.thread
        case .sevenDays, .leftSplit: ClassCategory.splits.thread
        case .tenClasses, .deepSquat: ClassCategory.backCare.thread
        case .hundredPoints, .rightSplit: ClassCategory.recovery.thread
        case .firstPhoto, .everyColor: ClassCategory.desk.thread
        case .programDone, .middleSplit: ClassCategory.relax.thread
        }
    }

    var symbol: String {
        switch self {
        case .firstClass: "sparkle"
        case .threeDays: "flame"
        case .sevenDays: "flame.fill"
        case .tenClasses: "10.circle"
        case .hundredPoints: "bolt.fill"
        case .firstPhoto: "camera"
        case .programDone: "flag.checkered"
        case .fiftyClasses: "50.circle"
        case .everyColor: "paintpalette"
        case .leftSplit, .rightSplit: "figure.gymnastics"
        case .middleSplit: "figure.cooldown"
        case .touchToes: "figure.flexibility"
        case .palmsFlat: "hand.raised"
        case .deepSquat: "figure.strengthtraining.functional"
        }
    }
}
