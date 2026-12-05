import Foundation
import SwiftData

/// Two weeks of believable days for a sample baby and a few parent entries, for screenshots and QA.
/// Debug builds only reach it from Account. Uses a fixed seed so every load looks the same.
enum SampleData {
    static func load(into context: ModelContext, model: AppModel) {
        var random = SeededRandom(seed: 7)
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let baby = Baby(name: "Mia", birthDate: calendar.date(byAdding: .day, value: -96, to: today) ?? today,
                        isBorn: true, sex: .girl, isFirst: true)
        context.insert(baby)
        let id = baby.id

        for dayOffset in (0...13).reversed() {
            guard let day = calendar.date(byAdding: .day, value: -dayOffset, to: today) else { continue }
            func at(_ minutes: Int) -> Date { day.addingTimeInterval(Double(minutes) * 60) }
            let isToday = dayOffset == 0
            let nowMinutes = calendar.dateComponents([.hour, .minute], from: .now).hour.map { $0 * 60 } ?? 0
            func fits(_ minutes: Int) -> Bool { !isToday || minutes + 30 < nowMinutes }

            // Feeds roughly every three hours, alternating breast and bottle.
            var minute = 30 + random.next(in: 0...40)
            var side = Side.left
            while minute < 1410 {
                if fits(minute) {
                    if minute % 2 == 0 || minute > 1200 {
                        let entry = LogEntry(kind: .breastfeed, profileID: id, start: at(minute))
                        entry.leftSeconds = (8 + random.next(in: 0...8)) * 60
                        entry.rightSeconds = (6 + random.next(in: 0...8)) * 60
                        entry.lastSide = side
                        entry.end = entry.start.addingTimeInterval(Double(entry.leftSeconds + entry.rightSeconds))
                        side = side == .left ? .right : .left
                        context.insert(entry)
                    } else {
                        let entry = LogEntry(kind: .bottle, profileID: id, start: at(minute))
                        entry.amountML = Double(90 + random.next(in: 0...6) * 10)
                        entry.subtype = random.next(in: 0...3) == 0 ? MilkKind.formula.rawValue : MilkKind.breastMilk.rawValue
                        context.insert(entry)
                    }
                }
                minute += 150 + random.next(in: 0...60)
            }

            // Diapers through the day.
            for slot in stride(from: 120, to: 1380, by: 210) {
                let when = slot + random.next(in: 0...50)
                guard fits(when) else { continue }
                let entry = LogEntry(kind: .diaper, profileID: id, start: at(when))
                let roll = random.next(in: 0...9)
                entry.tags = roll < 5 ? [DiaperKind.wet.rawValue] : roll < 8 ? [DiaperKind.wet.rawValue, DiaperKind.dirty.rawValue] : [DiaperKind.dirty.rawValue]
                context.insert(entry)
            }

            // Night sleep from the evening before, then three naps.
            if let previous = calendar.date(byAdding: .day, value: -1, to: day) {
                let night = LogEntry(kind: .sleep, profileID: id,
                                     start: previous.addingTimeInterval(Double(1170 + random.next(in: 0...40)) * 60))
                night.end = at(380 + random.next(in: 0...50))
                if !isToday || night.end ?? .now < .now { context.insert(night) }
            }
            for napStart in [560, 780, 1000] {
                let when = napStart + random.next(in: 0...40)
                guard fits(when + 60) else { continue }
                let nap = LogEntry(kind: .sleep, profileID: id, start: at(when))
                nap.end = at(when + 35 + random.next(in: 0...55))
                context.insert(nap)
            }

            if dayOffset % 2 == 0, fits(1110) {
                let bath = LogEntry(kind: .routine, profileID: id, start: at(1110))
                bath.subtype = BabyRoutine.bath.rawValue
                context.insert(bath)
            }
            if dayOffset % 3 == 1 {
                let tummy = LogEntry(kind: .routine, profileID: id, start: at(640))
                tummy.subtype = BabyRoutine.tummyTime.rawValue
                tummy.end = at(655)
                context.insert(tummy)
            }

            // The parent's own day.
            if fits(600) {
                let water = LogEntry(kind: .hydration, profileID: Profile.parentID, start: at(600))
                water.amountML = Double(1200 + random.next(in: 0...8) * 100)
                context.insert(water)
                let mood = LogEntry(kind: .mood, profileID: Profile.parentID, start: at(600))
                mood.subtype = [Mood.happy, .okay, .okay, .indifferent, .weepy][random.next(in: 0...4)].rawValue
                context.insert(mood)
            }
        }

        // Growth every couple of weeks since birth.
        for (week, weight, height, head) in [(0, 3.4, 50.0, 34.5), (2, 3.9, 52.5, 36.0), (6, 4.9, 56.0, 38.0), (10, 5.8, 59.5, 39.6), (13, 6.3, 61.0, 40.4)] {
            guard let date = calendar.date(byAdding: .day, value: week * 7, to: baby.birthDate), date <= .now else { continue }
            let growth = LogEntry(kind: .growth, profileID: id, start: date)
            growth.weightKg = weight
            growth.heightCm = height
            growth.headCm = head
            context.insert(growth)
        }

        let smile = LogEntry(kind: .first, profileID: id, start: calendar.date(byAdding: .day, value: -40, to: today) ?? today)
        smile.title = "First real smile"
        smile.notes = "At Grandma's voice on the phone."
        context.insert(smile)

        for milestoneID in ["m2-1", "m2-2", "m2-5"] {
            let milestone = LogEntry(kind: .milestone, profileID: id, start: calendar.date(byAdding: .day, value: -20, to: today) ?? today)
            milestone.subtype = milestoneID
            context.insert(milestone)
        }

        let vaccine = LogEntry(kind: .vaccine, profileID: id, start: calendar.date(byAdding: .day, value: -35, to: today) ?? today)
        vaccine.tags = ["DTaP", "Hib", "IPV", "PCV", "RV"]
        context.insert(vaccine)

        try? context.save()
        model.selectedProfile = id
        model.tracksPostpartum = true
        model.onboardingDone = true
    }
}
