import SwiftUI

/// "Create new feeling", pushed from the Feelings list: name it (up to 12 letters), pick its group,
/// add it, and go back to the list.
struct NewFeelingView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(FeelingStore.self) private var store
    @Environment(ToastCenter.self) private var toasts
    @State private var name = ""
    @State private var group = FeelingStore.Group.positive
    @State private var duplicate = false
    @FocusState private var focused: Bool

    var body: some View {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("1. Name the feeling")
                        .font(Theme.Typeface.headline)
                    TextField("", text: $name, prompt: Text("cozy").foregroundStyle(Theme.secondary.opacity(0.5)))
                        .focused($focused)
                        .textInputAutocapitalization(.never)
                        .accessibilityLabel("Feeling name")
                        .padding(Theme.Spacing.md)
                        .frame(minHeight: Theme.Size.primaryButton)
                        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.control))
                        .overlay(alignment: .topTrailing) {
                            Text("\(name.count)/\(MoodConfig.feelingLimit)")
                                .font(Theme.Typeface.tiny)
                                .monospacedDigit()
                                .foregroundStyle(Theme.plum)
                                .padding(.horizontal, Theme.Spacing.xs)
                                .padding(.vertical, Theme.Spacing.xxs)
                                .background(Theme.plumTint, in: .capsule)
                                .offset(x: -Theme.Spacing.xs, y: -Theme.Spacing.xs)
                                .accessibilityLabel("\(name.count) of \(MoodConfig.feelingLimit) letters")
                        }
                        .onChange(of: name) { _, new in
                            if new.count > MoodConfig.feelingLimit { name = String(new.prefix(MoodConfig.feelingLimit)) }
                            duplicate = false
                        }
                    if duplicate {
                        Text("That feeling is already on your list.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.danger)
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Text("2. Select the group")
                        .font(Theme.Typeface.headline)
                    SegmentToggle(options: FeelingStore.Group.allCases.map { ($0, $0.title) }, selection: $group)
                        .frame(maxWidth: Theme.Size.segmentWidth)
                }
                Spacer()
                PrimaryButton(title: "Add feeling", isEnabled: !name.trimmingCharacters(in: .whitespaces).isEmpty, action: add)
            }
            .foregroundStyle(Theme.ink)
            .padding(Theme.Spacing.gutter)
            .paperBackground()
            .navigationTitle("Create new feeling")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { focused = true }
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
