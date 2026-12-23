import SwiftUI

/// "About" with a chevron: two lines until opened.
struct AboutBlock: View {
    let text: String
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Button { withAnimation(Motion.quick) { isOpen.toggle() } } label: {
                HStack {
                    Text("About")
                        .font(Theme.Typeface.title3)
                        .foregroundStyle(Theme.ink)
                    Spacer()
                    Image(systemName: "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Theme.ink)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .frame(minHeight: Theme.Size.tapTarget)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
            Text(text)
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .lineLimit(isOpen ? nil : 2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
