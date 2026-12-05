import SwiftUI

/// The picture shared from the streak screen. Rendered on the device with ImageRenderer.
struct StreakShareCard: View {
    let days: Int

    var body: some View {
        VStack(spacing: 16) {
            Image("art-flame")
                .resizable()
                .scaledToFit()
                .frame(width: 140, height: 140)
            Text("\(days) day streak")
                .font(.system(size: 40, weight: .heavy, design: .rounded))
                .foregroundStyle(Color(red: 0.09, green: 0.09, blue: 0.12))
            Text("Learning with \(AppConfig.name)")
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundStyle(Color(red: 0.42, green: 0.3, blue: 0.95))
        }
        .padding(48)
        .frame(width: 540, height: 540)
        .background(Color(red: 1, green: 0.96, blue: 0.93))
    }
}
