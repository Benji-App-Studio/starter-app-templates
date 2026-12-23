import SwiftUI

/// Step 12: a reminder warm-up before the system prompt. "Not now" moves on without asking.
struct NotifyStep: View {
    let dayTime: DayTime
    let onSkip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var delivered = false

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            StepText(lead: "We will help you", emphasis: "stay consistent",
                     detail: "One gentle reminder at the time you picked. Change or turn it off any time.")
            HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                Image(decorative: "art-orb")
                    .resizable()
                    .scaledToFill()
                    .frame(width: 40, height: 40)
                    .clipShape(.rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    HStack {
                        Text(AppConfig.name).font(Theme.Typeface.label)
                        Spacer()
                        Text(timeText).font(Theme.Typeface.caption).opacity(0.7)
                    }
                    Text("Time to breathe").font(Theme.Typeface.headline)
                    Text("Daily breath: a few slow minutes.").font(Theme.Typeface.callout)
                }
            }
            .foregroundStyle(Theme.Dusk.onLight)
            .padding(Theme.Spacing.md)
            .background(.white.opacity(0.92), in: .rect(cornerRadius: Theme.Radius.card))
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Example reminder: Time to breathe, at \(timeText)")
            .opacity(delivered ? 1 : 0)
            .offset(y: delivered || reduceMotion ? 0 : -Motion.rise)
            TextLink(title: "Not now", action: onSkip)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.Dusk.secondary)
        }
        .task {
            try? await Task.sleep(for: .milliseconds(250))
            withAnimation(Motion.gated(Motion.step, reduceMotion: reduceMotion)) { delivered = true }
        }
    }

    private var timeText: String {
        let t = dayTime.reminderTime
        let date = Calendar.current.date(bySettingHour: t.hour, minute: t.minute, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}
