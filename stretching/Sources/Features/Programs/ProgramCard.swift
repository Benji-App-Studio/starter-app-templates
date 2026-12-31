import SwiftUI

/// A program as a card: its name, where you are in it, and its mat, rolled out as far as today.
struct ProgramCard: View {
    let program: StretchProgram
    let completed: Set<Int>
    /// Why it is here, like "My program".
    var label: String?
    /// The page the card is on, for the page that grows out of it.
    let source: String
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    private var zoomID: String { "\(source)-\(program.id)" }

    private var line: String {
        if completed.count >= program.dayCount { return "All \(program.dayCount) days done" }
        if let next = program.nextDay(after: completed), !completed.isEmpty { return "Day \(next.number) of \(program.dayCount)" }
        return "\(program.dayCount) days, about \(program.averageMinutes(at: model.level)) min a day"
    }

    var body: some View {
        NavigationLink(value: ProgramRoute(programID: program.id, source: zoomID)) {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                HStack(spacing: Theme.Spacing.sm) {
                    VStack(alignment: .leading, spacing: 2) {
                        if let label {
                            Text(label)
                                .font(Theme.Typeface.badge)
                                .foregroundStyle(Theme.accent)
                        }
                        Text(program.title)
                            .font(Theme.Typeface.section)
                            .foregroundStyle(Theme.ink)
                        Text(line)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if !typeSize.isAccessibilitySize {
                        Image(program.art)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 84, height: 72)
                            .accessibilityHidden(true)
                    }
                }
                .overlay(alignment: .topTrailing) { LockBadge(isLocked: !model.isUnlocked(program), compact: true) }
                ProgramMat(program: program, completed: completed, height: 48)
            }
            .card()
        }
        .buttonStyle(PressStyle())
        .zoomSource(zoomID)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}
