import SwiftUI
import SwiftData

/// Every program as a mat: yours first, then the challenge, then the others.
struct ProgramsView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [ClassSession]

    var body: some View {
        let stats = StretchStats(sessions: sessions)
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(ordered) { program in
                    ProgramCard(program: program, completed: stats.completedDays(of: program.id), label: label(for: program),
                                source: "programs")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .navigationTitle("Programs")
        .toolbarTitleDisplayMode(.inlineLarge)
    }

    private var ordered: [StretchProgram] {
        let mine = Catalog.programs.filter { $0.id == model.activeProgramID }
        let others = Catalog.programs.filter { $0.id != model.activeProgramID }
        return mine + others.filter(\.isChallenge) + others.filter { !$0.isChallenge }
    }

    private func label(for program: StretchProgram) -> String? {
        if program.id == model.activeProgramID { return "My program" }
        return program.isChallenge ? "Challenge" : nil
    }
}
