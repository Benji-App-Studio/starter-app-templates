import Foundation

/// Every course bundled with the app, written for six-string guitar in standard tuning. Lesson ids
/// stay fixed ("c2-l3") so saved stars survive edits to the words.
enum CourseLibrary {
    static let all: [Course] = [basics, firstChords, changes, strumming, barre, firstSong]

    static func course(id: Int) -> Course? {
        all.first { $0.id == id }
    }

    static func lesson(id: String) -> Lesson? {
        all.lazy.flatMap(\.lessons).first { $0.id == id }
    }

    static func course(containing lessonID: String) -> Course? {
        all.first { $0.lessons.contains { $0.id == lessonID } }
    }

    // MARK: Courses

    static let basics = Course(id: 1, title: "Start with basics", subtitle: "Learn the essentials and play your first riff", cover: "Course1", chapters: [
        Chapter(number: 1, title: "Open strings", lessons: [
            lesson(1, 1, "Learn to play open strings", [
                read("Meet your strings", "Strings are numbered from the thinnest, 1, to the thickest, 6. Tab draws them as six lines with string 1 on top."),
                note(6, 0, "Play string 6", "Pluck the thickest string without pressing a fret. The 0 on the line means open."),
                note(5, 0, "Play string 5", "One string down toward the floor. Pluck it open and let it ring."),
                note(4, 0, "Play string 4", "Keep your picking hand loose; the wrist does the work."),
                note(3, 0, "Play string 3", "Halfway there. Pluck the G string open."),
                note(2, 0, "Play string 2", "The B string is thinner, so pluck a little softer."),
                note(1, 0, "Play string 1", "The thinnest string, high E. Same note as string 6, two octaves up."),
            ]),
            lesson(1, 2, "Play open strings in rhythm", [
                read("Count to four", "Say 1, 2, 3, 4 at an even speed and pluck once on every number. Slow and steady beats fast and messy."),
                note(6, 0, "Beat 1 on string 6", "Pluck on \"one\" and keep counting."),
                note(5, 0, "Beat 2 on string 5", "Move without stopping the count."),
                note(4, 0, "Beat 3 on string 4", "Your pick travels toward the floor each time."),
                note(3, 0, "Beat 4 on string 3", "One bar done. Loop it four times on your own."),
                read("Use the metronome", "Tools has a metronome. Set it to 60 BPM and play one string per click."),
            ]),
            lesson(1, 3, "Jumping between strings", [
                read("Skip a string", "Now the pick jumps over a string. Look at the target string before you move."),
                note(6, 0, "Start on string 6", "Low and open."),
                note(4, 0, "Jump to string 4", "Skip string 5 without touching it."),
                note(6, 0, "Back to string 6", "Same jump, the other way."),
                note(3, 0, "Jump to string 3", "A bigger jump. Move from the elbow."),
                note(1, 0, "Finish on string 1", "All the way down to high E."),
            ]),
            lesson(1, 4, "Jumping between strings in rhythm", [
                read("Keep the count", "Same jumps, but now each one lands on a beat. Count out loud."),
                note(5, 0, "Beat 1 on string 5", "Open A."),
                note(3, 0, "Beat 2 on string 3", "Skip string 4."),
                note(5, 0, "Beat 3 on string 5", "Back up."),
                note(2, 0, "Beat 4 on string 2", "Skip two strings this time."),
                note(1, 0, "Land on string 1", "Ring it out to end the bar."),
            ]),
        ]),
        Chapter(number: 2, title: "Play a note on a fret", lessons: [
            lesson(1, 5, "Your first fretted note", [
                read("Press just behind the fret", "Use the tip of your finger, close to the metal fret wire, not on top of it. Press only as hard as you need for a clean note."),
                note(1, 3, "Fret 3 on string 1", "Third finger on fret 3 of the thinnest string. That's a G."),
                note(2, 1, "Fret 1 on string 2", "First finger on fret 1 of the B string. That's a C."),
                note(2, 3, "Fret 3 on string 2", "Third finger on fret 3. That's a D."),
                note(3, 2, "Fret 2 on string 3", "Second finger on fret 2 of the G string. That's an A."),
            ]),
            lesson(1, 6, "Walk up the B and E strings", [
                read("One finger per fret", "Fret 1 gets finger 1, fret 3 gets finger 3. Keep your thumb behind the neck."),
                note(2, 0, "B, open", "Start open."),
                note(2, 1, "C, fret 1", "First finger."),
                note(2, 3, "D, fret 3", "Third finger."),
                note(1, 0, "E, open", "Change string, open."),
                note(1, 1, "F, fret 1", "First finger again."),
                note(1, 3, "G, fret 3", "Top of the walk. Now try it back down."),
            ]),
        ]),
        Chapter(number: 3, title: "Play a rock riff", lessons: [
            lesson(1, 7, "The riff, part 1", [
                read("Low and heavy", "Rock riffs live on the low strings. Every note of this one is on string 6."),
                note(6, 0, "E, open", "Hit it with a down pick."),
                note(6, 3, "G, fret 3", "Third finger."),
                note(6, 5, "A, fret 5", "Little finger, or slide the third finger up."),
                note(6, 0, "E, open", "Back home. Loop the four notes."),
            ]),
            lesson(1, 8, "The riff, part 2", [
                read("Same shape, one string over", "Part 2 copies part 1 on string 5. Your hand keeps the same shape."),
                note(5, 0, "A, open", "Down pick."),
                note(5, 3, "C, fret 3", "Third finger."),
                note(5, 5, "D, fret 5", "Little finger."),
                note(5, 0, "A, open", "Home again."),
                read("Put it together", "Play part 1 twice, then part 2 twice, at 80 BPM. That's your first riff."),
            ]),
        ]),
    ])

    static let firstChords = Course(id: 2, title: "Play your first guitar chords", subtitle: "Learn the chords Em, A, E and Am", cover: "Course2", chapters: [
        Chapter(number: 1, title: "E minor", lessons: [
            lesson(2, 1, "Meet E minor", [
                read("Two fingers, six strings", "Em is the easiest full chord on guitar: two fingers on fret 2 and every string rings."),
                chord("Em", "Play the Em chord", "Second finger on string 5, third finger on string 4, both at fret 2. Strum all six strings."),
                read("Check each string", "Pluck the strings one by one. If one buzzes, press closer to the fret."),
                chord("Em", "Strum Em again", "One slow strum from string 6 to string 1."),
            ]),
            lesson(2, 2, "Strum Em in time", [
                read("Four down strums", "Strum down on each beat: 1, 2, 3, 4. Keep your hand moving even between strums."),
                chord("Em", "Beat 1", "Down."),
                chord("Em", "Beat 2", "Down."),
                chord("Em", "Beat 3", "Down."),
                chord("Em", "Beat 4", "Down, and let it ring."),
            ]),
        ]),
        Chapter(number: 2, title: "A major", lessons: [
            lesson(2, 3, "Meet A", [
                read("Three fingers in a row", "A puts three fingers side by side on fret 2. Skip string 6."),
                chord("A", "Play the A chord", "Fingers 1, 2 and 3 on strings 4, 3 and 2 at fret 2. Strum from string 5."),
                chord("A", "Strum A again", "If string 1 is muted, arch your fingers a little more."),
            ]),
            lesson(2, 4, "Switch Em to A", [
                read("Move as one", "Lift all fingers together and place them together. Speed comes later."),
                chord("Em", "Em", "Strum once."),
                chord("A", "A", "Switch and strum."),
                chord("Em", "Em", "Back again."),
                chord("A", "A", "One more change."),
            ]),
        ]),
        Chapter(number: 3, title: "E major", lessons: [
            lesson(2, 5, "Meet E", [
                read("Em plus one finger", "E is Em with your first finger added on string 3, fret 1."),
                chord("E", "Play the E chord", "Fingers 2 and 3 on fret 2, finger 1 on string 3 at fret 1. Strum all six."),
                chord("Em", "Back to Em", "Lift only finger 1 and hear the chord turn minor."),
                chord("E", "And E again", "Put finger 1 back."),
            ]),
            lesson(2, 6, "Switch E to A", [
                read("A classic change", "E to A is in countless rock and blues songs."),
                chord("E", "E", "Strum once."),
                chord("A", "A", "Switch and strum."),
                chord("E", "E", "Back."),
                chord("A", "A", "Again, a little faster."),
            ]),
        ]),
        Chapter(number: 4, title: "A minor", lessons: [
            lesson(2, 7, "Meet A minor", [
                read("The E shape, one string over", "Am uses the same finger shape as E, moved over by one string."),
                chord("Am", "Play the Am chord", "Finger 1 on string 2 at fret 1, fingers 2 and 3 on strings 4 and 3 at fret 2. Strum from string 5."),
                chord("Am", "Strum Am again", "Let it ring and listen for each string."),
            ]),
            lesson(2, 8, "Your first progression", [
                read("Four chords, one loop", "Play each chord for one strum and keep the loop going."),
                chord("Em", "Em", "Start here."),
                chord("Am", "Am", "Same shape, one string over."),
                chord("E", "E", "Back to the low strings."),
                chord("A", "A", "Finish on A and loop."),
            ]),
        ]),
    ])

    static let changes = Course(id: 3, title: "Change chords smoothly", subtitle: "Add G, C and D and switch in time", cover: "Course3", chapters: [
        Chapter(number: 1, title: "G and D", lessons: [
            lesson(3, 1, "Meet G", [
                read("A wide stretch", "G spans from string 6 to string 1. Keep your wrist low behind the neck."),
                chord("G", "Play the G chord", "Finger 2 on string 6 fret 3, finger 1 on string 5 fret 2, finger 3 on string 1 fret 3."),
                chord("G", "Strum G again", "All six strings ring."),
            ]),
            lesson(3, 2, "Meet D", [
                read("A small triangle", "D sits on the top four strings. Start your strum on string 4."),
                chord("D", "Play the D chord", "Finger 1 on string 3 fret 2, finger 3 on string 2 fret 3, finger 2 on string 1 fret 2."),
                chord("D", "Strum D again", "Avoid the low two strings."),
            ]),
            lesson(3, 3, "Switch G to D", [
                read("Anchor finger", "Finger 3 moves from string 1 to string 2 at fret 3. Slide it instead of lifting."),
                chord("G", "G", "Strum."),
                chord("D", "D", "Switch."),
                chord("G", "G", "Back."),
                chord("D", "D", "Again."),
            ]),
        ]),
        Chapter(number: 2, title: "C major", lessons: [
            lesson(3, 4, "Meet C", [
                read("A staircase", "C climbs from fret 1 to fret 3 across three strings."),
                chord("C", "Play the C chord", "Finger 3 on string 5 fret 3, finger 2 on string 4 fret 2, finger 1 on string 2 fret 1. Strum from string 5."),
                chord("C", "Strum C again", "Keep string 1 open and ringing."),
            ]),
            lesson(3, 5, "G, C and D", [
                read("Three chords, a thousand songs", "G, C and D cover a huge part of folk, pop and country."),
                chord("G", "G", "Start."),
                chord("C", "C", "Fingers move toward the floor."),
                chord("D", "D", "Up to the triangle."),
                chord("G", "G", "Home."),
            ]),
        ]),
    ])

    static let strumming = Course(id: 4, title: "Strumming patterns", subtitle: "Down, up and the rhythms behind most songs", cover: "Course5", chapters: [
        Chapter(number: 1, title: "Downs and ups", lessons: [
            lesson(4, 1, "Quarter-note strums", [
                read("One strum per beat", "Set the metronome to 70 BPM. Strum down on every click."),
                chord("G", "Down on 1", "Let your arm swing from the elbow."),
                chord("G", "Down on 2", "Same size of strum."),
                chord("G", "Down on 3", "Relax the grip on the pick."),
                chord("G", "Down on 4", "Keep the arm moving into the next bar."),
            ]),
            lesson(4, 2, "Eighth-note strums", [
                read("Down on the number, up on the \"and\"", "Count 1 and 2 and 3 and 4 and. Down on numbers, up on \"and\"."),
                chord("C", "Down on 1", "Full strum."),
                chord("C", "Up on \"and\"", "Catch just the top three or four strings on the way up."),
                chord("C", "Down on 2", "Keep the arm swinging like a pendulum."),
                chord("C", "Up on \"and\"", "Light and quick."),
            ]),
        ]),
        Chapter(number: 2, title: "Patterns", lessons: [
            lesson(4, 3, "Down, down-up", [
                read("The first real pattern", "Down on 1, down on 2, up on the \"and\". Repeat. The arm never stops."),
                chord("D", "Down", "Beat 1."),
                chord("D", "Down", "Beat 2."),
                chord("D", "Up", "The \"and\"."),
                chord("D", "Down", "Beat 3, and repeat."),
            ]),
            lesson(4, 4, "The island strum", [
                read("D, D-U, U-D-U", "This pattern drives countless pop songs. Miss the strum on beat 3 but keep the arm moving."),
                chord("G", "Down", "Beat 1."),
                chord("G", "Down-up", "Beat 2 and."),
                chord("G", "Up", "The \"and\" of 3."),
                chord("G", "Down-up", "Beat 4 and. Loop it."),
            ]),
        ]),
    ])

    static let barre = Course(id: 5, title: "Barre chords", subtitle: "One shape, every key: F and Bm", cover: "Course4", chapters: [
        Chapter(number: 1, title: "The index barre", lessons: [
            lesson(5, 1, "Build the barre", [
                read("Your first finger is the nut", "Lay finger 1 flat across all six strings at fret 1. Roll it slightly onto its bony side."),
                read("Thumb behind, not over", "Put your thumb behind the neck, around the middle finger. Squeeze lightly, like a clothes peg."),
                chord("F", "Play the F chord", "Barre fret 1, then add the E shape with fingers 2, 3 and 4. Strum all six."),
                chord("F", "Strum F again", "Some buzz is normal for the first week."),
            ]),
            lesson(5, 2, "Move the shape", [
                read("Same shape, new name", "Slide the F shape up two frets and it becomes G. Every fret is a new chord."),
                chord("F", "F at fret 1", "Strum."),
                chord("G", "Open G", "Rest your hand."),
                chord("F", "F again", "Rebuild the barre quickly."),
            ]),
        ]),
        Chapter(number: 2, title: "B minor", lessons: [
            lesson(5, 3, "Meet B minor", [
                read("The A-minor shape, barred", "Bm barres fret 2 from string 5 and adds the Am shape two frets up."),
                chord("Bm", "Play the Bm chord", "Barre fret 2, fingers 3 and 4 on fret 4, finger 2 on string 2 fret 3. Skip string 6."),
                chord("Bm", "Strum Bm again", "Mute string 6 with the tip of your barre finger."),
            ]),
            lesson(5, 4, "Bm in a progression", [
                read("Where Bm lives", "Bm often appears next to G and D. Practise the change slowly."),
                chord("G", "G", "Start."),
                chord("D", "D", "Up to the triangle."),
                chord("Bm", "Bm", "Build the barre."),
                chord("G", "G", "Back home."),
            ]),
        ]),
    ])

    static let firstSong = Course(id: 6, title: "Play your first song", subtitle: "Put it all together with G, D, Em and C", cover: "Course6", chapters: [
        Chapter(number: 1, title: "The verse", lessons: [
            lesson(6, 1, "G to D", [
                read("Half of the loop", "This song is one loop of four chords. Start with the first two."),
                chord("G", "G", "Four strums."),
                chord("D", "D", "Four strums."),
                chord("G", "G", "Again."),
                chord("D", "D", "And again."),
            ]),
            lesson(6, 2, "Em to C", [
                read("The other half", "Em to C moves two fingers over by one string each."),
                chord("Em", "Em", "Four strums."),
                chord("C", "C", "Four strums."),
                chord("Em", "Em", "Again."),
                chord("C", "C", "And again."),
            ]),
        ]),
        Chapter(number: 2, title: "The whole song", lessons: [
            lesson(6, 3, "The full loop", [
                read("G, D, Em, C", "These four chords power a huge number of pop songs. One bar each."),
                chord("G", "G", "Bar 1."),
                chord("D", "D", "Bar 2."),
                chord("Em", "Em", "Bar 3."),
                chord("C", "C", "Bar 4, then back to G."),
            ]),
            lesson(6, 4, "Play it with the metronome", [
                read("Lock in", "Set the metronome to 80 BPM and use the down, down-up pattern from course 4."),
                chord("G", "G", "Bar 1."),
                chord("D", "D", "Bar 2."),
                chord("Em", "Em", "Bar 3."),
                chord("C", "C", "Bar 4. Play the loop four times and you've played a song."),
            ]),
        ]),
    ])

    // MARK: Builders

    private typealias Draft = (kind: LessonStep.Kind, title: String, body: String)

    private static func lesson(_ course: Int, _ number: Int, _ title: String, _ drafts: [Draft]) -> Lesson {
        Lesson(id: "c\(course)-l\(number)", number: number, title: title,
               steps: drafts.enumerated().map { LessonStep(id: $0.offset, kind: $0.element.kind, title: $0.element.title, body: $0.element.body) })
    }

    private static func read(_ title: String, _ body: String) -> Draft { (.read, title, body) }
    private static func note(_ string: Int, _ fret: Int, _ title: String, _ body: String) -> Draft { (.note(string: string, fret: fret), title, body) }
    private static func chord(_ name: String, _ title: String, _ body: String) -> Draft { (.chord(name), title, body) }
}
