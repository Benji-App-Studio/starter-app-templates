import SwiftUI

/// A way to earn leaves that is a plain button.
struct EarnRow: View {
    let reward: Int
    let title: String
    let button: String
    let isClaimed: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            EarnRowLabel(reward: reward, title: title, button: button, isClaimed: isClaimed)
        }
        .buttonStyle(PressStyle())
    }
}
