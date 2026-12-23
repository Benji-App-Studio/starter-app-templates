import SwiftUI

/// Left behind by "Remind me later" on the widget page. Opens the how-to; the X puts it away.
struct WidgetReminderCard: View {
    @Environment(FeedSettings.self) private var settings

    var body: some View {
        HStack(spacing: Theme.Spacing.sm) {
            NavigationLink {
                WidgetsHelpView()
            } label: {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Add a widget").font(Theme.Typeface.headline)
                        Text("See a line without opening the app").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                } icon: {
                    Image(systemName: "square.grid.2x2").foregroundStyle(Theme.accent)
                }
                .foregroundStyle(Theme.ink)
            }
            Button("Dismiss", systemImage: "xmark") {
                withAnimation(Motion.quick) { settings.state.widgetReminder = false }
            }
            .labelStyle(.iconOnly)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Theme.muted)
            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
            .contentShape(.rect)
            .buttonStyle(.borderless)
        }
        .padding(.leading, Theme.Spacing.md)
        .padding(.vertical, Theme.Spacing.xs)
        .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
        .padding(.bottom, Theme.Spacing.sm)
    }
}
