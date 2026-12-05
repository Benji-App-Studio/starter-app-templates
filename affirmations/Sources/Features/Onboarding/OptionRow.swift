import SwiftUI

/// One answer: label on the left, the selection mark on the right. The same row serves single
/// and multi choice; the step decides what a tap does.
struct OptionRow: View {
    let option: OnboardingOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                if let symbol = option.symbol {
                    OptionGlyph(symbol: symbol)
                }
                Text(option.label)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                SelectionMark(isSelected: isSelected)
            }
            .padding(.horizontal, Theme.Spacing.md)
            .padding(.vertical, Theme.Spacing.sm)
            .frame(minHeight: Theme.Size.optionRow)
            .background(Theme.surface.opacity(isSelected ? 1 : 0.7), in: .rect(cornerRadius: Theme.Radius.control))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.control)
                    .strokeBorder(isSelected ? Theme.action : Theme.hairline, lineWidth: isSelected ? 1.5 : 1)
            }
            .contentShape(.rect(cornerRadius: Theme.Radius.control))
        }
        .buttonStyle(PressStyle())
        .animation(Motion.quick, value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// The small icon before a label: an SF Symbol, or a drawn mouth for the mood answers ("mood:0.5").
private struct OptionGlyph: View {
    let symbol: String

    var body: some View {
        Group {
            if symbol.hasPrefix("mood:"), let curve = Double(symbol.dropFirst(5)) {
                MoodCurve(curve: curve)
                    .stroke(Theme.ink, style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
                    .frame(width: 18, height: 10)
            } else {
                Image(systemName: symbol)
                    .font(.body)
                    .foregroundStyle(Theme.ink)
            }
        }
        .frame(width: 26, height: 26)
        .accessibilityHidden(true)
    }
}

/// A mouth: +1 is a full smile, 0 a flat line, -1 a full frown.
private struct MoodCurve: Shape {
    let curve: Double

    nonisolated func path(in rect: CGRect) -> Path {
        var path = Path()
        let lift = rect.height * curve
        path.move(to: CGPoint(x: rect.minX, y: rect.midY - lift / 2))
        path.addQuadCurve(
            to: CGPoint(x: rect.maxX, y: rect.midY - lift / 2),
            control: CGPoint(x: rect.midX, y: rect.midY + lift * 1.2)
        )
        return path
    }
}
