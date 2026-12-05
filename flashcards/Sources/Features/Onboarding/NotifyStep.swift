import SwiftUI

/// Explains the reminder before iOS asks. Continue shows the real prompt.
struct NotifyStep: View {
    @Environment(AppModel.self) private var model
    let next: () -> Void
    @State private var asking = false

    var body: some View {
        OnboardingPage(title: "A nudge when cards are due",
                       message: "One reminder a day at a time you choose. Change or turn it off in Settings.") {
            EmptyView()
        } content: {
            VStack(spacing: Theme.Spacing.md) {
                HStack(alignment: .top, spacing: Theme.Spacing.sm) {
                    Image("art-bell")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 40, height: 40)
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(AppConfig.name.uppercased()).font(Theme.Typeface.micro).foregroundStyle(Theme.secondary)
                            Spacer()
                            Text("now").font(Theme.Typeface.micro).foregroundStyle(Theme.muted)
                        }
                        Text("Cards are waiting").font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                        Text("A few minutes now keeps them fresh for weeks.").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                }
                .padding(Theme.Spacing.md)
                .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
                .shadow(color: .black.opacity(0.08), radius: 16, y: 6)
                .accessibilityElement(children: .combine)

                HStack {
                    Spacer()
                    Text("👆").font(.system(size: 44)).accessibilityHidden(true)
                    Spacer()
                }
                Text("Tap Allow on the next screen.")
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .frame(maxWidth: .infinity)
            }
        } footer: {
            VStack(spacing: Theme.Spacing.xs) {
                PrimaryButton(title: "Continue", isLoading: asking, action: ask)
                Button { next() } label: {
                    Text("Not now")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                        .contentShape(.rect)
                }
            }
        }
    }

    private func ask() {
        asking = true
        Task {
            let granted = await Reminders.requestPermission()
            model.remindersOn = granted
            if granted { Reminders.schedule(minutes: model.reminderMinutes) }
            asking = false
            next()
        }
    }
}
