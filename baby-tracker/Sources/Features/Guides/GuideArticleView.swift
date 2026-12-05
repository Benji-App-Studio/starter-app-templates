import SwiftUI

/// An article: hero art, tag, sections, the not-medical-advice note, a table of contents and more articles.
struct GuideArticleView: View {
    let guide: Guide
    @State private var showsContents = false

    private var more: [Guide] {
        Array(GuidesConfig.all.filter { $0.id != guide.id }.sorted { ($0.category == guide.category ? 0 : 1) < ($1.category == guide.category ? 0 : 1) }.prefix(3))
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Image(guide.art)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 230)
                        .frame(maxWidth: .infinity)
                        .clipShape(.rect(cornerRadius: Theme.Radius.card))
                        .contentShape(.rect(cornerRadius: Theme.Radius.card))
                        .accessibilityHidden(true)
                    GuideTag(category: guide.category, minutes: guide.minutes)
                    Text(guide.title)
                        .font(Theme.Typeface.display)
                        .foregroundStyle(Theme.ink)
                    Text(guide.summary)
                        .font(Theme.Typeface.body.italic())
                        .foregroundStyle(Theme.secondary)
                    ForEach(guide.sections) { section in
                        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                            Text(section.heading)
                                .font(Theme.Typeface.title)
                                .foregroundStyle(Theme.ink)
                                .accessibilityAddTraits(.isHeader)
                            Text(section.body)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .lineSpacing(4)
                        }
                        .id(section.id)
                    }
                    Label {
                        Text(GuidesConfig.disclaimer)
                    } icon: {
                        Image(systemName: "stethoscope")
                    }
                    .font(Theme.Typeface.caption)
                    .foregroundStyle(Theme.secondary)
                    .padding(Theme.Spacing.md)
                    .background(Theme.raised, in: .rect(cornerRadius: Theme.Radius.control))

                    SectionLabel(text: "More articles")
                    ForEach(more) { other in
                        NavigationLink(value: other) {
                            HStack(spacing: Theme.Spacing.sm) {
                                Image(other.art)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 72, height: 72)
                                    .clipShape(.rect(cornerRadius: Theme.Radius.control))
                                    .contentShape(.rect(cornerRadius: Theme.Radius.control))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(other.title).font(Theme.Typeface.headline).foregroundStyle(Theme.ink)
                                    Text("\(other.category.title) · \(other.minutes) min").font(Theme.Typeface.caption).foregroundStyle(Theme.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .multilineTextAlignment(.leading)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Contents", systemImage: "list.bullet") { showsContents = true }
                }
            }
            .sheet(isPresented: $showsContents) {
                NavigationStack {
                    List(guide.sections) { section in
                        Button(section.heading) {
                            showsContents = false
                            withAnimation(Motion.step) { proxy.scrollTo(section.id, anchor: .top) }
                        }
                        .foregroundStyle(Theme.ink)
                    }
                    .navigationTitle("Table of Contents")
                    .navigationBarTitleDisplayMode(.inline)
                }
                .presentationDetents([.medium])
            }
        }
    }
}
