import SwiftUI

/// One switch in Adjust home screen, kept in step with `AppModel.hiddenHomeCards`.
struct HomeCardToggle: View {
    let card: HomeCard
    @Environment(AppModel.self) private var model
    @State private var isOn = true

    var body: some View {
        Toggle(card.title, isOn: $isOn)
            .onAppear { isOn = !model.hiddenHomeCards.contains(card) }
            .onChange(of: isOn) { _, on in
                if on { model.hiddenHomeCards.remove(card) } else { model.hiddenHomeCards.insert(card) }
            }
            .sensoryFeedback(.selection, trigger: isOn)
    }
}
