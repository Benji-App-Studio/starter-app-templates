import SwiftUI

/// The drinks, one tap away. A tap pours the usual size; holding a cup asks how much.
struct CupShelf: View {
    let beverages: [Beverage]
    let unit: VolumeUnit
    let onPour: (Beverage) -> Void
    let onAmount: (Beverage) -> Void
    /// Nil: no "More" at the end.
    let onMore: (() -> Void)?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(alignment: .top, spacing: 0) {
                ForEach(beverages) { beverage in
                    Button { onPour(beverage) } label: { cup(beverage) }
                        .buttonStyle(SinkStyle())
                        .simultaneousGesture(LongPressGesture(minimumDuration: 0.45).onEnded { _ in onAmount(beverage) })
                        .accessibilityLabel("Log \(Volume.amount(beverage.sizeMl, in: unit)) of \(beverage.name)")
                        .accessibilityAction(named: "Other amount") { onAmount(beverage) }
                }
                if let onMore {
                    Button(action: onMore) { more }
                        .buttonStyle(SinkStyle())
                        .accessibilityLabel("All drinks")
                }
            }
        }
        .contentMargins(.horizontal, Theme.Spacing.xs, for: .scrollContent)
        .scrollIndicators(.hidden)
        .defaultScrollAnchor(.center, for: .alignment)
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .padding(.vertical, Theme.Spacing.sm)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.card))
        .clipShape(.rect(cornerRadius: Theme.Radius.card))
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func cup(_ beverage: Beverage) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            CupIcon(style: beverage.cup, color: beverage.hex)
                .frame(height: 46)
                .padding(.bottom, 2)
            Text(beverage.name)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
            Text(Volume.amount(beverage.sizeMl, in: unit))
                .font(.caption2)
                .foregroundStyle(Theme.secondary)
                .lineLimit(1)
        }
        .modifier(CupWidth(isShared: beverages.count <= 4))
        .contentShape(.rect)
    }

    private var more: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: "ellipsis")
                .font(.headline)
                .foregroundStyle(Theme.ink)
                .frame(width: 46, height: 46)
                .background(Theme.well, in: .circle)
                .padding(.bottom, 2)
            Text("More")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.ink)
        }
        .modifier(CupWidth(isShared: beverages.count <= 4))
        .contentShape(.rect)
    }
}

/// Up to five places share the width of the shelf. More than that scroll, and the last one is cut to show it.
private struct CupWidth: ViewModifier {
    let isShared: Bool
    @Environment(\.dynamicTypeSize) private var textSize

    func body(content: Content) -> some View {
        if isShared, textSize <= .large {
            content.containerRelativeFrame(.horizontal, count: 5, span: 1, spacing: 0)
        } else {
            content.frame(minWidth: 80)
        }
    }
}
