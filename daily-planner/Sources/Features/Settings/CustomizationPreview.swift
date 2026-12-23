import SwiftUI

/// A small stretch of timeline drawn in the chosen app color.
struct CustomizationPreview: View {
    let color: TaskColor

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            sample(symbol: "alarm.fill", title: "Rise and Shine", time: "7:00 AM", tint: color.color)
            sample(symbol: "cup.and.saucer.fill", title: "Coffee with Ana", time: "8:00–8:30 AM", tint: color.color.opacity(0.75))
            HStack {
                Spacer()
                Image(systemName: "plus")
                    .font(.headline)
                    .foregroundStyle(Theme.onAccent)
                    .frame(width: 40, height: 40)
                    .background(color.color, in: .circle)
            }
        }
        .padding(Theme.Spacing.md)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .animation(Motion.quick, value: color)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Preview in \(color.name)")
    }

    private func sample(symbol: String, title: String, time: String, tint: Color) -> some View {
        HStack(spacing: Theme.Spacing.sm) {
            TaskIcon(symbol: symbol, color: tint)
            VStack(alignment: .leading, spacing: 2) {
                Text(time).font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                Text(title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
            }
            Spacer()
            Circle().strokeBorder(tint, lineWidth: 2).frame(width: 26, height: 26)
        }
    }
}
