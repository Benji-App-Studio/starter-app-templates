import SwiftUI

/// A chord box: six strings, five frets, X over muted strings, O over open ones, and a numbered dot
/// per finger (a bar for a barre). Low E is on the left, or on the right in left-handed mode.
struct ChordDiagram: View {
    let shape: ChordShape
    var leftHanded = false
    var showsFingers = true

    static let fretsShown = 5

    /// One colour per finger so a glance shows which finger goes where.
    static func color(finger: Int) -> Color {
        switch finger {
        case 1: Theme.danger
        case 2: Theme.accent
        case 3: Theme.violet
        default: Theme.gold
        }
    }

    private var strings: [Int] { leftHanded ? Array((0..<6).reversed()) : Array(0..<6) }

    var body: some View {
        GeometryReader { proxy in
            let labelWidth = proxy.size.width * 0.14
            let gridWidth = proxy.size.width - labelWidth * 2
            let top = proxy.size.height * 0.14
            let gridHeight = proxy.size.height - top - proxy.size.height * 0.04
            let spacing = gridWidth / 5
            let fretHeight = gridHeight / CGFloat(Self.fretsShown)
            let dot = min(spacing, fretHeight) * 0.78
            let origin = CGPoint(x: labelWidth, y: top)

            ZStack(alignment: .topLeading) {
                grid(origin: origin, width: gridWidth, height: gridHeight, spacing: spacing, fretHeight: fretHeight)
                markers(origin: origin, spacing: spacing, size: dot * 0.8)
                if shape.baseFret > 1 {
                    Text("\(shape.baseFret)")
                        .font(.system(size: max(10, fretHeight * 0.42), weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.muted)
                        .position(x: labelWidth / 2, y: origin.y + fretHeight / 2)
                }
                if let barre = shape.barre {
                    barreBar(barre: barre, origin: origin, spacing: spacing, fretHeight: fretHeight, dot: dot)
                }
                ForEach(Array(strings.enumerated()), id: \.element) { column, string in
                    let fret = shape.frets[string]
                    if fret > 0, !(shape.barre == fret && shape.fingers[string] == 1) {
                        fingerDot(finger: shape.fingers[string], size: dot)
                            .position(x: origin.x + CGFloat(column) * spacing,
                                      y: origin.y + (CGFloat(fret - shape.baseFret) + 0.5) * fretHeight)
                    }
                }
            }
        }
        .aspectRatio(0.82, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func grid(origin: CGPoint, width: CGFloat, height: CGFloat, spacing: CGFloat, fretHeight: CGFloat) -> some View {
        Canvas { context, _ in
            for column in 0..<6 {
                var path = Path()
                let x = origin.x + CGFloat(column) * spacing
                path.move(to: CGPoint(x: x, y: origin.y))
                path.addLine(to: CGPoint(x: x, y: origin.y + height))
                context.stroke(path, with: .color(Theme.muted.opacity(0.8)), lineWidth: 1.2)
            }
            for row in 0...Self.fretsShown {
                var path = Path()
                let y = origin.y + CGFloat(row) * fretHeight
                path.move(to: CGPoint(x: origin.x, y: y))
                path.addLine(to: CGPoint(x: origin.x + width, y: y))
                let isNut = row == 0 && shape.baseFret == 1
                context.stroke(path, with: .color(isNut ? Theme.ink : Theme.muted.opacity(0.6)), lineWidth: isNut ? 5 : 1.2)
            }
        }
    }

    private func markers(origin: CGPoint, spacing: CGFloat, size: CGFloat) -> some View {
        ForEach(Array(strings.enumerated()), id: \.element) { column, string in
            let fret = shape.frets[string]
            if fret <= 0 {
                Image(systemName: fret < 0 ? "xmark" : "circle")
                    .font(.system(size: size * 0.6, weight: .bold))
                    .foregroundStyle(fret < 0 ? Theme.muted : Theme.ink)
                    .position(x: origin.x + CGFloat(column) * spacing, y: origin.y - size * 0.75)
            }
        }
    }

    private func barreBar(barre: Int, origin: CGPoint, spacing: CGFloat, fretHeight: CGFloat, dot: CGFloat) -> some View {
        let covered = strings.enumerated().filter { shape.frets[$0.element] >= barre && shape.frets[$0.element] > 0 }.map(\.offset)
        let first = CGFloat(covered.min() ?? 0), last = CGFloat(covered.max() ?? 5)
        return Capsule()
            .fill(Self.color(finger: 1))
            .overlay {
                if showsFingers {
                    Text("1")
                        .font(.system(size: dot * 0.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink)
                }
            }
            .frame(width: (last - first) * spacing + dot, height: dot)
            .position(x: origin.x + (first + last) / 2 * spacing,
                      y: origin.y + (CGFloat(barre - shape.baseFret) + 0.5) * fretHeight)
    }

    private func fingerDot(finger: Int, size: CGFloat) -> some View {
        Circle()
            .fill(Self.color(finger: finger))
            .frame(width: size, height: size)
            .overlay {
                if showsFingers, finger > 0 {
                    Text("\(finger)")
                        .font(.system(size: size * 0.5, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.ink)
                }
            }
    }

    private var accessibilityText: String {
        let names = ["low E", "A", "D", "G", "B", "high E"]
        let parts = (0..<6).map { index -> String in
            let fret = shape.frets[index]
            if fret < 0 { return "\(names[index]) muted" }
            if fret == 0 { return "\(names[index]) open" }
            return "\(names[index]) fret \(fret)"
        }
        return "\(shape.name) chord: " + parts.joined(separator: ", ")
    }
}
