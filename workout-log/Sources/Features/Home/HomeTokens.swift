import SwiftUI

/// Sizes only Home uses.
extension Theme.Size {
    /// A Getting Started card's width as a share of the screen, so the next card peeks in.
    static let homeCarouselShare: CGFloat = 0.86
    /// The shortest a hero card on Home may be, so the carousel cards line up.
    static let homeHeroCard: CGFloat = 196
    /// Kip beside the custom workout.
    static let homeWorkoutMascot: CGFloat = 96
    /// How many exercise names the custom workout card lists before "and N more".
    static let homeWorkoutLines = 4
    /// The half-ring gauge on the weight goal card.
    static let goalGauge: CGFloat = 116
    /// The spark bars on the recent workouts card.
    static let homeSparkHeight: CGFloat = 44
    static let sparkBar: CGFloat = 6
    /// How many workouts the recent workouts card covers.
    static let recentWorkouts = 14
}
