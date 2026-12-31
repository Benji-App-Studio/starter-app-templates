/// What a drawn piece of the body belongs to: a muscle group the app tracks, or skin and hair.
nonisolated enum BodyRegion: Equatable, Sendable {
    case muscle(MuscleGroup)
    case skin
    case hair
}
