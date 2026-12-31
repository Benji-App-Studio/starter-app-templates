import SwiftData
import SwiftUI

/// Every command in a grid, with chips for favourites, level, in progress and mastered.
struct CommandsCatalogView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query private var mastered: [MasteredCommand]
    @Query private var sessions: [TrainingSession]
    @State private var filter: CommandFilter = .all

    private var masteredIDs: Set<String> { Set(mastered.map(\.commandID)) }
    private var trainedIDs: Set<String> { Set(sessions.map(\.commandID)) }

    private var commands: [Command] {
        Library.commands.filter { command in
            switch filter {
            case .all: true
            case .favorites: model.favorites.contains(command.id)
            case .easy: command.level == 1
            case .medium: command.level == 2
            case .advanced: command.level == 3
            case .inProgress: trainedIDs.contains(command.id) && !masteredIDs.contains(command.id)
            case .mastered: masteredIDs.contains(command.id)
            }
        }
    }

    private var emptyMessage: String {
        switch filter {
        case .favorites: "Tap the heart on a command to keep it here."
        case .inProgress: "Commands you've trained show up here until they're mastered."
        case .mastered: "Commands your dog knows show up here."
        case .all, .easy, .medium, .advanced: ""
        }
    }

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: typeSize.isAccessibilitySize ? 1 : 2)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(CommandFilter.allCases) { option in
                            Chip(title: option.title, isSelected: filter == option, look: .filter) { filter = option }
                        }
                    }
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
                if commands.isEmpty {
                    EmptyState(pose: .sit, title: "Nothing here yet", message: emptyMessage)
                } else {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                        ForEach(commands) { command in
                            NavigationLink(value: Route.command(command.id)) {
                                CommandCard(command: command, isMastered: masteredIDs.contains(command.id), width: nil)
                            }
                            .buttonStyle(PressStyle())
                        }
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
            .animation(Motion.unfold, value: filter)
        }
        .background(Theme.background)
        .navigationTitle("Commands")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: filter)
    }
}
