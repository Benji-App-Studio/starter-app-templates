import SwiftData
import SwiftUI
import UIKit

/// Development only: about three weeks of classes with a day off here and there, the first six days
/// of a program, two favorites, a class scheduled for tomorrow, two progress photos and a milestone.
enum SampleData {
    static func load(into context: ModelContext, model: AppModel) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let program = model.activeProgram ?? Catalog.program("full-body-health")
        if let program { model.activeProgramID = program.id }

        // Program days 1 to 6 over the last six days, including today.
        var programDays: [Int: Date] = [:]
        for day in 1...6 {
            programDays[day] = calendar.date(byAdding: .day, value: day - 6, to: today)
        }
        for (day, date) in programDays {
            guard let program, let item = program.days.first(where: { $0.number == day })?.stretchClass else { continue }
            insert(item, on: date, hour: 8, context: context, model: model, programID: program.id, day: day)
        }

        // Loose classes before that, skipping some days.
        let extras = Catalog.classes.filter(\.isFree)
        for offset in stride(from: 22, through: 7, by: -1) where offset % 4 != 0 {
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            insert(extras[offset % extras.count], on: date, hour: 18 + offset % 3, context: context, model: model)
        }

        let favorites = Set(((try? context.fetch(FetchDescriptor<FavoriteClass>())) ?? []).map(\.classID))
        for id in ["hip-opener-basics", "bedtime"] where Catalog.stretchClass(id) != nil && !favorites.contains(id) {
            context.insert(FavoriteClass(classID: id))
        }
        if let tomorrow = calendar.date(byAdding: .day, value: 1, to: today),
           let when = calendar.date(bySettingHour: 7, minute: 30, second: 0, of: tomorrow) {
            context.insert(ScheduledClass(classID: "morning-wake-up", date: when, remind: false))
        }
        for (offset, art) in [(20, "noa-standing-fold"), (2, "noa-forward-fold")] {
            if let date = calendar.date(byAdding: .day, value: -offset, to: today), let data = photo(of: art) {
                context.insert(ProgressPhoto(imageData: data, takenAt: date))
            }
        }
        if let date = calendar.date(byAdding: .day, value: -3, to: today) {
            context.insert(ReportedAchievement(kind: .touchToes, date: date, photoData: nil))
        }
        try? context.save()
    }

    private static func insert(_ item: StretchClass, on date: Date, hour: Int, context: ModelContext, model: AppModel,
                               programID: String? = nil, day: Int? = nil) {
        let start = Calendar.current.date(bySettingHour: hour, minute: 10, second: 0, of: date) ?? date
        let seconds = item.seconds(for: model.level)
        context.insert(ClassSession(
            classID: item.id,
            title: item.title,
            startedAt: start,
            endedAt: start.addingTimeInterval(TimeInterval(seconds)),
            seconds: seconds,
            points: ClassSession.minutes(for: seconds),
            calories: model.calories(seconds: seconds),
            programID: programID,
            programDay: day
        ))
    }

    /// A stand-in progress photo: Noa's drawing on a warm backdrop, since the simulator has no camera.
    private static func photo(of art: String) -> Data? {
        guard let image = UIImage(named: art) else { return nil }
        let size = CGSize(width: 600, height: 780)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        let result = renderer.image { context in
            UIColor(red: 0.93, green: 0.89, blue: 0.86, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            image.draw(in: CGRect(x: 30, y: 120, width: 540, height: 540))
        }
        return result.jpegData(compressionQuality: 0.85)
    }
}
