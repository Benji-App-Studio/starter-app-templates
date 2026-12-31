import SwiftUI

/// An icon-over-label action on the darkroom background.
struct DetailAction: View {
    let title: String
    let symbol: String
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            DetailActionLabel(title: title, symbol: symbol, isWorking: isWorking)
        }
        .buttonStyle(PressStyle())
        .disabled(isWorking)
    }
}
