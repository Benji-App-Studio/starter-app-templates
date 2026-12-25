import SwiftData
import SwiftUI

/// The Diary tab: everything logged, newest first, ending with the day you joined.
struct DiaryView: View {
    @Environment(AppModel.self) private var model
    @Query private var checkIns: [CheckIn]
    @Query private var cravings: [CravingLog]
    @Query private var slips: [Slip]
    @Query private var memories: [Memory]
    @Query private var challenges: [Challenge]
    @Query private var trophies: [TrophyUnlock]
    @Query private var breaths: [BreathSession]
    @Query private var posts: [CirclePost]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    Masthead(title: "Diary", subtitle: "Everything you've logged, in one place.")
                    VStack(spacing: 0) {
                        ForEach(entries) { entry in
                            DiaryRow(entry: entry, isLast: entry.id == entries.last?.id)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .scrollBounceBehavior(.basedOnSize)
            .background(Theme.background)
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var entries: [DiaryEntry] {
        var list: [DiaryEntry] = []
        list += checkIns.map { item in
            DiaryEntry(id: "c\(item.persistentModelID)", date: item.date,
                       title: "Check-in: \(item.emotionValue?.title ?? "Indifferent")",
                       detail: ([item.details.joined(separator: ", "), item.because].filter { !$0.isEmpty }).joined(separator: " · ").nilIfEmpty,
                       art: item.emotionValue?.art, symbol: "sun.max", tint: Theme.sun)
        }
        list += cravings.map { item in
            DiaryEntry(id: "k\(item.persistentModelID)", date: item.date,
                       title: item.overcome ? "Craving overcome" : "Craving",
                       detail: [item.contextValue?.title, item.strategyValue?.title].compactMap { $0 }.joined(separator: " · ").nilIfEmpty,
                       art: item.moodValue?.art, symbol: "shield", tint: Theme.mint)
        }
        list += slips.map { item in
            DiaryEntry(id: "s\(item.persistentModelID)", date: item.date,
                       title: item.count == 1 ? "Smoked 1 cigarette" : "Smoked \(item.count) cigarettes",
                       detail: (item.restarted ? "Counter restarted. " : "") + item.note, symbol: "smoke", tint: Theme.lilac)
        }
        list += memories.map { item in
            DiaryEntry(id: "m\(item.persistentModelID)", date: item.date, title: "Memory", detail: item.text,
                       art: item.moodValue?.art, symbol: "square.and.pencil", tint: Theme.coral)
        }
        list += challenges.map { item in
            DiaryEntry(id: "h\(item.persistentModelID)", date: item.createdAt, title: "New challenge: \(item.name)",
                       detail: item.firstStep, symbol: item.symbol, tint: Theme.coral)
        }
        list += trophies.compactMap { item in
            guard let trophy = item.trophy else { return nil }
            return DiaryEntry(id: "t\(item.trophyID)", date: item.date, title: "Trophy: \(trophy.title)", art: trophy.art, symbol: "trophy", tint: Theme.sun)
        }
        list += breaths.map { item in
            DiaryEntry(id: "b\(item.persistentModelID)", date: item.date,
                       title: "\(item.exerciseValue?.title ?? "Breathing") breathing", detail: "\(item.seconds / 60) minutes",
                       symbol: "wind", tint: Theme.accent)
        }
        list += posts.map { item in
            DiaryEntry(id: "p\(item.persistentModelID)", date: item.date, title: "Shared in Circle: \(item.title)",
                       symbol: "person.2", tint: Theme.accent)
        }
        list.sort { $0.date > $1.date }
        list.append(DiaryEntry(id: "debut", date: model.profile.joinedAt, title: "Your first day on \(AppConfig.name)!",
                               detail: "The start of your journey.", art: .trophySprout, symbol: "sparkles", tint: Theme.mint))
        return list
    }
}
