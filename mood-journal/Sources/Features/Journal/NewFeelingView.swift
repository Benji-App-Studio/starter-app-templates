import SwiftUI

/// "Create new feeling": name it (up to 12 letters), pick its group, add it.
struct NewFeelingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(FeelingStore.self) private var store
    @Environment(ToastCenter.self) private var toasts
    @State private var name = ""
    @State private var group = FeelingStore.Group.positive
    @State private var duplicate = false
    @FocusState private var focused: Bool

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("1. Name the feeling")
                        .font(Theme.Typeface.headline)
                    TextField("e.g. cozy", text: $name)
                        .focused($focused)
                        .textInputAutocapitalization(.never)
                        .padding(Theme.Spacing.md)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                        .onChange(of: name) { _, new in
                            if new.count > MoodConfig.feelingLimit { name = String(new.prefix(MoodConfig.feelingLimit)) }
                            duplicate = false
                        }
                    HStack {
                        if duplicate {
                            Text("That feeling is already on your list.")
                                .foregroundStyle(Theme.danger)
                        }
                        Spacer()
                        Text("\(name.count)/\(MoodConfig.feelingLimit)")
                            .monospacedDigit()
                            .foregroundStyle(Theme.secondary)
                    }
                    .font(Theme.Typeface.caption)
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("2. Select the group")
                        .font(Theme.Typeface.headline)
                    HStack(spacing: Theme.Spacing.xs) {
                        ForEach(FeelingStore.Group.allCases) { option in
                            Chip(title: option.title, isOn: group == option) { group = option }
                        }
                    }
                }
                Spacer()
                PrimaryButton(title: "Add feeling", isEnabled: !name.trimmingCharacters(in: .whitespaces).isEmpty, action: add)
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.gutter)
            .paperBackground()
            .navigationTitle("Create new feeling")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { focused = true }
        }
        .presentationDetents([.medium, .large])
    }

    private func add() {
        if store.add(name, to: group) {
            toasts.show("Feeling added")
            dismiss()
        } else {
            duplicate = true
        }
    }
}
