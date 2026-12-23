import StoreKit
import SwiftData
import SwiftUI

/// The Store: the leaves balance, what leaves are, PRO, the colour looks and light or dark, ways
/// to get ahead (freeze or repair a streak, one more book slot) and two ways to earn leaves.
struct StoreView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.requestReview) private var requestReview
    @Query private var sessions: [ReadingSession]
    @State private var path = NavigationPath()
    @State private var wanted: Palette?
    @State private var confirmsLook = false
    @State private var showsShort = false
    @State private var purchases = 0

    private var stats: ReadingStats { ReadingStats(sessions: sessions, frozenDays: model.frozenDays) }
    private let columns = [GridItem(.adaptive(minimum: Theme.Size.gridCoverWidth), spacing: Theme.Spacing.sm, alignment: .top)]

    var body: some View {
        @Bindable var model = model
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Image(systemName: "leaf.fill")
                            .font(.title2)
                            .foregroundStyle(Theme.forest)
                        Text(model.leaves, format: .number)
                            .font(Theme.Typeface.bigNumber)
                            .monospacedDigit()
                            .foregroundStyle(Theme.ink)
                            .contentTransition(.numericText())
                            .animation(Motion.value, value: model.leaves)
                        Text(model.leaves == 1 ? "leaf" : "leaves")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                        Spacer(minLength: 0)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(model.leaves) leaves")

                    HStack(spacing: Theme.Spacing.sm) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                            Text("Read books to earn leaves.")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text("Use leaves to unlock looks, protect your streak and more.")
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.muted)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .card()

                    if !model.entitled { ProPromoCard() }

                    SectionLabel(title: "Looks")
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                        ForEach(Palette.allCases) { look in
                            LookCard(look: look, isActive: model.palette == look, isOwned: model.owns(look)) {
                                pick(look)
                            }
                        }
                    }
                    Picker("Appearance", selection: $model.appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    SectionLabel(title: "Get ahead")
                    VStack(spacing: Theme.Spacing.xs) {
                        StoreRow(
                            symbol: "snowflake", title: "Freeze today's reading streak",
                            detail: freezeDetail, price: StoreConfig.freezePrice, isEnabled: canFreeze
                        ) { buy(StoreConfig.freezePrice) { model.frozenDays.insert(DayKey.today) } }
                        StoreRow(
                            symbol: "bandage", title: "Repair reading streak",
                            detail: stats.canRepairStreak ? "Counts yesterday as a reading day" : "Your streak has no gap to mend",
                            price: StoreConfig.repairPrice, isEnabled: stats.canRepairStreak
                        ) { buy(StoreConfig.repairPrice) { model.frozenDays.insert(DayKey.today - 1) } }
                        StoreRow(
                            symbol: "plus.square.on.square", title: "Get an extra book",
                            detail: model.entitled ? "PRO has no book limit" : "Books unlocked: \(model.bookLimit)",
                            price: StoreConfig.bookSlotPrice, isEnabled: !model.entitled
                        ) { buy(StoreConfig.bookSlotPrice) { model.extraBookSlots += 1 } }
                    }

                    SectionLabel(title: "Leaves")
                    VStack(spacing: Theme.Spacing.xs) {
                        EarnRow(
                            reward: StoreConfig.rateReward, title: "Rate or review \(AppConfig.name)",
                            button: "Rate", isClaimed: model.claimedRewards.contains("rate")
                        ) {
                            requestReview()
                            if model.claim("rate", leaves: StoreConfig.rateReward) { purchases += 1 }
                        }
                        ShareLink(item: OnboardingConfig.inviteMessage) {
                            EarnRowLabel(
                                reward: StoreConfig.inviteReward, title: "Invite friends",
                                button: "Invite", isClaimed: model.claimedRewards.contains("invite")
                            )
                        }
                        .buttonStyle(PressStyle())
                        .simultaneousGesture(TapGesture().onEnded {
                            if model.claim("invite", leaves: StoreConfig.inviteReward) { purchases += 1 }
                        })
                    }
                    Text("Leaves are earned with the reading timer: one for every minute you read.")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(Theme.muted)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Store")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("More", systemImage: "gearshape") { path.append(MoreRoute.menu) }
                }
            }
            .moreDestinations { path.append($0) }
            .alert("Get this look?", isPresented: $confirmsLook, presenting: wanted) { look in
                Button("Cancel", role: .cancel) {}
                Button("Get \(look.title)") {
                    if model.buy(look) {
                        model.palette = look
                        purchases += 1
                    } else {
                        showsShort = true
                    }
                }
            } message: { look in
                Text("\(look.title) costs \(look.price) leaves. You have \(model.leaves). PRO unlocks every look.")
            }
            .alert("Not enough leaves!", isPresented: $showsShort) {
                Button("OK", role: .cancel) {}
                if !model.entitled {
                    Button("Get Pro") { model.presentPaywall() }
                }
            } message: {
                Text("Read with the timer to earn more: one leaf a minute, plus 50 for every achievement.")
            }
            .sensoryFeedback(.success, trigger: purchases)
            .sensoryFeedback(.selection, trigger: model.palette)
            .sensoryFeedback(.selection, trigger: model.appearance)
            .sensoryFeedback(.warning, trigger: showsShort) { _, new in new }
        }
    }

    private var canFreeze: Bool {
        let today = DayKey.today
        return stats.secondsByDay[today] == nil && !model.frozenDays.contains(today)
    }

    private var freezeDetail: String {
        let today = DayKey.today
        if model.frozenDays.contains(today) { return "Today is frozen" }
        if stats.secondsByDay[today] != nil { return "You already read today" }
        return "Keeps your streak if you can't read today"
    }

    private func pick(_ look: Palette) {
        if model.owns(look) {
            model.palette = look
        } else {
            wanted = look
            confirmsLook = true
        }
    }

    private func buy(_ price: Int, then apply: () -> Void) {
        if model.spend(price) {
            apply()
            purchases += 1
        } else {
            showsShort = true
        }
    }
}
