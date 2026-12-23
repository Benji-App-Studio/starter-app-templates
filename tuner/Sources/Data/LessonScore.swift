import Foundation

/// Stars for a finished lesson from how many of its notes and chords the tuner heard: all of them
/// 3, at least half 2, fewer 1. A lesson with nothing to play earns 3.
enum LessonScore {
    static func stars(heard: Int, of playSteps: Int) -> Int {
        guard playSteps > 0 else { return 3 }
        if heard >= playSteps { return 3 }
        return heard * 2 >= playSteps ? 2 : 1
    }
}
