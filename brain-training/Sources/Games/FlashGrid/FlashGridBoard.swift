import SwiftUI

/// The grid. Lit tiles show in the memory colour, found tiles keep it, a wrong tap turns red, and
/// during the reveal the missed tiles show again as outlines.
struct FlashGridBoard: View {
    let game: FlashGridGame
    let isActive: Bool

    private let color = SkillCategory.memory.color

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs), count: game.side)
        VStack(spacing: Theme.Spacing.md) {
            Text(caption)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.onBoard)
                .contentTransition(.opacity)
                .frame(minHeight: Theme.Size.tapTarget)
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                ForEach(0..<(game.side * game.side), id: \.self) { cell in
                    Button { game.tap(cell) } label: {
                        tile(cell)
                    }
                    .buttonStyle(PressStyle())
                    .disabled(game.stage != .recall)
                    .accessibilityLabel("Tile \(cell / game.side + 1), \(cell % game.side + 1)")
                    .accessibilityIdentifier("cell-\(cell)")
                    .accessibilityAddTraits(game.found.contains(cell) ? .isSelected : [])
                    .accessibilityValue(stateLabel(cell))
                }
            }
            .aspectRatio(1, contentMode: .fit)
            .id(game.side)
        }
        .padding(Theme.Spacing.md)
        .motion(Motion.quick, value: game.stage)
        .motion(Motion.quick, value: game.found)
        .task(id: "\(game.round)-\(game.stage)-\(isActive)") { await runBoard() }
    }

    private var caption: String {
        switch game.stage {
        case .showing: "Remember the lit tiles"
        case .recall: "Tap the \(game.lit.count - game.found.count) tiles left"
        case .reveal: game.miss == nil ? "Level cleared!" : "Not quite. Try this level again"
        }
    }

    private func tile(_ cell: Int) -> some View {
        let showLit = game.stage == .showing && game.lit.contains(cell)
        let isFound = game.found.contains(cell)
        let isMiss = game.miss == cell
        let isMissed = game.stage == .reveal && game.miss != nil && game.lit.contains(cell) && !isFound
        let fill: Color = isMiss ? Theme.danger : (showLit || isFound) ? color : Theme.boardCell
        return RoundedRectangle(cornerRadius: Theme.Radius.small)
            .fill(fill)
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.small)
                    .strokeBorder(isMissed ? color : .clear, lineWidth: 3)
            }
            .aspectRatio(1, contentMode: .fit)
            .contentShape(.rect)
    }

    /// Lit tiles are told apart by more than colour: VoiceOver (and test tools) read the state.
    private func stateLabel(_ cell: Int) -> String {
        if game.miss == cell { return "wrong" }
        if game.found.contains(cell) { return "found" }
        switch game.stage {
        case .showing: return game.lit.contains(cell) ? "lit" : ""
        case .reveal: return game.lit.contains(cell) ? "missed" : ""
        case .recall: return ""
        }
    }

    /// Shows the tiles, switches to recall, and moves on after a reveal. A pause cancels the
    /// wait, and the show starts over on resume.
    private func runBoard() async {
        guard isActive else { return }
        switch game.stage {
        case .showing:
            try? await Task.sleep(for: .seconds(game.showSeconds))
            guard !Task.isCancelled else { return }
            game.startRecall()
        case .reveal:
            try? await Task.sleep(for: .seconds(1.2))
            guard !Task.isCancelled else { return }
            game.next()
        case .recall:
            break
        }
    }
}
