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
    @State private var level = 2
    @State private var note = ""
    @State private var feelings: [String] = []
    @State private var activities: [String] = []
    @State private var photo: Data?
    @State private var photoItem: PhotosPickerItem?
    @State private var picksPhoto = false
    @State private var picksDate = false
    @State private var picksFeelings = false
    @State private var picksActivities = false
    @State private var editsFeelings = false

    var body: some View {
        let mood = Mood(clamping: level)
        VStack(spacing: 0) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close") { dismiss() }
                Spacer()
                Button { picksDate = true } label: {
                    Label(dateLabel, systemImage: "chevron.down")
                        .labelStyle(TrailingIconLabel())
                        .font(Theme.Typeface.captionBold)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget - 8)
                        .background(Theme.card, in: .capsule)
                        .shadow(color: Theme.shadow, radius: 6, y: 2)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Date, \(dateLabel)")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    block("Your note") {
                        TextField("Add a note...", text: $note, axis: .vertical)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(4...10)
                    }
                    block("Mood") { moodCard(mood) }
                    block("Feelings") { feelingsCard }
                    block("Activities") { activitiesCard }
                    block("Photo") { photoCard }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.md)
                .padding(.bottom, Theme.Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                PrimaryButton(title: "Save card", action: save)
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.bottom, Theme.Spacing.md)
            }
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
        .fullScreenCover(isPresented: $editsFeelings, onDismiss: { picksFeelings = true }) {
            NavigationStack { FeelingsEditView() }.toastHost()
        }
        .floatingCard(isPresented: $picksFeelings) {
            FeelingsCard(selected: $feelings, edit: {
                picksFeelings = false
                editsFeelings = true
            }, close: { picksFeelings = false })
        }
        .floatingCard(isPresented: $picksActivities) {
            ActivitiesCard(selected: $activities) { picksActivities = false }
        }
    }

    private var dateLabel: String {
        let time = date.formatted(.dateTime.hour().minute())
        if DayMath.isSameDay(date, .now) { return "Today, \(time)" }
        return "\(date.formatted(.dateTime.day().month(.abbreviated))), \(time)"
    }

    /// A light label over one part of the card.
    private func block<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title)
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary.opacity(0.75))
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func moodCard(_ mood: Mood) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(mood.image)
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.moodFaceSmall, height: Theme.Size.moodFaceSmall)
                .id(mood)
                .transition(.opacity.combined(with: .scale(scale: 0.9)))
                .accessibilityHidden(true)
            HStack(alignment: .firstTextBaseline) {
                Text(MoodConfig.lowEnd)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                Spacer()
                Text(mood.word)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(mood.color)
                    .contentTransition(.opacity)
                Spacer()
                Text(MoodConfig.highEnd)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .accessibilityHidden(true)
            StopSlider(value: $level, stops: Mood.allCases.count, tint: mood.color, label: "Mood", valueText: mood.word)
        }
        .frame(maxWidth: .infinity)
        .card(padding: Theme.Spacing.md)
        .animation(Motion.quick, value: mood)
        .sensoryFeedback(.selection, trigger: mood)
    }

    private var feelingsCard: some View {
        row(question: "Which words can describe your feelings?", isEmpty: feelings.isEmpty,
            add: AddCircleButton(label: "Add feelings") { picksFeelings = true }) {
            ForEach(feelings, id: \.self) { word in
                Chip(title: word, isOn: true) { feelings.removeAll { $0 == word } }
                    .accessibilityHint("Removes this feeling")
            }
        }
    }

    private var activitiesCard: some View {
        row(question: "What have you been up to?", isEmpty: activities.isEmpty,
            add: AddCircleButton(label: "Add activities") { picksActivities = true }) {
            ForEach(activities.compactMap(Activity.named), id: \.id) { activity in
                VStack(spacing: Theme.Spacing.xxs) {
                    ActivityBadge(activity: activity, size: Theme.Size.activity)
                    Text(activity.title)
                        .font(Theme.Typeface.tiny)
                        .foregroundStyle(Theme.secondary)
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// A white card holding either the question and a "+", or the picked items in one sideways row
    /// with the "+" floating at its end.
    private func row<Items: View>(question: String, isEmpty: Bool, add: AddCircleButton,
                                  @ViewBuilder items: () -> Items) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            if isEmpty {
                Text(question)
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: Theme.Spacing.xs) { items() }
                        .padding(.vertical, Theme.Spacing.xxs)
                }
                .scrollIndicators(.hidden)
                .scrollClipDisabled()
            }
            add
        }
        .card(padding: Theme.Spacing.md)
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
    }

    @ViewBuilder
    private var photoCard: some View {
        if let photo, let image = UIImage(data: photo) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.photo)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .overlay(alignment: .topTrailing) {
                    Menu {
                        Button("Choose another photo", systemImage: "photo") { picksPhoto = true }
                        Button("Remove photo", systemImage: "trash", role: .destructive) {
                            self.photo = nil
                            photoItem = nil
                        }
                    } label: {
                        Image(systemName: "pencil")
                            .font(.system(.footnote, weight: .bold))
                            .foregroundStyle(Theme.ink)
                            .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
                            .background(Theme.card, in: .circle)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    }
                    .accessibilityLabel("Change photo")
                    .padding(Theme.Spacing.xxs)
                }
                .accessibilityLabel("Photo of the day")
        } else {
            row(question: "What photo recaptures the atmosphere of the day?", isEmpty: true,
                add: AddCircleButton(label: "Add photo") { picksPhoto = true }) { EmptyView() }
        }
    }

    private func load() {
        guard let checkIn else { return }
        date = checkIn.date
        level = checkIn.mood
        note = checkIn.note
        feelings = checkIn.feelings
        activities = checkIn.activities
        photo = checkIn.photo
    }

    private func save() {
        let mood = Mood(clamping: level)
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
        try? context.save()
        dismiss()
    }
}
