import SwiftUI

/// A breathing pattern as a folded strip of paper. Up is in, flat is hold, down is out, and the wider a
/// fold, the longer it takes. It runs on for as long as there is room.
struct PatternStrip: View {
    let exercise: Exercise
    /// Points for one second. The same in every row, so patterns can be compared.
    var second: CGFloat = 5.5
    /// One breath, stretched over the whole width.
    var isSingle = false

    var body: some View {
        Canvas { context, size in
            let paper = exercise.category.paper
            let band = size.height * 0.42, travel = size.height - band
            let widths = Self.widths(of: exercise.phases, total: isSingle ? size.width : nil, second: second)
            let levels = BreathTimeline.levels(for: exercise.phases)
            var x: CGFloat = 0
            while x < size.width {
                for (index, phase) in exercise.phases.enumerated() {
                    let end = x + widths[index]
                    let from = travel * (1 - levels[index].start), to = travel * (1 - levels[index].end)
                    let fold = Path { path in
                        path.addLines([CGPoint(x: x, y: from), CGPoint(x: end, y: to),
                                       CGPoint(x: end, y: to + band), CGPoint(x: x, y: from + band)])
                        path.closeSubpath()
                    }
                    let light = switch phase.kind {
                    case .inhale: 0.14
                    case .hold, .rest: 0.0
                    case .exhale: -0.16
                    }
                    context.fill(fold, with: .color(paper.ground))
                    context.fill(fold, with: .color(light > 0 ? .white.opacity(light) : .black.opacity(-light)))
                    var line = Path()
                    line.move(to: CGPoint(x: x, y: from + band / 2))
                    line.addLine(to: CGPoint(x: end, y: to + band / 2))
                    context.stroke(line, with: .color(paper.print.opacity(0.9)), style: StrokeStyle(lineWidth: max(1.5, band * 0.13), dash: [band * 0.26, band * 0.26]))
                    x = end
                }
                if isSingle { break }
            }
        }
        .clipShape(.rect(cornerRadius: 3))
        .accessibilityHidden(true)
    }

    /// The width of each fold. A very short part of a single breath still gets room for its number.
    static func widths(of phases: [BreathPhase], total: CGFloat?, second: CGFloat = 1) -> [CGFloat] {
        guard let total else { return phases.map { $0.seconds * second } }
        let all = phases.reduce(0) { $0 + $1.seconds }
        let shares = phases.map { max(0.17, $0.seconds / all) }
        let sum = shares.reduce(0, +)
        return shares.map { total * $0 / sum }
    }
}
