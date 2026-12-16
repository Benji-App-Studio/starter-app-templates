import SwiftUI

/// How the batch went: what was baked, or a kind word about the burnt one. The treats earned
/// count up once after the card lands; with Reduce Motion they show their total at once.
struct ResultCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let state: TimerState
    let onDone: () -> Void
    @State private var counted = false

    var body: some View {
        switch state {
        case .finished(let minutes, let reward):
            CardShell(title: "FRESH BATCH!") {
                PetView(skin: room.skin, pose: .cookie, size: Theme.Size.pose * 0.7)
                Text("\(minutes) MINUTES OF FOCUS BAKED")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.lg) {
                    earned(.cookies, reward.cookies)
                    if reward.pies > 0 { earned(.pies, reward.pies) }
                }
                Button("COLLECT", action: onDone)
                    .buttonStyle(.compact(.sage))
            }
            .task { await countUp() }
        default:
            CardShell(title: "OH NO, IT BURNT!") {
                PetView(skin: room.skin, pose: .burnt, size: Theme.Size.pose * 0.7, breathes: false)
                Text("THAT'S OKAY! WE'LL BAKE ANOTHER BATCH TOGETHER.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Button("OKAY", action: onDone)
                    .buttonStyle(.compact(.cream))
            }
        }
    }

    private func earned(_ currency: Currency, _ amount: Int) -> some View {
        HStack(spacing: Theme.Spacing.xs) {
            Image(decorative: currency.icon)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
            Text("+\(counted ? amount : 0)")
                .font(Theme.Typeface.title)
                .monospacedDigit()
                .foregroundStyle(Theme.ink)
                .contentTransition(.numericText(value: Double(counted ? amount : 0)))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(amount) \(currency.name.lowercased()) earned")
    }

    private func countUp() async {
        guard !counted else { return }
        if reduceMotion {
            counted = true
            return
        }
        try? await Task.sleep(for: Motion.countDelay)
        withAnimation(Motion.count) { counted = true }
    }
}
