import SwiftUI

/// "December 2026" with arrows to the previous and next month.
struct MonthHeader: View {
    @Binding var month: Date
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack {
            arrow("chevron.left", label: "Previous month", step: -1)
            Spacer()
            Text(month.formatted(.dateTime.month(.wide).year()))
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .contentTransition(.numericText())
            Spacer()
            arrow("chevron.right", label: "Next month", step: 1)
        }
    }

    private func arrow(_ symbol: String, label: String, step: Int) -> some View {
        Button {
            withAnimation(Motion.animation(Motion.screen, reduceMotion: reduceMotion)) {
                month = DayKey.addMonths(step, to: month)
            }
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Theme.ink)
                .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                .background(Theme.well, in: .circle)
        }
        .buttonStyle(PressStyle())
        .accessibilityLabel(label)
    }
}
