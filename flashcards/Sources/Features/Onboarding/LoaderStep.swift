import SwiftUI

/// "Personalizing": three bars fill while the answers are applied, then the app opens.
struct LoaderStep: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let finish: () -> Void
    @State private var filled = 0

    private let rows = ["Algorithm", "Content", "Focus"]

    var body: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            Image("art-mark")
                .resizable()
                .scaledToFit()
                .frame(width: 110, height: 110)
                .accessibilityHidden(true)
            Text("Personalizing your plan")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            VStack(spacing: Theme.Spacing.md) {
                ForEach(rows.indices, id: \.self) { index in
                    VStack(alignment: .leading, spacing: Theme.Spacing.xxs) {
                        HStack {
                            Text(rows[index]).font(Theme.Typeface.callout.weight(.semibold)).foregroundStyle(Theme.ink)
                            Spacer()
                            Image(systemName: index < filled ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(index < filled ? Theme.success : Theme.muted)
                                .contentTransition(.symbolEffect(.replace))
                        }
                        ProgressView(value: index < filled ? 1 : 0)
                            .tint(Theme.accent)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(Theme.Spacing.lg)
            .background(Theme.surface, in: .rect(cornerRadius: Theme.Radius.card))
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .haptic(.selection, trigger: filled)
        .task {
            for index in rows.indices {
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 300 : 800))
                withAnimation(Motion.step) { filled = index + 1 }
            }
            try? await Task.sleep(for: .milliseconds(400))
            finish()
        }
    }
}
