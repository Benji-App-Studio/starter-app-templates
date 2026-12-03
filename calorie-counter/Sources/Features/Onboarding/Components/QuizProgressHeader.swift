import SwiftUI

/// The section chip above a four-part bar. The current section's segment is long and fills as the
/// person goes; finished sections are short and full, upcoming ones short and empty.
struct QuizProgressHeader: View {
    let section: QuizSection
    let progress: Double

    var body: some View {
        HStack(alignment: .bottom, spacing: Theme.Spacing.xs) {
            ForEach(QuizSection.allCases, id: \.self) { item in
                if item == section {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                        Text(item.title)
                            .font(Theme.Typeface.caption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, Theme.Spacing.xs)
                            .padding(.vertical, Theme.Spacing.xxs)
                            .background(item.color, in: .rect(cornerRadius: Theme.Radius.chip))
                        segment(fill: progress, color: item.color)
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    segment(fill: item.rawValue < section.rawValue ? 1 : 0, color: item.color)
                        .frame(width: 28)
                }
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .padding(.top, Theme.Spacing.xs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(section.title), \(Int(progress * 100)) percent")
    }

    private func segment(fill: Double, color: Color) -> some View {
        Capsule()
            .fill(Theme.track)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(color)
                        .frame(width: proxy.size.width * min(max(fill, 0), 1))
                }
            }
            .frame(height: 4)
            .animation(Motion.step, value: fill)
    }
}
