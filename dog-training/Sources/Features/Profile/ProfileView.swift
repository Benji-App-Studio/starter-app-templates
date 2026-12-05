import PhotosUI
import SwiftData
import SwiftUI

/// The dog's profile, opened from the avatar on any tab: the photo, name and breed, then Profile
/// info (passport, numbers, details) or Moments (a photo album). The gear opens Settings.
struct ProfileView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var segment: ProfileSegment = .info
    @State private var photo: PhotosPickerItem?
    @State private var editing = false
    @State private var picksPhoto = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    header
                    Picker("Section", selection: $segment) {
                        ForEach(ProfileSegment.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Group {
                        switch segment {
                        case .info: ProfileInfo(onEdit: { editing = true })
                        case .moments: MomentsGrid()
                        }
                    }
                    .transition(.opacity)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
                .animation(Motion.animation(Motion.quick, reduceMotion: reduceMotion), value: segment)
            }
            .scrollIndicators(.hidden)
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .appDestinations()
        }
        .tint(Theme.accent)
        .sheet(isPresented: $editing) { EditDogView() }
        .sensoryFeedback(.selection, trigger: segment)
        .onChange(of: photo) { _, item in
            guard let item else { return }
            Task {
                if let data = await PhotoData.load(item, maxSide: 600) { model.setAvatar(data) }
                photo = nil
            }
        }
    }

    private var header: some View {
        VStack(spacing: Theme.Spacing.xs) {
            Button { picksPhoto = true } label: {
                DogAvatar(size: Theme.Size.bigAvatar)
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "camera.fill")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(Theme.onAccent)
                            .frame(width: 32, height: 32)
                            .background(Theme.accent, in: .circle)
                            .overlay(Circle().stroke(Theme.background, lineWidth: 3))
                    }
            }
            .buttonStyle(PressStyle())
            .photosPicker(isPresented: $picksPhoto, selection: $photo, matching: .images)
            .accessibilityLabel("Change \(model.dog.name)'s photo")
            Text(model.dog.name)
                .font(Theme.Typeface.title)
                .foregroundStyle(Theme.ink)
            Text([model.dog.breed, model.dog.ageText].filter { !$0.isEmpty }.joined(separator: " · "))
                .font(Theme.Typeface.callout)
                .foregroundStyle(Theme.muted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Theme.Spacing.xs)
    }
}
