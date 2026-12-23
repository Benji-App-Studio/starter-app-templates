import SwiftUI

/// A drawing tool drawn in vector shapes, standing upright in the tray. The band near the tip
/// shows the current colour.
struct ToolGlyph: View {
    let tool: DrawingTool
    let color: Color

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            ZStack(alignment: .top) {
                tip(width: width, height: height)
                body(width: width, height: height)
                    .offset(y: height * 0.26)
            }
            .frame(width: width, height: height, alignment: .top)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func body(width: CGFloat, height: CGFloat) -> some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(tool.usesColor ? color : Color(hex: 0xD9D4CA))
                .frame(height: height * 0.1)
            Rectangle()
                .fill(bodyColor)
                .frame(height: height * 0.64)
        }
        .frame(width: width * bodyWidth)
        .overlay { roundness }
        .clipShape(.rect(cornerRadii: RectangleCornerRadii(topLeading: 2, bottomLeading: 0, bottomTrailing: 0, topTrailing: 2)))
    }

    @ViewBuilder
    private func tip(width: CGFloat, height: CGFloat) -> some View {
        switch tool {
        case .pencil, .crayon:
            Triangle()
                .fill(Color(hex: tool == .pencil ? 0xE9C9A0 : 0xD9D4CA))
                .overlay(alignment: .top) {
                    Triangle().fill(tool == .pencil ? Color(hex: 0x3B3A38) : color)
                        .frame(width: width * bodyWidth * 0.36, height: height * 0.1)
                }
                .frame(width: width * bodyWidth, height: height * 0.27)
        case .pen:
            NibShape()
                .fill(Color(hex: 0xC9A65A))
                .frame(width: width * bodyWidth * 0.8, height: height * 0.27)
        case .marker:
            WedgeShape()
                .fill(color)
                .frame(width: width * bodyWidth * 0.8, height: height * 0.27)
        case .felt:
            Capsule()
                .fill(color)
                .frame(width: width * 0.16, height: height * 0.3)
        case .watercolor:
            BrushTipShape()
                .fill(color)
                .frame(width: width * bodyWidth * 0.62, height: height * 0.3)
        case .eraser:
            RoundedRectangle(cornerRadius: 4)
                .fill(Color(hex: 0xF0A3A3))
                .frame(width: width * bodyWidth, height: height * 0.3)
        case .cut:
            Image(systemName: "scissors")
                .font(.system(size: width * 0.42, weight: .semibold))
                .foregroundStyle(Color(hex: 0xF4F1EA))
                .frame(width: width, height: height * 0.28)
        }
    }

    /// Light on the left, shade on the right, so the barrel reads as round.
    private var roundness: some View {
        LinearGradient(
            stops: [
                .init(color: .white.opacity(0.22), location: 0),
                .init(color: .white.opacity(0.06), location: 0.35),
                .init(color: .clear, location: 0.55),
                .init(color: .black.opacity(0.28), location: 1),
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }

    private var bodyWidth: CGFloat {
        switch tool {
        case .marker, .eraser: 0.72
        case .felt: 0.5
        case .watercolor: 0.4
        default: 0.56
        }
    }

    private var bodyColor: Color {
        switch tool {
        case .pencil: Color(hex: 0xE8A030)
        case .pen: Color(hex: 0x23262B)
        case .marker: Color(hex: 0xEDE8DD)
        case .felt: Color(hex: 0x5E5A52)
        case .watercolor: Color(hex: 0xB98B5A)
        case .crayon: color.opacity(0.85)
        case .eraser: Color(hex: 0x2F6FA8)
        case .cut: Color(hex: 0x8A857B)
        }
    }
}

private nonisolated struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private nonisolated struct NibShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        }
    }
}

private nonisolated struct WedgeShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX + rect.width * 0.2, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + rect.height * 0.3))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

private nonisolated struct BrushTipShape: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY), control: CGPoint(x: rect.maxX + rect.width * 0.2, y: rect.height * 0.55))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX - rect.width * 0.2, y: rect.height * 0.55))
        }
    }
}
