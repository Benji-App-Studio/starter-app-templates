import SwiftUI

/// For each thing tried: a bar split into helped, somewhat and didn't help, from the person's own
/// ratings. A legend names the parts so colour is never alone.
struct HelpfulBars: View {
    let items: [HelpfulItem]

    var body: some View {
        if items.isEmpty {
            Text("Rate how things went on the last log screen and they show up here.")
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack {
                            Text(item.name)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text("helped \(item.helped) of \(item.rated)")
                                .font(Theme.Typeface.caption.monospacedDigit())
                                .foregroundStyle(Theme.muted)
                        }
                        GeometryReader { proxy in
                            HStack(spacing: Theme.Spacing.hair) {
                                segment(item.helped, of: item.rated, width: proxy.size.width, color: Theme.positive)
                                segment(item.somewhat, of: item.rated, width: proxy.size.width, color: Theme.warm)
                                segment(item.didntHelp, of: item.rated, width: proxy.size.width, color: Theme.faint)
                            }
                        }
                        .frame(height: Theme.Size.dot)
                        .clipShape(.capsule)
                    }
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(item.name): helped \(item.helped), somewhat \(item.somewhat), didn't help \(item.didntHelp)")
                }
                HStack(spacing: Theme.Spacing.md) {
                    legend("Helped", Theme.positive)
                    legend("Somewhat", Theme.warm)
                    legend("Didn't help", Theme.faint)
                }
                .accessibilityHidden(true)
            }
        }
    }

    private func segment(_ count: Int, of total: Int, width: CGFloat, color: Color) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: total == 0 ? 0 : width * CGFloat(count) / CGFloat(total))
    }

    private func legend(_ title: String, _ color: Color) -> some View {
        HStack(spacing: Theme.Spacing.xxs) {
            Circle().fill(color).frame(width: Theme.Size.dot, height: Theme.Size.dot)
            Text(title)
        }
        .font(Theme.Typeface.small)
        .foregroundStyle(Theme.muted)
    }
}
