import SwiftData
import SwiftUI

/// Debug only: two weeks of believable use, so every screen has something to show. Replaces what
/// is there. Fills the dog's name if onboarding left it empty.
enum SampleData {
    static func load(into context: ModelContext, model: AppModel) {
        DataReset.deleteAll(in: context)
        if model.answer(DogProfile.Key.name) == nil { model.setAnswer("Biscuit", for: DogProfile.Key.name) }
        if model.passportIssued == nil { model.passportIssued = day(-12) }

        let calendar = Calendar.current
        let finished = ["welcome", "essentials", "barking"]
        var offset = -11
        for id in finished {
            for lesson in Library.course(id)?.lessons ?? [] {
                context.insert(LessonRecord(lessonID: lesson.id, completedAt: day(offset), rating: 5))
                offset = min(offset + 1, 0)
            }
        }
        for (index, id) in ["name", "sit", "down", "touch"].enumerated() {
            context.insert(MasteredCommand(commandID: id, masteredAt: day(-10 + index * 2)))
        }
        for daysAgo in 0..<10 {
            let command = ["sit", "down", "stay", "come", "leaveIt"][daysAgo % 5]
            let attempts = 6 + daysAgo % 4
            context.insert(TrainingSession(commandID: command, date: day(-daysAgo, hour: 18),
                                           seconds: 300 + daysAgo * 20, successes: attempts - daysAgo % 3, attempts: attempts))
        }
        for daysAgo in stride(from: 0, to: 14, by: 1) where daysAgo % 3 != 2 {
            let morning = daysAgo % 2 == 0
            let minutes = morning ? 25 + daysAgo : 40 - daysAgo
            let meters = Double(minutes) * 72
            context.insert(Walk(name: morning ? "Morning walk" : "Evening walk",
                                startedAt: day(-daysAgo, hour: morning ? 7 : 19),
                                seconds: minutes * 60, meters: meters,
                                route: daysAgo < 4 ? route(seed: daysAgo, meters: meters) : []))
        }
        context.insert(CareEvent(title: "Visit the vet", kind: CareEventKind.vet.rawValue, date: day(3, hour: 10),
                                 repeats: EventRepeat.yearly.rawValue, notifyMinutes: 60, note: "Annual check-up"))
        context.insert(CareEvent(title: "Grooming", kind: CareEventKind.grooming.rawValue, date: day(1, hour: 16),
                                 repeats: EventRepeat.monthly.rawValue, notifyMinutes: nil))
        context.insert(CareEvent(title: "Flea and tick pill", kind: CareEventKind.medicine.rawValue, date: day(-2, hour: 9),
                                 repeats: EventRepeat.monthly.rawValue, notifyMinutes: nil))
        let moods = ["happy", "calm", "happy", "tired", "happy"]
        for daysAgo in 0..<5 {
            context.insert(HealthCheck(day: calendar.startOfDay(for: day(-daysAgo)), mood: moods[daysAgo],
                                       activity: daysAgo == 3 ? "low" : "normal", symptoms: "none", feeding: "all"))
        }
        for (index, caption) in ["My walk", "Puppy time", "Nap time"].enumerated() {
            if let photo = artPhoto([MascotPose.walk, .celebrate, .sleepy][index]) {
                context.insert(Moment(date: day(-index * 3), caption: caption, photo: photo))
            }
        }
        try? context.save()
    }

    private static func day(_ offset: Int, hour: Int = 12) -> Date {
        let calendar = Calendar.current
        let base = calendar.date(byAdding: .day, value: offset, to: .now) ?? .now
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: base) ?? base
    }

    /// A loop around a park, about `meters` long.
    private static func route(seed: Int, meters: Double) -> [Double] {
        let center = (lat: 51.5226 + Double(seed) * 0.0005, lon: -0.1545)
        let radius = meters / (2 * .pi) / 111_000
        return (0...40).flatMap { step -> [Double] in
            let angle = Double(step) / 40 * 2 * .pi
            return [center.lat + radius * sin(angle), center.lon + radius * 1.6 * cos(angle)]
        }
    }

    /// Biscuit on a warm background, standing in for a photo.
    private static func artPhoto(_ pose: MascotPose) -> Data? {
        let renderer = ImageRenderer(content: Mascot(pose: pose, size: 360).padding(40).background(Theme.caramelSoft))
        renderer.scale = 2
        return renderer.uiImage?.jpegData(compressionQuality: 0.8)
    }
}
