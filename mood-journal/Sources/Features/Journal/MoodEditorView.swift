import PhotosUI
import SwiftData
import SwiftUI

/// A mood card: when, a note, the mood on a five-stop slider, feelings, activities and a photo.
/// Several cards a day are fine.
struct MoodEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(ToastCenter.self) private var toasts
    let checkIn: CheckIn?

    @State private var date = Date.now
    @State private var level = 2.0
    @State private var note = ""
    @State private var feelings: [String] = []
    @State private var activities: [String] = []
    @State private var photo: Data?
    @State private var photoItem: PhotosPickerItem?
    @State private var picksPhoto = false
    @State private var picksDate = false
    @State private var picksFeelings = false
    @State private var picksActivities = false

    var body: some View {
        let mood = Mood(clamping: Int(level.rounded()))
        VStack(spacing: 0) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close") { dismiss() }
                Spacer()
                Button { picksDate = true } label: {
                    Label(dateLabel, systemImage: "chevron.down")
                        .labelStyle(TrailingIconLabel())
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget - 4)
                        .background(Theme.card, in: .capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Date, \(dateLabel)")
                Spacer()
                Color.clear.frame(width: Theme.Size.tapTarget, height: 1)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    moodPicker(mood)
                    section("Your note") {
                        TextField("Add a note...", text: $note, axis: .vertical)
                            .font(Theme.Typeface.body)
                            .lineLimit(3...8)
                            .card(padding: Theme.Spacing.md, radius: Theme.Radius.control)
                    }
                    section("Which words can describe your feelings?", add: { picksFeelings = true }) {
                        if !feelings.isEmpty {
                            FlowLayout(spacing: Theme.Spacing.xs) {
                                ForEach(feelings, id: \.self) { word in
                                    Chip(title: word, isOn: true) { feelings.removeAll { $0 == word } }
                                }
                            }
                        }
                    }
                    section("What have you been up to?", add: { picksActivities = true }) {
                        if !activities.isEmpty {
                            FlowLayout(spacing: Theme.Spacing.xs) {
                                ForEach(activities.compactMap(Activity.named), id: \.id) { activity in
                                    Label(activity.title, systemImage: activity.symbol)
                                        .font(Theme.Typeface.subheadline)
                                        .foregroundStyle(Theme.Tint.skyInk)
                                        .padding(.horizontal, Theme.Spacing.sm)
                                        .frame(minHeight: Theme.Size.tapTarget - 8)
                                        .background(Theme.Tint.sky, in: .capsule)
                                }
                            }
                        }
                    }
                    photoSection
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            PrimaryButton(title: "Save card", action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .paperBackground()
        .photosPicker(isPresented: $picksPhoto, selection: $photoItem, matching: .images)
        .onAppear(perform: load)
        .task(id: photoItem) {
            if let data = await PhotoLoader.load(photoItem) { photo = data }
        }
        .sheet(isPresented: $picksDate) {
            DateSheet(date: $date)
        }
        .sheet(isPresented: $picksFeelings) {
            FeelingsSheet(selected: $feelings).toastHost()
        }
        .sheet(isPresented: $picksActivities) {
            ActivitiesSheet(selected: $activities)
        }
    }

    private var dateLabel: String {
        let time = date.formatted(.dateTime.hour().minute())
        if DayMath.isSameDay(date, .now) { return "Today, \(time)" }
        return "\(date.formatted(.dateTime.day().month(.abbreviated))), \(time)"
    }

    private func moodPicker(_ mood: Mood) -> some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(mood.image)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.moodFace, height: Theme.Size.moodFace)
                .contentTransition(.opacity)
                .id(mood)
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
                .accessibilityHidden(true)
            Text(mood.word)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            Slider(value: $level, in: 0...4, step: 1)
                .tint(mood.color)
                .accessibilityLabel("Mood")
                .accessibilityValue(mood.word)
            HStack {
                Text(MoodConfig.lowEnd)
                Spacer()
                Text(MoodConfig.highEnd)
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.secondary)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.lg)
        .animation(Motion.quick, value: mood)
        .sensoryFeedback(.selection, trigger: mood)
    }

    @ViewBuilder
    private var photoSection: some View {
        section("What photo recaptures the atmosphere of the day?") {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .overlay(alignment: .topTrailing) {
                        CircleIconButton(symbol: "trash", label: "Remove photo", tint: Theme.danger) {
                            self.photo = nil
                            photoItem = nil
                        }
                        .padding(Theme.Spacing.xs)
                    }
            } else {
                Button { picksPhoto = true } label: {
                    Label("Add photo", systemImage: "photo.badge.plus")
                        .font(Theme.Typeface.label)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .buttonStyle(PressStyle())
            }
        }
    }

    private func section<Content: View>(_ title: String, add: (() -> Void)? = nil,
                                        @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer()
                if let add {
                    Button(action: add) {
                        Image(systemName: "plus")
                            .font(.system(.callout, weight: .bold))
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                            .background(Theme.accent, in: .circle)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Add to \(title)")
                }
            }
            content()
        }
    }

    private func load() {
        guard let checkIn else { return }
        date = checkIn.date
        level = Double(checkIn.mood)
        note = checkIn.note
        feelings = checkIn.feelings
        activities = checkIn.activities
        photo = checkIn.photo
    }

    private func save() {
        let mood = Mood(clamping: Int(level.rounded()))
        let text = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if let checkIn {
            checkIn.date = date
            checkIn.mood = mood.rawValue
            checkIn.note = text
            checkIn.feelings = feelings
            checkIn.activities = activities
            checkIn.photo = photo
            toasts.show("Changes Saved")
        } else {
            context.insert(CheckIn(date: date, mood: mood, note: text, feelings: feelings, activities: activities, photo: photo))
            toasts.show("Mood added")
            if DayMath.isSameDay(date, .now) { model.recordActivity() }
        }
        dismiss()
    }
}
