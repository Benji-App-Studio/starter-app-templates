import PhotosUI
import SwiftData
import SwiftUI

/// A mood card: when, the mood on a five-stop slider with Pip's face, feelings, activities, a note
/// and a photo. Several cards a day are fine. Closing asks first when something would be lost.
struct MoodEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(AppModel.self) private var model
    @Environment(ToastCenter.self) private var toasts
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let checkIn: CheckIn?
    let day: Date
    var level: Int?

    @State private var draft = MoodDraft()
    /// The draft as it was when the card opened.
    @State private var opened = MoodDraft()
    @State private var confirmsClose = false
    @FocusState private var noteFocused: Bool

    private static let noteID = "note"
    @State private var photoItem: PhotosPickerItem?
    @State private var picksPhoto = false
    @State private var picksDate = false
    @State private var picksFeelings = false
    @State private var picksActivities = false
    @State private var editsFeelings = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                CircleIconButton(symbol: "xmark", label: "Close", action: close)
                Spacer()
                Button { picksDate = true } label: {
                    Label(dateLabel, systemImage: "chevron.down")
                        .labelStyle(TrailingIconLabel())
                        .font(Theme.Typeface.captionBold)
                        .foregroundStyle(Theme.ink)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.tapTarget - 8)
                        .background(Theme.card.shadow(Theme.Shadow.control), in: .capsule)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Date, \(dateLabel)")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.xs)
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        moodCard(draft.mood)
                        block("Feelings") { feelingsCard }
                        block("Activities") { activitiesCard }
                        block("Your note") {
                            TextField("Add a note...", text: $draft.note, axis: .vertical)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .lineLimit(3...10)
                                .focused($noteFocused)
                                .card()
                        }
                        .id(Self.noteID)
                        // Each new line moves the card up, so the words never go behind the button.
                        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { _ in
                            guard noteFocused else { return }
                            withAnimation(Motion.quick) { reader.scrollTo(Self.noteID, anchor: .bottom) }
                        }
                        block("Photo") { photoCard }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.xs)
                }
                .scrollDismissesKeyboard(.interactively)
                // The whole note stands clear of the keyboard and the button, not only its first line.
                .onChange(of: noteFocused) { _, focused in
                    guard focused else { return }
                    Task {
                        try? await Task.sleep(for: .milliseconds(350))
                        withAnimation(Motion.card) { reader.scrollTo(Self.noteID, anchor: .bottom) }
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                BottomBar { PrimaryButton(title: "Save card", action: save) }
            }
        }
        .paperBackground()
        .photosPicker(isPresented: $picksPhoto, selection: $photoItem, matching: .images)
        .onAppear(perform: load)
        .task(id: photoItem) {
            if let data = await PhotoLoader.load(photoItem) { draft.photo = data }
        }
        .sheet(isPresented: $picksDate) {
            DateSheet(date: $draft.date)
        }
        .fullScreenCover(isPresented: $editsFeelings, onDismiss: { picksFeelings = true }) {
            NavigationStack { FeelingsEditView() }.toastHost()
        }
        .floatingCard(isPresented: $picksFeelings) {
            FeelingsCard(selected: $draft.feelings, edit: {
                picksFeelings = false
                editsFeelings = true
            }, close: { picksFeelings = false })
        }
        .floatingCard(isPresented: $picksActivities) {
            ActivitiesCard(selected: $draft.activities) { picksActivities = false }
        }
        .centeredDialog(isPresented: $confirmsClose, title: checkIn == nil ? "Leave this card?" : "Leave without saving?",
                        message: checkIn == nil ? "What you added will be lost." : "Your changes will be lost.",
                        actions: [DialogAction(title: "Keep writing", role: .cancel),
                                  DialogAction(title: "Leave", role: .destructive) { dismiss() }])
    }

    private var dateLabel: String {
        let time = draft.date.formatted(.dateTime.hour().minute())
        if DayMath.isSameDay(draft.date, .now) { return "Today, \(time)" }
        return "\(draft.date.formatted(.dateTime.day().month(.abbreviated))), \(time)"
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

    /// Pip's face large on a wash of the mood's colour. The word is in ink: the mood colours are too
    /// pale to read as text.
    private func moodCard(_ mood: Mood) -> some View {
        VStack(spacing: Theme.Spacing.xs) {
            ZStack {
                Image(mood.image)
                    .resizable()
                    .scaledToFit()
                    .id(mood)
                    .transition(reduceMotion ? .opacity : .opacity.combined(with: .scale(scale: 0.82)))
            }
            .frame(width: Theme.Size.moodFace, height: Theme.Size.moodFace)
            .accessibilityHidden(true)
            Text(mood.word)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
                .accessibilityHidden(true)
            StopSlider(value: $draft.level, stops: Mood.allCases.count, tint: mood.color, label: "Mood", valueText: mood.word)
            HStack {
                Text(MoodConfig.lowEnd)
                Spacer()
                Text(MoodConfig.highEnd)
            }
            .font(Theme.Typeface.caption)
            .foregroundStyle(Theme.ink.opacity(0.7))
            .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .padding(Theme.Spacing.lg)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.sheet)
                .fill(LinearGradient(colors: [mood.color.opacity(0.34), mood.color.opacity(0.1)], startPoint: .top, endPoint: .bottom))
                .background(Theme.card.shadow(Theme.Shadow.card), in: .rect(cornerRadius: Theme.Radius.sheet))
        }
        .animation(Motion.respecting(reduceMotion, Motion.card), value: mood)
        .sensoryFeedback(.selection, trigger: mood)
    }

    private var feelingsCard: some View {
        row(question: "Which words can describe your feelings?", isEmpty: draft.feelings.isEmpty,
            add: AddCircleButton(label: "Add feelings") { picksFeelings = true }) {
            ForEach(draft.feelings, id: \.self) { word in
                Chip(title: word, isOn: true) { draft.feelings.removeAll { $0 == word } }
                    .accessibilityHint("Removes this feeling")
            }
        }
    }

    private var activitiesCard: some View {
        row(question: "What have you been up to?", isEmpty: draft.activities.isEmpty,
            add: AddCircleButton(label: "Add activities") { picksActivities = true }) {
            ForEach(draft.activities.compactMap(Activity.named), id: \.id) { activity in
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
        if let photo = draft.photo {
            StoredPhoto(data: photo)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.photo)
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
                .overlay(alignment: .topTrailing) {
                    Menu {
                        Button("Choose another photo", systemImage: "photo") { picksPhoto = true }
                        Button("Remove photo", systemImage: "trash", role: .destructive) {
                            draft.photo = nil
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
        if let checkIn {
            draft = MoodDraft(checkIn)
        } else {
            draft.date = DayMath.moment(on: day)
            if let level { draft.level = level }
        }
        opened = draft
    }

    private func close() {
        let losesWork = checkIn == nil ? draft.hasDetails : draft != opened
        if losesWork { confirmsClose = true } else { dismiss() }
    }

    private func save() {
        if let checkIn {
            draft.write(to: checkIn)
            toasts.show("Changes Saved")
        } else {
            let checkIn = CheckIn(date: draft.date, mood: draft.mood)
            draft.write(to: checkIn)
            context.insert(checkIn)
            toasts.show("Mood added")
            if DayMath.isSameDay(draft.date, .now) { model.recordActivity() }
        }
        try? context.save()
        dismiss()
    }
}
