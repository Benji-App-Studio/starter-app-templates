import SwiftUI

/// The layout shared by the motion, reminders and Apple Health pages.
struct PermissionStep: View {
    let pose: MascotPose
    let title: String
    let detail: String
    let points: [(symbol: String, text: String)]

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Mascot(pose: pose, size: Theme.Size.mascotLarge)
                StepTitle(title: title, detail: detail, alignment: .center)
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    ForEach(points, id: \.text) { point in
                        HStack(spacing: Theme.Spacing.sm) {
                            Image(systemName: point.symbol)
                                .font(.body.weight(.semibold))
                                .foregroundStyle(Theme.mint)
                                .frame(width: Theme.Size.iconTile, height: Theme.Size.iconTile)
                                .background(Theme.mintSoft, in: .rect(cornerRadius: Theme.Radius.chip))
                            Text(point.text)
                                .font(Theme.Typeface.callout)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .card()
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.vertical, Theme.Spacing.md)
        }
    }
}
