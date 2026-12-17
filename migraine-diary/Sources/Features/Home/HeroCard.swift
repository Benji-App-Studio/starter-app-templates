import SwiftData
import SwiftUI

/// The top card. An attack still going: how long, with Update and It's over. A record left part
/// way: finish it. No records yet: a nudge toward the bolt. Otherwise: time since the last one.
struct HeroCard: View {
    let attacks: [Attack]

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @State private var ended = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    private var ongoing: Attack? { attacks.first { $0.isOngoing } }

    /// Which card shows, so the change between them crossfades.
    private var state: String {
        if let ongoing { return "ongoing-\(ongoing.id)" }
        if let unfinished { return "unfinished-\(unfinished.id)" }
        return attacks.isEmpty ? "first" : "calm"
    }
    private var unfinished: Attack? { attacks.first { $0.resumeStep != nil && !$0.isOngoing } }

    var body: some View {
        Group {
            if let ongoing {
                ongoingCard(ongoing)
            } else if let unfinished {
                unfinishedCard(unfinished)
            } else if let last = attacks.first {
                calmCard(last)
            } else {
                firstCard
            }
        }
        .id(state)
        .transition(.opacity)
        .motion(Motion.screen, value: state)
        .sensoryFeedback(.success, trigger: ended)
    }

    private func ongoingCard(_ attack: Attack) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack(spacing: Theme.Spacing.sm) {
                PainBadge(pain: attack.pain)
                VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                    StatusPill(text: "Attack in progress", color: Theme.warm)
                    TimelineView(.periodic(from: .now, by: 60)) { context in
                        Text("Going for \(DurationText.short(context.date.timeIntervalSince(attack.start)))")
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                    }
                }
            }
            Text("Started \(attack.start.formatted(date: .omitted, time: .shortened)). Rest if you can; update it whenever.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: Theme.Spacing.sm) {
                secondaryButton("Update") {
                    model.startLog(LogRequest(attackID: attack.id, step: .pain))
                }
                PrimaryButton(title: "It's over") { end(attack) }
            }
            .dynamicTypeSize(...Theme.denseTypeLimit)
        }
        .padding(Theme.Spacing.lg)
        .background(Theme.warmSoft, in: .rect(cornerRadius: Theme.Radius.card))
    }

    private func unfinishedCard(_ attack: Attack) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Label("Finish your record", systemImage: "square.and.pencil")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("From \(attack.start.formatted(.dateTime.weekday(.wide).hour().minute())). Pick up where you left off.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
            PrimaryButton(title: "Continue") {
                model.startLog(LogRequest(attackID: attack.id))
            }
        }
        .card(padding: Theme.Spacing.lg)
    }

    /// A wide banner: the time since the last attack in large type, with the resting figure on the
    /// right. At the largest text sizes the figure moves under the words so neither is squeezed.
    private func calmCard(_ last: Attack) -> some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    calmText(last)
                    calmArt.frame(maxWidth: .infinity)
                }
                .padding([.top, .horizontal], Theme.Spacing.lg)
            } else {
                HStack(alignment: .bottom, spacing: 0) {
                    calmText(last)
                        .padding([.leading, .vertical], Theme.Spacing.lg)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    calmArt
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: Theme.Size.calmCard, alignment: .leading)
        .background(Theme.stage, in: .rect(cornerRadius: Theme.Radius.card))
        .accessibilityElement(children: .combine)
    }

    private func calmText(_ last: Attack) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
            Text("Attack-free for")
                .font(Theme.Typeface.callout.weight(.medium))
                .foregroundStyle(Theme.muted)
            TimelineView(.periodic(from: .now, by: 60)) { context in
                Text(DurationText.short(context.date.timeIntervalSince(last.end ?? last.start)))
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .contentTransition(.numericText())
            }
            Text("Since \((last.end ?? last.start).formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.muted)
                .padding(.top, Theme.Spacing.xxs)
        }
    }

    private var calmArt: some View {
        Image(decorative: "pose-calm")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.calmArt, height: Theme.Size.calmArt)
            .padding(.trailing, Theme.Spacing.xs)
    }

    private var firstCard: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ArtPlate(name: "pose-calm", height: Theme.Size.firstRecordArt)
            Text("Log your first attack")
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
            Text("When a headache starts, tap the bolt at the bottom. Fill in what you can; the rest can wait.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
            PrimaryButton(title: "Log an attack") { model.startLog() }
            Label("The bolt is always in the middle of the bar below", systemImage: "arrow.down")
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.faint)
        }
        .card(padding: Theme.Spacing.lg)
    }

    private func secondaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: Theme.Size.primaryButton)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
    }

    private func end(_ attack: Attack) {
        attack.end = .now
        attack.updatedAt = .now
        try? context.save()
        let snapshot = AttackSnapshot(attack)
        let settings = model.reminders
        Task { await Reminders.schedule(for: snapshot, settings: settings) }
        ended += 1
    }
}
