import SwiftUI

/// The picture a book's numbers are shared as. Fixed colours and sizes: it is rendered to an image.
struct InfographicCard: View {
    let title: String
    let author: String
    let cover: Image?
    let isFinished: Bool
    let rating: Double
    let dates: String
    let stats: [(value: String, label: String)]
    let accent: Color

    private let paper = Color(light: 0xFAF5EC, dark: 0xFAF5EC)
    private let ink = Color(light: 0x2B2118, dark: 0x2B2118)
    private let muted = Color(light: 0x6F6254, dark: 0x6F6254)
    private let gold = Color(light: 0xD99A0B, dark: 0xD99A0B)

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .top, spacing: 14) {
                if let cover {
                    cover
                        .resizable()
                        .scaledToFill()
                        .frame(width: 84, height: 126)
                        .clipShape(.rect(cornerRadius: 8))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(isFinished ? "I've read" : "I'm reading")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(muted)
                    Text(title)
                        .font(.system(size: 19, weight: .bold, design: .serif))
                        .foregroundStyle(ink)
                        .lineLimit(3)
                    Text("by \(author)")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(muted)
                        .lineLimit(1)
                    if rating > 0 {
                        HStack(spacing: 2) {
                            ForEach(1...5, id: \.self) { index in
                                Image(systemName: rating >= Double(index) ? "star.fill"
                                      : rating >= Double(index) - 0.5 ? "star.leadinghalf.filled" : "star")
                                    .font(.system(size: 12))
                                    .foregroundStyle(gold)
                            }
                        }
                    }
                    Text(dates)
                        .font(.system(size: 11, weight: .medium, design: .rounded))
                        .foregroundStyle(muted)
                }
                Spacer(minLength: 0)
            }
            VStack(spacing: 8) {
                ForEach(stats, id: \.label) { stat in
                    HStack {
                        Text(stat.label)
                            .font(.system(size: 13, weight: .medium, design: .rounded))
                            .foregroundStyle(muted)
                        Spacer()
                        Text(stat.value)
                            .font(.system(size: 17, weight: .bold, design: .serif))
                            .foregroundStyle(ink)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(.white, in: .rect(cornerRadius: 12))
                }
            }
            HStack(spacing: 4) {
                Text("Track your books with")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(muted)
                Text(AppConfig.name)
                    .font(.system(size: 15, weight: .bold, design: .serif).italic())
                    .foregroundStyle(accent)
            }
        }
        .padding(20)
        .frame(width: 320)
        .background(paper)
        .clipShape(.rect(cornerRadius: 24))
    }
}
