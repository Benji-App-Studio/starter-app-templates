import SwiftUI

/// The camera screen inside a phone, drawn at a fixed size: what the trial opens up.
struct PhoneMock: View {
    var body: some View {
        ZStack {
            ScenePhoto(name: "scene-rooftop", recipe: EditRecipe(presetID: "honey200"), maxPixel: 900)
            VStack {
                HStack {
                    Image(systemName: "bolt.fill")
                        .foregroundStyle(Theme.Darkroom.accent)
                    Spacer()
                    Text("24 left")
                        .monospacedDigit()
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.Darkroom.paper)
                .padding(.top, 34)
                Spacer()
                Text("Honey 200")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.Darkroom.paper)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(.black.opacity(0.45), in: .capsule)
                ZStack {
                    Circle().strokeBorder(Theme.Darkroom.paper, lineWidth: 3)
                    Circle().fill(Theme.Darkroom.paper).padding(6)
                }
                .frame(width: 54, height: 54)
                .padding(.top, 10)
                .padding(.bottom, 22)
            }
            .padding(.horizontal, 18)
        }
        .frame(width: 210, height: 430)
        .clipShape(.rect(cornerRadius: 34))
        .padding(7)
        .background(Theme.Darkroom.paperInk, in: .rect(cornerRadius: 41))
        .overlay(alignment: .top) {
            Capsule().fill(.black).frame(width: 66, height: 20).padding(.top, 16)
        }
        .shadow(color: .black.opacity(0.2), radius: 18, y: 10)
        .dynamicTypeSize(.large)
        .accessibilityHidden(true)
    }
}
