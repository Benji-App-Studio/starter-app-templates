import SwiftUI

/// Help: a questions card that opens a mail to support, guide tiles with step-by-step sheets, and
/// FAQ sections that open in place.
struct TutorialView: View {
    @Environment(\.openURL) private var openURL
    @State private var guide: TutorialContent.Guide?
    @State private var expanded: String?
    @State private var notice: Notice?

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        Label("Questions or feedback?", systemImage: "questionmark.circle")
                            .font(Theme.Typeface.headline)
                            .foregroundStyle(Theme.ink)
                        Text("We read every message and usually reply within a day.")
                            .font(Theme.Typeface.callout)
                            .foregroundStyle(Theme.secondary)
                        Button("Contact support") { Support.contact(openURL: openURL) { notice = $0 } }
                            .buttonStyle(.outlineFilled)
                            .frame(maxWidth: .infinity)
                            .padding(.top, Theme.Spacing.xxs)
                    }
                    .paperCard()

                    VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                        CaptionText("Guides")
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: Theme.Spacing.sm), GridItem(.flexible())], spacing: Theme.Spacing.sm) {
                            ForEach(TutorialContent.guides) { item in
                                Button { guide = item } label: { GuideTile(guide: item) }
                                    .buttonStyle(PressStyle())
                            }
                        }
                    }

                    ForEach(TutorialContent.sections) { section in
                        VStack(alignment: .leading, spacing: 0) {
                            CaptionText(section.title)
                                .padding(.bottom, Theme.Spacing.xs)
                            ForEach(section.questions) { item in
                                FAQRow(item: item, isOpen: expanded == item.id) {
                                    withAnimation(Motion.quick) { expanded = expanded == item.id ? nil : item.id }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            // The bar rides on the scroll view so content fades softly beneath it, never cut mid-glyph.
            .safeAreaBar(edge: .top) {
                NavTitle("Tutorial")
                    .frame(maxWidth: .infinity, minHeight: Theme.Size.hit)
            }
        }
        .paperBackground()
        .sheet(item: $guide) { GuideSheet(guide: $0) }
        .noticeAlert($notice)
    }
}
