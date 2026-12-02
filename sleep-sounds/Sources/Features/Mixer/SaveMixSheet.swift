import SwiftData
import SwiftUI

/// Name the current mix and keep it.
struct SaveMixSheet: View {
    @Environment(Mixer.self) private var mixer
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var notice: Notice?
    @State private var didSave = false
    @FocusState private var isFocused: Bool

    private static let maxLength = 40
    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Text("Save this mix")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text("\(SoundLibrary.list(mixer.sounds)). Timer \(NightFormat.timer(mixer.timerMinutes).lowercased()).")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
            }

            TextField("Name the mix", text: $name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit(save)
                .padding(Theme.Spacing.md)
                .background(Theme.surfaceRaised, in: .rect(cornerRadius: Theme.Radius.control))
                .onChange(of: name) { _, new in
                    if new.count > Self.maxLength { name = String(new.prefix(Self.maxLength)) }
                }

            Spacer(minLength: 0)

            PrimaryButton(title: "Save mix", isEnabled: !trimmed.isEmpty, action: save)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.section)
        .padding(.bottom, Theme.Spacing.md)
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationBackground(Theme.surface)
        .noticeAlert($notice)
        .sensoryFeedback(.success, trigger: didSave)
        .onAppear {
            name = SoundLibrary.describe(mixer.sounds)
            isFocused = true
        }
    }

    private func save() {
        guard !trimmed.isEmpty else { return }
        context.insert(SavedMix(name: trimmed, sounds: mixer.sounds, timerMinutes: mixer.timerMinutes))
        do {
            try context.save()
            didSave = true
            dismiss()
        } catch {
            notice = Notice(title: "Could not save", message: "The mix was not saved. Try again.")
        }
    }
}
