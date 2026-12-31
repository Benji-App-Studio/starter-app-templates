import SwiftUI

/// The bar between two frames of film, with the maker's words printed along the edge. Seen only
/// while a page is wound on.
struct FilmGap: View {
    var body: some View {
        Theme.Darkroom.filmBase
            .overlay {
                Text("\(AppConfig.name.uppercased())   SAFETY FILM   ▸ 400")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Theme.Darkroom.filmPrint)
                    .fixedSize()
                    .rotationEffect(.degrees(-90))
            }
            .accessibilityHidden(true)
    }
}
