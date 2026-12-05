import SwiftUI

/// Step two of an import: frame the square that becomes the page. Pinch to zoom, drag to move,
/// and turn the picture a quarter at a time.
struct CropView: View {
    let image: CGImage
    let onRotate: () -> Void
    /// The crop as a rect in the picture's own pixels.
    let onNext: (CGRect) -> Void

    @State private var scale: CGFloat = 1
    @State private var baseScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var baseOffset: CGSize = .zero
    @State private var frameSide: CGFloat = 1

    private var isChanged: Bool { scale != 1 || offset != .zero }

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    Image(decorative: image, scale: 1)
                        .resizable()
                        .scaledToFill()
                        .scaleEffect(scale)
                        .offset(offset)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.chip))
                .overlay { RoundedRectangle(cornerRadius: Theme.Radius.chip).strokeBorder(Theme.hairline) }
                .contentShape(.rect)
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { frameSide = max($0, 1) }
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            offset = clamped(CGSize(width: baseOffset.width + value.translation.width, height: baseOffset.height + value.translation.height), scale: scale)
                        }
                        .onEnded { _ in baseOffset = offset }
                        .simultaneously(with: MagnifyGesture()
                            .onChanged { value in
                                scale = min(max(baseScale * value.magnification, 1), 5)
                                offset = clamped(offset, scale: scale)
                            }
                            .onEnded { _ in
                                baseScale = scale
                                baseOffset = offset
                            })
                )
                .accessibilityLabel("Picture to crop")
                .accessibilityHint("Pinch to zoom and drag to move the square.")

            HStack {
                Button("Rotate", systemImage: "rotate.right") {
                    reset()
                    onRotate()
                }
                .labelStyle(.iconOnly)
                .font(.title3)
                .frame(width: Theme.Size.tap, height: Theme.Size.tap)
                Spacer()
                Text("Pinch and drag to frame the square")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .multilineTextAlignment(.center)
                Spacer()
                Button("Reset", action: reset)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minHeight: Theme.Size.tap)
                    .disabled(!isChanged)
            }
            .foregroundStyle(Theme.ink)

            Spacer(minLength: 0)
            PillButton(title: "Next") { onNext(cropRect) }
        }
        .animation(Motion.quick, value: isChanged)
    }

    private func reset() {
        withAnimation(Motion.settle) {
            scale = 1
            baseScale = 1
            offset = .zero
            baseOffset = .zero
        }
    }

    /// Points of picture per point of frame at scale 1 (the picture fills the square).
    private var fill: CGFloat { frameSide / CGFloat(min(image.width, image.height)) }

    private func clamped(_ value: CGSize, scale: CGFloat) -> CGSize {
        let limitX = max((CGFloat(image.width) * fill * scale - frameSide) / 2, 0)
        let limitY = max((CGFloat(image.height) * fill * scale - frameSide) / 2, 0)
        return CGSize(width: min(max(value.width, -limitX), limitX), height: min(max(value.height, -limitY), limitY))
    }

    private var cropRect: CGRect {
        let perPoint = 1 / (fill * scale)
        let side = frameSide * perPoint
        let centerX = CGFloat(image.width) / 2 - offset.width * perPoint
        let centerY = CGFloat(image.height) / 2 - offset.height * perPoint
        return CGRect(x: centerX - side / 2, y: centerY - side / 2, width: side, height: side)
            .intersection(CGRect(x: 0, y: 0, width: image.width, height: image.height))
    }
}
