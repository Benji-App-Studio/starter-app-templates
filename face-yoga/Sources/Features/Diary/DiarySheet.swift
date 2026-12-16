import SwiftData
import SwiftUI

/// The skin diary for one day: skin condition, concerns with a severity each, sleep, skincare
/// routine, other factors, a note and the day's progress photo. Nothing is stored until Save.
struct DiarySheet: View {
    let day: Date

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var skin: String?
    @State private var concerns: [String: Int] = [:]
    @State private var sleep: String?
    @State private var routine: Set<String> = []
    @State private var other: Set<String> = []
    @State private var note = ""
    @State private var photo: UIImage?
    /// A photo taken in this sheet, stored only on Save.
    @State private var newPhoto: UIImage?
    @State private var original = Draft()
    @State private var showsCamera = false
    @State private var confirmsDiscard = false
    @State private var notice: Notice?
    @State private var saves = 0
    @State private var picks = 0
    @FocusState private var noteFocused: Bool

    /// What the form held when it opened, to tell whether anything changed.
    private struct Draft: Equatable {
        var skin: String?
        var concerns: [String: Int] = [:]
        var sleep: String?
        var routine: Set<String> = []
        var other: Set<String> = []
        var note = ""
    }

    private var draft: Draft { Draft(skin: skin, concerns: concerns, sleep: sleep, routine: routine, other: other, note: note) }
    private var hasChanges: Bool { draft != original || newPhoto != nil }
    private static let noteID = "note"
    @Environment(\.dynamicTypeSize) private var typeSize

    /// As in the reference: short lists sit on four columns, longer ones on five, both
    /// left-aligned so every section lines up. Large text falls back to wider wrapping cells.
    private func columns(for count: Int) -> [GridItem] {
        if typeSize.isAccessibilitySize {
            return [GridItem(.adaptive(minimum: 96), spacing: Theme.Spacing.xs, alignment: .top)]
        }
        // Five across only at default sizes; one step up the labels need the room.
        let wide = count > 4 && typeSize <= .large ? 5 : 4
        let across = typeSize > .xLarge ? 3 : wide
        return Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xs, alignment: .top), count: across)
    }

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                section("Skin Condition") {
                    grid(DiaryConfig.skin) { skin == $0 } toggle: { skin = skin == $0 ? nil : $0 }
                }
                section("Concerns") {
                    grid(DiaryConfig.concerns) { concerns[$0] != nil } toggle: { id in
                        if concerns[id] == nil { concerns[id] = 0 } else { concerns[id] = nil }
                    }
                    ForEach(DiaryConfig.concerns.filter { concerns[$0.id] != nil }) { option in
                        SeverityRow(title: option.title, level: concerns[option.id] ?? 0) { level in
                            concerns[option.id] = level
                            picks += 1
                        }
                        .transition(.opacity)
                    }
                }
                section("Sleeping Time") {
                    grid(DiaryConfig.sleep) { sleep == $0 } toggle: { sleep = sleep == $0 ? nil : $0 }
                }
                section("Skincare Routine") {
                    grid(DiaryConfig.routine) { routine.contains($0) } toggle: { flip($0, in: &routine) }
                }
                section("Other") {
                    grid(DiaryConfig.other) { other.contains($0) } toggle: { flip($0, in: &other) }
                }
                section("Skin Diary") {
                    VStack(alignment: .trailing, spacing: Theme.Spacing.xs) {
                        TextField(DiaryConfig.notePrompt, text: $note, axis: .vertical)
                            .font(Theme.Typeface.body)
                            .lineLimit(4...8)
                            .focused($noteFocused)
                        Text("\(note.count)/\(DiaryConfig.noteLimit)")
                            .font(Theme.Typeface.caption.monospacedDigit())
                            .foregroundStyle(Theme.muted)
                    }
                    .padding(Theme.Spacing.md)
                    .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.row))
                }
                .id(Self.noteID)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.sm)
            .padding(.bottom, Theme.Spacing.gutter)
            .animation(Motion.quick, value: concerns)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .top, spacing: 0) {
            header
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.lg)
                .padding(.bottom, Theme.Spacing.sm)
                .background(Theme.background)
        }
        .onChange(of: noteFocused) { _, focused in
            // Once the keyboard is up, bring the whole note (and its counter) above the Save bar.
            guard focused else { return }
            Task {
                try? await Task.sleep(for: .milliseconds(350))
                withAnimation(Motion.screen) { proxy.scrollTo(Self.noteID, anchor: .bottom) }
            }
        }
        .onChange(of: note) { _, _ in
            if noteFocused { proxy.scrollTo(Self.noteID, anchor: .bottom) }
        }
        .background(Theme.background)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryButton(title: "Save", action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.xs)
                .background(Theme.background)
                .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .interactiveDismissDisabled(hasChanges)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .fullScreenCover(isPresented: $showsCamera) {
            SelfieCaptureView(caption: "Position your face within the frame.") { image in
                newPhoto = image
                showsCamera = false
            } onClose: {
                showsCamera = false
            }
        }
        .alert("Discard your changes?", isPresented: $confirmsDiscard) {
            Button("Discard", role: .destructive) { dismiss() }
            Button("Keep editing", role: .cancel) {}
        } message: {
            Text("What you changed in this entry will not be saved.")
        }
        .noticeAlert($notice)
        .sensoryFeedback(.selection, trigger: picks)
        .sensoryFeedback(.success, trigger: saves)
        .onAppear(perform: load)
        .onChange(of: note) { _, value in
            if value.count > DiaryConfig.noteLimit { note = String(value.prefix(DiaryConfig.noteLimit)) }
        }
        }
    }

    private var shownPhoto: UIImage? { newPhoto ?? photo }

    private var header: some View {
        HStack(alignment: .center, spacing: Theme.Spacing.md) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(day, format: .dateTime.month(.abbreviated).day())
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(shownPhoto == nil ? "Add a progress photo" : newPhoto == nil ? "Progress photo added" : "New photo, saved with the diary")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer()
            Button { showsCamera = true } label: {
                ZStack {
                    if let shownPhoto {
                        Image(uiImage: shownPhoto).resizable().scaledToFill()
                    } else {
                        Theme.accent
                        Image(systemName: "camera.fill").font(.title3).foregroundStyle(Theme.onAccent)
                    }
                }
                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                .clipShape(.circle)
                .overlay { Circle().strokeBorder(Theme.surface, lineWidth: 3) }
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel(shownPhoto == nil ? "Take a progress photo" : "Retake the progress photo")
            CloseButton { if hasChanges { confirmsDiscard = true } else { dismiss() } }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title).font(Theme.Typeface.title3).foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func grid(_ options: [DiaryOption], isOn: @escaping (String) -> Bool, toggle: @escaping (String) -> Void) -> some View {
        LazyVGrid(columns: columns(for: options.count), alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(options) { option in
                DiaryChip(option: option, isSelected: isOn(option.id)) {
                    toggle(option.id)
                    picks += 1
                }
            }
        }
    }

    private func flip(_ id: String, in set: inout Set<String>) {
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
    }

    private func load() {
        let start = Calendar.current.startOfDay(for: day)
        let found = try? context.fetch(FetchDescriptor<DiaryEntry>(predicate: #Predicate { $0.day == start })).first
        guard let entry = found else { return }
        skin = entry.skin
        concerns = entry.concerns
        sleep = entry.sleep
        routine = entry.routine
        other = entry.other
        note = entry.note
        photo = entry.selfieFile.flatMap(SelfieStore.image)
        original = draft
    }

    private func save() {
        noteFocused = false
        if let newPhoto {
            do {
                try Journal.savePhoto(newPhoto, for: day, in: context)
            } catch {
                notice = Notice(title: "Photo not saved", message: error.localizedDescription)
                return
            }
        }
        let entry = Journal.entry(for: day, in: context)
        entry.skin = skin
        entry.concerns = concerns
        entry.sleep = sleep
        entry.routine = routine
        entry.other = other
        entry.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        entry.isLogged = true
        Journal.award(.diary, on: day, in: context)
        saves += 1
        dismiss()
    }
}
