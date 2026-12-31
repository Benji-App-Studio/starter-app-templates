import SwiftUI

/// Every adjustment as a round button with its name; a dot marks the ones in use. Tapping one
/// opens the ruler for it.
struct AdjustPanel: View {
    let adjust: Adjustments
    let onPick: (AdjustKind) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: Theme.Spacing.md) {
                ForEach(AdjustKind.allCases) { item in
                    let inUse = adjust[keyPath: item.keyPath] != 0
                    Button { onPick(item) } label: {
                        VStack(spacing: Theme.Spacing.xs) {
                            Image(systemName: item.symbol)
                                .font(.system(size: 19, weight: .medium))
                                .foregroundStyle(Theme.Darkroom.ink)
                                .frame(width: 52, height: 52)
                                .background(Theme.Darkroom.control, in: .circle)
                                .overlay(alignment: .topTrailing) {
                                    if inUse {
                                        Circle()
                                            .fill(Theme.Darkroom.accent)
                                            .frame(width: 8, height: 8)
                                            .offset(x: -2, y: 2)
                                    }
                                }
                            Text(item.title)
                                .font(Theme.Typeface.label)
                                .foregroundStyle(inUse ? Theme.Darkroom.ink : Theme.Darkroom.secondary)
                                .lineLimit(1)
                                .fixedSize()
                        }
                        .frame(minWidth: 64)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityValue(inUse ? "Changed" : "")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.md)
        }
        .scrollIndicators(.hidden)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
