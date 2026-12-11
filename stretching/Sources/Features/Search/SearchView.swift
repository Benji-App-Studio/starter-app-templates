import SwiftUI

/// Search classes by name, body part, muscle or pose. Before you type: body areas and the most
/// popular classes.
struct SearchView: View {
    @State private var query = ""

    private static let popularIDs = ["daily-stretch", "hip-opener-basics", "full-split-session", "gentle-back",
                                     "desk-break", "bedtime", "post-gym"]

    private var results: [StretchClass] { Catalog.search(query) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                if query.trimmingCharacters(in: .whitespaces).isEmpty {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Body areas")
                        FlowLayout {
                            ForEach(BodyArea.allCases) { area in
                                Button { query = area.title } label: {
                                    Label(area.title, systemImage: area.symbol)
                                        .font(Theme.Typeface.callout.weight(.semibold))
                                        .foregroundStyle(Theme.ink)
                                        .padding(.horizontal, Theme.Spacing.md)
                                        .frame(minHeight: Theme.Size.tapTarget)
                                        .background(Theme.surface, in: .capsule)
                                        .overlay { Capsule().strokeBorder(Theme.hairline) }
                                }
                                .buttonStyle(PressStyle())
                            }
                        }
                    }
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        SectionHeader(title: "Most popular")
                        ForEach(Self.popularIDs.compactMap(Catalog.stretchClass)) { item in
                            ClassRow(item: item, showsSchedule: true)
                        }
                    }
                } else if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    Text(results.count == 1 ? "1 class" : "\(results.count) classes")
                        .font(Theme.Typeface.callout.weight(.semibold))
                        .foregroundStyle(Theme.secondary)
                    ForEach(results) { item in
                        ClassRow(item: item, showsSchedule: true)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.section)
        }
        .navigationTitle("Search")
        .toolbarTitleDisplayMode(.inlineLarge)
        .searchable(text: $query, prompt: "Classes, body parts, muscles, poses")
    }
}
