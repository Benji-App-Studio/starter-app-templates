import SwiftUI

/// The thing while it is being made: you write on the cloth.
struct EditorCloth: View {
    @Binding var draft: TaskDraft
    let wind: Int
    @Binding var picksSign: Bool
    var writes: FocusState<Bool>.Binding
    let onSubmit: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        let sag = 6 + CGFloat(min(draft.duration, 240)) / 16
        VStack(spacing: Theme.Spacing.sm) {
            HStack(alignment: .firstTextBaseline, spacing: Theme.Spacing.sm) {
                Button { withAnimation(Motion.step) { picksSign.toggle() } } label: {
                    Image(systemName: draft.symbol)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Theme.onAccent)
                        .frame(width: Theme.Size.target, height: Theme.Size.target)
                        .background(draft.color.color, in: .rect(cornerRadius: Theme.Radius.control))
                        .contentTransition(.symbolEffect(.replace))
                }
                .buttonStyle(PressStyle(scale: 0.92))
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                .accessibilityLabel("Sign")
                .accessibilityHint(picksSign ? "Closes the signs" : "Shows all signs")
                TextField("What is it?", text: $draft.title, prompt: Text("Gym tomorrow 6pm 45 min").foregroundStyle(Theme.ink.opacity(0.75)), axis: .vertical)
                    .font(Theme.Typeface.title3)
                    .foregroundStyle(Theme.ink)
                    .lineLimit(1...4)
                    .focused(writes)
                    .submitLabel(.done)
                    .onChange(of: draft.title) { _, text in
                        // A field that grows takes Return as a new line.
                        guard text.contains("\n") else { return }
                        draft.title = text.replacing("\n", with: " ").trimmingCharacters(in: .whitespaces)
                        writes.wrappedValue = false
                        onSubmit()
                    }
            }
            ColorDots(selection: $draft.color)
        }
        .padding(.horizontal, Theme.Spacing.md)
        .padding(.top, 34)
        .padding(.bottom, 26 + CGFloat(min(draft.duration, 240)) * 0.16)
        .background {
            Color.clear.keyframeAnimator(initialValue: CGFloat.zero, trigger: wind) { [color = draft.color, sag] _, wind in
                Cloth(color: color, shape: ClothShape(left: sag * 0.18, middle: sag, wind: wind))
            } keyframes: { _ in
                let strength: CGFloat = reduceMotion ? 0 : 1
                CubicKeyframe(0.9 * strength, duration: 0.35)
                CubicKeyframe(-0.5 * strength, duration: 0.5)
                CubicKeyframe(0, duration: 0.6)
            }
        }
        .overlay { Pegs(sag: sag, lift: 0) }
        .padding(.top, 16)
        .padding(.horizontal, Theme.Size.ropeInset - Theme.Spacing.gutter)
        .background {
            Canvas { context, size in
                let edge = Theme.Size.pulley
                context.rope(RopeCurve(from: edge, to: size.width - edge, y: 16, sag: sag).path())
                context.pulley(at: CGPoint(x: edge, y: 16))
                context.pulley(at: CGPoint(x: size.width - edge, y: 16))
            }
            .accessibilityHidden(true)
        }
        .animation(reduceMotion ? Motion.still : Motion.rope, value: draft.duration)
        .padding(.top, Theme.Spacing.sm)
    }
}
