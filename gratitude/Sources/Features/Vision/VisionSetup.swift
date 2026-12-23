import SwiftUI

/// Two steps to a new board: a name (typed or from chips), then the goal areas it holds.
struct VisionSetup: View {
    let create: (String, [String]) -> Void
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step = 0
    @State private var name = ""
    @State private var sections: [String] = []

    var body: some View {
        NavigationStack {
            Group {
                if step == 0 {
                    StepLayout(title: "Name your vision board", subtitle: "Something that makes you smile when you see it.") {
                        TextField("Board name", text: $name)
                            .font(Theme.Typeface.title3)
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: Theme.Size.optionRow)
                            .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                        FlowLayout {
                            ForEach(VisionSuggestions.boardNames, id: \.self) { suggestion in
                                Chip(title: suggestion, isSelected: name == suggestion) { name = suggestion }
                            }
                        }
                    } actions: {
                        PrimaryButton(title: "Continue", isEnabled: !trimmedName.isEmpty) { step = 1 }
                    }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                } else {
                    SectionChooser(title: "What do you want to manifest?", selection: $sections, existing: []) {
                        PrimaryButton(title: "Create board", isEnabled: !sections.isEmpty) {
                            create(trimmedName, sections)
                            dismiss()
                        }
                    }
                    .transition(Motion.stepTransition(reduceMotion: reduceMotion))
                }
            }
            .animation(Motion.screen, value: step)
            .background(Backdrop())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if step == 0 {
                        Button("Cancel") { dismiss() }
                    } else {
                        Button("Back", systemImage: "chevron.left") { step = 0 }
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: name)
        }
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
