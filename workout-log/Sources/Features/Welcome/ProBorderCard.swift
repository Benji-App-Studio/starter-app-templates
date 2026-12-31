import SwiftUI

/// Pro tour page five: the avatar with the Pro ring and crown, and the switch that turns them on.
struct ProBorderCard: View {
    let avatarAsset: String
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            Image(avatarAsset)
                .resizable()
                .scaledToFill()
                .frame(width: Theme.Size.proBorderAvatar, height: Theme.Size.proBorderAvatar, alignment: .top)
                .clipShape(.circle)
                .padding(Theme.Size.proBorderRing * 2)
                .overlay {
                    Circle()
                        .strokeBorder(
                            AngularGradient(colors: [Theme.accent, Theme.gold, Theme.select, Theme.accent], center: .center),
                            lineWidth: Theme.Size.proBorderRing
                        )
                        .opacity(isOn ? 1 : 0)
                }
                .overlay {
                    Circle()
                        .strokeBorder(Theme.hairline, lineWidth: Theme.Line.hairline)
                        .opacity(isOn ? 0 : 1)
                }
                .overlay(alignment: .top) {
                    Image(systemName: "crown.fill")
                        .font(Theme.Icon.large)
                        .foregroundStyle(Theme.gold)
                        .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                        .opacity(isOn ? 1 : 0)
                }
                .accessibilityHidden(true)
            Toggle(isOn: $isOn) {
                Text("Pro profile ring")
                    .fixedSize(horizontal: false, vertical: true)
            }
                .font(Theme.Typeface.heading)
                .foregroundStyle(Theme.ink)
                .tint(Theme.select)
                .frame(minHeight: Theme.Size.tapTarget)
        }
        .padding(Theme.Spacing.xl)
        .frame(maxWidth: Theme.Size.proPhoneWidth)
        .cardBackground(radius: Theme.Radius.hero)
        .animation(Motion.quick, value: isOn)
        .sensoryFeedback(.impact(weight: .light), trigger: isOn)
    }
}
