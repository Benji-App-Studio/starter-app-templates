import SwiftData
import SwiftUI

/// The home tab: what is happening now, two short questions, this month at a glance and the first
/// steps checklist. The menu button opens Profile; the bell opens Reminders.
struct HomeView: View {
    @Environment(AppModel.self) private var model
    @Query(sort: \Attack.start, order: .reverse) private var attacks: [Attack]
    @State private var adjusting = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text(greeting)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.ink)
                        .accessibilityAddTraits(.isHeader)
                    HeroCard(attacks: attacks)
                    if !model.hiddenHomeCards.contains(.questions) {
                        KnowYouCard()
                    }
                    if !model.hiddenHomeCards.contains(.month) {
                        MonthGlanceCard(attacks: attacks)
                    }
                    if !model.hiddenHomeCards.contains(.journey) {
                        JourneyCard(hasRecords: !attacks.isEmpty)
                    }
                    Button {
                        adjusting = true
                    } label: {
                        Label("Adjust home screen", systemImage: "slider.horizontal.3")
                            .font(Theme.Typeface.callout.weight(.semibold))
                            .foregroundStyle(Theme.muted)
                            .frame(maxWidth: .infinity, minHeight: Theme.Size.tapTarget)
                    }
                    .buttonStyle(PressStyle())
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Size.tabBar + Theme.Spacing.xl)
                .motion(Motion.screen, value: model.hiddenHomeCards)
            }
            .background(Theme.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        ProfileView()
                    } label: {
                        Image(systemName: "line.3.horizontal")
                    }
                    .accessibilityLabel("Profile and settings")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        RemindersView()
                    } label: {
                        Image(systemName: "bell")
                    }
                    .accessibilityLabel("Reminders")
                }
            }
            .sheet(isPresented: $adjusting) {
                AdjustHomeSheet()
                    .presentationDetents([.medium])
            }
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        let part = switch hour {
        case 5..<12: "Good morning"
        case 12..<18: "Good afternoon"
        default: "Good evening"
        }
        let name = model.profileName.split(separator: " ").first.map(String.init) ?? ""
        return name.isEmpty ? part : "\(part), \(name)"
    }
}
