import Foundation

/// A class about to play, and the program day it counts for, if any.
struct ClassLaunch: Identifiable {
    let id = UUID()
    let stretchClass: StretchClass
    var programID: String?
    var programDay: Int?
}
