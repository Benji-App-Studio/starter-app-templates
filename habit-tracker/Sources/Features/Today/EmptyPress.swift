import SwiftUI

/// Today without a habit: an empty sheet, Dot, and the one thing to do.
struct EmptyPress: View {
    let add: () -> Void

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            PrintView(sheet: PrintSheet(icon: "habit-plant", ink: .mint, ground: .butter, layout: .sun), days: 0)
                .frame(maxWidth: 200)
                .padding(Theme.Size.margin)
                .sheetOfPaper()
                .overlay(alignment: .bottomTrailing) { DotView(mood: .curious, size: 84).offset(x: 34, y: 14) }
            VStack(spacing: Theme.Spacing.xxs) {
                Text("The press is empty")
                    .font(Theme.Typeface.title)
                    .foregroundStyle(Theme.ink)
                Text("Add a habit, and its first sheet goes in.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            .multilineTextAlignment(.center)
            PrimaryButton(title: "Add a habit", action: add)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.xxl)
    }
}
