import SwiftUI

/// "Getting started": short notes on how the canvas works.
struct DiscoverSheet: View {
    @Environment(\.dismiss) private var dismiss

    private struct Tip: Identifiable {
        let id: String
        let symbol: String
        let title: String
        let text: String
    }

    private let tips = [
        Tip(id: "fill", symbol: "drop.fill", title: "Fill an area",
            text: "Pick the drop, pick a color, then tap any area. The paint stops at the lines around it."),
        Tip(id: "brush", symbol: "paintbrush.pointed.fill", title: "Paint with a brush",
            text: "Pick the brush and draw. The gear holds the brushes, their size and how see-through they are."),
        Tip(id: "lines", symbol: "slider.horizontal.3", title: "Stay inside the lines",
            text: "Under the sliders at the top, Automatic keeps each stroke inside the area it starts in."),
        Tip(id: "shade", symbol: "circle.lefthalf.filled", title: "Lighter and darker",
            text: "The short slider above the swatches gives a tint or a shade of the color you picked."),
        Tip(id: "palette", symbol: "paintpalette.fill", title: "Palettes and your own colors",
            text: "The palette button opens every palette, a color wheel with an eyedropper, and the outline color."),
        Tip(id: "zoom", symbol: "hand.pinch.fill", title: "Zoom and undo",
            text: "Pinch with two fingers to zoom and drag to move. Tap with two fingers to undo, three to redo."),
        Tip(id: "save", symbol: "tray.and.arrow.down.fill", title: "Everything is saved here",
            text: "Close a page and it is in My Work. From there you can share it, print it or save it to Photos."),
    ]

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            SheetHeader(title: "Getting Started", onClose: { dismiss() })
            ScrollView {
                VStack(spacing: Theme.Spacing.sm) {
                    ForEach(tips) { tip in
                        HStack(alignment: .top, spacing: Theme.Spacing.md) {
                            Image(systemName: tip.symbol)
                                .font(.title3)
                                .foregroundStyle(Theme.accent)
                                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                                .background(Theme.accentSoft, in: .circle)
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(tip.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                Text(tip.text)
                                    .font(Theme.Typeface.callout)
                                    .foregroundStyle(Theme.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
        }
        .background(Theme.background)
    }
}
