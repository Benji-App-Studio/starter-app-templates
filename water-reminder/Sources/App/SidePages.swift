import SwiftUI

/// Days, Friends and Me. They lie side by side behind the water and slide.
struct SidePages: View {
    let book: DayBook
    @Environment(Navigator.self) private var navigator
    @Environment(WaterBody.self) private var water
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch navigator.page {
            case .today: EmptyView()
            case .days: DaysView(book: book).transition(slide)
            case .friends: FriendsView(book: book, onJump: jump).transition(slide)
            case .me: MeView().transition(slide)
            }
        }
    }

    private var slide: AnyTransition {
        guard !reduceMotion, water.isMoving else { return .opacity }
        let right = navigator.direction > 0
        return .asymmetric(insertion: .move(edge: right ? .trailing : .leading), removal: .move(edge: right ? .leading : .trailing))
    }

    /// Back to Today, and the friend jumps in there.
    private func jump(_ critter: Critter) {
        navigator.sheet = nil
        navigator.go(.today, water: water) { water.welcome(critter) }
    }
}
