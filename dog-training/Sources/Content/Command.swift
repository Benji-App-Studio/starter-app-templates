import Foundation

/// A command from `Resources/Content/commands.json`: what it is, how hard, what you need and the
/// steps. `group` is the onboarding page it is asked on ("basic" or "more").
nonisolated struct Command: Codable, Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let summary: String
    /// 1 easy, 2 medium, 3 advanced.
    let level: Int
    let minutes: Int
    let equipment: [String]
    let pose: MascotPose
    let steps: [LessonPage]
    let group: String

    var levelTitle: String {
        switch level {
        case 1: "Easy"
        case 2: "Medium"
        default: "Advanced"
        }
    }
}
