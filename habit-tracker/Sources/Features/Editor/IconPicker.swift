import SwiftUI

/// Every picture a habit can print. A tap picks it and closes.
struct IconPicker: View {
    @Binding var selection: String
    let ink: HabitColor

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: Theme.Spacing.sm)], spacing: Theme.Spacing.sm) {
                    ForEach(HabitPresets.icons, id: \.self) { icon in
                        Button {
                            selection = icon
                            dismiss()
                        } label: {
                            StampIcon(icon: icon, ink: ink, size: Theme.Size.iconLarge)
                                .frame(maxWidth: .infinity, minHeight: 76)
                                .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.control))
                                .overlay {
                                    if selection == icon {
                                        RoundedRectangle(cornerRadius: Theme.Radius.control)
                                            .strokeBorder(Theme.ink, lineWidth: Theme.Line.selection)
                                    }
                                }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(icon.replacingOccurrences(of: "habit-", with: ""))
                        .accessibilityAddTraits(selection == icon ? .isSelected : [])
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.sm)
            }
            .background(Theme.background)
            .navigationTitle("Picture")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Theme.background)
    }
}
