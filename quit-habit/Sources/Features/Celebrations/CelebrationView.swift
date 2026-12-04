import SwiftUI

/// Whichever moment is next in the queue.
struct CelebrationView: View {
    let celebration: Celebration
    let onClose: () -> Void

    var body: some View {
        switch celebration {
        case .trophy(let trophy, let date):
            TrophyCelebrationView(trophy: trophy, date: date, onClose: onClose)
        case .goal(let goal):
            GoalCelebrationView(goal: goal, onClose: onClose)
        }
    }
}
