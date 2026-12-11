import SwiftUI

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
