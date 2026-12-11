import SwiftUI

/// Pick goal areas from wrapping chips, or type one's own. Used by setup and "New section".
struct SectionChooser<Actions: View>: View {
    let title: String
    @Binding var selection: [String]
    let existing: [String]
    @ViewBuilder let actions: Actions
    @State private var custom = ""

    var body: some View {
        StepLayout(title: title, subtitle: "Choose a few areas. You can add more later.") {
            FlowLayout {
                ForEach(options, id: \.self) { option in
                    Chip(title: option, isSelected: selection.contains(option)) { toggle(option) }
                }
            }
            HStack(spacing: Theme.Spacing.xs) {
                TextField("Your own area", text: $custom)
                    .submitLabel(.done)
                    .onSubmit(addCustom)
                    .padding(.horizontal, Theme.Spacing.md)
                    .frame(minHeight: Theme.Size.tapTarget + 4)
                    .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))
                Button("Add", action: addCustom)
                    .font(Theme.Typeface.callout.weight(.semibold))
                    .frame(minWidth: Theme.Size.tapTarget, minHeight: Theme.Size.tapTarget)
                    .disabled(custom.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        } actions: {
            actions
        }
        .sensoryFeedback(.selection, trigger: selection)
    }

    private var options: [String] {
        let extra = selection.filter { !VisionSuggestions.sections.contains($0) }
        return (VisionSuggestions.sections + extra).filter { !existing.contains($0) }
    }

    private func toggle(_ option: String) {
        if let index = selection.firstIndex(of: option) {
            selection.remove(at: index)
        } else {
            selection.append(option)
        }
    }

    private func addCustom() {
        let name = custom.trimmingCharacters(in: .whitespacesAndNewlines)
        custom = ""
        guard !name.isEmpty, !selection.contains(name) else { return }
        selection.append(name)
    }
}

/// "New section" on an existing board.
struct SectionPicker: View {
    let existing: [String]
    let add: ([String]) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selection: [String] = []

    var body: some View {
        NavigationStack {
            SectionChooser(title: "Add a section", selection: $selection, existing: existing) {
                PrimaryButton(title: "Add", isEnabled: !selection.isEmpty) {
                    add(selection)
                    dismiss()
                }
            }
            .background(Backdrop())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
