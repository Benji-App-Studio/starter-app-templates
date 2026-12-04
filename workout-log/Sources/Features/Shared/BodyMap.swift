import SwiftUI

/// Front and back figures side by side, each muscle region filled by `fill`. Used by Recovery Zone,
/// the ranked bodygraph, Last 7 Days and the onboarding muscle step.
struct BodyMap: View {
    var height: CGFloat = Theme.Size.bodyMap
    var showsFront = true
    var showsBack = true
    let fill: (MuscleGroup) -> Color

    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            if showsFront {
                figure(BodyFigure.front)
            }
            if showsBack {
                figure(BodyFigure.back)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Body map")
    }

    private func figure(_ parts: [BodyPart]) -> some View {
        Canvas { context, size in
            let scale = min(size.width / BodyFigure.unitSize.width, size.height / BodyFigure.unitSize.height)
            let offsetX = (size.width - BodyFigure.unitSize.width * scale) / 2
            for part in parts {
                let rect = CGRect(
                    x: offsetX + part.rect.minX * scale, y: part.rect.minY * scale,
                    width: part.rect.width * scale, height: part.rect.height * scale
                )
                let path = Path(roundedRect: rect, cornerRadius: part.corner * scale)
                context.fill(path, with: .color(part.muscle.map(fill) ?? Theme.bodyBase))
                context.stroke(path, with: .color(Theme.bodyOutline), lineWidth: 1)
            }
        }
        .frame(maxWidth: height / 2)
        .frame(height: height)
    }
}
