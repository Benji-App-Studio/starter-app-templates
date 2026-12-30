import SwiftUI

/// Every move Rally can show, by part of the body. A tap adds a move to the end of the workout, and
/// a second tap takes it out.
struct MovePicker: View {
    @Binding var exercises: [Exercise]
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        List {
            ForEach(BodyArea.allCases) { area in
                Section(area.title) {
                    ForEach(area.exercises) { exercise in
                        Button { toggle(exercise) } label: { row(exercise) }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(exercises.contains(exercise) ? .isSelected : [])
                    }
                }
                .listRowBackground(Theme.surface)
            }
        }
        // The editor under this page is in edit mode; here a tap picks.
        .environment(\.editMode, .constant(.inactive))
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(exercises.isEmpty ? "Moves" : "\(exercises.count) picked")
        .navigationBarTitleDisplayMode(.inline)
        .sensoryFeedback(.selection, trigger: exercises)
    }

    private func row(_ exercise: Exercise) -> some View {
        let isPicked = exercises.contains(exercise)
        return HStack(spacing: Theme.Spacing.sm) {
            if !typeSize.isAccessibilitySize {
                PartnerArt(partner: model.partner, pose: exercise.rawValue, stage: false)
                    .frame(width: 52, height: 52)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Text(note(exercise))
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            Spacer(minLength: Theme.Spacing.xs)
            Image(systemName: isPicked ? "checkmark.circle.fill" : "circle")
                .font(.title2)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .foregroundStyle(isPicked ? Theme.accent : Theme.muted)
                .contentTransition(.symbolEffect(.replace))
                .accessibilityHidden(true)
        }
        .contentShape(.rect)
    }

    /// The form tip, or the move you get instead when this one strains something you work around.
    private func note(_ exercise: Exercise) -> String {
        // Worked out with the moves picked so far, because the swap depends on them.
        let picked = exercises.contains(exercise) ? exercises : exercises + [exercise]
        guard let move = Workout.moves(of: picked, for: model.limitations).first(where: { $0.original == exercise }),
              let reason = move.swapReason else { return exercise.tip }
        return "You get \(move.exercise.title.lowercased()) instead, for \(reason.reason)."
    }

    private func toggle(_ exercise: Exercise) {
        if let index = exercises.firstIndex(of: exercise) {
            exercises.remove(at: index)
        } else {
            exercises.append(exercise)
        }
    }
}
