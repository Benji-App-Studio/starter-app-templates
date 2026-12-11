import PhotosUI
import SwiftData
import SwiftUI

/// Writing or editing one entry on a coloured page: the date, a prompt that can be swapped,
/// the text, up to six photos and the paper colour. Saving a new entry shows the celebration.
struct EntryEditor: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \JournalEntry.date) private var entries: [JournalEntry]
    @Query private var runs: [ChallengeRun]

    private let entry: JournalEntry?
    private let draft: EntryDraft?
    @State private var date: Date
    @State private var prompt: String
    @State private var text: String
    @State private var paper: Int
    @State private var photos: [Data]
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var isImporting = false
    @State private var showsPrompts = false
    @State private var confirmsDiscard = false
    @State private var confirmsDelete = false
    @State private var celebration: Celebration?
    @State private var promptChanges = 0
    @FocusState private var isWriting: Bool

    static let maxPhotos = 6

    init(draft: EntryDraft) {
        entry = nil
        self.draft = draft
        _date = State(initialValue: .now)
        _prompt = State(initialValue: draft.prompt ?? "")
        _text = State(initialValue: "")
        _paper = State(initialValue: Int.random(in: 0..<Theme.Pastel.all.count))
        _photos = State(initialValue: [])
    }

    init(entry: JournalEntry) {
        self.entry = entry
        draft = nil
        _date = State(initialValue: entry.date)
        _prompt = State(initialValue: entry.prompt)
        _text = State(initialValue: entry.text)
        _paper = State(initialValue: entry.paper)
        _photos = State(initialValue: entry.sortedPhotos.map(\.data))
    }

    var body: some View {
        NavigationStack {
            Group {
                if let celebration {
                    CelebrationView(celebration: celebration) { dismiss() }
                        .transition(.opacity)
                } else {
                    page
                }
            }
            .animation(Motion.screen, value: celebration)
        }
        .interactiveDismissDisabled(hasChanges && celebration == nil)
        .onAppear {
            if prompt.isEmpty { prompt = PromptPicker.today(for: model.focuses).text }
        }
    }

    private var page: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                DatePicker("Date", selection: $date, in: ...Date.now, displayedComponents: .date)
                    .font(Theme.Typeface.subheadline.weight(.medium))
                    .foregroundStyle(Theme.secondary)
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                Text(prompt)
                    .font(Theme.Typeface.prompt)
                    .foregroundStyle(Theme.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .contentTransition(.opacity)
                    .animation(Motion.quick, value: prompt)
                if !isChallenge {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Theme.Spacing.xs) { promptButtons }
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) { promptButtons }
                    }
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                }
                TextEditor(text: $text)
                    .font(Theme.Typeface.page)
                    .foregroundStyle(Theme.ink)
                    .scrollContentBackground(.hidden)
                    .focused($isWriting)
                    .frame(minHeight: 220)
                    .overlay(alignment: .topLeading) {
                        if text.isEmpty {
                            Text("Start writing…")
                                .font(Theme.Typeface.page)
                                .foregroundStyle(Theme.muted)
                                .padding(.top, Theme.Spacing.xs)
                                .padding(.leading, Theme.Spacing.xxs + 1)
                                .allowsHitTesting(false)
                        }
                    }
                    .accessibilityLabel("Entry")
                if !photos.isEmpty || isImporting {
                    photoStrip
                }
            }
            .padding(Theme.Spacing.gutter)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.Pastel.at(paper).ignoresSafeArea())
        .animation(Motion.quick, value: paper)
        .safeAreaInset(edge: .bottom) {
            if !isWriting { toolbar.transition(.opacity) }
        }
        .animation(Motion.quick, value: isWriting)
        .navigationTitle(entry == nil ? "New Entry" : "Entry")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") {
                    if hasChanges { confirmsDiscard = true } else { dismiss() }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", action: save)
                    .fontWeight(.semibold)
                    .disabled(!canSave)
            }
            if entry != nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("More", systemImage: "ellipsis") {
                        Button("Delete entry", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                    }
                }
            }
        }
        .confirmationDialog("Discard this entry?", isPresented: $confirmsDiscard, titleVisibility: .visible) {
            Button("Discard", role: .destructive) { dismiss() }
            Button("Keep writing", role: .cancel) {}
        }
        .confirmationDialog("Delete this entry?", isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive, action: delete)
        } message: {
            Text("The text and its photos are removed from this phone.")
        }
        .sheet(isPresented: $showsPrompts) {
            PromptListSheet(current: prompt) { picked in
                prompt = picked
                promptChanges += 1
            }
        }
        .onChange(of: pickerItems) { _, items in
            Task { await importPhotos(items) }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") { isWriting = false }
                    .fontWeight(.semibold)
            }
        }
        .sensoryFeedback(.selection, trigger: paper)
        .sensoryFeedback(.selection, trigger: promptChanges)
    }

    @ViewBuilder private var promptButtons: some View {
        promptButton("New Prompt", systemImage: "arrow.triangle.2.circlepath") {
            prompt = PromptPicker.another(than: prompt, for: model.focuses).text
            promptChanges += 1
        }
        promptButton("Show All", systemImage: "list.bullet") { showsPrompts = true }
    }

    private var toolbar: some View {
        // The picker's label closure is Sendable, so it captures plain values.
        let ink = Theme.ink
        let target = Theme.Size.tapTarget
        return HStack(spacing: Theme.Spacing.sm) {
            PhotosPicker(selection: $pickerItems, maxSelectionCount: max(Self.maxPhotos - photos.count, 1),
                         matching: .images, photoLibrary: .shared()) {
                Image(systemName: "photo.badge.plus")
                    .font(.title3)
                    .foregroundStyle(ink)
                    .frame(width: target, height: target)
                    .contentShape(.rect)
            }
            .disabled(photos.count >= Self.maxPhotos)
            .accessibilityLabel("Add photos")
            Divider().frame(height: 24)
            PaperPicker(selection: $paper)
            Spacer(minLength: 0)
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xxs)
        .background(.bar)
    }

    private var photoStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(Array(photos.enumerated()), id: \.offset) { index, data in
                    PhotoView(data: data, maxPixel: 300)
                        .frame(width: 96, height: 96)
                        .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                        .overlay(alignment: .topTrailing) {
                            Button {
                                photos.remove(at: index)
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .symbolRenderingMode(.palette)
                                    .foregroundStyle(.white, .black.opacity(0.6))
                                    .font(.title3)
                                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                                    .contentShape(.rect)
                            }
                            .accessibilityLabel("Remove photo \(index + 1)")
                        }
                }
                if isImporting {
                    ProgressView()
                        .frame(width: 96, height: 96)
                        .background(Theme.surface.opacity(0.6), in: .rect(cornerRadius: Theme.Radius.chip))
                }
            }
        }
        .scrollIndicators(.hidden)
        .animation(Motion.list, value: photos.count)
    }

    private func promptButton(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .padding(.horizontal, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.tapTarget - 8)
                .background(Theme.surface.opacity(0.7), in: .capsule)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }

    private var isChallenge: Bool {
        (entry?.challengeID ?? draft?.challengeID) != nil
    }

    private var canSave: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !photos.isEmpty
    }

    private var hasChanges: Bool {
        if let entry {
            return entry.text != text || entry.prompt != prompt || entry.paper != paper
                || entry.photos.count != photos.count || entry.date != date
        }
        return canSave
    }

    private func importPhotos(_ items: [PhotosPickerItem]) async {
        guard !items.isEmpty else { return }
        isImporting = true
        defer {
            isImporting = false
            pickerItems = []
        }
        for item in items.prefix(Self.maxPhotos - photos.count) {
            guard let raw = try? await item.loadTransferable(type: Data.self),
                  let small = await ImageImport.downsample(raw) else { continue }
            photos.append(small)
        }
    }

    private func save() {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let entry {
            entry.date = date
            entry.prompt = prompt
            entry.text = trimmed
            entry.paper = paper
            replacePhotos(of: entry)
            dismiss()
            return
        }
        let new = JournalEntry(date: date, prompt: prompt, text: trimmed, paper: paper,
                               challengeID: draft?.challengeID, challengeDay: draft?.challengeDay)
        context.insert(new)
        replacePhotos(of: new)
        celebration = makeCelebration(for: new)
    }

    private func replacePhotos(of entry: JournalEntry) {
        for photo in entry.photos { context.delete(photo) }
        entry.photos = photos.enumerated().map { EntryPhoto(data: $1, order: $0) }
    }

    private func makeCelebration(for new: JournalEntry) -> Celebration {
        let dates = entries.map(\.date) + (entries.contains(new) ? [] : [new.date])
        let streaks = Streaks(dates: dates)
        if let challengeID = draft?.challengeID, let day = draft?.challengeDay,
           let run = runs.first(where: { $0.challengeID == challengeID && $0.isActive }),
           run.openDay() == day, let total = run.challenge?.days.count {
            run.completions.append(.now)
            return .challengeDay(day: day, total: total, streak: streaks.current)
        }
        return .entry(name: model.name.trimmingCharacters(in: .whitespaces), streak: streaks.current, total: streaks.totalEntries)
    }

    private func delete() {
        if let entry { context.delete(entry) }
        dismiss()
    }
}
