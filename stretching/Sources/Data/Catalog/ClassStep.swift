import Foundation

/// One pose in a class and how long it is held at the intermediate level.
struct ClassStep: Hashable, Sendable {
    let poseID: String
    let seconds: Int

    init(_ poseID: String, _ seconds: Int) {
        self.poseID = poseID
        self.seconds = seconds
    }
}
