import SwiftUI

/// The three intro pages before the questions, laid out like the reference: page dots and Skip
/// along the top, a big two-weight title, art that runs off the edges, and a round arrow in the
/// bottom corner. The first and last pages are full color; the middle one is a pale wash.
struct IntroPage: View {
    let step: OnboardingStep
    let onNext: () -> Void
    let onSkip: () -> Void

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    private var isPale: Bool { step == .timeline }
    private var ink: Color { isPale ? model.tint : Theme.onAccent }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            art
            VStack(alignment: .leading, spacing: 0) {
                topBar
                title
                    .padding(.top, Theme.Spacing.xl)
                Spacer(minLength: 0)
                footer
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.sm)
        }
        .onAppear { withAnimation(Motion.screen.delay(0.1)) { shown = true } }
    }

    @ViewBuilder
    private var background: some View {
        if isPale {
            Theme.background.overlay(model.tint.opacity(0.1))
        } else {
            LinearGradient(colors: [model.tint.opacity(0.88), model.tint], startPoint: .top, endPoint: .bottom)
                .background(Theme.surface)
        }
    }

    private var topBar: some View {
        HStack {
            HStack(spacing: 6) {
                ForEach(0..<3, id: \.self) { dot in
                    Capsule()
                        .fill(ink.opacity(dot == step.rawValue ? 1 : 0.45))
                        .frame(width: dot == step.rawValue ? 18 : 7, height: 7)
                }
            }
            .animation(Motion.fill, value: step)
            .accessibilityElement()
            .accessibilityLabel("Page \(step.rawValue + 1) of 3")
            Spacer()
            Button(action: onSkip) {
                Text("Skip")
                    .font(Theme.Typeface.subheadline.weight(.medium))
                    .foregroundStyle(ink.opacity(0.85))
                    .frame(minWidth: Theme.Size.target, minHeight: Theme.Size.target)
                    .contentShape(.rect)
            }
            .buttonStyle(PressStyle())
        }
    }

    @ViewBuilder
    private var title: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            switch step {
            case .welcome:
                Text("\(Text("Welcome to").font(Theme.Typeface.displayLight))\n\(Text(AppConfig.name).font(Theme.Typeface.display))")
            case .timeline:
                Text("\(Text("A ").font(Theme.Typeface.displayLight))\(Text("Timeline").font(Theme.Typeface.display))\(Text(" of\nyour day").font(Theme.Typeface.displayLight))")
                Text("Tasks, to-dos and the free time between them, in one line.")
                    .font(Theme.Typeface.subheadline)
                    .foregroundStyle(Theme.secondary)
            default:
                Text("\(Text(AppConfig.name).font(Theme.Typeface.display))\n\(Text("helps you…").font(Theme.Typeface.displayLight))")
            }
        }
        .foregroundStyle(ink)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityAddTraits(.isHeader)
        .opacity(shown ? 1 : 0)
        .offset(y: shown || reduceMotion ? 0 : 10)
    }

    @ViewBuilder
    private var art: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            switch step {
            case .welcome:
                Image(decorative: "welcome-desk")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 1.05)
                    .rotationEffect(.degrees(-8))
                    .position(x: width * 0.5, y: proxy.size.height * 0.56)
                    .shadow(color: .black.opacity(0.12), radius: 16, y: 8)
            case .timeline:
                Image(decorative: "deco-scribble-coral")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 0.5)
                    .opacity(0.5)
                    .rotationEffect(.degrees(20))
                    .position(x: width * 0.92, y: proxy.size.height * 0.5)
                PhoneTimelineArt()
                    .frame(width: min(width * 0.62, 280))
                    .position(x: width * 0.5, y: proxy.size.height * 0.58)
            default:
                Image(decorative: "deco-plant")
                    .resizable()
                    .scaledToFit()
                    .frame(width: width * 0.48)
                    .rotationEffect(.degrees(-12))
                    .position(x: width * 0.94, y: proxy.size.height * 0.04)
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    HelpRow(image: "note-focus", text: "stay focused and distraction-free")
                    HelpRow(image: "note-calendar", text: "keep control on busy days")
                    HelpRow(image: "note-goal", text: "reach your goals in the long run")
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .frame(width: width)
                .position(x: width * 0.5, y: proxy.size.height * 0.55)
            }
        }
        .opacity(shown ? 1 : 0)
        .scaleEffect(shown || reduceMotion ? 1 : 0.97)
    }

    private var footer: some View {
        HStack(alignment: .center) {
            if step == .welcome {
                Text("Everything stays on your iPhone.")
                    .font(Theme.Typeface.caption.weight(.medium))
                    .foregroundStyle(ink.opacity(0.85))
            }
            Spacer()
            Button(action: onNext) {
                Image(systemName: "arrow.right")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(isPale ? Theme.onAccent : model.tint)
                    .frame(width: 52, height: 52)
                    .background(isPale ? AnyShapeStyle(model.tint) : AnyShapeStyle(.white.opacity(0.92)), in: .circle)
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(PressStyle(scale: 0.92))
            .accessibilityLabel("Next")
        }
    }
}
