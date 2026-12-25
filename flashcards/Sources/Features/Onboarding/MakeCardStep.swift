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
    @FocusState private var focused: Bool
    @FocusState private var backFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            Text("Make a flashcard from a single word")
                .font(Theme.Typeface.display)
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.top, Theme.Spacing.lg)
            GeometryReader { proxy in
                ScrollView {
                    Group {
                        if made { preview.transition(.opacity) } else { editor.transition(.opacity) }
                    }
                    .padding(.horizontal, Theme.Spacing.gutter)
                    .padding(.vertical, Theme.Spacing.lg)
                    // Centered in the open space while it fits; scrolls at the largest text sizes.
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            footer
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
        }
        .animation(Motion.step, value: made)
        .haptic(.success, trigger: made) { _, new in new }
    }

    private var editor: some View {
        VStack(spacing: Theme.Spacing.xl) {
            VStack(spacing: Theme.Spacing.sm) {
                TextField("A word", text: $front)
                    .autocorrectionDisabled()
                    .font(Theme.Typeface.title)
                    .multilineTextAlignment(.center)
                    .focused($focused)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .frame(maxWidth: 260, minHeight: 52)
                    .background(Theme.surface, in: .capsule)
                    .shadow(color: Theme.accent.opacity(0.12), radius: 14, y: 4)
                TextField("What it means", text: $back, axis: .vertical)
                    .lineLimit(1...3)
                    .autocorrectionDisabled()
                    .focused($backFocused)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.lg)
                    .padding(.vertical, Theme.Spacing.sm)
                    .frame(maxWidth: 300)
                    .background(Theme.field, in: .rect(cornerRadius: Theme.Radius.control))
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                extra("Add pronunciation", symbol: "speaker.wave.2", isOn: $pronunciation)
                extra("Add a picture", symbol: "photo", isOn: $picture)
            }
        }
    }

    private func extra(_ title: String, symbol: String, isOn: Binding<Bool>) -> some View {
        Button { isOn.wrappedValue.toggle() } label: {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol).frame(width: 24)
                Text(title)
                Image(systemName: isOn.wrappedValue ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isOn.wrappedValue ? Theme.accent : Theme.muted)
                    .contentTransition(.symbolEffect(.replace))
            }
            .font(Theme.Typeface.callout)
            .foregroundStyle(Theme.secondary)
            .frame(minHeight: Theme.Size.tap)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .haptic(.selection, trigger: isOn.wrappedValue)
        .accessibilityAddTraits(isOn.wrappedValue ? .isSelected : [])
    }

    private var preview: some View {
        VStack(spacing: Theme.Spacing.md) {
            if picture {
                Image("art-rainbow")
                    .resizable()
                    .scaledToFill()
                    .frame(height: 150)
                    .frame(maxWidth: .infinity)
                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                    .accessibilityHidden(true)
            }
            Text(front)
                .font(.system(.title, weight: .semibold))
                .foregroundStyle(Theme.ink)
            if pronunciation {
                Button { speaker.speak(front, language: "en-US") } label: {
                    Label("Listen", systemImage: "speaker.wave.2")
                        .labelStyle(.iconOnly)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                        .background(Theme.field, in: .circle)
                }
            }
            Text(back)
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
                .multilineTextAlignment(.center)
            Text("Saved in My first deck")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.accent)
        }
        .padding(Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.sm)
        .frame(maxWidth: 320)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.flashcard))
        .shadow(color: Theme.accent.opacity(0.14), radius: 24, y: 10)
        .background { SoftGlow(size: 360) }
    }

    @ViewBuilder private var footer: some View {
        if made {
            PrimaryButton(title: "Continue", action: next)
        } else {
            Button(action: make) {
                Label("Make flashcard", systemImage: "sparkles.rectangle.stack")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                    .overlay {
                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                            .strokeBorder(LinearGradient(colors: [Theme.accent, Theme.peach], startPoint: .leading, endPoint: .trailing), lineWidth: 1.5)
                    }
            }
            .buttonStyle(PressStyle())
            .disabled(front.trimmingCharacters(in: .whitespaces).isEmpty || back.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    private func make() {
        focused = false
        backFocused = false
        let deck = Deck(name: "My first deck", emoji: "🌈", sortIndex: context.nextDeckIndex())
        context.insert(deck)
        deck.cards.append(Card(front: front.trimmingCharacters(in: .whitespaces), back: back.trimmingCharacters(in: .whitespaces)))
        made = true
        if pronunciation { speaker.speak(front, language: "en-US") }
    }
}
