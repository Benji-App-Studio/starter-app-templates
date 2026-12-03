import SwiftData
import SwiftUI

/// Me: a pink header with the crowned avatar, name and plan, then cards for moods, the stress meter,
/// the daily quote and settings.
struct MeView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \MoodEntry.date, order: .reverse) private var moods: [MoodEntry]
    @State private var path: [MeRoute] = []
    @State private var naming = false
    @State private var name = ""
    @State private var meterSettled = 0.0

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    header
                    GoalsCard(answers: model.answers)
                    MoodWeekCard(moods: moods) { path.append(.moods) }
                    StressMeterCard(moods: moods, settled: meterSettled)
                    QuoteCard()
                    settingsCard
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.moodButton + Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            .background(alignment: .top) {
                LinearGradient(colors: [Theme.wash, Theme.background], startPoint: .top, endPoint: .bottom)
                    .frame(height: Theme.Size.illustration + Theme.Spacing.section)
                    .ignoresSafeArea()
            }
            .background(Theme.background)
            .fillIn(.me, progress: $meterSettled)
            .toolbarVisibility(.hidden, for: .navigationBar)
            .navigationDestination(for: MeRoute.self) { route in
                switch route {
                case .settings: SettingsView()
                case .manager: HabitManagerView()
                case .moods: MoodsView()
                }
            }
            .onChange(of: model.dataGeneration) { path = [] }
            .alert("Your name", isPresented: $naming) {
                TextField("Name", text: $name)
                Button("Save") { model.profileName = name.trimmingCharacters(in: .whitespaces) }
                Button("Cancel", role: .cancel) {}
            }
        }
    }

    private var header: some View {
        HStack(spacing: Theme.Spacing.md) {
            Image("dot-proud")
                .resizable()
                .scaledToFit()
                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                .background(Theme.surface, in: .circle)
                .overlay(alignment: .top) {
                    Image(systemName: "crown.fill")
                        .font(Theme.Typeface.caption)
                        .foregroundStyle(model.entitled ? Theme.gold : Theme.muted)
                        .offset(y: -Theme.Spacing.sm)
                }
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                Button {
                    name = model.profileName
                    naming = true
                } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(model.profileName.isEmpty ? "No Name" : model.profileName)
                            .font(Theme.Typeface.heading)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                        Image(systemName: "pencil").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                    }
                    .frame(minHeight: Theme.Size.tapTarget)
                    .contentShape(.rect)
                }
                .buttonStyle(PressStyle())
                .accessibilityLabel("Name, \(model.profileName.isEmpty ? "not set" : model.profileName)")
                .accessibilityHint("Edits your name")
                Button {
                    if !model.entitled { model.paywallRequest = true }
                } label: {
                    Text(model.entitled ? "Premium Member" : "Free plan · Upgrade")
                        .font(Theme.Typeface.micro)
                        .foregroundStyle(model.entitled ? Theme.gold : Theme.accent)
                        .padding(.horizontal, Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(Theme.surface, in: .capsule)
                }
                .buttonStyle(PressStyle())
                .disabled(model.entitled)
            }
            Spacer(minLength: 0)
            CircleIconButton(symbol: "gearshape.fill", label: "Settings") { path.append(.settings) }
        }
        .padding(.top, Theme.Spacing.lg)
        .padding(.bottom, Theme.Spacing.xs)
    }

    private var settingsCard: some View {
        VStack(spacing: 0) {
            row("More Settings", symbol: "gearshape") { path.append(.settings) }
            Divider()
            row("Habit Manager", symbol: "list.bullet.rectangle") { path.append(.manager) }
        }
        .card(padding: Theme.Spacing.xs)
    }

    private func row(_ title: String, symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol).foregroundStyle(Theme.accent).frame(width: Theme.Size.tapTarget - Theme.Spacing.md)
                Text(title).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                Spacer()
                Image(systemName: "chevron.right").font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
            }
            .padding(.horizontal, Theme.Spacing.xs)
            .frame(minHeight: Theme.Size.tapTarget + Theme.Spacing.xxs)
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
    }
}
