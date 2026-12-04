import SwiftUI

/// The first card on Today. Ready: when the next fast starts and Start Fasting. Running: a small
/// ring, how long so far and a link to the Fast tab.
struct NextFastCard: View {
    let fast: Fast?
    let plan: FastingProtocol
    let startHour: Int
    let startMinute: Int
    let now: Date
    let onStart: () -> Void
    let onOpen: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Side by side normally; the ring above the text at accessibility sizes.
    private var layout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.lg))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.lg))
    }

    var body: some View {
        layout {
            StageRing(progress: fast?.progress(at: now) ?? 0, goalHours: fast?.goalHours ?? plan.fastHours,
                      size: Theme.Size.cardRing, reached: fast?.isGoalReached(at: now) ?? false) {
                Image(systemName: fast == nil ? "moon.zzz.fill" : FastStage.stage(atHours: (fast?.duration(at: now) ?? 0) / 3600).symbol)
                    .font(.title)
                    .foregroundStyle(Theme.accent)
            }
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                if let fast {
                    Text("Fasting for").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    Text(FastFormat.duration(fast.duration(at: now)))
                        .font(Theme.Typeface.stat)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    LinkButton(title: "Open timer", color: Theme.accent, action: onOpen)
                } else {
                    Text("Next fast").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                    Text(FastFormat.time(FastCalendar.nextOccurrence(hour: startHour, minute: startMinute, after: now)))
                        .font(Theme.Typeface.stat)
                        .foregroundStyle(Theme.ink)
                    Button(action: onStart) {
                        Text("Start fasting")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.onAccent)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.tapTarget)
                            .background(Theme.accent, in: .capsule)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(padding: Theme.Spacing.lg)
    }
}
