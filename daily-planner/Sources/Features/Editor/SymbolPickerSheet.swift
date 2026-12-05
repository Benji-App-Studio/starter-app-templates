import SwiftUI

/// Every task icon. The first rows are free; the rest come with Pro and open the paywall.
struct SymbolPickerSheet: View {
    let symbol: String
    let color: Color
    let entitled: Bool
    let onPick: (String) -> Void
    let onLocked: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var lockedTaps = 0

    private let columns = [GridItem(.adaptive(minimum: 52), spacing: Theme.Spacing.xs)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: Theme.Spacing.xs) {
                    ForEach(TaskSymbols.all, id: \.self) { name in
                        let locked = !entitled && !TaskSymbols.isFree(name)
                        Button {
                            if locked { lockedTaps += 1; onLocked() } else { onPick(name); dismiss() }
                        } label: {
                            Image(systemName: name)
                                .font(.title3)
                                .foregroundStyle(symbol == name ? Theme.onAccent : locked ? Theme.muted : Theme.ink)
                                .frame(width: 52, height: 52)
                                .background(symbol == name ? color : Theme.sunk, in: .rect(cornerRadius: Theme.Radius.control))
                                .overlay(alignment: .topTrailing) {
                                    if locked {
                                        Image(systemName: "lock.fill")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundStyle(Theme.muted)
                                            .padding(5)
                                    }
                                }
                        }
                        .buttonStyle(PressStyle(scale: 0.92))
                        .accessibilityLabel(name.replacingOccurrences(of: ".fill", with: "").replacingOccurrences(of: ".", with: " "))
                        .accessibilityAddTraits(symbol == name ? .isSelected : [])
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("Icon")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .sensoryFeedback(.warning, trigger: lockedTaps)
    }
}
