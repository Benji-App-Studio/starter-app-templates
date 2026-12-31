import SwiftUI

/// The picture shared from the streak screen. Rendered on the device with ImageRenderer.
struct StreakShareCard: View {
    let days: Int

    var body: some View {
        VStack(spacing: 0) {
            Image("art-flame")
                .resizable()
                .scaledToFit()
                .frame(width: 170, height: 170)
            Text("\(days)")
                .font(.system(size: 170, weight: .black).width(.condensed))
                .frame(height: 160)
            Text("day streak")
                .font(.system(size: 44, weight: .heavy).width(.condensed))
            Text("Learning with \(AppConfig.name)")
                .font(.system(size: 20, weight: .semibold))
                .opacity(0.8)
                .padding(.top, 24)
        }
        .foregroundStyle(.white)
        .frame(width: 540, height: 540)
        .background(Theme.streak)
        .environment(\.colorScheme, .light)
    }
}
