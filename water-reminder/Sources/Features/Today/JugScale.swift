import SwiftUI

/// The marks on the side of the glass, and the line at the goal.
struct JugScale: View {
    let layout: TodayLayout
    let goalMl: Int
    let unit: VolumeUnit
    /// The part of the goal that belongs to this hour; nil hides the mark.
    let pace: Double?
    /// The hour beside that mark.
    let hour: String
    @Environment(\.isUnderWater) private var isUnderWater

    var body: some View {
        Canvas { context, size in
            let color = isUnderWater ? Color.white : Theme.ink
            for mark in marks {
                let y = layout.top(for: Double(mark.ml) / Double(goalMl))
                let length: CGFloat = mark.isMain ? 18 : 9
                context.fill(Path(roundedRect: CGRect(x: 0, y: y - 1.25, width: length, height: 2.5), cornerRadius: 1.25),
                             with: .color(color.opacity(mark.isMain ? 0.75 : 0.4)))
                if mark.isMain {
                    context.draw(Text(mark.label).font(Theme.Typeface.mark).foregroundStyle(color.opacity(0.85)),
                                 at: CGPoint(x: 25, y: y), anchor: .leading)
                }
            }
            let goal = layout.fullTop
            var line = Path()
            line.move(to: CGPoint(x: 0, y: goal))
            line.addLine(to: CGPoint(x: size.width, y: goal))
            context.stroke(line, with: .color(color.opacity(0.55)), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, dash: [1, 8]))
            if let pace, pace > 0.02, pace < 0.985 {
                let y = layout.top(for: pace)
                let tint = isUnderWater ? Color.white : Theme.ring
                var arrow = Path()
                arrow.move(to: CGPoint(x: 78, y: y))
                arrow.addLine(to: CGPoint(x: 87, y: y - 6))
                arrow.addLine(to: CGPoint(x: 87, y: y + 6))
                arrow.closeSubpath()
                context.fill(arrow, with: .color(tint))
                context.draw(Text(hour).font(Theme.Typeface.mark).foregroundStyle(tint), at: CGPoint(x: 92, y: y), anchor: .leading)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityHidden(true)
    }

    private struct Mark { let ml: Int; let label: String; let isMain: Bool }

    /// Round numbers in the person's unit, about four of them with a name.
    private var marks: [Mark] {
        let total = Volume.exact(goalMl, in: unit)
        let steps: [Double] = unit == .ml ? [250, 500, 1000, 2000] : [8, 16, 32, 64]
        let step = steps.first { total / $0 <= 5.5 } ?? steps[steps.count - 1]
        return stride(from: step / 2, to: total * 0.97, by: step / 2).enumerated().compactMap { index, value in
            let isMain = index % 2 == 1
            guard value < total * 0.95 else { return nil }
            return Mark(ml: Volume.ml(from: value, in: unit), label: Int(value).formatted(), isMain: isMain)
        }
    }
}
