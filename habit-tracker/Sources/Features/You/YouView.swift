import SwiftData
import SwiftUI

/// The person: name and plan, what they want more of, how the week felt, and the way to the lists.
struct YouView: View {
    @Binding var path: [Route]

    @Environment(AppModel.self) private var model
    @Query(filter: #Predicate<Habit> { !$0.isArchived }) private var active: [Habit]
    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @Namespace private var pages
    @State private var isNaming = false
    @State private var name = ""

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    header
                    GoalsCard()
                    MoodWeek(moods: moods, today: model.today) { path.append(.moods) }
                    VStack(spacing: 0) {
                        row("All habits", value: active.count.formatted()) { path.append(.manager) }
                        Divider().overlay(Theme.hairline)
                        row("Settings", value: "") { path.append(.settings) }
                    }
                    .padding(.horizontal, Theme.Spacing.md)
                    .background(Theme.paper, in: .rect(cornerRadius: Theme.Radius.card))
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.barRoom)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .routes(in: pages)
            .alert("Your name", isPresented: $isNaming) {
                TextField("Name", text: $name)
                Button("Save") { model.profileName = name.trimmingCharacters(in: .whitespaces) }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var plan: String {
        if model.entitled { return "\(AppConfig.name) Pro" }
        let limit = PaywallConfig.freeHabitLimit
        return active.count > limit ? "Free plan, \(active.count) habits" : "Free plan, \(active.count) of \(limit) habits"
    }

    private var header: some View {
        HStack(alignment: .top, spacing: Theme.Spacing.sm) {
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                Button {
                    name = model.profileName
                    isNaming = true
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.xs) {
                        Text(model.profileName.isEmpty ? "You" : model.profileName)
                            .font(Theme.Typeface.poster)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(2)
                            .minimumScaleFactor(0.6)
                            .multilineTextAlignment(.leading)
                        Image(systemName: "pencil")
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Theme.secondary)
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel(model.profileName.isEmpty ? "Your name, not set" : "Your name, \(model.profileName)")
                Text(plan)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                if !model.entitled {
                    ProButton(title: "See Pro") { model.paywallRequest = .everything }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            DotView(mood: WeekFeel(moods, today: model.today) == .heavy ? .sad : .smile, size: 104)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .padding(.top, Theme.Spacing.xs)
    }

    private func row(_ title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Text(title).foregroundStyle(Theme.ink)
                Spacer(minLength: 0)
                Text(value).foregroundStyle(Theme.secondary)
                Image(systemName: "chevron.right")
                    .font(Theme.Typeface.captionStrong)
                    .foregroundStyle(Theme.secondary)
                    .accessibilityHidden(true)
            }
            .font(Theme.Typeface.body)
            .frame(minHeight: 54)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
