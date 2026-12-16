import SwiftUI

/// Picking a habit to add: a row of round category icons with the chosen one's name and line, the
/// presets as white rows, and a floating Custom Habit pill. Any choice opens the editor filled in.
struct NewHabitView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var category: HabitCategory = .popular
    @State private var path: [HabitPreset] = []
    @State private var custom = false
    @State private var seeded = false

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    categoryHeader
                        .padding(.bottom, Theme.Spacing.xs)

                    if let goal = OnboardingInsights.goals(model.answers).first {
                        Label("Picked for your goal: \(goal)", systemImage: "target")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }

                    ForEach(HabitPresets.presets(category)) { preset in
                        NavigationLink(value: preset) { PresetRow(preset: preset) }
                            .buttonStyle(PressStyle())
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                // Room for the floating Custom Habit pill.
                .padding(.bottom, Theme.Size.primaryButton + Theme.Spacing.section)
                .animation(reduceMotion ? nil : Motion.step, value: category)
            }
            .scrollIndicators(.hidden)
            .overlay(alignment: .bottom) {
                Button { custom = true } label: {
                    Label("Custom Habit", systemImage: "plus")
                        .font(Theme.Typeface.button)
                        .foregroundStyle(Theme.onAccent)
                        .padding(.horizontal, Theme.Spacing.xl)
                        .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
                        .background(Theme.accent, in: .capsule)
                        .shadow(color: Theme.accent.opacity(0.35), radius: 10, y: 4)
                }
                .buttonStyle(PressStyle())
                .padding(.bottom, Theme.Spacing.md)
            }
            .background(Theme.background)
            .onAppear {
                guard !seeded else { return }
                seeded = true
                category = OnboardingInsights.category(model.answers)
            }
            .navigationTitle("New Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .navigationDestination(for: HabitPreset.self) { preset in
                HabitEditorView(preset: preset, onSave: { dismiss() })
            }
            .navigationDestination(isPresented: $custom) {
                HabitEditorView(preset: nil, onSave: { dismiss() })
            }
        }
    }

    /// Six round category icons, the chosen one filled rose, with its name and a line underneath.
    private var categoryHeader: some View {
        VStack(spacing: Theme.Spacing.sm) {
            HStack(spacing: 0) {
                ForEach(HabitCategory.allCases) { item in
                    let on = category == item
                    Button { category = item } label: {
                        Image(systemName: item.symbol)
                            .font(.system(size: Theme.Size.categoryIcon * 0.42, weight: .semibold))
                            .foregroundStyle(on ? Theme.onAccent : Theme.accent)
                            .frame(width: Theme.Size.categoryIcon, height: Theme.Size.categoryIcon)
                            .background(on ? Theme.accent : Theme.accentTint, in: .circle)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
            VStack(spacing: Theme.Spacing.xxs) {
                Text(category.title)
                    .font(Theme.Typeface.heading)
                    .foregroundStyle(Theme.ink)
                Text(category.subtitle)
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
            }
            .frame(maxWidth: .infinity)
            .contentTransition(.opacity)
        }
        .padding(.top, Theme.Spacing.xs)
        .sensoryFeedback(.selection, trigger: category)
    }
}
