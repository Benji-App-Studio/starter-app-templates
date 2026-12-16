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
                .padding(.bottom, Theme.Spacing.xxl)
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
                .padding(Theme.Spacing.xxs)
                .frame(width: Theme.Size.avatar, height: Theme.Size.avatar)
                .background(Theme.surface, in: .circle)
                .overlay(Circle().stroke(model.entitled ? Theme.gold : Theme.track, lineWidth: Theme.Line.selection))
                .overlay(alignment: .top) {
                    Image(systemName: "crown.fill")
                        .font(Theme.Typeface.bodyStrong)
                        .foregroundStyle(model.entitled ? Theme.gold : Theme.muted)
                        .alignmentGuide(.top) { $0[VerticalAlignment.center] }
                }
                .padding(.top, Theme.Spacing.xs)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 0) {
                Button {
                    name = model.profileName
                    naming = true
                } label: {
                    HStack(spacing: Theme.Spacing.xs) {
                        Text(model.profileName.isEmpty ? "No Name" : model.profileName)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(Theme.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Image(systemName: "pencil").font(Theme.Typeface.bodyStrong).foregroundStyle(Theme.secondary)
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
                    Label(model.entitled ? "Premium Member" : "Free plan · Upgrade", systemImage: model.entitled ? "diamond.fill" : "sparkles")
                        .font(Theme.Typeface.captionStrong)
                        .foregroundStyle(model.entitled ? Theme.gold : Theme.accent)
                        .padding(.horizontal, model.entitled ? 0 : Theme.Spacing.xs)
                        .padding(.vertical, Theme.Spacing.xxs)
                        .background(model.entitled ? .clear : Theme.surface, in: .capsule)
                }
                .buttonStyle(PressStyle())
                .disabled(model.entitled)
            }
            Spacer(minLength: 0)
            Button { path.append(.settings) } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: Theme.Size.tabIcon + Theme.Spacing.xxs, weight: .medium))
                    .foregroundStyle(Theme.ink)
                    .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityLabel("Settings")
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
