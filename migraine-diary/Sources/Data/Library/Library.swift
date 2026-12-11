import Foundation

/// Everything in Discover, written for this app and bundled with it. About keeping a diary and
/// talking with your doctor; never about which treatment to take.
enum Library {
    static let articles: [Article] = [
        Article(id: "why-diary", title: "Why keep a headache diary", summary: "What a few weeks of notes can show.",
                cover: "cover-diary", minutes: 3, paragraphs: [
                    "Memory is a poor record of pain. A week later it is hard to say how many days hurt, how long each one lasted or what you took.",
                    "A diary keeps those details while they are fresh. Over a few weeks it turns into a picture: how often, how strong, and what tends to be around when it starts.",
                    "You don't need to fill in everything. The start time and how much it hurt are already useful. Add the rest when you feel up to it.",
                ], action: .log),
        Article(id: "triggers", title: "Noticing possible triggers", summary: "Logging what was around, without jumping to conclusions.",
                cover: "cover-triggers", minutes: 4, paragraphs: [
                    "Many people find that some things seem to come before their headaches: a short night, a skipped meal, a stressful day, bright light.",
                    "Logging these each time lets you see how often they really line up. Something that feels like a cause can turn out to be rare, and the reverse.",
                    "A pattern in your diary is a starting point for a talk with your doctor, not proof that one thing causes another.",
                ], action: .reports),
        Article(id: "signs", title: "Signs some people notice first", summary: "Yawning, light sensitivity, stiff neck and more.",
                cover: "cover-signs", minutes: 3, paragraphs: [
                    "Some people notice changes before the pain starts, such as yawning, a stiff neck, food cravings or being bothered by light.",
                    "If you notice something like this, the symptoms screen is a good place to log it. Over time you can see whether it shows up often.",
                    "Everyone is different, and many people notice nothing beforehand. Both are normal.",
                ]),
        Article(id: "doctor", title: "Getting ready for your appointment", summary: "Bring the numbers, not just the memory.",
                cover: "cover-doctor", minutes: 3, paragraphs: [
                    "Appointments are short. A one-page summary helps your doctor see the last few months at a glance.",
                    "The report from Records shows how many attacks you logged, the days you took medication, what you marked as helpful and every record in the period.",
                    "Write down your questions beforehand too. The notes field on any record works for that.",
                ], action: .doctorReport),
        Article(id: "routines", title: "Steady days", summary: "Small regular habits people often track.",
                cover: "cover-routines", minutes: 3, paragraphs: [
                    "Sleep, meals, water and screen time are things many people like to keep an eye on. You can add any of them as triggers to log.",
                    "A daily diary reminder helps you note good days too. Days without a headache are part of the picture.",
                ], action: .reminders),
        Article(id: "med-days", title: "Counting medication days", summary: "Why the count matters to your doctor.",
                cover: "cover-meddays", minutes: 3, paragraphs: [
                    "Reports shows how many days each week you logged medication. Doctors often ask for this number.",
                    "Hushday only counts what you enter. It does not say what to take or how often; talk to your doctor or pharmacist about that.",
                ], action: .reports),
    ]

    static let programs: [Program] = [
        Program(id: "first-weeks", title: "Your first two weeks", summary: "Get into the habit, one small step a day.",
                image: "program-start", badge: .new, needsPlus: false,
                learn: ["Log in under a minute", "What is worth noting", "Use reminders without nagging"],
                lessons: [
                    Lesson(id: "fw1", title: "Start small", minutes: 2, paragraphs: [
                        "Your first record only needs a start time and a pain level. Everything else can wait or stay empty.",
                        "If the headache is still going, save it for now. Hushday reminds you to finish it later.",
                    ], action: .log),
                    Lesson(id: "fw2", title: "Make the lists yours", minutes: 2, paragraphs: [
                        "Each list (symptoms, triggers, medication, what you tried) can be reordered, trimmed and added to from the menu in the log flow.",
                        "Hide what you never use so the screens stay short.",
                    ]),
                    Lesson(id: "fw3", title: "A gentle reminder", minutes: 2, paragraphs: [
                        "A daily reminder at a quiet time of day helps you note good days as well as bad ones.",
                    ], action: .reminders),
                    Lesson(id: "fw4", title: "Look back after a week", minutes: 2, paragraphs: [
                        "Open Records after a week. The calendar colours each day by its highest pain, so busy weeks stand out.",
                    ], action: .records),
                ]),
        Program(id: "patterns", title: "Spotting your patterns", summary: "Read your own charts with a calm eye.",
                image: "program-patterns", badge: .plus, needsPlus: true,
                learn: ["Read the trigger and timing charts", "Tell a pattern from a coincidence", "Note questions for your doctor"],
                lessons: [
                    Lesson(id: "pt1", title: "Give it time", minutes: 2, paragraphs: [
                        "A handful of records rarely shows a pattern. Most people need a month or two of entries before the charts settle.",
                    ]),
                    Lesson(id: "pt2", title: "Counts, not causes", minutes: 3, paragraphs: [
                        "The trigger chart counts how often you logged each one. Something can appear often simply because it is common in your week.",
                        "Use what you see as questions to bring to your doctor.",
                    ], action: .reports),
                    Lesson(id: "pt3", title: "Time and place", minutes: 2, paragraphs: [
                        "The time-of-day and weekday charts can show whether attacks bunch up, for example on weekend mornings.",
                    ], action: .reports),
                ]),
        Program(id: "appointment", title: "Before your appointment", summary: "Turn your diary into a clear summary.",
                image: "program-appointment", badge: .popular, needsPlus: false,
                learn: ["Choose the right period", "What the report shows", "Share it from your phone"],
                lessons: [
                    Lesson(id: "ap1", title: "Pick a period", minutes: 2, paragraphs: [
                        "Ninety days is a good default. Choose Custom if your doctor asked about a specific stretch.",
                    ]),
                    Lesson(id: "ap2", title: "Make and share", minutes: 2, paragraphs: [
                        "The report is made on this iPhone as a PDF. Share it by AirDrop, message or email, or print it.",
                    ], action: .doctorReport),
                ]),
        Program(id: "gentle", title: "Gentle days", summary: "Notes on rest and routine you can track.",
                image: "program-gentle", badge: .plus, needsPlus: true,
                learn: ["Track rest and routine", "Log good days", "Notice what you tried"],
                lessons: [
                    Lesson(id: "gd1", title: "Rate what you tried", minutes: 2, paragraphs: [
                        "On the last log screen you can mark how each thing you tried went. Reports gathers those ratings side by side.",
                    ], action: .reports),
                    Lesson(id: "gd2", title: "Good days count", minutes: 2, paragraphs: [
                        "Days without a headache show up as empty days on the calendar. Over time they are as telling as the bad ones.",
                    ], action: .records),
                ]),
    ]
}
