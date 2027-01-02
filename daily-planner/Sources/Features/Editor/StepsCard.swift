import SwiftUI

/// The checklist. Return makes the next line.
struct StepsCard: View {
    @Binding var steps: [Subtask]
    @FocusState private var line: UUID?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach($steps) { $step in
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "circle").foregroundStyle(Theme.muted).accessibilityHidden(true)
                    TextField("Step", text: $step.title)
                        .foregroundStyle(Theme.ink)
                        .focused($line, equals: step.id)
                        .submitLabel(.next)
                        .onSubmit { if !step.title.isEmpty { add() } }
                    Button { withAnimation(Motion.quick) { steps.removeAll { $0.id == step.id } } } label: {
                        Image(systemName: "xmark")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Theme.muted)
                            .frame(width: Theme.Size.target, height: Theme.Size.target)
                            .contentShape(.rect)
                    }
                    .accessibilityLabel("Remove step \(step.title)")
                }
            }
            Button(action: add) {
                Label("Add a step", systemImage: "plus")
                    .font(Theme.Typeface.body.weight(.medium))
                    .foregroundStyle(Theme.ink)
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.target, alignment: .leading)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
        .font(Theme.Typeface.body)
        .padding(.vertical, -Theme.Spacing.xs)
        .card()
    }

    private func add() {
        let step = Subtask(title: "")
        withAnimation(Motion.quick) { steps.append(step) }
        line = step.id
    }
}
