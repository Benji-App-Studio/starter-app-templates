import SwiftUI

/// After the paywall: the optional calories step, then Noa's recommended program to join.
struct SetupView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = Page.calories

    enum Page { case calories, program }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            switch page {
            case .calories:
                CaloriesStep { withAnimation(Motion.step) { page = .program } }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            case .program:
                ProgramOfferStep { model.setupDone = true }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
    }
}
