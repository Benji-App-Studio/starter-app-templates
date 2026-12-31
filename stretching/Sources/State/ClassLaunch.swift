import Foundation

/// What the player needs to run a class, and where it came from.
struct ClassLaunch: Identifiable {
    let id = UUID()
    let stretchClass: StretchClass
    var programID: String?
    var programDay: Int?
    /// Where the wall met the floor on the page that starts the class, so the room does not jump.
    var horizon: CGFloat?
}
