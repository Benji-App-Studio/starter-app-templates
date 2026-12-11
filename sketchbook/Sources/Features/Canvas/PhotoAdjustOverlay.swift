import SwiftUI

/// Over the page while photos are being placed: tap a photo to pick it, drag to move it, pinch
/// to size it. Done goes back to drawing.
struct PhotoAdjustOverlay: View {
    let controller: CanvasController
    @State private var dragOffset: CGSize = .zero
    @State private var pinchScale: CGFloat = 1

    var body: some View {
        let page = controller.pageFrame
        ZStack(alignment: .topLeading) {
            Color.black.opacity(0.001)
                .onTapGesture { controller.selectedPhotoID = nil }
            ForEach(controller.page?.sortedPhotos ?? []) { photo in
                let isSelected = controller.selectedPhotoID == photo.id
                let frame = viewFrame(photo.unitFrame, in: page, live: isSelected)
                Rectangle()
                    .fill(Color.white.opacity(0.001))
                    .overlay {
                        Rectangle().strokeBorder(isSelected ? Theme.accent : Color.white.opacity(0.7), style: StrokeStyle(lineWidth: isSelected ? 3 : 1.5, dash: isSelected ? [] : [6, 4]))
                    }
                    .overlay(alignment: .bottomTrailing) {
                        if isSelected {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(Theme.onAccent)
                                .padding(6)
                                .background(Theme.accent, in: .circle)
                                .offset(x: 10, y: 10)
                                .accessibilityHidden(true)
                        }
                    }
                    .frame(width: frame.width, height: frame.height)
                    .position(x: frame.midX, y: frame.midY)
                    .onTapGesture { controller.selectedPhotoID = photo.id }
                    .gesture(isSelected ? moveGesture(photo, page: page) : nil)
                    .simultaneousGesture(isSelected ? scaleGesture(photo) : nil)
                    .accessibilityElement()
                    .accessibilityLabel("Photo")
                    .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                    .accessibilityAction(named: "Make larger") { resize(photo, by: 1.15) }
                    .accessibilityAction(named: "Make smaller") { resize(photo, by: 0.87) }
            }
        }
        .overlay(alignment: .top) {
            HStack(spacing: Theme.Spacing.sm) {
                if let id = controller.selectedPhotoID {
                    Button("Remove photo", systemImage: "trash", role: .destructive) { controller.deletePhoto(id) }
                        .buttonStyle(.bordered)
                        .tint(Theme.danger)
                }
                Spacer()
                Button("Done") { controller.endPhotoAdjust() }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.accent)
                    .foregroundStyle(Theme.onAccent)
            }
            .font(Theme.Typeface.callout.weight(.semibold))
            .padding(Theme.Spacing.sm)
        }
        .sensoryFeedback(.selection, trigger: controller.selectedPhotoID)
    }

    private func viewFrame(_ unit: CGRect, in page: CGRect, live: Bool) -> CGRect {
        var frame = CGRect(
            x: page.minX + unit.minX * page.width,
            y: page.minY + unit.minY * page.height,
            width: unit.width * page.width,
            height: unit.height * page.height
        )
        if live {
            let scaled = CGSize(width: frame.width * pinchScale, height: frame.height * pinchScale)
            frame = CGRect(
                x: frame.midX - scaled.width / 2 + dragOffset.width,
                y: frame.midY - scaled.height / 2 + dragOffset.height,
                width: scaled.width,
                height: scaled.height
            )
        }
        return frame
    }

    private func moveGesture(_ photo: PagePhoto, page: CGRect) -> some Gesture {
        DragGesture()
            .onChanged { dragOffset = $0.translation }
            .onEnded { value in
                var frame = photo.unitFrame
                frame.origin.x += value.translation.width / max(page.width, 1)
                frame.origin.y += value.translation.height / max(page.height, 1)
                dragOffset = .zero
                controller.updatePhoto(photo.id, frame: clamped(frame))
            }
    }

    private func scaleGesture(_ photo: PagePhoto) -> some Gesture {
        MagnifyGesture()
            .onChanged { pinchScale = $0.magnification }
            .onEnded { value in
                pinchScale = 1
                resize(photo, by: value.magnification)
            }
    }

    private func resize(_ photo: PagePhoto, by factor: CGFloat) {
        let frame = photo.unitFrame
        let factor = min(max(factor, 0.15 / max(frame.width, 0.01)), 1.4 / max(frame.width, 0.01))
        let size = CGSize(width: frame.width * factor, height: frame.height * factor)
        let resized = CGRect(x: frame.midX - size.width / 2, y: frame.midY - size.height / 2, width: size.width, height: size.height)
        controller.updatePhoto(photo.id, frame: clamped(resized))
    }

    /// Keeps at least a corner of the photo on the page.
    private func clamped(_ frame: CGRect) -> CGRect {
        var frame = frame
        frame.origin.x = min(max(frame.origin.x, -frame.width * 0.8), 0.8)
        frame.origin.y = min(max(frame.origin.y, -frame.height * 0.8), 0.8)
        return frame
    }
}
