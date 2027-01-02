import SwiftUI

/// One thing in the basket.
struct BasketRow: View {
    let task: PlannerTask
    let onOpen: () -> Void
    let onHang: () -> Void
    let onToggle: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
                                                  : AnyLayout(HStackLayout(spacing: Theme.Spacing.xs))
        layout {
            Button(action: onToggle) {
                Image(systemName: "circle")
                    .font(.title2)
                    .foregroundStyle(Theme.ink.opacity(0.7))
                    .frame(width: Theme.Size.target, height: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle(scale: 0.85))
            .accessibilityLabel("Done: \(task.title)")
            Button(action: onOpen) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Image(systemName: task.symbol).foregroundStyle(task.color.sign).accessibilityHidden(true)
                        Text(task.title).foregroundStyle(Theme.ink)
                    }
                    .font(Theme.Typeface.headline)
                    Text(DurationText.long(task.duration))
                        .font(Theme.Typeface.subheadline)
                        .foregroundStyle(Theme.ink)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Opens it")
            Button("Hang it", action: onHang)
                .font(Theme.Typeface.subheadline.weight(.semibold))
                .foregroundStyle(Theme.onAccent)
                .padding(.horizontal, Theme.Spacing.md)
                .frame(minHeight: Theme.Size.target)
                .background(task.color.color, in: .rect(cornerRadius: Theme.Radius.control))
                .buttonStyle(PressStyle(scale: 0.95))
                .accessibilityLabel("Hang \(task.title) on the line")
        }
        .padding(Theme.Spacing.sm)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: Theme.Radius.card).fill(task.color.cloth)
                Canvas { [weave = task.color.weave, thread = task.color.thread] context, size in
                    weave.draw(in: &context, size: size, color: thread)
                }
                .clipShape(.rect(cornerRadius: Theme.Radius.card))
            }
        }
    }
}
