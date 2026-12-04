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

    private let columns = [GridItem(.adaptive(minimum: 84), spacing: Theme.Spacing.xs)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack {
                    TextAction(title: "SHUFFLE", color: Theme.accentInk, action: shuffle)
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
                    Image(next.imageName)
                        .resizable().renderingMode(ready ? .original : .template).scaledToFit()
                        .foregroundStyle(Theme.silhouette)
                        .frame(width: Theme.Size.featured, height: Theme.Size.featured)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text(ready ? next.name : "Next character")
                            .font(Theme.Typeface.title3).foregroundStyle(Theme.ink)
                        Text(ready ? next.line : "Finish today's hydration goal to collect a new character.")
                            .font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("\(rewards.collected.count) of \(CritterCatalog.all.count) collected")
                            .font(Theme.Typeface.caption.weight(.semibold)).foregroundStyle(Theme.accentInk)
                    }
                    Spacer(minLength: 0)
                }
                PillButton(title: allowed ? "COLLECT CHARACTER" : "UNLOCK WITH PRO", systemImage: allowed ? "gift.fill" : "lock.fill",
                           tint: Theme.accent, foreground: .white, isEnabled: ready || !allowed) {
                    allowed ? collect() : onPaywall()
                }
            }
            .padding(Theme.Spacing.md)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        } else {
            Text("You have collected every daily character. Wow!")
                .font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
        }
    }

    private func section(title: String, critters: [Critter], note: String?) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionTitle(title: title, done: critters.filter(rewards.isCollected).count, total: critters.count, color: Theme.accentInk)
            if let note {
                Text(note).font(Theme.Typeface.subheadline).foregroundStyle(Theme.secondary)
            }
            LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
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
