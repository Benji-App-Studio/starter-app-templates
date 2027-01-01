import SwiftUI

/// Four short guides, the questions people ask, and a mail to support.
struct HelpView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var guide: HelpContent.Guide?
    @State private var open: String?
    @State private var notice: Notice?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: 2), spacing: Theme.Spacing.md) {
                    ForEach(HelpContent.guides) { item in
                        Button { guide = item } label: { tile(item) }
                            .buttonStyle(PressStyle())
                    }
                }
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    GroupTitle("Questions")
                    VStack(spacing: 0) {
                        ForEach(HelpContent.questions) { item in
                            question(item)
                            if item.id != HelpContent.questions.last?.id { RowRule() }
                        }
                    }
                    .rowsCard()
                }
                WashButton(title: "Write to us", symbol: "envelope") { Support.contact(openURL: openURL) { notice = $0 } }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.top, Theme.Spacing.xs)
            .padding(.bottom, Theme.Spacing.xxl)
        }
        .scrollEdgeEffectStyle(.soft, for: .top)
        .toolbar { ToolbarItem(placement: .principal) { BarTitle("Help") } }
        .navigationBarTitleDisplayMode(.inline)
        .paperBackground()
        .sheet(item: $guide) { GuideSheet(guide: $0) }
        .noticeAlert($notice)
    }

    private func tile(_ item: HelpContent.Guide) -> some View {
        EnvelopeView(tint: Theme.color(item.colorIndex), level: 0, flap: -1)
            .overlay(alignment: .bottom) {
                Text(item.title)
                    .font(Theme.Typeface.name)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, Theme.Spacing.xs)
                    .padding(.bottom, Theme.Spacing.sm)
            }
            // A shut envelope leaves the space for its flap free; the tiles do not need it.
            .padding(.top, -44)
            .contentShape(.rect)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.title)
            .accessibilityAddTraits(.isButton)
    }

    private func question(_ item: HelpContent.Question) -> some View {
        let isOpen = open == item.id
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(Motion.unlessReduced(Motion.step, reduceMotion)) { open = isOpen ? nil : item.id }
            } label: {
                HStack(spacing: Theme.Spacing.sm) {
                    Text(item.question)
                        .font(Theme.Typeface.body)
                        .foregroundStyle(Theme.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: Theme.Spacing.xs)
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.muted)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .padding(.vertical, Theme.Spacing.sm)
                .frame(minHeight: Theme.Size.row)
                .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
            .accessibilityValue(isOpen ? "Open" : "Closed")
            if isOpen {
                Text(item.answer)
                    .font(Theme.Typeface.callout)
                    .foregroundStyle(Theme.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Theme.Spacing.md)
                    .transition(reduceMotion ? .opacity : .move(edge: .top).combined(with: .opacity))
            }
        }
        .clipped()
    }
}

/// The steps of one guide, on a letter from its envelope.
private struct GuideSheet: View {
    let guide: HelpContent.Guide
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(guide.steps.enumerated()), id: \.offset) { index, step in
                        HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                            Text(index + 1, format: .number)
                                .font(Theme.Typeface.heading)
                                .foregroundStyle(Theme.accentInk)
                                .frame(width: 22, alignment: .leading)
                            Text(step)
                                .font(Theme.Typeface.body)
                                .foregroundStyle(Theme.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, Theme.Spacing.sm)
                        .accessibilityElement(children: .combine)
                        if index < guide.steps.count - 1 { RowRule(inset: 34) }
                    }
                }
                .rowsCard()
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.top, Theme.Spacing.xs)
                .padding(.bottom, Theme.Spacing.xl)
            }
            .sheetBar(guide.title) { dismiss() }
        }
        .presentationDetents([.medium, .large])
    }
}
