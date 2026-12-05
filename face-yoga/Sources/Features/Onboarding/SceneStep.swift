import SwiftUI

/// A full-screen picture with the question over its lower third and No / Yes. Both move on.
struct SceneStep: View {
    let id: String
    let title: String
    let art: String
    let onNext: () -> Void
    let onBack: () -> Void

    @Environment(AppModel.self) private var model
    @State private var picks = 0

    var body: some View {
        Color.black
            .overlay {
                Image(art)
                    .resizable()
                    .scaledToFill()
                    .accessibilityHidden(true)
            }
            .overlay {
                LinearGradient(colors: [.clear, Theme.scrim.opacity(0.75)], startPoint: .center, endPoint: .bottom)
            }
            .clipped()
            .ignoresSafeArea()
            .safeAreaInset(edge: .top, spacing: 0) {
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(Theme.onArt)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            .background(.black.opacity(0.25), in: .circle)
                    }
                    .buttonStyle(PressStyle())
                    .accessibilityLabel("Back")
                    Spacer()
                }
                .padding(.horizontal, Theme.Spacing.xs)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    Text(title)
                        .font(Theme.Typeface.title)
                        .foregroundStyle(Theme.onArt)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    HStack(spacing: Theme.Spacing.sm) {
                        Button { answer("no") } label: {
                            Text("No")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(Theme.onArt)
                                .frame(maxWidth: .infinity)
                                .frame(height: Theme.Size.primaryButton)
                                .overlay { Capsule().strokeBorder(Theme.onArt, lineWidth: 1.5) }
                                .contentShape(.capsule)
                        }
                        .buttonStyle(PressStyle())
                        .frame(maxWidth: 110)
                        Button { answer("yes") } label: {
                            Text("Yes")
                                .font(Theme.Typeface.headline)
                                .foregroundStyle(.black)
                                .frame(maxWidth: .infinity)
                                .frame(height: Theme.Size.primaryButton)
                                .background(Theme.onArt, in: .capsule)
                                .contentShape(.capsule)
                        }
                        .buttonStyle(PressStyle())
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
                .dynamicTypeSize(...Theme.denseTypeLimit)
            }
            .sensoryFeedback(.selection, trigger: picks)
    }

    private func answer(_ value: String) {
        model.setAnswer(value, for: id)
        picks += 1
        onNext()
    }
}
