import SwiftUI

/// The program Noa picked from your answers: Noa on a soft stage that fades into the page, the
/// title, Join now and what the program does. Joining opens the join sheet; Not now goes straight
/// to the app.
struct ProgramOfferStep: View {
    let onDone: () -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var joining: StretchProgram?

    var body: some View {
        let program = model.recommendedProgram ?? Catalog.programs[0]
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !typeSize.isAccessibilitySize {
                    hero(program)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        Text("Noa picked this for you")
                            .font(Theme.Typeface.caption.weight(.semibold))
                            .foregroundStyle(Theme.accent)
                        Text(program.title)
                            .font(Theme.Typeface.display)
                            .foregroundStyle(Theme.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text("\(program.dayCount) days · about \(program.averageMinutes) min a day · \(model.level.title)")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                    }

                    VStack(spacing: Theme.Spacing.xxs) {
                        PrimaryButton(title: "Join now") {
                            if model.isUnlocked(program) { joining = program } else { model.requestPro() }
                        }
                        SecondaryButton(title: "Not now", action: onDone)
                    }

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text(program.summary)
                            .font(Theme.Typeface.body)
                            .foregroundStyle(Theme.ink)
                        if !model.isUnlocked(program) {
                            Label("Part of \(AppConfig.name) Pro. The free classes stay open either way.", systemImage: "lock.fill")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, typeSize.isAccessibilitySize ? Theme.Spacing.xl : 0)
                .padding(.bottom, Theme.Spacing.xl)
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .ignoresSafeArea(edges: typeSize.isAccessibilitySize ? [] : .top)
        .sheet(item: $joining) { program in
            JoinProgramSheet(program: program, onJoined: onDone)
        }
    }

    /// Noa on a full-width plum stage whose lower edge melts into the page.
    private func hero(_ program: StretchProgram) -> some View {
        Image(program.art)
            .resizable()
            .scaledToFit()
            .padding(.top, Theme.Spacing.section + Theme.Spacing.xl)
            .padding(.horizontal, Theme.Spacing.section)
            .frame(maxWidth: .infinity)
            .frame(height: 360)
            .background(Theme.accentSoft)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [Theme.background.opacity(0), Theme.background],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: 96)
            }
            .accessibilityHidden(true)
    }
}
