import SwiftUI

/// A sheet got its last ink. It comes forward from where it was printed, gets its number, and goes to
/// the wall when the person lets it; the next sheet then slides onto the press.
struct FinishedView: View {
    let print: FinishedSheet

    private enum Phase { case waiting, shown, leaving }

    @Environment(AppModel.self) private var model
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var phase = Phase.waiting

    var body: some View {
        ZStack {
            Theme.background
                .opacity(phase == .shown ? 1 : 0)
                .ignoresSafeArea()
            if phase != .waiting {
                VStack(spacing: Theme.Spacing.xl) {
                    Spacer(minLength: 0)
                    sheet.zIndex(1)
                    words
                    Spacer(minLength: 0)
                    buttons
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.md)
                .environment(\.isLeaving, phase == .leaving)
            }
        }
        .allowsHitTesting(phase == .shown)
        .accessibilityAddTraits(.isModal)
        .sensoryFeedback(.success, trigger: phase) { _, new in new == .shown }
        .task {
            // Dot first rolls the last ink on, in its own place.
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.3 : Motion.pass + 0.1))
            withAnimation(Motion.unlessReduced(.smooth(duration: 0.35), reduceMotion)) { phase = .shown }
        }
    }

    private var sheet: some View {
        PrintView(sheet: print.sheet, days: Double(PrintSheet.length))
            .padding(Theme.Size.margin)
            .sheetOfPaper()
            .frame(maxWidth: Theme.Size.bigSheet)
            .modifier(Departure(target: phase == .leaving && !reduceMotion ? model.places.wall : nil))
            .modifier(Arrival(origin: reduceMotion ? nil : model.places.habits[print.habitID]))
            .opacity(phase == .leaving && reduceMotion ? 0 : 1)
            .accessibilityLabel("Finished print of \(print.habitName)")
    }

    private var words: some View {
        VStack(spacing: Theme.Spacing.xxs) {
            Text("Print \(print.number) is done")
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            Text("\(PrintSheet.length) days of \(print.habitName)")
                .font(Theme.Typeface.body)
                .foregroundStyle(Theme.secondary)
        }
        .multilineTextAlignment(.center)
        .inked(3)
    }

    private var buttons: some View {
        VStack(spacing: Theme.Spacing.xs) {
            PrimaryButton(title: "Hang it on the wall", action: hang)
            SharePrintLink(print: print)
        }
        .inked(5)
    }

    private func hang() {
        withAnimation(Motion.unlessReduced(.smooth(duration: 0.5), reduceMotion)) { phase = .leaving }
        Task {
            try? await Task.sleep(for: .milliseconds(reduceMotion ? 220 : 480))
            model.finished = nil
            model.letGo()
        }
    }
}

/// Sends a view to another place on the screen, getting smaller on the way.
private struct Departure: ViewModifier {
    let target: CGRect?

    func body(content: Content) -> some View {
        content.visualEffect { [target] view, proxy in
            let place = proxy.frame(in: .global)
            let end = target ?? place
            return view
                .scaleEffect(target == nil || place.width < 1 ? 1 : 24 / place.width)
                .offset(x: end.midX - place.midX, y: target == nil ? 0 : end.minY + 24 - place.midY)
        }
    }
}
