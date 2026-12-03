import SwiftUI

/// Every habit icon in a grid; tapping one picks it and closes.
struct IconPicker: View {
    @Binding var selection: String
    let color: HabitColor

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: Theme.Size.habitIconLarge + Theme.Spacing.md), spacing: Theme.Spacing.sm)], spacing: Theme.Spacing.sm) {
                    ForEach(HabitPresets.icons, id: \.self) { icon in
                        Button {
                            selection = icon
                            dismiss()
                        } label: {
                            Image(icon)
                                .resizable()
                                .scaledToFit()
                                .padding(Theme.Spacing.sm)
                                .frame(width: Theme.Size.habitIconLarge + Theme.Spacing.md, height: Theme.Size.habitIconLarge + Theme.Spacing.md)
                                .background(selection == icon ? color.fill : Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityLabel(icon.replacingOccurrences(of: "habit-", with: ""))
                        .accessibilityAddTraits(selection == icon ? .isSelected : [])
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
