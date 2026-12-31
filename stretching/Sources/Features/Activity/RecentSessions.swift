import SwiftData
import SwiftUI

/// The last few classes in the range, with their date, minutes and points. Touch and hold a class
/// to delete it (a class ended by mistake, for example).
struct RecentSessions: View {
    let sessions: [ClassSession]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.modelContext) private var context
    @State private var pendingDelete: ClassSession?
    @State private var confirmsDelete = false
    @State private var showsAll = false

    /// How many classes show before "Show all".
    private static let shortCount = 5
    private var shown: [ClassSession] { showsAll ? sessions : Array(sessions.prefix(Self.shortCount)) }

    /// Thumbnail, title and numbers side by side; stacked at the accessibility text sizes.
    private var rowLayout: AnyLayout {
        typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Theme.Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Theme.Spacing.sm))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            SectionHeader(title: "Recent classes")
            VStack(spacing: 0) {
                if sessions.isEmpty {
                    Text("No classes in this range.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget, alignment: .leading)
                }
                ForEach(shown) { session in
                    rowLayout {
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
                        if !typeSize.isAccessibilitySize { Spacer(minLength: Theme.Spacing.xs) }
                        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 2) {
                            Text("\(session.minutes) min")
                                .font(Theme.Typeface.callout.weight(.semibold))
                                .foregroundStyle(Theme.ink)
                            Text(session.points == 1 ? "+1 point" : "+\(session.points) points")
                                .font(Theme.Typeface.caption)
                                .foregroundStyle(Theme.secondary)
                        }
                    }
                    .padding(.vertical, Theme.Spacing.xs)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(.rect)
                    .accessibilityElement(children: .combine)
                    .contextMenu {
                        Button("Delete from history", systemImage: "trash", role: .destructive) {
                            pendingDelete = session
                            confirmsDelete = true
                        }
                    }
                    if session.id != shown.last?.id {
                        Divider().overlay(Theme.hairline)
                    }
                }
            }
            .card(padding: Theme.Spacing.sm)
            // Older classes stay reachable, so each one can still be looked at or deleted.
            if sessions.count > Self.shortCount {
                Button(showsAll ? "Show fewer" : "Show all \(sessions.count) classes") {
                    withAnimation(Motion.value) { showsAll.toggle() }
                }
                .font(Theme.Typeface.callout.weight(.semibold))
                .foregroundStyle(Theme.accent)
                .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
            }
        }
        .confirmationDialog("Delete this class from your history?", isPresented: $confirmsDelete, titleVisibility: .visible, presenting: pendingDelete) { session in
            Button("Delete", role: .destructive) {
                context.delete(session)
                try? context.save()
            }
            Button("Keep", role: .cancel) {}
        } message: { session in
            Text("\(session.title): its minutes and points leave your totals.")
        }
    }
}
