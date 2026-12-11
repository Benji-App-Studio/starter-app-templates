import SwiftUI

/// The collage tab: pick a template to start.
struct CollageView: View {
    @Environment(StudioModel.self) private var studio
    @State private var samples: [Int: UIImage] = [:]

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: Theme.Spacing.md)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                    Text("Pick a template, drop in your photos, give it one film and a line of text.")
                        .font(Theme.Typeface.callout)
                        .foregroundStyle(Theme.secondary)
                    LazyVGrid(columns: columns, spacing: Theme.Spacing.lg) {
                        ForEach(CollageLayout.allCases) { layout in
                            Button { studio.collage = layout } label: {
                                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                                    GeometryReader { proxy in
                                        CollageCanvas(layout: layout, images: samples, paper: .cream,
                                                      caption: layout.title, size: proxy.size)
                                    }
                                    .aspectRatio(CollageLayout.aspect, contentMode: .fit)
                                    .clipShape(.rect(cornerRadius: Theme.Radius.print))
                                    .shadow(color: .black.opacity(0.08), radius: 6, y: 2)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(layout.title)
                                            .font(Theme.Typeface.headline)
                                            .foregroundStyle(Theme.ink)
                                        Text(layout.line)
                                            .font(Theme.Typeface.caption)
                                            .foregroundStyle(Theme.secondary)
                                            .lineLimit(2, reservesSpace: true)
                                    }
                                }
                                .contentShape(.rect)
                            }
                            .buttonStyle(PressStyle())
                            .accessibilityElement(children: .combine)
                            .accessibilityLabel("\(layout.title), \(layout.line)")
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.vertical, Theme.Spacing.md)
            }
            .background(Theme.background)
            .navigationTitle("Collage")
            .task { samples = await Self.loadSamples() }
        }
    }

    private static func loadSamples() async -> [Int: UIImage] {
        var result: [Int: UIImage] = [:]
        for (index, name) in ["sample-seaside", "sample-dog", "sample-flowers", "sample-tram"].enumerated() {
            guard let data = SampleLibrary.data(name) else { continue }
            result[index] = await UIImage(data: data)?.byPreparingThumbnail(ofSize: CGSize(width: 300, height: 400))
        }
        return result
    }
}
