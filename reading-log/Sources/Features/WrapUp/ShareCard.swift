import SwiftUI

/// The picture a session is shared as: read time, pages, the book and the yearly goal. It is drawn
/// with fixed colours and sizes because it is rendered to an image, not laid out on the screen.
struct ShareCard: View {
    let title: String
    let author: String
    let cover: Image?
    let seconds: Int
    let pages: Int
    let finished: Int
    let goal: Int
    let accent: Color

    private let paper = Color(light: 0xFAF5EC, dark: 0xFAF5EC)
    private let ink = Color(light: 0x2B2118, dark: 0x2B2118)
    private let muted = Color(light: 0x6F6254, dark: 0x6F6254)

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 12) {
                stat(ReadingFormat.hoursMinutes(seconds), "Read time")
                stat("\(pages)", "Pages read")
            }
            VStack(spacing: 8) {
                Text("Reading now")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(muted)
                if let cover {
                    cover
                        .resizable()
                        .scaledToFill()
                        .frame(width: 96, height: 144)
                        .clipShape(.rect(cornerRadius: 8))
                }
                Text(title.uppercased())
                    .font(.system(size: 17, weight: .bold, design: .serif))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                Text(author.uppercased())
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(muted)
                    .lineLimit(1)
            }
            HStack {
                Text(AppConfig.name)
                    .font(.system(size: 17, weight: .bold, design: .serif).italic())
                    .foregroundStyle(accent)
                Spacer()
                Text("\(finished)/\(goal)")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(ink)
                Text("Books goal")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(muted)
            }
        }
        .padding(20)
        .frame(width: 300)
        .background(paper)
        .clipShape(.rect(cornerRadius: 24))
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .serif))
                .foregroundStyle(ink)
            Text(label)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(.white, in: .rect(cornerRadius: 14))
    }
}
