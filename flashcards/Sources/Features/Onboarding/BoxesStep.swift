import SwiftUI

/// Free boxes to start with. A picked one is pulled up off the shelf with its cards showing.
struct BoxesStep: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(AppModel.self) private var model
    let flow: OnboardingFlow

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: typeSize.isAccessibilitySize ? 2 : 3)
        OnboardingPage(title: "Take a box or two", message: "Twenty cards in each, ready to study.") {
            LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                ForEach(flow.offeredDecks) { deck in
                    let isPicked = flow.pickedDecks.contains(deck.id)
                    Button {
                        if isPicked { flow.pickedDecks.remove(deck.id) } else { flow.pickedDecks.insert(deck.id) }
                    } label: {
                        GeometryReader { proxy in
                            DeckBox(cover: deck.cover, title: deck.title, width: proxy.size.width, standing: isPicked ? 3 : 0)
                                .overlay(alignment: .bottomTrailing) { tick(isPicked) }
                                .offset(y: isPicked ? -6 : 0)
                        }
                        .aspectRatio(1 / 1.42, contentMode: .fit)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("\(deck.title), \(deck.cards.count) cards")
                    .accessibilityAddTraits(isPicked ? .isSelected : [])
                }
            }
            .animation(Motion.step, value: flow.pickedDecks)
            .haptic(.selection, trigger: flow.pickedDecks)
        }
        .onAppear(perform: suggest)
    }

    private func tick(_ isPicked: Bool) -> some View {
        Image(systemName: "checkmark")
            .font(.system(size: 13, weight: .heavy))
            .foregroundStyle(Theme.onAccent)
            .frame(width: 28, height: 28)
            .background(Theme.accent, in: .circle)
            .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
            .rotationEffect(.degrees(isPicked ? 0 : -90))
            .opacity(isPicked ? 1 : 0)
            .offset(x: 6, y: 6)
    }

    /// One box that fits the goal is picked already, the first time the page opens.
    private func suggest() {
        guard flow.pickedDecks.isEmpty, !flow.hasSuggested else { return }
        flow.hasSuggested = true
        let goal = model.answer(OnboardingConfig.goalID)
        let id = goal == OnboardingConfig.languageGoal ? model.answer(OnboardingConfig.languageID) : OnboardingConfig.suggestedDecks[goal ?? ""]
        if let id, flow.offeredDecks.contains(where: { $0.id == id }) { flow.pickedDecks = [id] }
    }
}
