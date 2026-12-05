import SwiftUI

/// The fertility line, the big countdown and the period button, with Posy beside it.
struct TodayHero: View {
    let math: CycleMath
    let onStart: () -> Void
    let onEnd: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var heroSize = Theme.Size.heroNumber

    private var theme: HomeTheme { model.homeTheme }

    var body: some View {
        VStack(spacing: Theme.Spacing.xs) {
            if model.showsFertilityLine, math.hasData, !isPeriod {
                Text(math.info(for: .now).chance.title)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(theme.subInk)
            }
            Text(content.kicker)
                .font(Theme.Typeface.title3)
                .foregroundStyle(theme.ink)
                .padding(.top, Theme.Spacing.sm)
            Text(content.headline)
                .font(Theme.Typeface.hero(heroSize))
                .foregroundStyle(content.isAccent ? Theme.accent : theme.ink)
                .contentTransition(.numericText())
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)
                .lineLimit(2)
            if let detail = content.detail {
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(theme.subInk)
                    .multilineTextAlignment(.center)
            }
            ZStack {
                Button(content.buttonTitle, action: buttonAction)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.onAccent)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .frame(minHeight: Theme.Size.tapTarget)
                    .background(Theme.accent, in: .capsule)
                    .buttonStyle(PressStyle())
                // At the accessibility text sizes the button needs the whole width.
                if let pose = model.buddy.pose, !typeSize.isAccessibilitySize {
                    Mascot(pose: pose, size: Theme.Size.buddy)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.trailing, Theme.Spacing.md)
                }
            }
            .frame(minHeight: Theme.Size.buddy)
            .padding(.top, Theme.Spacing.xs)
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, Theme.Spacing.gutter)
        .animation(Motion.animation(Motion.value, reduceMotion: reduceMotion), value: math.status)
        .sensoryFeedback(.success, trigger: isPeriod)
    }

    private var isPeriod: Bool {
        if case .period = math.status { return true }
        return false
    }

    private func buttonAction() {
        if model.goal == .pregnancy {
            model.openLog()
        } else if isPeriod {
            onEnd()
        } else {
            onStart()
        }
    }

    private var ovulationLine: String? {
        guard model.showsOvulation, model.goal != .pregnancy, let days = math.daysToOvulation else { return nil }
        switch days {
        case 0: return "Ovulation is expected today"
        case 1: return "Next ovulation: tomorrow"
        default: return "Next ovulation: \(days) days left"
        }
    }

    /// Trying to conceive leads with the fertile window instead of the period countdown.
    private var conceiveContent: HeroContent? {
        let today = math.info(for: .now)
        if today.isFertile || today.isOvulation {
            return HeroContent(kicker: "Fertile window", headline: today.isOvulation ? "Ovulation Day" : "Fertile Day",
                               detail: today.isOvulation ? nil : ovulationLine, isAccent: true, buttonTitle: "Period starts")
        }
        guard let window = math.nextFertileWindow else { return nil }
        let days = DayKey.days(from: .now, to: window.lowerBound)
        guard days > 0 else { return nil }
        return HeroContent(kicker: "Fertile window in", headline: days == 1 ? "1 Day" : "\(days) Days",
                           detail: ovulationLine, isAccent: false, buttonTitle: "Period starts")
    }

    private var content: HeroContent {
        if model.goal == .pregnancy, let pregnancy = math.pregnancy {
            return HeroContent(
                kicker: "Pregnancy",
                headline: "Week \(pregnancy.week)",
                detail: "Day \(pregnancy.day) · Due \(pregnancy.due.formatted(.dateTime.month(.abbreviated).day()))",
                isAccent: true,
                buttonTitle: "Log symptoms"
            )
        }
        if model.goal == .conceive, math.hasData, !isPeriod, let conceive = conceiveContent {
            return conceive
        }
        switch math.status {
        case .noData:
            return HeroContent(kicker: "Welcome to \(AppConfig.name)", headline: "Log your period",
                               detail: "Tap the button when it starts and predictions begin.",
                               isAccent: false, buttonTitle: "Period starts")
        case .period(let day):
            return HeroContent(kicker: "Period", headline: "Day \(day)", detail: ovulationLine,
                               isAccent: true, buttonTitle: "Period ends")
        case .upcoming(let days):
            return HeroContent(kicker: "Next period", headline: days == 1 ? "1 Day Left" : "\(days) Days Left",
                               detail: model.isIrregular ? "Give or take a few days" : ovulationLine,
                               isAccent: false, buttonTitle: "Period starts")
        case .dueToday:
            return HeroContent(kicker: "Next period", headline: "Expected today", detail: nil,
                               isAccent: true, buttonTitle: "Period starts")
        case .late(let days):
            return HeroContent(kicker: "Period", headline: days == 1 ? "1 Day Late" : "\(days) Days Late",
                               detail: "Log it when it starts and we'll adjust.",
                               isAccent: true, buttonTitle: "Period starts")
        }
    }
}
