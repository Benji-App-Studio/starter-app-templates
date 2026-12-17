import SwiftUI

/// The top of the summary: when it started and how long it lasted, then the pain as a ten-step
/// bar beside the face. Each half is a button that opens its step to change it.
struct SummaryHero: View {
    let start: Date
    let end: Date?
    let pain: Int?
    let onEditTime: () -> Void
    let onEditPain: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: onEditTime) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .top, spacing: Theme.Spacing.md) { started; Spacer(minLength: 0); lasted }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) { started; lasted }
                }
                .padding(Theme.Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .combine)
            .accessibilityHint("Edit the time")

            Divider().overlay(Theme.hairline)

            Button(action: onEditPain) {
                HStack(spacing: Theme.Spacing.md) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text("Pain at its worst")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                        bar
                        Text(pain.map { "\($0) of 10, \(PainWords.label($0).lowercased())" } ?? "Not recorded")
                            .font(Theme.Typeface.callout.weight(.medium))
                            .foregroundStyle(Theme.ink)
                    }
                    PainFace(level: Double(pain ?? 0), isSet: pain != nil)
                        .frame(width: Theme.Size.summaryFace, height: Theme.Size.summaryFace)
                }
                .padding(Theme.Spacing.md)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityElement(children: .combine)
            .accessibilityHint("Edit the pain")
        }
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private var started: some View {
        stat("Started", start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).hour().minute()))
    }

    private var lasted: some View {
        TimelineView(.periodic(from: .now, by: 60)) { context in
            stat(end == nil ? "Going for" : "Lasted",
                 DurationText.short((end ?? context.date).timeIntervalSince(start)))
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.hair) {
            Text(label)
                .font(Theme.Typeface.caption.weight(.semibold))
                .foregroundStyle(Theme.muted)
            Text(value)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Ten short segments, filled with the ramp up to the level.
    private var bar: some View {
        HStack(spacing: Theme.Spacing.hair) {
            ForEach(1...10, id: \.self) { step in
                RoundedRectangle(cornerRadius: Theme.Radius.tiny)
                    .fill(step <= (pain ?? 0) ? Theme.pain(step) : Theme.track)
                    .frame(height: Theme.Size.painBar)
            }
        }
        .accessibilityHidden(true)
    }
}
