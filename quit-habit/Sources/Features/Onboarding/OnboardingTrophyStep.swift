import SwiftData
import SwiftUI

/// Onboarding's own trophy pages ("A fresh start", "The winning trial"): awarded on appear.
struct OnboardingTrophyStep: View {
    @Environment(\.modelContext) private var context
    let trophy: Trophy
    let onClose: () -> Void
    @State private var date = Date.now

    var body: some View {
        CelebrationView(moment: Moment(trophies: [TrophyWin(trophy: trophy, date: date)], goals: []), drawsSky: false, onClose: onClose)
            .onAppear(perform: award)
    }

    private func award() {
        TrophyAwarder.award(trophy, in: context, celebrations: nil, date: date, celebrate: false)
    }
}
