import SwiftData
import SwiftUI

/// Logging a mood: the face, and if the person wants, the feelings, the reason and a note.
struct MoodPickerSheet: View {
    @State private var mood: Mood
    @State private var feelings: Set<String> = []
    @State private var impacts: Set<String> = []
    @State private var note = ""

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(mood: Mood) {
        _mood = State(initialValue: mood)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    faces
                    chips("What did it feel like?", MoodConfig.feelings, selection: $feelings)
                    chips("What was it about?", MoodConfig.impacts, selection: $impacts)
                    TextField("Add a note", text: $note, axis: .vertical)
                        .lineLimit(2...5)
                        .font(Theme.Typeface.body)
                        .card()
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Theme.background)
            .navigationTitle("Mood")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                PrimaryButton(title: "Save", action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.sm)
                    .background(Theme.background)
            }
        }
        .presentationBackground(Theme.background)
        .sensoryFeedback(.selection, trigger: mood)
        .sensoryFeedback(.selection, trigger: feelings.count + impacts.count)
    }

    private var faces: some View {
        VStack(spacing: Theme.Spacing.md) {
            ZStack {
                StampIcon(icon: mood.asset, ink: mood.ink, size: Theme.Size.faceLarge)
                    .id(mood)
                    .transition(Motion.words(reduceMotion: reduceMotion))
            }
            Text(mood.title)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText())
            HStack(spacing: 0) {
                ForEach(Mood.allCases) { item in
                    Button {
                        withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { mood = item }
                    } label: {
                        StampIcon(icon: item.asset, ink: item.ink, size: 38)
                            .opacity(item == mood ? 1 : Theme.Opacity.disabled)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle(depth: 0.88))
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(item == mood ? .isSelected : [])
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func chips(_ title: String, _ options: [String], selection: Binding<Set<String>>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            FlowLayout {
                ForEach(options, id: \.self) { option in
                    Chip(title: option, isSelected: selection.wrappedValue.contains(option)) {
                        selection.wrappedValue.formSymmetricDifference([option])
                    }
                }
            }
        }
    }

    private func save() {
        HabitActions.saveMood(
            mood, feelings: MoodConfig.feelings.filter(feelings.contains), impacts: MoodConfig.impacts.filter(impacts.contains),
            note: note.trimmingCharacters(in: .whitespacesAndNewlines), in: context
        )
        dismiss()
    }
}
