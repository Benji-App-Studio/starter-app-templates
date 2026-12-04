import SwiftUI

/// "What have you been up to?": the sixteen activity icons to pick, and Save.
struct ActivitiesSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selected: [String]
    @State private var picked: [String] = []

    private let columns = Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.sm), count: 4)

    var body: some View {
        NavigationStack {
            VStack(spacing: Theme.Spacing.md) {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.md) {
                        ForEach(MoodConfig.activities) { activity in
                            let isOn = picked.contains(activity.id)
                            Button { toggle(activity.id) } label: {
                                VStack(spacing: Theme.Spacing.xxs) {
                                    Image(systemName: activity.symbol)
                                        .font(.title3)
                                        .foregroundStyle(isOn ? Theme.onPlum : Theme.Tint.skyInk)
                                        .frame(width: 56, height: 56)
                                        .background(isOn ? Theme.plum : Theme.Tint.sky, in: .circle)
                                    Text(activity.title)
                                        .font(Theme.Typeface.caption)
                                        .foregroundStyle(Theme.ink)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.8)
                                }
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityAddTraits(isOn ? .isSelected : [])
                        }
                    }
                }
                PrimaryButton(title: "Save") {
                    selected = picked
                    dismiss()
                }
            }
            .padding(Theme.Spacing.gutter)
            .paperBackground()
            .navigationTitle("What have you been up to?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
            }
            .animation(Motion.quick, value: picked)
            .sensoryFeedback(.selection, trigger: picked)
        }
        .onAppear { picked = selected }
    }

    private func toggle(_ id: String) {
        if let index = picked.firstIndex(of: id) { picked.remove(at: index) } else { picked.append(id) }
    }
}
