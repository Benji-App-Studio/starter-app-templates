import SwiftUI

/// History opened from Profile. HistoryView brings its own navigation, so it's shown as a sheet with
/// a close button, and closes itself if something inside switches tabs.
struct HistorySheet: View {
    @Environment(Navigator.self) private var navigator
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HistoryView()
            .overlay(alignment: .topTrailing) {
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(Theme.Icon.cell)
                        .foregroundStyle(Theme.ink)
                        .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                        .background(Theme.raised, in: .circle)
                }
                .buttonStyle(PressStyle())
                .padding(.trailing, Theme.Spacing.gutter)
                .accessibilityLabel("Close history")
            }
            .onChange(of: navigator.tab) { dismiss() }
            .onChange(of: navigator.showsWorkout) { _, showing in if showing { dismiss() } }
    }
}
