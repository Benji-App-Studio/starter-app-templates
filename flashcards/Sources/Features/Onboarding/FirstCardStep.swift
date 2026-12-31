import PhotosUI
import SwiftUI

/// The first card, written right on the paper. Then it turns over with its picture. Everything is the
/// person's own input; nothing is generated.
struct FirstCardStep: View {
    @Environment(Speaker.self) private var speaker
    let flow: OnboardingFlow
    @State private var picked: PhotosPickerItem?
    @State private var isTurned = false
    @FocusState private var field: Field?

    private enum Field { case word, meaning }

    var body: some View {
        OnboardingPage(title: flow.cardIsMade ? "Your first card" : "Write a card",
                       message: flow.cardIsMade ? "Tap it to turn it over." : "Keep our example, or use a word of your own.") {
            ZStack {
                if flow.cardIsMade {
                    StudyCard(content: flow.firstCard, appearance: CardAppearance(), isTurned: isTurned) {
                        speaker.speak(isTurned ? flow.firstCard.back.text : flow.firstCard.front.text, language: "en-US")
                    }
                    .frame(height: 340)
                    .onTapGesture { isTurned.toggle() }
                    .transition(.identity)
                } else {
                    editor.transition(.identity)
                }
            }
            .padding(.horizontal, Theme.Spacing.xs)
        }
        .onChange(of: flow.cardIsMade) { _, made in
            guard made else {
                isTurned = false
                return
            }
            field = nil
            Task {
                try? await Task.sleep(for: Motion.beforeTurn)
                isTurned = true
            }
        }
        .onChange(of: field) { _, focused in
            // The example makes room for a word of their own, and comes back if none was written.
            if focused == .word, flow.hasExample {
                (flow.word, flow.meaning) = ("", "")
            } else if focused == nil, flow.word.isEmpty, flow.meaning.isEmpty {
                flow.putExampleBack()
            }
        }
        .task(id: picked) {
            guard let picked, let data = try? await picked.loadTransferable(type: Data.self) else { return }
            flow.photo = await CardPicture.prepared(from: data)
        }
        .haptic(.impact(weight: .light), trigger: isTurned)
    }

    private var editor: some View {
        @Bindable var flow = flow
        return VStack(spacing: 0) {
            TextField("A word", text: $flow.word)
                .font(.system(size: 28, weight: .semibold))
                .focused($field, equals: .word)
                .submitLabel(.next)
                .onSubmit { field = .meaning }
                .frame(minHeight: 84)
            Rectangle().fill(Theme.ruled).frame(height: 1.5)
            TextField("What it means", text: $flow.meaning, axis: .vertical)
                .font(Theme.Typeface.body)
                .lineLimit(2...4)
                .focused($field, equals: .meaning)
                .padding(.vertical, Theme.Spacing.md)
                .frame(minHeight: 120)
            pictureRow
        }
        .autocorrectionDisabled()
        .multilineTextAlignment(.center)
        .foregroundStyle(Theme.ink)
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.sm)
        .background {
            RoundedRectangle(cornerRadius: Theme.Radius.flashcard)
                .fill(Theme.raised)
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.flashcard).strokeBorder(Theme.hairline) }
        }
    }

    private var pictureRow: some View {
        let hasOwnPhoto = flow.photo != nil
        return HStack(spacing: Theme.Spacing.sm) {
            if let photo = flow.firstCard.back.photo {
                CardPhoto(data: photo).frame(maxHeight: 64)
            }
            PhotosPicker(selection: $picked, matching: .images) {
                Label(hasOwnPhoto ? "Another picture" : "Your own picture", systemImage: "photo")
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
        }
        .frame(minHeight: 72)
    }
}
