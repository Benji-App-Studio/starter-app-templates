import SwiftUI

/// A round button on the wall of the room: back, close, sound. 44 pt.
struct RoomButton: View {
    let symbol: String
    let label: String
    let hour: RoomHour
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(hour.ink)
                .contentTransition(.symbolEffect(.replace))
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(hour.isDim ? Color.black.opacity(0.22) : Color.white.opacity(0.55), in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
