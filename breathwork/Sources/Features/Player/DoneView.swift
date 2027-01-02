import SwiftUI

/// The end of a session: the instrument closes and a punched ticket slides out from under it.
struct DoneView: View {
    let ticket: Ticket
    let paper: BellowsPaper
    /// The instrument comes up from where it stood in the session, as open as it was.
    let from: CGRect?
    @State var level: Double
    let toBook: () -> Void
    let close: () -> Void

    @Environment(InstrumentStage.self) private var stage
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var out = false
    @State private var hasArrived = false

    /// Where the instrument still is before it comes up.
    private var start: CGRect? { hasArrived || reduceMotion ? nil : from }

    var body: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    PaperedConcertina(level: level, paper: paper)
                        .instrumentSpot(.player)
                        .frame(height: start?.height ?? min(230, proxy.size.height * 0.3))
                        .visualEffect { [start] content, place in
                            content.offset(y: start.map { $0.midY - place.frame(in: .global).midY } ?? 0)
                        }
                        .zIndex(1)
                    TicketCard(ticket: ticket)
                        .geometryGroup()
                        .padding(.top, -24)
                        .offset(y: out || reduceMotion ? 0 : -260)
                        .opacity(reduceMotion && !out ? 0 : 1)
                        .mask(alignment: .top) {
                            Rectangle().padding(.top, -24).padding(.bottom, -40).padding(.horizontal, -40)
                        }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.xl)
                .frame(maxWidth: .infinity, minHeight: proxy.size.height)
            }
            .scrollIndicators(.hidden)
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: Theme.Spacing.xxs) {
                PrimaryButton(title: "Put it in the book", action: toBook)
                Button("Done", action: close)
                    .font(Theme.Typeface.headline)
                    .foregroundStyle(Theme.ink)
                    .frame(minWidth: 120, minHeight: Theme.Size.tap)
                    .contentShape(.rect)
            }
            .padding(.horizontal, Theme.Spacing.gutter)
            .padding(.bottom, Theme.Spacing.xs)
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : Motion.flight) { hasArrived = true }
            withAnimation(reduceMotion ? nil : .smooth(duration: 1.1)) { level = PaperedConcertina.rest }
            withAnimation(reduceMotion ? Motion.still : .spring(duration: 0.9, bounce: 0.12).delay(0.5)) { out = true }
            stage.level = PaperedConcertina.rest
        }
        .sensoryFeedback(.success, trigger: out) { _, now in now }
    }
}
