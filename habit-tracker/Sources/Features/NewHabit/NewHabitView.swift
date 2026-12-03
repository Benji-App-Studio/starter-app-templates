import SwiftUI

/// Picking a habit to add: a "Custom Habit" pill, the category chips, and the presets as pastel rows.
/// Any choice opens the editor filled in.
struct NewHabitView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var category: HabitCategory = .popular
    @State private var path: [HabitPreset] = []
    @State private var custom = false
    @State private var seeded = false
    /// The chip scrolled to the middle, so a seeded "Time" is not cut off at the edge.
    @State private var visibleChip: HabitCategory?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Button { custom = true } label: {
                        Label("Custom Habit", systemImage: "plus")
                            .font(Theme.Typeface.button)
                            .foregroundStyle(Theme.onAccent)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.primaryButton)
                            .background(Theme.accent, in: .capsule)
                    }
                    .buttonStyle(PressStyle())

                    if let goal = OnboardingInsights.goals(model.answers).first {
                        Label("Picked for your goal: \(goal)", systemImage: "target")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }

                    ScrollView(.horizontal) {
                        HStack(spacing: Theme.Spacing.xs) {
                            ForEach(HabitCategory.allCases) { item in
                                Chip(title: item.title, isSelected: category == item) { category = item }
                            }
                        }
                        .scrollTargetLayout()
                        .padding(.horizontal, Theme.Spacing.gutter)
                    }
                    .scrollPosition(id: $visibleChip, anchor: .center)
                    .scrollIndicators(.hidden)
                    .padding(.horizontal, -Theme.Spacing.gutter)

                    ForEach(HabitPresets.presets(category)) { preset in
                        NavigationLink(value: preset) { PresetRow(preset: preset) }
                            .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(reduceMotion ? nil : Motion.step, value: category)
            }
            .background(Theme.background)
            .onAppear {
                guard !seeded else { return }
                seeded = true
                category = OnboardingInsights.category(model.answers)
                visibleChip = category
            }
            .onChange(of: category) { _, newValue in
                withAnimation(reduceMotion ? nil : Motion.step) { visibleChip = newValue }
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
}
