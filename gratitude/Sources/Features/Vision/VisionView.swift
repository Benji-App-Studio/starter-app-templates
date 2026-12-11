import SwiftData
import SwiftUI

/// The fourth tab: a vision board of the person's own photos, in sections, with captions.
/// The board name opens the switcher; Play shows the board as a slow reel.
struct VisionView: View {
    @Environment(AppModel.self) private var model
    @Environment(Router.self) private var router
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \VisionBoard.createdAt) private var boards: [VisionBoard]
    @State private var setsUp = false
    @State private var switches = false
    @State private var plays = false
    @State private var addsSection = false
    @State private var toast: Toast?

    var body: some View {
        NavigationStack {
            ScrollView {
                if let board {
                    VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                        boardHeader(board)
                        ForEach(board.sortedSections) { section in
                            VisionSectionView(section: section, toast: $toast)
                                .transition(Motion.rowTransition(reduceMotion: reduceMotion))
                        }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, 96)
                    .animation(Motion.list, value: board.sections.count)
                } else {
                    EmptyState(
                        art: "art-vision-empty",
                        title: "Picture the life you want",
                        message: "Make a board of your own photos for the goals you are working toward.",
                        actionTitle: "Create my vision board"
                    ) { setsUp = true }
                    .padding(.horizontal, Theme.Spacing.gutter)
                }
            }
            .background(Backdrop())
            .overlay(alignment: .bottomTrailing) {
                if board != nil {
                    FloatingButton(title: "New section") { addsSection = true }
                        .padding(Theme.Spacing.gutter)
                }
            }
            .tabHeader("Vision Board")
            .toolbar {
                if let board, board.photoCount > 0 {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Play board", systemImage: "play.fill") { plays = true }
                    }
                }
            }
            .toast($toast)
            .sheet(isPresented: $setsUp) {
                VisionSetup { name, sections in createBoard(name: name, sections: sections) }
            }
            .sheet(isPresented: $switches) {
                BoardSwitcher(currentID: board?.boardID) { newBoard in
                    switches = false
                    if newBoard {
                        Task {
                            try? await Task.sleep(for: .milliseconds(400))
                            startNewBoard()
                        }
                    }
                }
            }
            .sheet(isPresented: $addsSection) {
                SectionPicker(existing: board?.sections.map(\.name) ?? []) { names in
                    addSections(names)
                }
            }
            .fullScreenCover(isPresented: $plays) {
                if let board { VisionReel(board: board) }
            }
        }
    }

    private var board: VisionBoard? {
        boards.first { $0.boardID == model.currentBoardID } ?? boards.first
    }

    private func boardHeader(_ board: VisionBoard) -> some View {
        Button { switches = true } label: {
            HStack(spacing: Theme.Spacing.xs) {
                Text(board.name)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                Image(systemName: "chevron.down.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Theme.accent)
            }
            .frame(minHeight: Theme.Size.tapTarget)
        }
        .buttonStyle(PressStyle())
        .accessibilityHint("Switch boards")
    }

    private func startNewBoard() {
        if !model.isPremium && boards.count >= PaywallConfig.freeBoards {
            router.showsPaywall = true
        } else {
            setsUp = true
        }
    }

    private func createBoard(name: String, sections: [String]) {
        let board = VisionBoard(name: name)
        context.insert(board)
        board.sections = sections.enumerated().map { VisionSection(name: $1, order: $0) }
        model.currentBoardID = board.boardID
    }

    private func addSections(_ names: [String]) {
        guard let board else { return }
        let start = (board.sections.map(\.order).max() ?? -1) + 1
        for (offset, name) in names.enumerated() {
            board.sections.append(VisionSection(name: name, order: start + offset))
        }
    }
}
