import PhotosUI
import SwiftUI

/// Writing or editing a folder affirmation: the words, card and text colours, an optional photo
/// and an optional recording of the person's own voice (up to 15 seconds), with a live preview.
struct AffirmationEditor: View {
    let folder: AffirmationFolder
    var affirmation: FolderAffirmation?
    @Environment(\.dismiss) private var dismiss
    @State private var text = ""
    @State private var background = Int(Theme.Card.all[0])
    @State private var foreground = 0xFFFFFF
    @State private var photo: Data?
    @State private var voiceFile: String?
    @State private var pickerItem: PhotosPickerItem?
    @State private var recorder = VoiceRecorder()
    @State private var speaker = Speaker()
    @State private var recordedFiles: [String] = []
    @State private var loaded = false

    private static let textColours: [(value: Int, name: String)] = [(0xFFFFFF, "White"), (0xFFF4D6, "Cream"), (0x231A33, "Ink")]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    AffirmationCardView(text: text.isEmpty ? "I am enough." : text, background: background,
                                        foreground: foreground, photo: photo, hasVoice: voiceFile != nil)
                        .frame(maxWidth: 240)
                        .frame(maxWidth: .infinity)
                        .animation(Motion.quick, value: background)
                        .animation(Motion.quick, value: foreground)
                    TextField("Write your affirmation", text: $text, axis: .vertical)
                        .font(Theme.Typeface.body)
                        .lineLimit(2...5)
                        .padding(Theme.Spacing.md)
                        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                    swatches("Card colour", values: Theme.Card.all.map(Int.init), selection: $background)
                    textColourRow
                    photoRow
                    voiceRow
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Backdrop())
            .navigationTitle(affirmation == nil ? "New affirmation" : "Edit affirmation")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: cancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .fontWeight(.semibold)
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || recorder.isRecording)
                }
            }
            .onChange(of: pickerItem) { _, item in
                Task { await importPhoto(item) }
            }
            .onAppear(perform: load)
            .onDisappear {
                speaker.stop()
                if recorder.isRecording { recorder.stop() }
            }
            .sensoryFeedback(.selection, trigger: background)
            .sensoryFeedback(.selection, trigger: foreground)
            .sensoryFeedback(.impact(weight: .light), trigger: recorder.isRecording)
        }
        .interactiveDismissDisabled(recorder.isRecording)
    }

    private func swatches(_ title: String, values: [Int], selection: Binding<Int>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text(title.uppercased())
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
            ScrollView(.horizontal) {
                HStack(spacing: Theme.Spacing.xs) {
                    ForEach(values, id: \.self) { value in
                        swatch(value, isSelected: selection.wrappedValue == value, label: "Colour \((values.firstIndex(of: value) ?? 0) + 1)") {
                            selection.wrappedValue = value
                        }
                    }
                }
            }
            .scrollIndicators(.hidden)
        }
    }

    private var textColourRow: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("TEXT COLOUR")
                .font(Theme.Typeface.label)
                .foregroundStyle(Theme.secondary)
            HStack(spacing: Theme.Spacing.xs) {
                ForEach(Self.textColours, id: \.value) { colour in
                    swatch(colour.value, isSelected: foreground == colour.value, label: colour.name) {
                        foreground = colour.value
                    }
                }
            }
        }
    }

    private func swatch(_ value: Int, isSelected: Bool, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Circle()
                .fill(Color(hex: UInt32(value)))
                .overlay { Circle().strokeBorder(Theme.hairline) }
                .padding(isSelected ? 4 : 2)
                .overlay { Circle().strokeBorder(isSelected ? Theme.accent : .clear, lineWidth: 2.5) }
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle(scale: 0.9))
        .animation(Motion.quick, value: isSelected)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var photoRow: some View {
        // The picker's label closure is Sendable, so it captures plain values.
        let title = photo == nil ? "Add a photo" : "Change photo"
        let font = Theme.Typeface.callout.weight(.semibold)
        let height = Theme.Size.tapTarget
        return HStack(spacing: Theme.Spacing.sm) {
            PhotosPicker(selection: $pickerItem, matching: .images, photoLibrary: .shared()) {
                Label(title, systemImage: "photo")
                    .font(font)
                    .frame(minHeight: height)
            }
            Spacer()
            if photo != nil {
                Button("Remove", role: .destructive) { photo = nil }
                    .font(Theme.Typeface.callout)
                    .frame(minHeight: Theme.Size.tapTarget)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
    }

    private var voiceRow: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(spacing: Theme.Spacing.sm) {
                if recorder.isRecording {
                    Button { recorder.stop() } label: {
                        Label("Stop", systemImage: "stop.circle.fill")
                            .foregroundStyle(Theme.danger)
                    }
                    ProgressView(value: recorder.elapsed, total: VoiceRecorder.limit)
                        .tint(Theme.danger)
                    Text(Duration.seconds(recorder.elapsed), format: .time(pattern: .minuteSecond))
                        .font(Theme.Typeface.caption.monospacedDigit())
                        .foregroundStyle(Theme.secondary)
                } else if let voiceFile {
                    Button {
                        _ = speaker.play(file: voiceFile)
                    } label: {
                        Label("Play my voice", systemImage: "play.circle.fill")
                    }
                    Spacer()
                    Button("Record again") { Task { await record() } }
                    Button("Remove", systemImage: "trash", role: .destructive) { self.voiceFile = nil }
                        .labelStyle(.iconOnly)
                } else {
                    Button { Task { await record() } } label: {
                        Label("Record my voice", systemImage: "mic.circle.fill")
                    }
                    Spacer()
                    Text("Up to 15 seconds")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .frame(minHeight: Theme.Size.tapTarget)
            if recorder.isDenied {
                Text("Microphone access is off. You can turn it on for \(AppConfig.name) in the Settings app.")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.danger)
            }
        }
        .padding(.horizontal, Theme.Spacing.md)
        .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
        .animation(Motion.quick, value: recorder.isRecording)
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if let affirmation {
            text = affirmation.text
            background = affirmation.background
            foreground = affirmation.foreground
            photo = affirmation.photo
            voiceFile = affirmation.voiceFile
        } else {
            background = Int(Theme.Card.all[folder.items.count % Theme.Card.all.count])
        }
    }

    private func record() async {
        speaker.stop()
        guard let name = await recorder.start() else { return }
        recordedFiles.append(name)
        voiceFile = name
    }

    private func importPhoto(_ item: PhotosPickerItem?) async {
        guard let item, let raw = try? await item.loadTransferable(type: Data.self) else { return }
        photo = await ImageImport.downsample(raw)
        pickerItem = nil
    }

    private func cancel() {
        for file in recordedFiles { VoiceStore.delete(file) }
        dismiss()
    }

    private func save() {
        let words = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let target: FolderAffirmation
        if let affirmation {
            target = affirmation
        } else {
            target = FolderAffirmation(text: words)
            folder.items.append(target)
        }
        if target.voiceFile != voiceFile { VoiceStore.delete(target.voiceFile) }
        for file in recordedFiles where file != voiceFile { VoiceStore.delete(file) }
        target.text = words
        target.background = background
        target.foreground = foreground
        target.photo = photo
        target.voiceFile = voiceFile
        dismiss()
    }
}
