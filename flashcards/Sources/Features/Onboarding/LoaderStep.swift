import SwiftUI

/// "Personalizing": three bars fill one after another while the answers are applied, then the app opens.
struct LoaderStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let finish: () -> Void
    @State private var filled = 0

    private let rows = [
        ("Algorithm", "Spaced repetition, ready for your first review"),
        ("Content", "Your first card and your starter deck"),
        ("Focus", "Set to the goal you chose"),
    ]

    var body: some View {
        // Scrolls only when large text makes the rows taller than the screen.
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.section) {
                Text("Personalizing your experience…")
                    .font(Theme.Typeface.display)
                    .foregroundStyle(Theme.ink)
                    .padding(.top, Theme.Spacing.section)
                VStack(spacing: Theme.Spacing.xl) {
                    ForEach(rows.indices, id: \.self) { index in
                        row(index)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .scrollIndicators(.hidden)
        .haptic(.selection, trigger: filled)
        .task {
            for index in rows.indices {
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 300 : 900))
                withAnimation(Motion.fill) { filled = index + 1 }
            }
            try? await Task.sleep(for: .milliseconds(400))
            finish()
        }
    }

    private func row(_ index: Int) -> some View {
        let done = index < filled
        return VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(rows[index].0).font(Theme.Typeface.body).foregroundStyle(Theme.ink)
                    Text(rows[index].1).font(Theme.Typeface.caption).foregroundStyle(Theme.muted)
                }
                .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(done ? Theme.accent : Theme.hairline)
                    .contentTransition(.symbolEffect(.replace))
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.field)
                    Capsule().fill(Theme.accent).frame(width: done ? proxy.size.width : 0)
                }
            }
            .frame(height: 8)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rows[index].0)
        .accessibilityValue(done ? "Done" : "In progress")
    }
}
