import SwiftData
import SwiftUI

/// One workout before it starts: its icon and length, Start, three quick settings (partner, rounds,
/// voice), then every move with the times to change. Tapping a move opens its form tip. One of your
/// own workouts can be edited or deleted from here.
struct WorkoutDetailView: View {
    let workout: Workout
    /// Set for a workout the person made.
    var own: OwnWorkout?
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Nil until you pick: then the level and the subscription decide.
    @State private var chosenRounds: Int?
    @State private var showsRounds = false
    @State private var showsVoice = false
    @State private var showsTimes = false
    @State private var showsEditor = false
    @State private var confirmsDelete = false
    @State private var info: Move?

    private var rounds: Int { chosenRounds ?? model.startingRounds }
    private var isUnlocked: Bool { workout.isFree || model.entitled }

    var body: some View {
        let moves = workout.moves(for: model.limitations)
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                heading(moves: moves.count)
                if isUnlocked {
                    PrimaryButton(title: "Start workout", systemImage: "play.fill", isEnabled: !moves.isEmpty) {
                        model.launch = Trainer(model: model, sessions: []).launch(workout, rounds: rounds)
                    }
                } else {
                    PrimaryButton(title: "Unlock with Pro", systemImage: "lock.open.fill") { model.requestPro() }
                }
                actions
                movesHeader
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(moves) { move in
                        Button { info = move } label: {
                            MoveRow(move: move, partner: model.partner, timing: model.timing)
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityHint("Shows how to do it")
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showsRounds) {
            RoundsSheet(chosen: $chosenRounds, moves: moves.count)
        }
        .sheet(isPresented: $showsVoice) { VoiceSheet() }
        .sheet(isPresented: $showsTimes) { TimesSheet() }
        .sheet(isPresented: $showsEditor) { OwnWorkoutEditor(editing: own) }
        .toolbar {
            if own != nil {
                Menu("More", systemImage: "ellipsis") {
                    Button("Edit", systemImage: "pencil") { showsEditor = true }
                    Button("Delete", systemImage: "trash", role: .destructive) { confirmsDelete = true }
                }
                .confirmationDialog("Delete \(workout.title)?", isPresented: $confirmsDelete, titleVisibility: .visible) {
                    Button("Delete workout", role: .destructive, action: delete)
                } message: {
                    Text("The times you did it stay in your history.")
                }
            }
        }
        .sheet(item: $info) { move in
            MoveInfoSheet(move: move, partner: model.partner)
        }
        .sensoryFeedback(.selection, trigger: rounds)
    }

    private func delete() {
        guard let own else { return }
        dismiss()
        context.delete(own)
        try? context.save()
    }

    /// The title of the list with the times beside it; at the largest text they go under it.
    private var movesHeader: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
        return layout {
            Text("Moves")
                .font(.title3.weight(.bold))
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.sm) }
            Button { showsTimes = true } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Text("\(model.timing.work) s, rest \(model.timing.rest) s")
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    Image(systemName: "slider.horizontal.3").accessibilityHidden(true)
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Moves of \(model.timing.work) seconds, rests of \(model.timing.rest) seconds")
            .accessibilityHint("Changes the times")
        }
        .padding(.top, Theme.Spacing.xs)
    }

    private func heading(moves: Int) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Image(systemName: workout.symbol)
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(Theme.accent)
                .frame(width: 72, height: 72)
                .background(Theme.accentSoft, in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Text(workout.title)
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text("\(moves.counted("move")), about \(model.timing.minutes(moves: moves, rounds: rounds)) min")
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.secondary)
                    .contentTransition(.numericText())
                    .animation(Motion.quick, value: rounds)
            }
            Text("\(workout.summary).")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Partner, rounds and voice as three tiles in a row; they stack at large text sizes.
    private var actions: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Theme.Spacing.sm) { tiles }
            VStack(spacing: Theme.Spacing.sm) { tiles }
        }
    }

    @ViewBuilder private var tiles: some View {
        @Bindable var model = model
        Menu {
            Picker("Partner", selection: $model.partner) {
                ForEach(Partner.allCases) { Text($0.name).tag($0) }
            }
        } label: {
            tile(symbol: "person.fill", title: model.partner.name, caption: "Partner")
        }
        .accessibilityLabel("Partner, \(model.partner.name)")
        Button { showsRounds = true } label: {
            tile(symbol: "repeat", title: rounds.counted("round"), caption: "Rounds")
        }
        .accessibilityLabel("Rounds, \(rounds)")
        Button { showsVoice = true } label: {
            tile(symbol: model.coachLevel.symbol, title: model.coachLevel.shortTitle, caption: "Voice")
        }
        .accessibilityLabel("Voice, \(model.coachLevel.title)")
    }

    private func tile(symbol: String, title: String, caption: String) -> some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Image(systemName: symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(height: 28)
                .contentTransition(.symbolEffect(.replace))
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
                .contentTransition(.opacity)
            Text(caption)
                .font(Theme.Typeface.caption)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Radius.card).strokeBorder(Theme.hairline)
        }
        .contentShape(.rect(cornerRadius: Theme.Radius.card))
    }
}

/// One, two or three rounds with how long each takes. More than one round is part of Pro.
private struct RoundsSheet: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var chosen: Int?
    let moves: Int
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss

    private var rounds: Int { chosen ?? model.startingRounds }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Each round runs every move once, with a short break between rounds.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    GroupedRows {
                        ForEach(1...3, id: \.self) { count in
                            Button { pick(count) } label: {
                                HStack {
                                    // Side by side normally; the minutes go under the name at accessibility sizes.
                                    let layout = typeSize.isAccessibilitySize
                                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                                        : AnyLayout(HStackLayout())
                                    layout {
                                        Text(["One round", "Two rounds", "Three rounds"][count - 1])
                                            .font(Theme.Typeface.body)
                                            .foregroundStyle(Theme.ink)
                                        if !typeSize.isAccessibilitySize { Spacer() }
                                        Text("\(model.timing.minutes(moves: moves, rounds: count)) min")
                                            .font(Theme.Typeface.body.monospacedDigit())
                                            .foregroundStyle(Theme.secondary)
                                    }
                                    if typeSize.isAccessibilitySize { Spacer() }
                                    Group {
                                        if count > 1 && !model.entitled {
                                            Image(systemName: "lock.fill").foregroundStyle(Theme.muted)
                                        } else {
                                            Image(systemName: "checkmark").foregroundStyle(Theme.accent).opacity(count == rounds ? 1 : 0)
                                        }
                                    }
                                    .font(Theme.Typeface.headline)
                                    .frame(width: 28)
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(count == rounds ? .isSelected : [])
                        }
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("Rounds")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func pick(_ count: Int) {
        if count > 1 && !model.entitled {
            dismiss()
            model.requestPro()
        } else {
            chosen = count
        }
    }
}
