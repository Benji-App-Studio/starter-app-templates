import SwiftUI

/// Picking a habit to add: what fits the person's goals first, then every group, or an own one. Each
/// choice opens the editor filled in.
struct NewHabitView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Nil shows the habits for the person's goals.
    @State private var category: HabitCategory?
    @State private var path: [Choice] = []

    private enum Choice: Hashable {
        case preset(HabitPreset), own
    }

    private var goals: [Goal] { Goal.chosen(in: model.answers) }

    private var presets: [HabitPreset] {
        category.map(HabitPresets.presets) ?? goals.flatMap(\.presets)
    }

    private var message: String {
        category?.subtitle ?? "For what you want more of. Change that on You."
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    groups
                    Text(message)
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    ZStack(alignment: .top) {
                        VStack(spacing: Theme.Spacing.xs) {
                            ForEach(presets) { preset in
                                Button { path.append(.preset(preset)) } label: { PresetRow(preset: preset) }
                                    .buttonStyle(PressStyle())
                            }
                        }
                        .id(category)
                        .transition(Motion.words(reduceMotion: reduceMotion))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: "Make my own") { path.append(.own) }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
            .navigationTitle("New habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close", systemImage: "xmark") { dismiss() }.tint(Theme.ink) }
            }
            .navigationDestination(for: Choice.self) { choice in
                switch choice {
                case .preset(let preset): HabitEditorView(preset: preset) { dismiss() }
                case .own: HabitEditorView(preset: nil) { dismiss() }
                }
            }
        }
        .onAppear { if goals.isEmpty { category = .starters } }
        .sensoryFeedback(.selection, trigger: category)
    }

    private var groups: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                if !goals.isEmpty { Chip(title: "For you", isSelected: category == nil) { choose(nil) } }
                ForEach(HabitCategory.allCases) { item in
                    Chip(title: item.title, isSelected: category == item) { choose(item) }
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    private func choose(_ next: HabitCategory?) {
        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { category = next }
    }
}
