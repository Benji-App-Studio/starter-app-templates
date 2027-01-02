import SwiftUI

/// One sheet of the herbarium.
struct PressedCard: View {
    let cycle: CycleBook.Cycle
    let petals: [Petal]
    let tilt: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            PressedFlower(petals: petals, tilt: tilt).padding(.bottom, Theme.Spacing.xs)
            Text(cycle.start.text(.dateTime.month(.wide))).font(Theme.Typeface.heading)
            Text("\((cycle.length ?? 0).days)").font(Theme.Typeface.small)
        }
        .foregroundStyle(Theme.pencil)
        .padding(Theme.Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { Paper() }
        .clipShape(.rect(cornerRadius: 18))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cycle from \(cycle.start.long), \((cycle.length ?? 0).days), period \(cycle.periodLength.days)")
    }
}

/// The dried flower with its stem under two strips of tape.
struct PressedFlower: View {
    let petals: [Petal]
    let tilt: Double

    var body: some View {
        GeometryReader { box in
            let w = box.size.width, head = CGPoint(x: w * 0.5, y: w * 0.44)
            Canvas { context, _ in
                var stem = Path()
                stem.move(to: head)
                stem.addQuadCurve(to: CGPoint(x: w * (0.5 + tilt / 120), y: w * 1.16), control: CGPoint(x: w * 0.46, y: w * 0.86))
                context.stroke(stem, with: .color(Color(red: 0.48, green: 0.52, blue: 0.36)), style: StrokeStyle(lineWidth: w * 0.018, lineCap: .round))
                for (side, y) in [(-1.0, 0.99), (1.0, 1.05)] {
                    var leaf = context
                    leaf.translateBy(x: w * (0.5 + tilt / 190), y: w * y)
                    leaf.rotate(by: .degrees(side * 62))
                    leaf.fill(FlowerDrawing.petal(length: w * 0.24, width: w * 0.10, isRound: false, skew: 0), with: .color(Color(red: 0.55, green: 0.59, blue: 0.43)))
                }
                // Tape
                var tape = context
                tape.translateBy(x: w * (0.5 + tilt / 150), y: w * 1.11)
                tape.rotate(by: .degrees(tilt > 0 ? -8 : 9))
                tape.fill(Path(CGRect(x: -w * 0.13, y: -w * 0.03, width: w * 0.26, height: w * 0.06)), with: .color(.white.opacity(0.62)))
            }
            FlowerDrawing(petals: petals, palette: .pressed, open: Double(petals.count), isPressed: true)
                .frame(width: w * 0.84, height: w * 0.84)
                .rotationEffect(.degrees(tilt))
                .position(head)
        }
        .aspectRatio(1 / 1.18, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

/// Warm paper with its fibres.
struct Paper: View {
    var body: some View {
        Theme.paper.overlay {
            Canvas { context, size in
                for index in 0..<70 {
                    let x = FlowerDrawing.noise(index) * size.width, y = FlowerDrawing.noise(index + 300) * size.height, long = 4 + FlowerDrawing.noise(index + 80) * 9
                    var fibre = Path()
                    fibre.move(to: CGPoint(x: x, y: y))
                    fibre.addLine(to: CGPoint(x: x + long, y: y + (FlowerDrawing.noise(index + 9) - 0.5) * 6))
                    context.stroke(fibre, with: .color(Color(red: 0.45, green: 0.32, blue: 0.2).opacity(0.07)), lineWidth: 1)
                }
            }
        }
        .accessibilityHidden(true)
    }
}
