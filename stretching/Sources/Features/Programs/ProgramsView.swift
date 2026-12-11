import SwiftData
import SwiftUI

/// The challenge at the top, then every program with your progress in it.
struct ProgramsView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [ClassSession]

    private var stats: StretchStats { StretchStats(sessions: sessions) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if let challenge = Catalog.challenge {
                    ChallengeCard(program: challenge, done: stats.completedDays(of: challenge.id).count)
                }
                SectionHeader(title: "Health programs")
                ForEach(Catalog.programs.filter { !$0.isChallenge }) { program in
                    NavigationLink(value: program) {
                        ProgramCard(program: program, done: stats.completedDays(of: program.id).count,
                                    isActive: model.activeProgramID == program.id,
                                    isLocked: !model.isUnlocked(program))
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .navigationTitle("Programs")
        .toolbarTitleDisplayMode(.inlineLarge)
    }
}
