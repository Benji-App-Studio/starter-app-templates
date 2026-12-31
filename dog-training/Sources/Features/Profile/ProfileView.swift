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
    @State private var notice: Notice?

    var body: some View {
        @Bindable var model = model
        NavigationStack {
            ScrollView {
                VStack(spacing: Theme.Spacing.lg) {
                    header
                    PillSegments(options: ProfileSegment.allCases, selection: $segment) { $0.title }
                    ZStack(alignment: .top) {
                        switch segment {
                        case .info:
                            ProfileInfo(onEdit: { editing = true })
                                .transition(.asymmetric(insertion: AnyTransition(TimeSlide(forward: false)), removal: AnyTransition(TimeSlide(forward: true))))
                        case .moments:
                            MomentsGrid()
                                .transition(.asymmetric(insertion: AnyTransition(TimeSlide(forward: true)), removal: AnyTransition(TimeSlide(forward: false))))
                        }
                    }
                    .animation(Motion.reduced(Motion.tab, reduceMotion: reduceMotion), value: segment)
                }
                .padding(.horizontal, Theme.Spacing.gutter)
                .padding(.bottom, Theme.Spacing.section)
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
            .clearBarOverScene()
            .background(Theme.background)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close", systemImage: "xmark") { dismiss() }
                        .tint(Theme.ink)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape").foregroundStyle(Theme.ink)
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .navigationDestination(isPresented: $model.showsPassport) {
                PassportView(issued: model.passportIssued ?? .now)
            }
            .appDestinations()
        }
        .tint(Theme.accent)
        .sheet(isPresented: $editing) { EditDogView() }
        .paywallSheet(isOnTop: true)
        .noticeAlert($notice)
        .onChange(of: photo) { _, item in
            guard let item else { return }
            Task {
                if let data = await PhotoData.load(item, maxSide: 600) { model.setAvatar(data) } else { notice = PhotoData.failed }
                photo = nil
            }
        }
    }

    private var header: some View {
        VStack(spacing: Theme.Spacing.xs) {
            ScenePanorama(scenes: [.park], place: 0.72)
                .frame(height: Theme.Size.scene)
                .clipShape(UnevenRoundedRectangle(bottomLeadingRadius: Theme.Radius.sheet, bottomTrailingRadius: Theme.Radius.sheet))
                .padding(.horizontal, -Theme.Spacing.gutter)
                .padding(.bottom, -Theme.Size.bigAvatar / 2 - Theme.Spacing.xs)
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
    }
}
