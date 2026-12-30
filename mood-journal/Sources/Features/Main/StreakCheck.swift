import SwiftUI

/// One day of the week on the streak page. An active day fills from its middle and its check draws
/// itself, one day after another.
struct StreakCheck: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isDone: Bool
    let order: Int
    @State private var filled = false
    @State private var drawn = false

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Theme.Radius.small - 4)
        shape
            .fill(Theme.card)
            .overlay { shape.fill(Theme.flame).scaleEffect(filled || reduceMotion ? 1 : 0.2).opacity(filled ? 1 : 0) }
            .overlay {
                CheckMark()
                    .trim(from: 0, to: drawn || reduceMotion ? 1 : 0)
                    .stroke(.white, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                    .opacity(filled ? 1 : 0)
                    .padding(Theme.Spacing.xs + 1)
            }
            .frame(width: Theme.Size.smallIcon, height: Theme.Size.smallIcon)
            .onAppear {
                guard isDone else { return }
                let wait = Motion.checkLead + Double(order) * Motion.checkStagger
                withAnimation(Motion.respecting(reduceMotion, Motion.card).delay(wait)) { filled = true }
                withAnimation(Motion.card.delay(wait + Motion.checkDraw)) { drawn = true }
            }
    }
}
