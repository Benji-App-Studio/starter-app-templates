import SwiftData
import SwiftUI

/// The knife: pull the top of the candle up or down, or use the buttons. Above 18 hours it is part of Pro.
struct CutView: View {
    let isOn: Bool
    let layout: TableLayout
    let active: Fast?
    @Environment(AppModel.self) private var model
    @Environment(FastingPreferences.self) private var preferences
    @Environment(FastLog.self) private var log
    @Environment(Candle.self) private var candle
    @Environment(Navigator.self) private var navigator
    @Environment(DayClock.self) private var clock
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var chosen: FastingProtocol?

    private var plan: FastingProtocol { chosen ?? active.map { .with(id: $0.protocolID) } ?? preferences.plan }
    private var isLocked: Bool { plan.isPro && !model.entitled }

    var body: some View {
        ZStack(alignment: .top) {
            if isOn { page }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .dynamicTypeSize(...Theme.Typeface.limit)
        .sensoryFeedback(.selection, trigger: plan)
        .onChange(of: isOn) {
            if isOn {
                chosen = nil
                if active == nil { candle.plannedStart = preferences.nextStart(after: clock.now) }
            } else {
                candle.show(hours: active?.goalHours ?? preferences.plan.fastHours, startedAt: active?.startedAt)
            }
        }
    }

    @ViewBuilder private var page: some View {
        CutHandle(layout: layout, limit: model.profile.longestHours, plan: plan) { chosen = $0 }
        ZStack(alignment: .topTrailing) {
            LengthWords(plan: plan, start: active?.startedAt ?? preferences.nextStart(after: clock.now), now: clock.now)
                .padding(.trailing, Theme.Size.hit)
            CloseButton { navigator.cut(false) }.padding(.trailing, -2)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, layout.safeTop + Theme.Spacing.sm)
        .transition(Motion.words(reduceMotion))
        VStack(spacing: Theme.Spacing.sm) {
            LengthStepper(plan: plan, limit: model.profile.longestHours) { set($0) }
            MainButton(title: isLocked ? "See Pro" : active == nil ? "Use \(plan.fastHours) hours" : "Cut it to \(plan.fastHours) hours", action: save)
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.bottom, layout.barLift + Theme.Spacing.xxs)
        .frame(maxHeight: .infinity, alignment: .bottom)
        .transition(Motion.foot(reduceMotion, height: layout.foot))
    }

    private func set(_ new: FastingProtocol) {
        chosen = new
        candle.cut(to: new.fastHours)
    }

    private func save() {
        if isLocked { return navigator.askPrice(.longCandle) }
        preferences.protocolID = plan.id
        if let active { log.cut(active, to: plan, context: context) }
        navigator.cut(false)
    }
}

/// The finger on the top of the candle.
struct CutHandle: View {
    let layout: TableLayout
    let limit: Int
    let plan: FastingProtocol
    let onChange: (FastingProtocol) -> Void
    @Environment(Candle.self) private var candle
    @State private var grip: Double?

    var body: some View {
        Color.clear
            .contentShape(.rect)
            .gesture(DragGesture(minimumDistance: 4).onChanged { value in
                let hour = layout.hour(candle.panel.to)
                if grip == nil { grip = Double(plan.fastHours) }
                let length = min(Double(limit) + 0.4, max(11.6, (grip ?? 16) - value.translation.height / hour))
                candle.stretch(to: length)
                let near = FastingProtocol.nearest(to: length, upTo: limit)
                if near != plan { onChange(near) }
            }.onEnded { _ in
                grip = nil
                candle.cut(to: plan.fastHours)
            })
            .accessibilityHidden(true)
    }
}

/// "16 hours", from when to when, and a line about it.
struct LengthWords: View {
    let plan: FastingProtocol
    let start: Date
    let now: Date

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Text("\(plan.fastHours) hours")
                .font(Theme.Typeface.display)
                .contentTransition(.numericText(value: Double(plan.fastHours)))
                .accessibilityAddTraits(.isHeader)
            Text("\(FastFormat.time(start)) to \(FastFormat.time(start.addingTimeInterval(Double(plan.fastHours) * 3600)))")
                .font(Theme.Typeface.heading)
                .contentTransition(.numericText())
            Text(plan.note).font(Theme.Typeface.note).foregroundStyle(Theme.onScene)
        }
        .foregroundStyle(Theme.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(Motion.quick, value: plan)
        .dynamicTypeSize(...Theme.Typeface.limit)
    }
}

/// Shorter, longer.
struct LengthStepper: View {
    let plan: FastingProtocol
    let limit: Int
    let onChange: (FastingProtocol) -> Void
    @Environment(AppModel.self) private var model

    private var lengths: [FastingProtocol] { FastingProtocol.all.filter { $0.fastHours <= limit } }
    private var place: Int { lengths.firstIndex(of: plan) ?? 0 }

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            button("minus", "Shorter", place > 0) { onChange(lengths[place - 1]) }
            HStack(spacing: 6) {
                if plan.isPro, !model.entitled {
                    ProMark()
                }
                Text("\(plan.fastHours) h fast, \(plan.eatHours) h open").font(Theme.Typeface.strong).foregroundStyle(Theme.ink)
                    .contentTransition(.numericText())
                    .lineLimit(2).minimumScaleFactor(0.8).multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            button("plus", "Longer", place < lengths.count - 1) { onChange(lengths[place + 1]) }
        }
        .padding(7)
        .background(Theme.card, in: .capsule)
        .animation(Motion.quick, value: plan)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Length")
        .accessibilityValue("\(plan.fastHours) hours\(plan.isPro && !model.entitled ? ", part of Pro" : "")")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if place < lengths.count - 1 { onChange(lengths[place + 1]) }
            case .decrement: if place > 0 { onChange(lengths[place - 1]) }
            @unknown default: break
            }
        }
    }

    private func button(_ symbol: String, _ name: String, _ isOn: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.headline.weight(.bold))
                .foregroundStyle(Theme.ink)
                .frame(width: 46, height: 46)
                .background(Theme.well, in: .circle)
                .contentShape(.circle)
        }
        .buttonStyle(SinkStyle())
        .disabled(!isOn)
        .opacity(isOn ? 1 : 0.4)
        .accessibilityLabel(name)
    }
}
