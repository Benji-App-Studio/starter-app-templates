import SwiftUI

/// The picture that is shared: the friend on a full glass, and the day.
struct ShareCard: View {
    let critter: Critter
    let amount: String
    let date: String

    var body: some View {
        ZStack(alignment: .topLeading) {
            FloatingFriend(critter: critter, waterLine: 0.73, scale: 0.66)
            VStack(alignment: .leading, spacing: 2) {
                Text("A full glass").font(.system(size: 30, weight: .heavy).width(.expanded))
                Text("\(amount), \(date)").font(.system(size: 15, weight: .semibold))
            }
            .foregroundStyle(Theme.ink)
            .padding(22)
            Text(AppConfig.name)
                .font(.system(size: 17, weight: .heavy).width(.expanded))
                .foregroundStyle(.white)
                .padding(22)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        }
        .frame(width: 324, height: 405)
        .background(Theme.well)
    }
}
