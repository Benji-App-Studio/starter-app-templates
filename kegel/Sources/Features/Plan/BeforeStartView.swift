import SwiftUI

/// "Before you start": pick which of today's three sessions to do, see what is in it set by set,
/// read three short pointers, then Start training.
struct BeforeStartView: View {
    let level: Int
    let done: Set<Int>
    let isLocked: (Int) -> Bool
    let onStart: (Routine) -> Void
    let onUpgrade: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var slot: Int

    init(level: Int, slot: Int, done: Set<Int>, isLocked: @escaping (Int) -> Bool,
         onStart: @escaping (Routine) -> Void, onUpgrade: @escaping () -> Void) {
        self.level = level
        self.done = done
        self.isLocked = isLocked
        self.onStart = onStart
        self.onUpgrade = onUpgrade
        _slot = State(initialValue: slot)
    }

    private var routine: Routine {
        Program.kegelSession(level: level, slot: slot, rest: model.restSeconds)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    ArtPlate(name: "artKegel", height: Theme.Size.stepArt - Theme.Spacing.section)
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(routine.title)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                        Text("Level \(level) · \(routine.durationText) · \(routine.reps) reps")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.muted)
                    }
                    slotPicker
                    section("In this session") {
                        VStack(spacing: Theme.Spacing.xs) {
                            ForEach(routine.sets) { set in
                                setRow(set)
                            }
                        }
                    }
                    section("How to do it") {
                        VStack(alignment: .leading, spacing: 0) {
                            pointer("figure.seated.side", "Position", "Sit or lie down, knees bent, belly and thighs soft.")
                            pointer("lungs", "Breathing", "Breathe normally through every hold. Never hold your breath.")
                            pointer("scope", "The right muscle", "Lift as if stopping the flow of urine. Glutes and abs stay relaxed.")
                        }
                        .card()
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .background(Theme.background)
            .navigationTitle("Before you start")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                BottomBar {
                    PrimaryButton(title: isLocked(slot) ? "Unlock with Premium" : "Start training") {
                        if isLocked(slot) { return onUpgrade() }
                        onStart(routine)
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: slot)
        }
    }

    private var slotPicker: some View {
        HStack(spacing: Theme.Spacing.xs) {
            ForEach(1...Program.sessionsPerDay, id: \.self) { item in
                let isOn = item == slot
                let locked = isLocked(item)
                Button { slot = item } label: {
                    VStack(spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xxs) {
                            if locked {
                                Image(systemName: "lock.fill").font(Theme.Typeface.small)
                            } else if done.contains(item) {
                                Image(systemName: "checkmark").font(Theme.Typeface.small.weight(.bold))
                            }
                            Text("Session \(item)")
                                .font(Theme.Typeface.callout.weight(.semibold))
                        }
                        Text(item == Program.sessionsPerDay ? "Optional" : Program.kegelSession(level: level, slot: item, rest: model.restSeconds).durationText)
                            .font(Theme.Typeface.small)
                            .opacity(0.75)
                    }
                    .foregroundStyle(isOn ? Theme.onAccent : Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.optionHeight)
                    .background(isOn ? Theme.accent : Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
                }
                .buttonStyle(PressStyle())
                .motion(Motion.quick, value: isOn)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .dynamicTypeSize(...Theme.denseTypeLimit)
    }

    private func setRow(_ set: RoutineSet) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            SetGlyph(set: set, tint: set.kind == .rest ? Theme.muted : Theme.accent)
                .padding(Theme.Spacing.xs)
                .frame(width: Theme.Size.setTile, height: Theme.Size.setTile * 0.75)
                .background(Theme.well, in: .rect(cornerRadius: Theme.Radius.small))
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs / 2) {
                Text(set.name)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(set.kind == .rest ? Theme.muted : Theme.ink)
                Text(set.detail)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
            }
            Spacer(minLength: 0)
            Text(Duration.seconds(set.totalSeconds).formatted(.time(pattern: .minuteSecond)))
                .font(Theme.Typeface.callout.monospacedDigit())
                .foregroundStyle(Theme.faint)
        }
        .padding(Theme.Spacing.sm)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
        .accessibilityElement(children: .combine)
    }

    private func pointer(_ symbol: String, _ title: String, _ body: String) -> some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            Image(systemName: symbol)
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs / 2) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(body)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, Theme.Spacing.xs)
        .accessibilityElement(children: .combine)
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.title3)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }
}
