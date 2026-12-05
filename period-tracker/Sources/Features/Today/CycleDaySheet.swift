import SwiftUI

/// What today's cycle day means: a large ring, the phase and its explanation, the next dates and
/// the routine that fits.
struct CycleDaySheet: View {
    let math: CycleMath
    let onRoutine: () -> Void
    @Environment(\.dismiss) private var dismiss

    private var info: DayInfo { math.info(for: .now) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    CycleRing(
                        progress: math.cycleDay.map { min(Double($0) / Double(max(math.averageCycle, 1)), 1) } ?? 0,
                        color: info.phase?.color ?? Theme.accent,
                        size: Theme.Size.sheetRing,
                        lineWidth: Theme.Stroke.bigRing
                    ) {
                        Image(systemName: info.phase == .period ? "drop.fill" : "sparkle")
                            .font(.largeTitle)
                            .foregroundStyle(info.phase?.color ?? Theme.accent)
                    }
                    VStack(spacing: Theme.Spacing.xxs) {
                        Text(math.cycleDay.map { "Cycle day \($0)" } ?? "Cycle day")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Text(info.phase?.title ?? "No cycle yet")
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                    }
                    Text(info.phase?.explanation ?? "Log a period and Petalday will show what each day of your cycle means.")
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                    if math.hasData {
                        VStack(spacing: 0) {
                            if let next = math.nextStart {
                                row("Next period", next.formatted(.dateTime.month(.abbreviated).day()))
                            }
                            if let window = math.nextFertileWindow {
                                Divider().overlay(Theme.hairline)
                                row("Fertile window", "\(window.lowerBound.formatted(.dateTime.month(.abbreviated).day())) – \(window.upperBound.formatted(.dateTime.month(.abbreviated).day()))")
                            }
                            Divider().overlay(Theme.hairline)
                            row("Average cycle", "\(math.averageCycle) days")
                        }
                        .card()
                    }
                    Button {
                        dismiss()
                        onRoutine()
                    } label: {
                        HStack(spacing: Theme.Spacing.md) {
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(info.phase == .period ? "Ease cramps" : "Move gently")
                                    .font(Theme.Typeface.headline)
                                Text("Guided routines in Self Care")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                            .foregroundStyle(Theme.ink)
                            Spacer()
                            Mascot(pose: .yoga, size: Theme.Size.smallArt)
                        }
                        .card(fill: Theme.accentSoft)
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    private func row(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundStyle(Theme.muted)
            Spacer()
            Text(value).foregroundStyle(Theme.ink).fontWeight(.semibold)
        }
        .font(Theme.Typeface.callout)
        .padding(.vertical, Theme.Spacing.sm)
    }
}
