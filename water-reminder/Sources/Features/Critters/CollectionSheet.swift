import SwiftUI

/// The characters: the next one to collect (once today's goal is met), then every daily and
/// challenge character. Tapping a collected one makes it the shape Home fills.
struct CollectionSheet: View {
    let today: String
    let goalMet: Bool
    let isPro: Bool
    let onPaywall: () -> Void
    let onCollected: (Critter) -> Void

    @Environment(Rewards.self) private var rewards
    @Environment(HydrationSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var collectedNow = 0

    @Environment(\.dynamicTypeSize) private var typeSize

    private var columns: [GridItem] {
        Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.xxs), count: typeSize.isAccessibilitySize ? 3 : 5)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    Button(action: shuffle) {
                        Label("SHUFFLE", systemImage: "shuffle")
                            .font(Theme.Typeface.label)
                            .tracking(0.6)
                            .foregroundStyle(Theme.accentInk)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.closeButton)
                            .background(Theme.accentWash, in: .capsule)
                            .frame(minHeight: Theme.Size.hit)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .disabled(rewards.collected.count < 2)
                    Spacer()
                    CloseButton { dismiss() }
                }
                featured
                section(title: "Daily", critters: CritterCatalog.daily, note: nil)
                section(title: "Challenges", critters: CritterCatalog.challenge,
                        note: "Win a challenge character by finishing its 10-day challenge.")
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
        .background(Theme.background)
        .haptic(.success, trigger: collectedNow, enabled: settings.haptics)
        .haptic(.selection, trigger: rewards.activeCritterID, enabled: settings.haptics)
    }

    @ViewBuilder private var featured: some View {
        if let next = rewards.nextDaily {
            let allowed = isPro || rewards.dailyCollectedCount < CritterCatalog.freeDailyCount
            let ready = rewards.canCollect(today: today, goalMet: goalMet)
            VStack(spacing: Theme.Spacing.md) {
                HStack(spacing: Theme.Spacing.md) {
                    Image(decorative: next.imageName)
                        .resizable().renderingMode(ready ? .original : .template).scaledToFit()
                        .foregroundStyle(Theme.silhouette)
                        .padding(Theme.Spacing.sm)
                        .frame(width: Theme.Size.featured, height: Theme.Size.featured)
                        .background(Theme.coral.opacity(0.1), in: .circle)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(ready ? next.name : "Who's next?")
                            .font(Theme.Typeface.title2).foregroundStyle(Theme.ink)
                        Text(ready ? next.line : "Reach today's goal to meet a new friend tomorrow.")
                            .font(Theme.Typeface.callout).foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(rewards.collected.count) of \(CritterCatalog.all.count) collected")
                            .font(Theme.Typeface.callout.weight(.semibold)).foregroundStyle(Theme.accentInk)
                    }
                    Spacer(minLength: 0)
                }
                PillButton(title: allowed ? "ADOPT THEM" : "UNLOCK WITH PRO", systemImage: allowed ? "gift.fill" : "lock.fill",
                           tint: Theme.accent, foreground: .white, isEnabled: ready || !allowed) {
                    allowed ? collect() : onPaywall()
                }
            }
            .padding(.vertical, Theme.Spacing.xs)
        } else {
            Text("You have collected every daily character. Wow!")
                .font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
        }
    }

    private func section(title: String, critters: [Critter], note: String?) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: title, done: critters.filter(rewards.isCollected).count, total: critters.count,
                         color: Theme.accentInk, font: Theme.Typeface.display)
            if let note {
                Text(note).font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
            }
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xxs) {
                ForEach(critters) { critter in
                    CritterCell(critter: critter, collected: rewards.isCollected(critter),
                                active: rewards.activeCritterID == critter.id) {
                        rewards.activeCritterID = critter.id
                    }
                }
            }
        }
        .padding(.top, Theme.Spacing.sm)
    }

    private func collect() {
        guard let critter = rewards.collectNext(today: today) else { return }
        collectedNow += 1
        onCollected(critter)
    }

    private func shuffle() {
        let options = rewards.collected.filter { $0 != rewards.activeCritterID }
        if let pick = options.randomElement() { rewards.activeCritterID = pick }
    }
}
