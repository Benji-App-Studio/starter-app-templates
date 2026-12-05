import SwiftData
import SwiftUI

/// Make a first card from a single word. Everything here is the person's own input; nothing is generated.
struct MakeCardStep: View {
    @Environment(\.modelContext) private var context
    @Environment(Speaker.self) private var speaker
    let next: () -> Void
    @State private var front = "Rainbow"
    @State private var back = "An arc of colors in the sky after rain"
    @State private var picture = true
    @State private var pronunciation = true
    @State private var made = false
    @State private var showsBack = false

    var body: some View {
        OnboardingPage(title: made ? "Your first card" : "Make a card from a single word",
                       message: made ? "Tap it to flip. It's saved in My first deck." : "Type a word and what it means. Try the example or write your own.") {
            EmptyView()
        } content: {
            if made {
                VStack(spacing: Theme.Spacing.sm) {
                    Button { showsBack.toggle() } label: {
                        FlipCard(flipped: showsBack) {
                            FlashcardFace(text: front, caption: "Front", art: picture ? "art-rainbow" : nil, minHeight: 320)
                        } back: {
                            FlashcardFace(text: back, caption: "Back", minHeight: 320)
                        }
                    }
                    .buttonStyle(PressStyle())
                    if pronunciation {
                        Button {
                            speaker.speak(showsBack ? back : front, language: "en-US")
                        } label: {
                            Label("Listen", systemImage: "speaker.wave.2.fill")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.accent)
                                .frame(minHeight: Theme.Size.tap)
                                .contentShape(.rect)
                        }
                    }
                }
                .transition(.opacity)
            } else {
                VStack(spacing: Theme.Spacing.sm) {
                    field("Word", text: $front)
                    field("Meaning", text: $back)
                    Toggle("Add a picture", isOn: $picture).tint(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 52)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    Toggle("Pronunciation (on-device)", isOn: $pronunciation).tint(Theme.accent)
                        .padding(.horizontal, Theme.Spacing.md)
                        .frame(minHeight: 52)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                }
                .transition(.opacity)
            }
        } footer: {
            if made {
                PrimaryButton(title: "Continue", action: next)
            } else {
                Button(action: make) {
                    Label("Make flashcard", systemImage: "rectangle.on.rectangle")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.accent)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.control)
                                .strokeBorder(LinearGradient(colors: [Theme.accent, Theme.peach], startPoint: .leading, endPoint: .trailing), lineWidth: 2)
                        }
                }
                .buttonStyle(PressStyle())
                .disabled(front.trimmingCharacters(in: .whitespaces).isEmpty || back.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .animation(Motion.step, value: made)
        .haptic(.selection, trigger: showsBack)
        .haptic(.success, trigger: made) { _, new in new }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            SectionLabel(text: title)
            TextField(title, text: text, axis: .vertical)
                .lineLimit(1...3)
                .font(Theme.Typeface.body)
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
        }
    }

    private func make() {
        let deck = Deck(name: "My first deck", emoji: "🌈", sortIndex: context.nextDeckIndex())
        context.insert(deck)
        deck.cards.append(Card(front: front.trimmingCharacters(in: .whitespaces), back: back.trimmingCharacters(in: .whitespaces)))
        made = true
        if pronunciation { speaker.speak(front, language: "en-US") }
    }
}
