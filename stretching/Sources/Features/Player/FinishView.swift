import SwiftUI

/// The end of a class: Noa cheering, minutes, points and calories, and whether it went to Apple Health.
struct FinishView: View {
    let session: ClassSession
    let healthOn: Bool
    let onDone: () -> Void
    @State private var celebrating = false

    var body: some View {
        ZStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    Image("noa-cheer")
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 260)
                        .accessibilityHidden(true)
                    VStack(spacing: Theme.Spacing.xs) {
                        Text("Class complete")
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.Player.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(session.title)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.Player.secondary)
                    }
                    HStack(spacing: Theme.Spacing.sm) {
                        let minutes = max(1, session.seconds / 60)
                        tile("\(minutes)", minutes == 1 ? "minute" : "minutes")
                        tile("+\(session.points)", session.points == 1 ? "point" : "points")
                        if session.calories > 0 {
                            tile("\(session.calories)", session.calories == 1 ? "calorie" : "calories")
                        }
                    }
                    .dynamicTypeSize(...Theme.denseTypeLimit)
                    if healthOn {
                        Label(session.savedToHealth ? "Saved to Apple Health" : "Saving to Apple Health…",
                              systemImage: "heart.fill")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.Player.secondary)
                            .contentTransition(.opacity)
                    }
                    if let day = session.programDay {
                        Text("Day \(day) done")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.Player.accent)
                    }
                }
                .padding(Theme.Spacing.gutter)
                .frame(maxWidth: .infinity)
            }
            Confetti(isActive: celebrating)
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: onDone) {
                Text("Done")
                    .font(.headline)
                    .foregroundStyle(Theme.Player.background)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                    .background(Theme.Player.accent, in: .rect(cornerRadius: Theme.Radius.control))
            }
            .buttonStyle(PressStyle())
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .sensoryFeedback(.success, trigger: celebrating) { _, new in new }
        .onAppear { celebrating = true }
    }

    private func tile(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(Theme.Typeface.stat)
                .monospacedDigit()
                .foregroundStyle(Theme.Player.ink)
            Text(label)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.Player.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.Player.stage, in: .rect(cornerRadius: Theme.Radius.control))
        .accessibilityElement(children: .combine)
    }
}
