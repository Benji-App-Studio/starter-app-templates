import SwiftData
import SwiftUI

/// Logging a mood: six faces in a ring around the question, then the chosen face on a card with a
/// painted stroke under its name, the feeling and impact chips, and Save.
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
            .navigationTitle(mood == nil ? "" : Date.now.formatted(.dateTime.month(.twoDigits).day(.twoDigits)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if mood != nil {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Close", systemImage: "xmark") { dismiss() }
                    }
                }
            }
            .toolbarVisibility(mood == nil ? .hidden : .visible, for: .navigationBar)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if mood == nil {
                    // On the faces, close is a quiet circled X under the ring.
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(Theme.Typeface.bodyStrong)
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            .overlay(Circle().stroke(Theme.ink.opacity(0.6), lineWidth: Theme.Line.hairline * 1.5))
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Close")
                    .padding(.bottom, Theme.Spacing.xl)
                } else if let mood {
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

    /// The six faces in a ring around the question, each a step around the clock from the last.
    private var faces: some View {
        let moods = Mood.allCases
        let radius = Theme.Size.moodRing / 2 - Theme.Size.moodFace
        return ZStack {
            Text(MoodConfig.prompt)
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .frame(width: radius * 1.1)
                .background(alignment: .bottom) { brush(Theme.accent).offset(y: Theme.Spacing.xxs) }
            ForEach(Array(moods.enumerated()), id: \.element) { index, item in
                let angle = Angle.degrees(Double(index) / Double(moods.count) * 360 - 90)
                Button { mood = item } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        Image(item.asset).resizable().scaledToFit()
                            .frame(width: Theme.Size.moodFace + Theme.Spacing.md, height: Theme.Size.moodFace + Theme.Spacing.md)
                            .shadow(color: item.color.opacity(0.35), radius: 8, y: 4)
                        Text(item.title).font(Theme.Typeface.captionStrong).foregroundStyle(Theme.secondary)
                    }
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .offset(x: cos(angle.radians) * radius, y: sin(angle.radians) * radius)
            }
        }
        .frame(width: Theme.Size.moodRing, height: Theme.Size.moodRing)
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Size.moodRingTop)
    }

    /// A soft painted stroke laid under a word, tilted a touch like a highlighter.
    private func brush(_ color: Color) -> some View {
        Capsule()
            .fill(color.opacity(0.28))
            .frame(height: Theme.Spacing.sm)
            .rotationEffect(.degrees(-3))
            .padding(.horizontal, -Theme.Spacing.xs)
            .accessibilityHidden(true)
    }

    private func reasons(_ mood: Mood) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(Date.now.formatted(date: .omitted, time: .shortened))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Button { self.mood = nil } label: {
                    Image(mood.asset).resizable().scaledToFit()
                        .frame(width: Theme.Size.moodFaceLarge, height: Theme.Size.moodFaceLarge)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("\(mood.title). Change mood")
                Text(mood.title)
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .background(alignment: .bottom) { brush(mood.color) }
            }
            .padding(.vertical, Theme.Spacing.lg)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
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
