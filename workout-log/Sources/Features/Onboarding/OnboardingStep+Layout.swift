import Foundation

/// How each step sits in the frame: which chrome it shows and which progress chapter it fills.
extension OnboardingStep {
    static let tour: [OnboardingStep] = [.featureRanks, .featureBody, .featurePlan, .featureAllInOne]

    /// The thin progress bar restarts for each chapter, like the reference.
    static let chapters: [[OnboardingStep]] = [
        [.hello, .intro, .name, .experience, .goal, .rightPlace, .attribution, .otherApps, .goodHands,
         .sex, .age, .height, .weight],
        [.journeyOne, .journeyTwo, .avatarMeet, .avatarReflect, .avatarOwn, .avatarPick, .lookingGood],
        [.targetWeight, .realistic, .pace, .blockers, .gotYou, .diet, .potential, .location, .equipment,
         .lastMuscles, .duration, .frequency, .notifications, .benefits],
    ]

    /// Back arrow and progress bar on top.
    var showsHeader: Bool {
        Self.chapters.contains { $0.contains(self) }
    }

    /// Looking good shows the back arrow without the bar.
    var showsProgress: Bool { self != .lookingGood }

    /// 0…1 through this step's chapter.
    var progress: Double {
        guard let chapter = Self.chapters.first(where: { $0.contains(self) }),
              let index = chapter.firstIndex(of: self) else { return 0 }
        return Double(index + 1) / Double(chapter.count)
    }

    /// Pages that move on by themselves. Back skips over them so it never lands on one.
    var isAutomatic: Bool {
        self == .commit || self == .welcomeSplash || self == .loader
    }

    /// No pinned button: these pages advance on a gesture or a timer.
    var hasDock: Bool { !isAutomatic }
}
