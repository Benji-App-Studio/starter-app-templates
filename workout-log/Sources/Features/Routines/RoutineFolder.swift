import SwiftUI

/// "My Routines (n)": a folder row that opens and closes the routine cards under it. Remembers
/// whether it was open.
struct RoutineFolder<Content: View>: View {
    let count: Int
    @ViewBuilder let content: Content

    @AppStorage("workout.routinesExpanded") private var isExpanded = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Button {
                withAnimation(reduceMotion ? nil : Motion.step) { isExpanded.toggle() }
            } label: {
                HStack(spacing: Theme.Spacing.xs) {
                    Image(systemName: "folder.fill")
                        .foregroundStyle(Theme.accent)
                        .accessibilityHidden(true)
                    Text("My Routines (\(count))")
                        .font(Theme.Typeface.heading)
                        .foregroundStyle(Theme.ink)
                        .contentTransition(.numericText())
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(Theme.Icon.chevron)
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isExpanded ? 0 : -90))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("My Routines, \(count)")
            .accessibilityValue(isExpanded ? "Open" : "Closed")
            .sensoryFeedback(.impact(weight: .light), trigger: isExpanded)

            if isExpanded {
                content
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
            }
        }
    }
}
