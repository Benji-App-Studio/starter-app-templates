import SwiftUI

/// The last few classes in the range, with their date, minutes and points.
struct RecentSessions: View {
    let sessions: [ClassSession]

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Recent classes")
            if sessions.isEmpty {
                Text("No classes in this range.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
            }
            VStack(spacing: 0) {
                ForEach(sessions) { session in
                    HStack(spacing: Theme.Spacing.sm) {
                        Image(Catalog.stretchClass(session.classID)?.art ?? "noa-wave")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                            .background(Theme.accentSoft, in: .rect(cornerRadius: Theme.Radius.control))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(session.title)
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.ink)
                            Text(session.startedAt.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated)))
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                        Spacer(minLength: Theme.Spacing.xs)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(max(1, session.seconds / 60)) min")
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Text(session.points == 1 ? "+1 point" : "+\(session.points) points")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .accessibilityElement(children: .combine)
                    if session.id != sessions.last?.id {
                        Divider().overlay(Theme.hairline)
                    }
                }
            }
            .card(padding: Theme.Spacing.sm)
        }
    }
}
