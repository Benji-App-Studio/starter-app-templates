import SwiftData
import SwiftUI

/// Every board, the current one ticked. New board is Premium after the first.
struct BoardSwitcher: View {
    let currentID: String?
    let close: (_ wantsNewBoard: Bool) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Query(sort: \VisionBoard.createdAt) private var boards: [VisionBoard]
    @State private var deleting: VisionBoard?
    @State private var confirmsDelete = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(boards) { board in
                        Button {
                            model.currentBoardID = board.boardID
                            close(false)
                        } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                    Text(board.name)
                                        .font(Theme.Typeface.headline)
                                        .foregroundStyle(Theme.ink)
                                    Text("\(board.sections.count) sections · \(board.photoCount) photos")
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.secondary)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                if board.boardID == currentID {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Theme.accent)
                                        .accessibilityLabel("Current board")
                                }
                            }
                            .frame(minHeight: Theme.Size.tapTarget)
                        }
                        .swipeActions {
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                deleting = board
                                confirmsDelete = true
                            }
                        }
                    }
                }
                Section {
                    Button { close(true) } label: {
                        HStack {
                            Label("New board", systemImage: "plus")
                            Spacer()
                            if !model.isPremium && boards.count >= PaywallConfig.freeBoards {
                                LockBadge()
                            }
                        }
                        .frame(minHeight: Theme.Size.tapTarget)
                    }
                }
            }
            .navigationTitle("Your boards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close", systemImage: "xmark") { close(false) }
                }
            }
            .confirmationDialog("Delete \u{201C}\(deleting?.name ?? "")\u{201D}?", isPresented: $confirmsDelete,
                                titleVisibility: .visible, presenting: deleting) { board in
                Button("Delete board", role: .destructive) {
                    context.delete(board)
                    deleting = nil
                }
            } message: { _ in
                Text("Its sections and photos are removed from this phone.")
            }
        }
        .presentationDetents([.medium, .large])
    }
}
