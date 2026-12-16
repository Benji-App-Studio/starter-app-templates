import SwiftUI

/// The reference app's confirm card: a white rounded card centred over a dim, a title and a
/// message with room around them, and the buttons side by side under a hairline. Used for every
/// "Are you sure?".
struct CenteredDialog: View {
    let title: String
    let message: String
    let actions: [DialogAction]
    let dismiss: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.ink.opacity(0.8))
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, Theme.Spacing.lg)
            .padding(.top, Theme.Spacing.section + Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.section)
            Rectangle().fill(Theme.hairline).frame(height: Theme.Size.hairline)
            HStack(spacing: 0) {
                ForEach(Array(actions.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        Rectangle().fill(Theme.hairline).frame(width: Theme.Size.hairline)
                    }
                    Button {
                        dismiss()
                        item.action()
                    } label: {
                        Text(item.title)
                            .font(Theme.Typeface.label)
                            .foregroundStyle(item.role == .destructive ? Theme.danger : Theme.plum)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.dialogButton)
                            .contentShape(.rect)
                    }
                    .buttonStyle(PressStyle())
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: Theme.Size.dialogWidth)
        .background(Theme.card, in: .rect(cornerRadius: Theme.Radius.sheet))
        .shadow(color: .black.opacity(0.18), radius: 24, y: 10)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }
}
