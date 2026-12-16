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
                    .font(Theme.Typeface.callout.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                SelectionMark(isSelected: isSelected)
            }
            .padding(.leading, Theme.Spacing.md)
            .padding(.trailing, Theme.Spacing.sm + 2)
            .padding(.vertical, Theme.Spacing.xs + 2)
            .frame(minHeight: Theme.Size.optionRow)
            .background(isSelected ? Theme.surface : Theme.cardFill, in: .rect(cornerRadius: Theme.Radius.button))
            .overlay {
                RoundedRectangle(cornerRadius: Theme.Radius.button)
                    .strokeBorder(isSelected ? Theme.action.opacity(0.85) : Theme.cardStroke, lineWidth: isSelected ? 1.5 : 1)
            }
            .shadow(color: .black.opacity(isSelected ? 0.06 : 0.025), radius: isSelected ? 8 : 4, y: 2)
            .contentShape(.rect(cornerRadius: Theme.Radius.button))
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
