import SwiftUI

/// A new print comes out of the top of the camera blank, develops over the viewfinder, and is filed
/// in the last-print button.
struct EjectedPrintView: View {
    let print: EjectedPrint
    /// Both in the camera screen's own space.
    let viewfinder: CGRect
    let button: CGRect
    let onFiled: () -> Void

    private enum Place { case inside, out, filed }

    @State private var place = Place.inside
    @State private var development = 0.0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Both sides of the paper edge together.
    private var edge: CGFloat { print.hasBorder ? 0 : 12 }

    private var size: CGSize {
        let room = CGSize(width: viewfinder.width * 0.62, height: viewfinder.height * 0.72)
        let scale = min(room.width / print.image.size.width, room.height / print.image.size.height)
        return CGSize(width: print.image.size.width * scale + edge, height: print.image.size.height * scale + edge)
    }

    var body: some View {
        Image(uiImage: print.image)
            .resizable()
            .scaledToFill()
            .modifier(Developing(progress: development))
            .frame(width: isFiling ? button.width : size.width - edge, height: isFiling ? button.height : size.height - edge)
            .clipShape(.rect(cornerRadius: isFiling ? Theme.Radius.control : 0))
            .padding(isFiling ? 0 : edge / 2)
            .background(Theme.Darkroom.paper, in: .rect(cornerRadius: isFiling ? Theme.Radius.control : 0))
            .rotationEffect(.degrees(place == .out && !reduceMotion ? -2 : 0))
            .opacity(reduceMotion && place != .out ? 0 : 1)
            .position(position)
            .mask {
                // Until it is filed, the print shows only inside the viewfinder: it comes out of the camera.
                Rectangle()
                    .frame(width: viewfinder.width * (place == .filed ? 5 : 1),
                           height: viewfinder.height * (place == .filed ? 5 : 1))
                    .position(x: viewfinder.midX, y: viewfinder.midY)
                    .animation(nil, value: place)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
            .task { await run() }
    }

    private var isFiling: Bool { place == .filed && !reduceMotion }

    private var position: CGPoint {
        if reduceMotion { return CGPoint(x: viewfinder.midX, y: viewfinder.midY) }
        switch place {
        case .inside: return CGPoint(x: viewfinder.midX, y: viewfinder.minY - size.height / 2)
        case .out: return CGPoint(x: viewfinder.midX, y: viewfinder.midY)
        case .filed: return CGPoint(x: button.midX, y: button.midY)
        }
    }

    private func run() async {
        withAnimation(Motion.reduced(Motion.eject, reduceMotion: reduceMotion)) { place = .out }
        withAnimation(Motion.reduced(Motion.develop.delay(0.25), reduceMotion: reduceMotion)) { development = 1 }
        try? await Task.sleep(for: Motion.ejectTime)
        withAnimation(Motion.reduced(Motion.file, reduceMotion: reduceMotion)) { place = .filed }
        try? await Task.sleep(for: Motion.fileTime)
        if !Task.isCancelled { onFiled() }
    }
}
