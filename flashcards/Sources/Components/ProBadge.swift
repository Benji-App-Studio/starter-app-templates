import SwiftUI

struct ProBadge: View {
    var body: some View {
        // A plain stack, not a Label: inside a Form row's own Label the system would
        // pull a nested Label's icon out into the row's icon column.
        HStack(spacing: 3) {
            Image(systemName: "lock.fill").imageScale(.small)
            Text("Premium")
        }
        .font(Theme.Typeface.micro)
        .foregroundStyle(Theme.accent)
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Theme.accentSoft, in: .capsule)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Premium")
        .fixedSize()
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
