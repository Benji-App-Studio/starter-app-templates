import SwiftUI

/// Name, cover, band colour and page ruling for a journal.
struct CustomizeJournalSheet: View {
    @Bindable var journal: Journal
    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.adaptive(minimum: 74), spacing: Theme.Spacing.sm)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    HStack {
                        Spacer()
                        ZStack {
                            JournalCover(coverID: journal.coverID, band: journal.band, width: 140)
                                .id("\(journal.coverID)-\(journal.bandHex)")
                                .transition(.opacity)
                        }
                        .animation(Motion.quick, value: journal.coverID)
                        .animation(Motion.quick, value: journal.bandHex)
                        Spacer()
                    }
                    section("Name") {
                        TextField("Journal name", text: $journal.title)
                            .font(Theme.Typeface.body)
                            .padding(Theme.Spacing.sm)
                            .frame(minHeight: Theme.Size.tap)
                            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.control))
                            .submitLabel(.done)
                    }
                    section("Cover image") {
                        LazyVGrid(columns: columns, spacing: Theme.Spacing.sm) {
                            ForEach(covers, id: \.self) { cover in
                                Button { journal.coverID = cover } label: {
                                    Image(decorative: cover)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 74, height: 98)
                                        .clipShape(.rect(cornerRadius: Theme.Radius.small))
                                        .overlay {
                                            RoundedRectangle(cornerRadius: Theme.Radius.small)
                                                .strokeBorder(Theme.accent, lineWidth: journal.coverID == cover ? 3 : 0)
                                        }
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityLabel(cover.replacingOccurrences(of: "cover-", with: "").replacingOccurrences(of: "workbook-", with: "") + " cover")
                                .accessibilityAddTraits(journal.coverID == cover ? [.isButton, .isSelected] : .isButton)
                            }
                        }
                    }
                    section("Cover band colour") {
                        HStack(spacing: 0) {
                            ForEach(CoverConfig.bands, id: \.self) { band in
                                Button { journal.band = band } label: {
                                    Circle()
                                        .fill(Color(hex: band))
                                        .frame(width: 30, height: 30)
                                        .padding(3)
                                        .overlay { Circle().strokeBorder(Theme.accent, lineWidth: journal.band == band ? 2.5 : 0) }
                                        .frame(maxWidth: .infinity, minHeight: Theme.Size.tap)
                                }
                                .buttonStyle(PressStyle())
                                .accessibilityLabel(ColorName.describe(band))
                                .accessibilityAddTraits(journal.band == band ? [.isButton, .isSelected] : .isButton)
                            }
                        }
                    }
                    section("Page template") {
                        Picker("Page template", selection: $journal.templateRaw) {
                            ForEach(PageTemplate.allCases) { template in
                                Text(template.title).tag(template.rawValue)
                            }
                        }
                        .pickerStyle(.segmented)
                        Text("New pages use this ruling. Change a single page from its menu while drawing.")
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(Theme.secondary)
                    }
                }
                .padding(Theme.Spacing.gutter)
            }
            .background(Theme.background)
            .navigationTitle("Customize journal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        if journal.title.trimmingCharacters(in: .whitespaces).isEmpty { journal.title = "Untitled" }
                        journal.updatedAt = .now
                        dismiss()
                    }
                }
            }
            .sensoryFeedback(.selection, trigger: journal.coverID)
            .sensoryFeedback(.selection, trigger: journal.bandHex)
        }
    }

    private var covers: [String] {
        let extra = CoverConfig.covers.contains(journal.coverID) ? [] : [journal.coverID]
        return extra + CoverConfig.covers
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(title)
                .font(Theme.Typeface.headline)
                .foregroundStyle(Theme.ink)
            content()
        }
    }
}
