import SwiftData
import SwiftUI

/// The Stats tab: this week on a calendar strip, "Your reading progress" over a chosen span
/// (longer spans are PRO), totals of what was written down, and links to achievements and every
/// session. The gear opens More.
struct StatsView: View {
    @Environment(AppModel.self) private var model
    @Query private var sessions: [ReadingSession]
    @Query private var books: [Book]
    @State private var range: StatsRange = .week
    @State private var path = NavigationPath()

    private var locked: Bool { !range.isFree && !model.entitled }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: Theme.Spacing.md) {
                    CalendarStrip(sessions: sessions) { path.append(StatsRoute.calendar) }

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Text("Your reading progress")
                            .font(Theme.Typeface.title3)
                            .foregroundStyle(Theme.ink)
                        SegmentBar(options: StatsRange.allCases, title: \.title, selection: $range)
                    }

                    if sessions.isEmpty && books.isEmpty {
                        StatsEmptyState()
                    } else {
                        ProgressSection(range: locked ? .week : range, sessions: sessions, books: books, frozenDays: model.frozenDays)
                            .blur(radius: locked ? 14 : 0)
                            .allowsHitTesting(!locked)
                            .accessibilityHidden(locked)
                            .overlay {
                                if locked {
                                    StatsLock { model.lockedTap() }
                                        .transition(.opacity)
                                }
                            }
                            .animation(Motion.quick, value: locked)
                    }

                    NotesTotals(books: books)

                    VStack(spacing: Theme.Spacing.xs) {
                        linkRow("Achievements", symbol: "rosette", detail: "\(model.unlocked.count)/\(AchievementsConfig.all.count)") {
                            path.append(StatsRoute.achievements)
                        }
                        linkRow("All reading sessions", symbol: "list.bullet", detail: "\(sessions.count)") {
                            path.append(StatsRoute.sessions)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background.ignoresSafeArea())
            .navigationTitle("Stats")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("More", systemImage: "gearshape") { path.append(MoreRoute.menu) }
                }
            }
            .navigationDestination(for: StatsRoute.self) { route in
                switch route {
                case .calendar: CalendarView()
                case .achievements: AchievementsView()
                case .sessions: AllSessionsView()
                }
            }
            .moreDestinations { path.append($0) }
        }
    }

    private func linkRow(_ title: String, symbol: String, detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.sm) {
                Image(systemName: symbol)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Theme.accent)
                    .frame(width: Theme.Size.iconWell, height: Theme.Size.iconWell)
                    .background(Theme.accentSoft, in: .circle)
                Text(title)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                Spacer(minLength: Theme.Spacing.xs)
                Text(detail)
                    .font(Theme.Typeface.callout)
                    .monospacedDigit()
                    .foregroundStyle(Theme.muted)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Theme.muted)
            }
            .padding(Theme.Spacing.sm)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.row))
            .contentShape(.rect(cornerRadius: Theme.Radius.row))
        }
        .buttonStyle(PressStyle())
    }
}
