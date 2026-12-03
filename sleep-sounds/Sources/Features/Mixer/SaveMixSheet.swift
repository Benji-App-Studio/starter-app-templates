import SwiftData
import SwiftUI

/// Name the current mix and keep it. The form scrolls and the button rides above the keyboard, so
/// the field is never covered. An empty name or one already used is explained under the field.
struct SaveMixSheet: View {
    @Environment(Mixer.self) private var mixer
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var savedMixes: [SavedMix]
    @State private var name = ""
    @State private var selection: TextSelection?
    @State private var saveFailed = false
    @State private var didSave = false
    @FocusState private var isFocused: Bool

    static let maxLength = 40
    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// What makes the name unusable. A failed save is not one: the button stays live to try again.
    private var nameIssue: MixNameIssue? {
        if trimmed.isEmpty { return .empty }
        if let existing = existingName(matching: trimmed) { return .duplicate(existing) }
        return nil
    }

    /// What the line under the field says.
    private var issue: MixNameIssue? {
        nameIssue ?? (saveFailed ? .saveFailed : nil)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                    Text("Name your mix")
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button("Cancel") { dismiss() }
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                        .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                        .contentShape(.rect)
                        .buttonStyle(PressStyle())
                }

                Text("\(SoundLibrary.list(mixer.sounds)). Timer \(NightFormat.timer(mixer.timerMinutes).lowercased()).")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("Name")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .accessibilityHidden(true)
                    TextField("Name", text: $name, selection: $selection, prompt: Text("Rainy window"))
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .focused($isFocused)
                        .submitLabel(.done)
                        .onSubmit(save)
                        .padding(Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .background(Theme.surfaceRaised, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(issue == nil ? .clear : Theme.accent, lineWidth: Theme.Stroke.hairline)
                        }
                        .accessibilityLabel("Mix name")
                        .accessibilityHint(issue?.message ?? "")
                    FieldMessage(issue: issue, isAtLimit: name.count >= Self.maxLength)
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.section)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Save mix", isEnabled: nameIssue == nil, action: save)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.md)
                .background(Theme.surface)
        }
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.sheet)
        .presentationBackground(Theme.surface)
        .sensoryFeedback(.success, trigger: didSave)
        .onChange(of: name) { _, new in
            saveFailed = false
            if new.count > Self.maxLength {
                // The old selection points into the longer text; drop it before shortening.
                selection = nil
                name = String(new.prefix(Self.maxLength))
            }
        }
        .onChange(of: issue) { _, new in
            if let new { AccessibilityNotification.Announcement(new.message).post() }
        }
        .onAppear(perform: prefill)
    }

    /// Starts from the mix's own name, numbered if a saved mix already has it, and selects it so
    /// typing replaces it.
    private func prefill() {
        let base = SoundLibrary.describe(mixer.sounds)
        var candidate = base
        var number = 2
        while existingName(matching: candidate) != nil {
            candidate = "\(base) \(number)"
            number += 1
        }
        name = String(candidate.prefix(Self.maxLength))
        isFocused = true
        selection = TextSelection(range: name.startIndex..<name.endIndex)
    }

    /// A saved mix whose name matches, ignoring case and surrounding spaces.
    private func existingName(matching candidate: String) -> String? {
        let key = candidate.trimmingCharacters(in: .whitespacesAndNewlines)
        return savedMixes.first {
            $0.name.trimmingCharacters(in: .whitespacesAndNewlines).compare(key, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame
        }?.name
    }

    private func save() {
        guard nameIssue == nil else {
            isFocused = true
            return
        }
        saveFailed = false
        let mix = SavedMix(name: trimmed, sounds: mixer.sounds, timerMinutes: mixer.timerMinutes)
        context.insert(mix)
        do {
            try context.save()
            didSave = true
            mixer.title = mix.name
            dismiss()
        } catch {
            // Take the unsaved mix back out so it does not appear later as a half-saved row.
            context.delete(mix)
            saveFailed = true
        }
    }
}
