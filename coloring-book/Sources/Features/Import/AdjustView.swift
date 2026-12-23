import SwiftUI

/// Step three of an import: choose how the picture becomes line work, and see it before coloring.
struct AdjustView: View {
    let image: CGImage
    let onDone: (CGImage) -> Void

    @State private var style = InkStyle.sketch
    @State private var inks: [InkStyle: CGImage] = [:]

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Theme.paper
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let ink = inks[style] {
                        Image(decorative: ink, scale: 1)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                            .transition(.opacity)
                            .id(style)
                    } else {
                        ProgressView()
                    }
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline) }
                .animation(Motion.step, value: style)
                .accessibilityLabel("Preview, \(style.title)")

            VStack(spacing: Theme.Spacing.xs) {
                Picker("Style", selection: $style) {
                    ForEach(InkStyle.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                Text(style.detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.opacity)
                    .animation(Motion.quick, value: style)
            }

            Spacer(minLength: 0)
            PillButton(title: "Done", isEnabled: inks[style] != nil, expands: false) {
                if let ink = inks[style] { onDone(ink) }
            }
        }
        .sensoryFeedback(.selection, trigger: style)
        .task {
            for option in InkStyle.allCases where inks[option] == nil {
                inks[option] = PhotoInk.ink(from: image, style: option)
                await Task.yield()
            }
        }
    }
}
