import SwiftUI

/// A program: what you will learn and its lessons. Plus programs show the lessons locked.
struct ProgramView: View {
    let program: Program
    @Environment(AppModel.self) private var model

    private var locked: Bool { program.needsPlus && !model.entitled }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                ArtPlate(name: program.image, height: Theme.Size.heroArt, contentMode: .fill)
                Text(program.summary)
                    .font(Theme.Typeface.body)
                    .foregroundStyle(Theme.muted)
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("What you will learn")
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(Theme.ink)
                    ForEach(program.learn, id: \.self) { item in
                        Label(item, systemImage: "checkmark.circle")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.ink)
                    }
                }
                .card()
                Text("Lessons")
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                if locked {
                    LockedCard(title: "Part of Hushday Plus", detail: "Unlock every program and the pattern charts in Reports.")
                }
                ForEach(Array(program.lessons.enumerated()), id: \.element.id) { index, lesson in
                    let done = model.doneLessons.contains(lesson.id)
                    NavigationLink(value: lesson) {
                        HStack(spacing: Theme.Spacing.md) {
                            Image(systemName: done ? "checkmark.circle.fill" : "\(index + 1).circle")
                                .font(Theme.Typeface.title3)
                                .foregroundStyle(done ? Theme.positive : Theme.accent)
                            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                                Text(lesson.title)
                                    .font(Theme.Typeface.headline)
                                    .foregroundStyle(Theme.ink)
                                Text("\(lesson.minutes) min")
                                    .font(Theme.Typeface.caption)
                                    .foregroundStyle(Theme.muted)
                            }
                            Spacer()
                            Image(systemName: locked ? "lock.fill" : "chevron.right")
                                .font(Theme.Typeface.caption.weight(.semibold))
                                .foregroundStyle(Theme.faint)
                        }
                        .card(padding: Theme.Spacing.sm)
                    }
                    .buttonStyle(PressStyle())
                    .disabled(locked)
                    .opacity(locked ? Theme.dimmedOpacity : 1)
                    .accessibilityValue(done ? "Read" : "")
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
        }
        .background(Theme.background.ignoresSafeArea())
        .navigationTitle(program.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
