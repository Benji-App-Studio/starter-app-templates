import SwiftData
import SwiftUI

/// How the batch went: what was baked and how the day is going, or a kind word about the burnt one.
/// The treats earned count up once after the card lands; with Reduce Motion they show their total
/// at once.
struct ResultCard: View {
    @Environment(RoomStore.self) private var room
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query private var sessions: [FocusSession]
    let state: TimerState
    let onDone: () -> Void
    @State private var counted = false

    var body: some View {
        switch state {
        case .finished(let minutes, let reward):
            CardShell(title: "FRESH BATCH!") {
                PetView(skin: room.skin, pose: .happy, size: Theme.Size.pose * 0.75)
                Text("\(minutes) MINUTES OF FOCUS BAKED")
                    .font(Theme.Typeface.label)
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                HStack(spacing: Theme.Spacing.lg) {
                    earned(.cookies, reward.cookies)
                    if reward.pies > 0 { earned(.pies, reward.pies) }
                }
                Text(day)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.inkSoft)
                    .multilineTextAlignment(.center)
                Button("COLLECT", action: onDone)
                    .buttonStyle(.compact(.sage))
            }
            .task { await countUp() }
        default:
            CardShell(title: "OH NO, IT BURNT!") {
                PetView(skin: room.skin, pose: .burnt, size: Theme.Size.pose * 0.75)
                Text("THAT'S OKAY! WE'LL BAKE ANOTHER BATCH TOGETHER.")
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                Button("OKAY", action: onDone)
                    .buttonStyle(.compact(.cream))
            }
        }
    }

    /// "BATCH 3 TODAY, 1H 15M IN ALL. 4 DAYS IN A ROW!"
    private var day: String {
        let log = BakeryLog(sessions: sessions)
        let today = "BATCH \(log.today.count) TODAY, \(BakeryLog.length(BakeryLog.minutes(log.today))) IN ALL."
        return log.streak > 1 ? "\(today) \(log.streak) DAYS IN A ROW!" : today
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
