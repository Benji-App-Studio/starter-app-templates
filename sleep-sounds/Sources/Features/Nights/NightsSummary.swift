import SwiftUI

/// Three figures on the page (no cards), then the week on the clock. With nothing played yet the
/// figures read as dashes, the chart keeps its frame with tonight outlined, and the slot under it
/// opens tonight's mix. At the largest text sizes the figures stack.
struct NightsSummary: View {
    let sessions: [NightSession]

    @Environment(AppModel.self) private var model
    @Environment(Mixer.self) private var mixer
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Without a timer, tonight's outline runs to this hour (6 am).
    private static let morning = 30.0
    /// Tonight is outlined from now in the evening and small hours; in the day, from the usual start.
    private static let evening = 18.0
    /// Tonight's outline in the day when there is no usual start yet: 10:30 pm.
    private static let defaultStart = 22.5

    var body: some View {
        let bars = NightCalendar.lastSevenNights(sessions)
        let stats = WeekStats(bars: bars, sessions: sessions)
        let usual = NightCalendar.usualStart(bars)
        let planned = plannedTonight(bars: bars, usual: usual)
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.lg))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Theme.Spacing.md))

        VStack(alignment: .leading, spacing: Theme.Spacing.section) {
            layout {
                StatFigure(
                    value: "\(stats.nights)",
                    number: Double(stats.nights),
                    label: stats.nights == 1 ? "night this week" : "nights this week"
                )
                StatFigure(
                    value: stats.nights > 0 ? NightFormat.duration(Double(stats.averageMinutes) * 60) : "—",
                    number: Double(stats.averageMinutes),
                    label: "average night",
                    spokenValue: stats.nights > 0 ? nil : "No nights this week"
                )
                StatFigure(
                    value: stats.restedPercent.map { "\($0)%" } ?? "—",
                    number: Double(stats.restedPercent ?? 0),
                    label: "woke up rested",
                    spokenValue: stats.restedPercent == nil ? "No nights rated yet" : nil
                )
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("When you listened")
                    .font(Theme.Typeface.section)
                    .foregroundStyle(Theme.ink)
                    .accessibilityHidden(true)
                NightsChart(bars: bars, planned: planned, usualStart: usual)
                if let legend = legend(planned: planned, usual: usual, tonight: bars.last?.night) {
                    Text(legend)
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityHidden(true)
                }
            }

            if stats.nights == 0 {
                SlotRow(title: "Open tonight's mix", detail: tonightDetail, action: openMixer) {
                    MixTile(sounds: mixer.sounds)
                }
            }
        }
    }

    /// Tonight's planned night while nothing has played tonight: from now (or the usual start in
    /// the day) for the mixer's timer, or until morning without one.
    private func plannedTonight(bars: [NightBar], usual: Double?) -> NightWindow? {
        guard let tonight = bars.last, tonight.windows.isEmpty else { return nil }
        let now = NightCalendar.hours(of: .now, on: tonight.night)
        let start = now >= Self.evening ? now : usual ?? Self.defaultStart
        let end = mixer.timerMinutes.map { start + Double($0) / 60 } ?? Self.morning
        return NightWindow(start: start, end: min(Self.morning, max(start, end)), hues: mixer.sounds.map { SoundLibrary.sound($0.id).hue })
    }

    /// What the dashed marks stand for, in one or two short sentences.
    private func legend(planned: NightWindow?, usual: Double?, tonight: Date?) -> String? {
        guard let tonight else { return nil }
        var lines: [String] = []
        if let planned {
            lines.append("The outline is tonight from \(NightSpan.clock(NightCalendar.date(at: planned.start, on: tonight))), \(NightFormat.ending(mixer.timerMinutes)).")
        }
        if let usual {
            lines.append("The line is your usual start, \(NightSpan.clock(NightCalendar.date(at: usual, on: tonight))).")
        }
        return lines.isEmpty ? nil : lines.joined(separator: " ")
    }

    private var tonightDetail: String {
        mixer.hasSounds
            ? "\(SoundLibrary.describe(mixer.sounds)), \(NightFormat.ending(mixer.timerMinutes))"
            : "Pick sounds on the mixer, then press play"
    }

    private func openMixer() {
        model.tab = .mix
    }
}
