import SwiftUI

/// A symbol in a round tinted well: goals, tools, challenges, breathing exercises. The symbol stops
/// growing before it is larger than its well.
struct IconWell: View {
    let symbol: String
    let tint: Color
    var size = Theme.Size.goalIcon
    /// A filled well with a light symbol, for something that is reached.
    var isSolid = false

    var body: some View {
        Image(systemName: symbol)
            .font(.body.weight(.semibold))
            .foregroundStyle(isSolid ? Theme.surface : tint)
            .frame(width: size, height: size)
            .background(tint.opacity(isSolid ? 1 : 0.15), in: .circle)
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .accessibilityHidden(true)
    }
}
