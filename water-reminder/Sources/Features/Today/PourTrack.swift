import SwiftUI

/// Where one drink took the day, drawn under its row: the goal as an empty track, what was drunk
/// before it in light water, and the drink itself in deep water. Past the goal the track is simply
/// full; the row's words say "goal met". VoiceOver skips it: the row says the running total.
struct PourTrack: View {
    let beforeMl: Int
    let amountMl: Int
    let goalMl: Int

    var body: some View {
        Canvas { context, size in
            let radius = size.height / 2
            let goal = Double(max(1, goalMl))
            let before = min(1, Double(beforeMl) / goal)
            let after = min(1, Double(beforeMl + amountMl) / goal)
            let track = CGRect(origin: .zero, size: size)
            context.fill(Path(roundedRect: track, cornerRadius: radius), with: .color(Theme.hairline))
            if after > 0 {
                let drunk = CGRect(x: 0, y: 0, width: size.width * after, height: size.height)
                context.fill(Path(roundedRect: drunk, cornerRadius: radius), with: .color(Theme.water))
            }
            if after > before {
                let drink = CGRect(
                    x: size.width * before,
                    y: 0,
                    width: size.width * (after - before),
                    height: size.height
                )
                context.fill(Path(roundedRect: drink, cornerRadius: radius), with: .color(Theme.accent))
            }
        }
        .frame(height: Theme.Stroke.pourTrack)
        .accessibilityHidden(true)
    }
}
