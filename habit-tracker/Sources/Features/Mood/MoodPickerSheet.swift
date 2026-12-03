import SwiftData
import SwiftUI

/// Logging a mood: six faces, then the chosen face large with feeling and impact chips, then Save.
struct MoodPickerSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var mood: Mood?
    @State private var feelings: Set<String> = []
    @State private var impacts: Set<String> = []
    @State private var note = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.xl) {
                    if let mood {
                        reasons(mood)
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    } else {
                        faces
                            .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
                .animation(Motion.step, value: mood)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let mood {
                    PrimaryButton(title: "Save") {
                        HabitActions.saveMood(mood, feelings: Array(feelings), impacts: Array(impacts), note: note, in: context)
                        model.moodsLogged += 1
                        dismiss()
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
                }
            }
        }
        .sensoryFeedback(.selection, trigger: mood)
        .sensoryFeedback(.selection, trigger: feelings.count + impacts.count)
    }

    private var faces: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Text(MoodConfig.prompt)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: 3), spacing: Theme.Spacing.lg) {
                ForEach(Mood.allCases) { item in
                    Button { mood = item } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            Image(item.asset).resizable().scaledToFit()
                                .frame(width: Theme.Size.moodFace + Theme.Spacing.md, height: Theme.Size.moodFace + Theme.Spacing.md)
                            Text(item.title).font(Theme.Typeface.label).foregroundStyle(Theme.ink)
                        }
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
            }
        }
        .padding(.top, Theme.Spacing.xl)
    }

    private func reasons(_ mood: Mood) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(Date.now.formatted(date: .abbreviated, time: .shortened))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Button { self.mood = nil } label: {
                    Image(mood.asset).resizable().scaledToFit()
                        .frame(width: Theme.Size.moodFaceLarge, height: Theme.Size.moodFaceLarge)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("\(mood.title). Change mood")
                Text(mood.title).font(Theme.Typeface.title).foregroundStyle(Theme.ink)
            }
            .frame(maxWidth: .infinity)
            Text(MoodConfig.reasonPrompt).font(Theme.Typeface.heading).foregroundStyle(Theme.ink)
            chips("Feelings", MoodConfig.feelings, selection: $feelings)
            chips("About", MoodConfig.impacts, selection: $impacts)
            TextField("Add a note", text: $note, axis: .vertical)
                .lineLimit(2...4)
                .font(Theme.Typeface.body)
                .card()
        }
    }

    private func chips(_ title: String, _ options: [String], selection: Binding<Set<String>>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title).font(Theme.Typeface.label).foregroundStyle(Theme.secondary)
            FlowLayout {
                ForEach(options, id: \.self) { option in
                    Chip(title: option, isSelected: selection.wrappedValue.contains(option)) {
                        if selection.wrappedValue.contains(option) {
                            selection.wrappedValue.remove(option)
                        } else {
                            selection.wrappedValue.insert(option)
                        }
                    }
                }
            }
        }
    }
}
