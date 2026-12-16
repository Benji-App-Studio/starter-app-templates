import SwiftUI

/// The card every overlay uses: a cream recipe sheet on a honey-wood cutting board, held by a
/// rolling pin across the top, wheat tucked in two corners and the sheet's bottom corner folded.
/// An optional title; the round close button sits centred under the board. Content scrolls when
/// it is taller than the screen allows.
struct CardShell<Content: View>: View {
    var title: String?
    var onClose: (() -> Void)?
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: Theme.Spacing.md) {
            board
            if let onClose {
                CloseButton(action: onClose)
            }
        }
        .padding(.horizontal, Theme.Spacing.gutter)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
    }

    private var board: some View {
        let board = RoundedRectangle(cornerRadius: Theme.Radius.card, style: .continuous)
        let sheet = RoundedRectangle(cornerRadius: Theme.Radius.sheet, style: .continuous)
        return ViewThatFits(in: .vertical) {
            inner
            ScrollView { inner }
                .scrollBounceBehavior(.basedOnSize)
        }
        .background(sheet.fill(Theme.cream))
        .overlay(sheet.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.thin))
        .overlay(alignment: .bottomLeading) { DogEar() }
        .padding(Theme.Spacing.boardRim)
        .padding(.top, Theme.Spacing.xs)
        .frame(maxWidth: Theme.Size.cardMaxWidth)
        .background(board.fill(Theme.board))
        .overlay(board.strokeBorder(Theme.ink, lineWidth: Theme.Stroke.ink))
        .background(board.fill(Theme.ink).offset(y: Theme.Edge.card))
        .overlay(alignment: .top) { pin }
        .overlay(alignment: .topLeading) {
            // The art leans up and right; mirrored it leans out of the top-left corner.
            sprig.scaleEffect(x: -1).offset(x: -Theme.Spacing.sm, y: -Theme.Spacing.sm)
        }
        .overlay(alignment: .bottomTrailing) {
            sprig.rotationEffect(.degrees(90)).offset(x: Theme.Spacing.sm, y: Theme.Spacing.xs)
        }
        .padding(.top, Theme.Spacing.md)
    }

    private var inner: some View {
        VStack(spacing: Theme.Spacing.md) {
            if let title {
                Text(title)
                    .font(Theme.Typeface.title)
                    .tracking(Theme.Typeface.tracking)
                    .foregroundStyle(Theme.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            content
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .padding(.top, Theme.Spacing.xl)
        .padding(.bottom, Theme.Spacing.xl)
        .frame(maxWidth: .infinity)
    }

    private var pin: some View {
        Image(decorative: "ui-card-pin")
            .resizable()
            .scaledToFit()
            .frame(width: Theme.Size.cardPin)
            .offset(y: -Theme.Size.cardPin * 0.08)
            .accessibilityHidden(true)
    }

    private var sprig: some View {
        Image(decorative: "ui-card-sprig")
            .resizable()
            .scaledToFit()
            .frame(height: Theme.Size.cardSprig)
            .accessibilityHidden(true)
    }
}

/// The sheet's bottom-left corner folded up: the board shows through the cut, and the flap lies
/// on the sheet with its own outline.
private struct DogEar: View {
    var body: some View {
        let size = Theme.Size.dogEar
        ZStack {
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: size, y: size))
                path.addLine(to: CGPoint(x: 0, y: size))
                path.closeSubpath()
            }
            .fill(Theme.board)
            let flap = Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: size, y: 0))
                path.addLine(to: CGPoint(x: size, y: size))
                path.closeSubpath()
            }
            flap.fill(Theme.creamDeep)
            flap.stroke(Theme.ink, style: StrokeStyle(lineWidth: Theme.Stroke.thin, lineJoin: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
