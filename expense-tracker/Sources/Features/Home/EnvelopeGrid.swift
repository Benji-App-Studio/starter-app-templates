import SwiftUI

/// The envelopes, two next to each other, or one in a row when the text is very large.
struct EnvelopeGrid: View {
    let board: Board
    let offset: Int
    let namespace: Namespace.ID
    let open: (Category) -> Void
    let move: (Category) -> Void
    @Environment(AppModel.self) private var model
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let count = typeSize.isAccessibilitySize ? 1 : 2
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Theme.Spacing.md), count: count), spacing: Theme.Spacing.md) {
            ForEach(Array(board.envelopes.enumerated()), id: \.element.id) { index, envelope in
                Button { open(envelope.category) } label: {
                    EnvelopeCell(envelope: envelope, place: index)
                }
                .buttonStyle(PressStyle())
                .contextMenu {
                    Button("New entry", systemImage: "plus") { model.entrySheet = .new(.expense, envelope.category) }
                    if board.envelopes.count > 1 {
                        Button("Move money", systemImage: "arrow.left.arrow.right") { move(envelope.category) }
                    }
                }
                .matchedTransitionSource(id: Route.envelope(envelope.category, offset: offset), in: namespace)
                .zIndex(model.flight?.categoryID == envelope.id ? 1 : 0)
                .id(envelope.id)
            }
        }
    }
}

/// An envelope with its name and what is left written on it.
struct EnvelopeCell: View {
    @Environment(AppModel.self) private var model
    let envelope: Envelope
    var place = 0

    var body: some View {
        LiveEnvelope(envelope: envelope, place: place)
            .overlay(alignment: .bottom) {
                VStack(spacing: 0) {
                    Text(envelope.category.name)
                        .font(Theme.Typeface.name)
                        .foregroundStyle(Theme.ink)
                        .minimumScaleFactor(0.75)
                    HStack(spacing: 4) {
                        RollingMoney(value: abs(envelope.left))
                            .fontWeight(.semibold)
                        Text(envelope.isOver ? "over" : "left")
                    }
                    .font(Theme.Typeface.callout.monospacedDigit())
                    .foregroundStyle(envelope.isOver ? Theme.over : Theme.ink)
                    .minimumScaleFactor(0.6)
                }
                .lineLimit(1)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .padding(.horizontal, Theme.Spacing.sm)
                .padding(.bottom, Theme.Spacing.sm)
            }
            .contentShape(.rect)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(envelope.category.name)
            .accessibilityValue("\(model.money(abs(envelope.left))) \(envelope.isOver ? "over" : "left") of \(model.money(envelope.filled))")
            .accessibilityAddTraits(.isButton)
    }
}
