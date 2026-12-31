import SwiftUI

/// The round mark at the end of a row that can be picked: an open ring, or a filled check.
struct PickMark: View {
    let isOn: Bool
    /// The sign inside the ring while it is open, for rows that add something.
    var openSymbol: String?

    var body: some View {
        Image(systemName: isOn ? "checkmark" : openSymbol ?? "checkmark")
            .font(.footnote.weight(.bold))
            .dynamicTypeSize(...Theme.Typeface.limit)
            .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
            .opacity(isOn || openSymbol != nil ? 1 : 0)
            .contentTransition(.symbolEffect(.replace))
            .frame(width: Theme.Size.mark, height: Theme.Size.mark)
            .background(isOn ? Theme.accent : .clear, in: .circle)
            .overlay { Circle().strokeBorder(isOn ? .clear : Theme.outline, lineWidth: 1.5) }
            .animation(Motion.quick, value: isOn)
            .accessibilityHidden(true)
    }
}
