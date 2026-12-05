import SwiftUI

/// Two pictures on top of each other with a handle to wipe between them.
struct CompareSlider: View {
    let before: Image
    let after: Image
    let beforeLabel: String
    let afterLabel: String

    @State private var split = 0.5

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            ZStack(alignment: .leading) {
                picture(after, size: proxy.size)
                picture(before, size: proxy.size)
                    .mask(alignment: .leading) { Rectangle().frame(width: width * split) }
                Rectangle().fill(Theme.onArt).frame(width: 2).offset(x: width * split - 1)
                Image(systemName: "chevron.left.chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 36, height: 36)
                    .background(Theme.onArt, in: .circle)
                    .offset(x: width * split - 18)
                VStack {
                    Spacer()
                    HStack {
                        tag(beforeLabel)
                        Spacer()
                        tag(afterLabel)
                    }
                    .padding(Theme.Spacing.sm)
                }
            }
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                split = min(0.95, max(0.05, value.location.x / max(width, 1)))
            })
        }
        .aspectRatio(4 / 5, contentMode: .fit)
        .clipShape(.rect(cornerRadius: Theme.Radius.row))
        .dynamicTypeSize(...Theme.illustrationTypeLimit)
        .accessibilityElement()
        .accessibilityLabel("Comparison of \(beforeLabel) and \(afterLabel)")
        .accessibilityValue("\(Int(split * 100)) percent \(beforeLabel)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: split = min(0.95, split + 0.1)
            case .decrement: split = max(0.05, split - 0.1)
            @unknown default: break
            }
        }
    }

    private func picture(_ image: Image, size: CGSize) -> some View {
        image.resizable().scaledToFill().frame(width: size.width, height: size.height).clipped()
    }

    private func tag(_ text: String) -> some View {
        Text(text)
            .font(Theme.Typeface.badge)
            .foregroundStyle(Theme.onArt)
            .padding(.horizontal, Theme.Spacing.xs)
            .padding(.vertical, Theme.Spacing.xxs)
            .background(Theme.scrim.opacity(0.55), in: .capsule)
    }
}
