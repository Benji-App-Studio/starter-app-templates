import SwiftUI

/// The months, with this one in view. A tap opens the day. Or the whole year at once.
struct CalendarView: View {
    let diary: Diary
    @Environment(Navigator.self) private var navigator
    @State private var showsYear = false
    @State private var place: Day?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var textSize

    /// From the first written month, but a year at least, to half a year from now.
    private var months: [Day] {
        let now = diary.today.monthStart, first = min(now.addingMonths(-11), diary.logs.keys.min()?.monthStart ?? now)
        let count = (now.parts.year - first.parts.year) * 12 + now.parts.month - first.parts.month + 7
        return (0..<count).map { first.addingMonths($0) }
    }

    var body: some View {
        VStack(spacing: 0) {
            head
            ZStack {
                if showsYear {
                    YearView(diary: diary, months: months) { month in open(month) }.transition(turn)
                } else {
                    monthList.transition(turn)
                }
            }
            .overlay(alignment: .top) {
                // The months go in softly under the head.
                LinearGradient(colors: [Theme.page, Theme.page.opacity(0)], startPoint: .top, endPoint: .bottom).frame(height: 14).allowsHitTesting(false)
            }
        }
        .background(Theme.page.ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
        .onAppear { if place == nil { place = diary.today.monthStart } }
    }

    private var turn: AnyTransition { reduceMotion ? .opacity : .scale(scale: showsYear ? 0.86 : 1.12).combined(with: .opacity) }

    private var head: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            let isLarge = textSize.isAccessibilitySize
            let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs)) : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
            layout {
                PageTitle("Calendar").lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: Theme.Spacing.xs) {
                    small("Mark", symbol: "drop.fill") { navigator.sheet = .dates }.accessibilityLabel("Mark period days")
                    small(showsYear ? "Months" : "Year") { withAnimation(Motion.slide) { showsYear.toggle() } }
                }
            }
            CalendarLegend(showsGold: diary.book.input.showsFertile && !diary.book.input.isPregnant, showsLikely: !diary.book.input.isPregnant)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.sm)
        .padding(.bottom, Theme.Spacing.sm)
    }

    private func small(_ title: String, symbol: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let symbol { Image(systemName: symbol).imageScale(.small).foregroundStyle(Theme.accentInk) }
                Text(title)
            }
            .lineLimit(1).fixedSize()
            .font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
            .padding(.horizontal, Theme.Spacing.md).frame(minHeight: Theme.Size.hit).background(Theme.card, in: .capsule)
        }
        .buttonStyle(SinkStyle())
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var monthList: some View {
        let months = months
        return ScrollViewReader { reader in
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.md) {
                    ForEach(months, id: \.self) { month in MonthCard(month: month, diary: diary) { navigator.sheet = .day($0) }.id(month) }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, 10)
                .padding(.bottom, Theme.Size.tabBar + 64)
            }
            .scrollIndicators(.hidden)
            .onAppear { if let place { reader.scrollTo(place, anchor: .top) } }
            .onChange(of: place) { if let place { reader.scrollTo(place, anchor: .top) } }
        }
    }

    private func open(_ month: Day) {
        place = month
        withAnimation(Motion.slide) { showsYear = false }
    }
}

struct MonthCard: View {
    let month: Day
    let diary: Diary
    let onTap: (Day) -> Void

    var body: some View {
        let last = month + (month.daysInMonth - 1)
        Card(padding: Theme.Spacing.sm, spacing: Theme.Spacing.xs) {
            CardTitle(month.monthName).padding(.leading, Theme.Spacing.xs).padding(.top, Theme.Spacing.xxs)
            MonthGrid(month: month, info: diary.book.info(for: month...last), today: diary.today, hasDew: { diary.logs[$0]?.hasDetails == true && $0 <= diary.today }, onTap: onTap)
        }
    }
}

/// What the colours mean.
struct CalendarLegend: View {
    let showsGold: Bool
    var showsLikely = true

    var body: some View {
        FlowLayout(spacing: Theme.Spacing.xs) {
            item("Period") { Circle().fill(Theme.rose) }
            if showsLikely { item("Likely") { Circle().fill(Theme.roseSoft) } }
            if showsGold {
                item("Fertile") { Circle().fill(Theme.goldSoft) }
                item("Ovulation") { Circle().fill(Theme.gold) }
            }
            item("Written") { Circle().fill(Theme.leaf).padding(3) }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
    }

    private func item(_ name: String, @ViewBuilder mark: () -> some View) -> some View {
        HStack(spacing: 4) {
            mark().frame(width: 11, height: 11)
            Text(name).font(Theme.Typeface.small).foregroundStyle(Theme.secondary)
        }
    }
}
