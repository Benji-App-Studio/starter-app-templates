import SwiftUI

/// The board as a slow full-screen reel: each photo drifts closer while its caption shows,
/// then fades into the next. With Reduce Motion the photos hold still and only crossfade.
struct VisionReel: View {
    let board: VisionBoard
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var index = 0

    private var slides: [(photo: VisionPhoto, section: String)] {
        board.sortedSections.flatMap { section in section.sortedPhotos.map { ($0, section.name) } }
    }

    var body: some View {
        ZStack {
            Theme.night.ignoresSafeArea()
            if slides.indices.contains(index) {
                let slide = slides[index]
                ReelPhoto(data: slide.photo.data)
                    .ignoresSafeArea()
                    .id(slide.photo.persistentModelID)
                    .transition(.opacity)
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    Spacer()
                    Text(slide.section.uppercased())
                        .font(Theme.Typeface.label)
                        .tracking(1.5)
                        .foregroundStyle(.white.opacity(0.8))
                    if !slide.photo.caption.isEmpty {
                        Text(slide.photo.caption)
                            .font(Theme.Typeface.title)
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.lg)
                .background(alignment: .bottom) {
                    LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
                        .frame(height: 260)
                        .ignoresSafeArea()
                }
                .id("caption-\(index)")
                .transition(.opacity)
            }
            VStack {
                HStack {
                    Text(board.name)
                        .font(Theme.Typeface.headline)
                        .foregroundStyle(.white)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(width: Theme.Size.tapTarget, height: Theme.Size.tapTarget)
                            .background(.black.opacity(0.3), in: .circle)
                    }
                    .accessibilityLabel("Close")
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                Spacer()
            }
        }
        .animation(Motion.slideFade, value: index)
        .preferredColorScheme(.dark)
        .statusBarHidden()
        .contentShape(.rect)
        .onTapGesture { advance() }
        .accessibilityAction(named: "Next photo") { advance() }
        .task(id: index) {
            try? await Task.sleep(for: .seconds(Motion.kenBurns))
            guard !Task.isCancelled else { return }
            advance()
        }
    }

    private func advance() {
        guard !slides.isEmpty else { return }
        index = (index + 1) % slides.count
    }
}

/// One reel photo with its own slow push-in, so every slide starts from its full frame.
private struct ReelPhoto: View {
    let data: Data
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var zoomed = false

    var body: some View {
        PhotoView(data: data, maxPixel: 1400)
            .scaleEffect(zoomed ? 1.1 : 1)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: Motion.kenBurns)) { zoomed = true }
            }
    }
}
