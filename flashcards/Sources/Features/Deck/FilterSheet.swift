import SwiftUI

struct FilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var filter: CardFilter
    let algorithm: Algorithm
    @State private var draft = CardFilter()

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                Text("Learning status")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                VStack(spacing: Theme.Spacing.xs) {
                    ForEach(LearningStatus.allCases) { status in
                        let isOn = draft.statuses.contains(status)
                        Button {
                            if isOn { draft.statuses.remove(status) } else { draft.statuses.insert(status) }
                        } label: {
                            HStack(spacing: Theme.Spacing.sm) {
                                Circle().fill(status.color).frame(width: 10, height: 10)
                                Text(status.title(for: algorithm)).foregroundStyle(Theme.ink)
                                Spacer()
                                Image(systemName: isOn ? "checkmark.square.fill" : "square")
                                    .font(.title3)
                                    .foregroundStyle(isOn ? Theme.accent : Theme.muted)
                                    .contentTransition(.symbolEffect(.replace))
                            }
                            .padding(.horizontal, Theme.Spacing.md)
                            .frame(minHeight: 52)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                            .overlay {
                                RoundedRectangle(cornerRadius: Theme.Radius.control)
                                    .strokeBorder(isOn ? Theme.accent : Theme.hairline, lineWidth: isOn ? 1.5 : 1)
                            }
                        }
                        .buttonStyle(PressStyle())
                        .accessibilityAddTraits(isOn ? .isSelected : [])
                    }
                }
                Text("Cards")
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.muted)
                    .padding(.top, Theme.Spacing.xs)
                Picker("Cards", selection: $draft.activity) {
                    ForEach(CardFilter.Activity.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                Spacer()
                PrimaryButton(title: "Apply") {
                    filter = draft
                    dismiss()
                }
            }
            .padding(Theme.Spacing.gutter)
            .background(Theme.surface)
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Reset") { draft = CardFilter() }.disabled(!draft.isActive)
                }
            }
            .onAppear { draft = filter }
            .animation(Motion.quick, value: draft)
            .haptic(.selection, trigger: draft)
        }
        .presentationDetents([.large])
        .presentationCornerRadius(Theme.Radius.tray)
    }
}
