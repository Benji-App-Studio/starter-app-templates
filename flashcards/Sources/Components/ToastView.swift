import SwiftUI

struct ToastView: View {
    let toast: ToastMessage
    var action: () -> Void = {}

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            Image(systemName: toast.symbol)
                .foregroundStyle(Theme.success)
                .accessibilityHidden(true)
            Text(toast.text)
                .font(Theme.Typeface.callout.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
            if let title = toast.actionTitle {
                Button { action() } label: {
                    Text(title)
                        .font(Theme.Typeface.callout.weight(.bold))
                        .foregroundStyle(Theme.accent)
                        .frame(minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
        }
        .foregroundStyle(Theme.onInverse)
        .padding(.horizontal, Theme.Spacing.md)
        .frame(minHeight: 52)
        .background(Theme.inverse, in: .rect(cornerRadius: Theme.Radius.control))
        .shadow(color: .black.opacity(0.18), radius: 16, y: 6)
        .padding(.horizontal, Theme.Spacing.gutter)
        .accessibilityElement(children: .combine)
    }
}
