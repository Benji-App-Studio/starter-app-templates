import SwiftUI

/// How much a good day holds. The rope shows it: more hours, deeper sag.
struct SizePage: View {
    @Binding var limit: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let sizes = [(4 * 60, "A light day", "Room for all that comes up."),
                                (6 * 60, "A good day", "Full, and still some air."),
                                (8 * 60, "A heavy day", "Hour after hour.")]

    var body: some View {
        RunPage(title: "How much is a good day?", text: "Hang more than this, and the line tells you. It never stops you.") {
            SizeRope(hours: CGFloat(limit) / 60)
                .frame(height: 150)
                .animation(reduceMotion ? Motion.still : Motion.rope, value: limit)
            VStack(spacing: Theme.Spacing.xs) {
                ForEach(Self.sizes, id: \.0) { size in
                    let chosen = limit == size.0
                    Button { limit = size.0 } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(size.1): \(DurationText.long(size.0))").font(Theme.Typeface.headline)
                                Text(size.2).font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
                            }
                            .foregroundStyle(Theme.ink)
                            .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            Image(systemName: chosen ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(chosen ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.muted))
                        }
                        .padding(Theme.Spacing.md)
                        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                        .overlay {
                            RoundedRectangle(cornerRadius: Theme.Radius.card)
                                .strokeBorder(chosen ? AnyShapeStyle(.tint) : AnyShapeStyle(Theme.hairline), lineWidth: chosen ? 2 : 1)
                        }
                    }
                    .buttonStyle(PressStyle(scale: 0.98))
                    .accessibilityAddTraits(chosen ? .isSelected : [])
                }
            }
            .sensoryFeedback(.selection, trigger: limit)
        }
    }
}

/// A rope with one cloth for each hour.
struct SizeRope: View, Animatable {
    var hours: CGFloat

    var animatableData: CGFloat {
        get { hours }
        set { hours = newValue }
    }

    var body: some View {
        Canvas { context, size in
            let curve = RopeCurve(from: 9, to: size.width - 9, y: 30, sag: hours * 6)
            context.rope(curve.path(), travel: hours * 20)
            context.pulley(at: CGPoint(x: 9, y: 30), turn: .radians(hours * 2))
            context.pulley(at: CGPoint(x: size.width - 9, y: 30), turn: .radians(hours * 2))
            let wide = (size.width - 50) / 8
            let colors = TaskColor.allCases
            for index in 0..<8 {
                let there = min(max(hours - CGFloat(index), 0), 1)
                guard there > 0 else { continue }
                let x = 25 + wide * (CGFloat(index) + 0.5)
                let y = curve.height(at: x)
                let color = colors[index % colors.count]
                let rect = CGRect(x: x - wide / 2 + 3, y: y + 2, width: wide - 6, height: (46 + CGFloat(index % 3) * 8) * there)
                let cloth = Path(roundedRect: rect, cornerRadius: 4)
                context.fill(cloth, with: .color(color.cloth))
                var inside = context
                inside.clip(to: cloth)
                inside.fill(Path(CGRect(x: rect.minX, y: rect.maxY - 6, width: rect.width, height: 6)), with: .color(color.thread))
                if there > 0.6 { context.peg(at: CGPoint(x: x, y: y)) }
            }
        }
        .accessibilityHidden(true)
    }
}
