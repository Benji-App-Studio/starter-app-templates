import SwiftUI

/// Where the time went: a bar per tag, longest first.
struct TagShares: View {
    @Environment(RoomStore.self) private var room
    let shares: [BakeryLog.Share]

    var body: some View {
        SettingsSection(title: "BAKED FOR") {
            VStack(spacing: Theme.Spacing.sm) {
                ForEach(shares) { share in
                    VStack(spacing: Theme.Spacing.xxs) {
                        HStack(spacing: Theme.Spacing.xs) {
                            Text(share.tag.isEmpty ? TagConfig.none : share.tag)
                                .foregroundStyle(Theme.ink)
                            Spacer()
                            Text(BakeryLog.length(share.minutes))
                                .foregroundStyle(Theme.inkSoft)
                        }
                        .font(Theme.Typeface.label)
                        Capsule()
                            .fill(Theme.creamDeep)
                            .overlay(alignment: .leading) {
                                GeometryReader { proxy in
                                    Capsule()
                                        .fill(share.tag.isEmpty ? Theme.inkSoft : room.color(of: share.tag))
                                        .overlay(Capsule().strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
                                        .frame(width: max(proxy.size.width * CGFloat(share.minutes) / CGFloat(most), proxy.size.height))
                                }
                            }
                            .frame(height: Theme.Size.bakeBar.height)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.vertical, Theme.Spacing.xs)
        }
    }

    private var most: Int { max(shares.first?.minutes ?? 0, 1) }
}
