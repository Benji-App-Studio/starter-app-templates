import SwiftUI

/// The program Noa picked from your answers, with Join now. Joining opens the join sheet; Not now
/// goes straight to the app.
struct ProgramOfferStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var joining: StretchProgram?

    var body: some View {
        let program = model.recommendedProgram ?? Catalog.programs[0]
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                HStack(spacing: Theme.Spacing.sm) {
                    CoachAvatar(size: Theme.Size.iconWell)
                    Text("Noa picked this for you")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                }
                if !typeSize.isAccessibilitySize {
                    PoseArt(art: program.art)
                        .frame(height: 240)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text(program.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("\(program.dayCount) days · about \(program.averageMinutes) min a day · \(model.level.title)")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.accent)
                    Text(program.summary)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.secondary)
                    if !model.isUnlocked(program) {
                        Label("Part of Lithe Pro. Free classes stay open either way.", systemImage: "lock.fill")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.lg)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "Join now") {
                    if model.isUnlocked(program) { joining = program } else { model.requestPro() }
                }
                SecondaryButton(title: "Not now", action: onDone)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .background(Theme.background)
        }
        .sheet(item: $joining) { program in
            JoinProgramSheet(program: program, onJoined: onDone)
        }
    }
}
