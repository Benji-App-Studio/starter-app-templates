import SwiftUI

/// Every move of the workout, opened from the panel at the bottom of the player: what is done, what
/// is on now and what comes next. Tapping a move goes to it and waits for Start. The workout keeps
/// running behind the sheet, so looking ahead costs no time.
struct MovesSheet: View {
    let player: WorkoutPlayer
    @Environment(\.dismiss) private var dismiss
    @State private var info: Move?

    /// The moves of each round, as places in the player's phases.
    private var rounds: [(number: Int, positions: [Int])] {
        (1...max(1, player.launch.rounds)).map { round in
            (round, player.phases.indices.filter { player.phases[$0].kind == .work && player.phases[$0].round == round })
        }
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { reader in
                List {
                    ForEach(rounds, id: \.number) { round in
                        Section {
                            ForEach(round.positions, id: \.self) { position in
                                MovesSheetRow(
                                    move: player.phases[position].move,
                                    partner: player.launch.partner,
                                    state: state(of: position),
                                    onGo: { go(to: position) },
                                    onInfo: { info = player.phases[position].move }
                                )
                                .id(position)
                            }
                        } header: {
                            if player.launch.rounds > 1 {
                                Text("Round \(round.number)")
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                    .textCase(nil)
                            }
                        }
                    }
                }
                .contentMargins(.top, Theme.Spacing.sm, for: .scrollContent)
                .scrollContentBackground(.hidden)
                .background(Theme.background)
                .onAppear { reader.scrollTo(player.shownPosition, anchor: .center) }
            }
            .navigationTitle("\(player.movesDone) of \(player.totalWorkPhases) done")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .animation(Motion.quick, value: player.shownPosition)
        .sheet(item: $info) { move in
            MoveInfoSheet(move: move, partner: player.launch.partner)
        }
    }

    private func state(of position: Int) -> MovesSheetRow.State {
        if position == player.shownPosition { return player.phase?.kind == .work ? .now : .next }
        if player.donePositions.contains(position) { return .done }
        if position == player.nextPosition, player.phase?.kind == .work { return .next }
        return .later
    }

    private func go(to position: Int) {
        player.go(to: position)
        dismiss()
    }
}
