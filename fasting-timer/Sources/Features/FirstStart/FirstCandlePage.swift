import SwiftUI

/// The finished candle, cut to the length that fits the answers. It can be made longer or shorter here.
struct FirstCandlePage: View {
    let isOn: Bool
    let layout: TableLayout
    @Binding var plan: FastingProtocol
    let onBack: () -> Void
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(Candle.self) private var candle
    @Environment(DayClock.self) private var clock
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The long ones are part of Pro and are offered on the next page.
    private var limit: Int { min(18, model.profile.longestHours) }

    var body: some View {
        ZStack(alignment: .top) {
            if isOn { page }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .dynamicTypeSize(...Theme.Typeface.limit)
        .onChange(of: isOn) { if isOn { candle.plannedStart = preferences.nextStart(after: clock.now) } }
        .sensoryFeedback(.selection, trigger: plan)
    }

    @ViewBuilder private var page: some View {
        CutHandle(layout: layout, limit: limit, plan: plan) { plan = $0 }
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            BackButton(action: onBack)
            Text(model.profile.name.isEmpty ? "Your candle" : "\(model.profile.name), your candle")
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.onScene)
                .lineLimit(1)
            LengthWords(plan: plan, start: preferences.nextStart(after: clock.now), now: clock.now)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, layout.safeTop + Theme.Spacing.xxs)
        .transition(.asymmetric(insertion: .opacity.animation(Motion.arrive.delay(0.9)), removal: .move(edge: .top).combined(with: .opacity)))
        VStack(spacing: Theme.Spacing.sm) {
            LengthStepper(plan: plan, limit: limit) { new in
                plan = new
                candle.cut(to: new.fastHours)
            }
            MainButton(title: "Keep \(plan.fastHours) hours", action: onDone)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, layout.barLift + Theme.Spacing.xxs)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .transition(Motion.foot(reduceMotion, height: layout.foot))
    }
}
