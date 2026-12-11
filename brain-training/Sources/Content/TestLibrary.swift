import Foundation

/// The four self-checks, written for this app.
nonisolated enum TestLibrary {
    static let all: [SelfTest] = [reasoning, focus, memory, stress]

    static func test(_ id: String) -> SelfTest? {
        all.first { $0.id == id }
    }

    static let reasoning = SelfTest(
        id: "reasoning",
        title: "Reasoning Sprint",
        summary: "10 puzzles on numbers, words and patterns",
        minutes: 6,
        symbol: "brain.head.profile",
        category: .logic,
        about: "Ten short puzzles that mix number patterns, word relationships and everyday logic. There is no clock, so take the time you need.",
        whatYouGet: ["Your score out of 10", "Which kinds of puzzles came easily", "Games that train the same skills"],
        questions: [
            TestQuestion(id: 1, symbol: "number", text: "What comes next: 3, 6, 12, 24, …", options: ["30", "36", "48", "42"], answer: 2),
            TestQuestion(id: 2, symbol: "text.book.closed", text: "Book is to reading as fork is to …", options: ["Kitchen", "Eating", "Spoon", "Metal"], answer: 1),
            TestQuestion(id: 3, symbol: "person.3", text: "Ana is taller than Ben. Ben is taller than Cy. Who is the shortest?", options: ["Ana", "Ben", "Cy", "Can't tell"], answer: 2),
            TestQuestion(id: 4, symbol: "number", text: "What comes next: 1, 4, 9, 16, …", options: ["25", "20", "24", "32"], answer: 0),
            TestQuestion(id: 5, symbol: "textformat.abc", text: "Which word does not belong?", options: ["Apple", "Carrot", "Banana", "Cherry"], answer: 1),
            TestQuestion(id: 6, symbol: "clock", text: "A train leaves at 9:45 and the trip takes 50 minutes. When does it arrive?", options: ["10:25", "10:35", "10:45", "10:15"], answer: 1),
            TestQuestion(id: 7, symbol: "arrow.left.arrow.right", text: "If all bloops are razzies and all razzies are lazzies, are all bloops lazzies?", options: ["Yes", "No", "Only some", "Can't tell"], answer: 0),
            TestQuestion(id: 8, symbol: "number", text: "What comes next: 2, 3, 5, 8, 13, …", options: ["18", "20", "26", "21"], answer: 3),
            TestQuestion(id: 9, symbol: "textformat.abc", text: "Which letter comes next: A, C, F, J, …", options: ["M", "O", "N", "P"], answer: 1),
            TestQuestion(id: 10, symbol: "cart", text: "Three pens cost 4.50. How much do five pens cost?", options: ["7.50", "6.50", "7.00", "8.00"], answer: 0),
        ],
        bands: [
            ResultBand(from: 0, title: "Warming up", detail: "Some of these puzzles were tricky today. Pattern games like Next in Line are a playful way to build the habit of spotting rules."),
            ResultBand(from: 5, title: "Solid reasoner", detail: "You worked through most of the puzzles. Keep a mix of logic and word games in your week to stay sharp."),
            ResultBand(from: 8, title: "Sharp thinker", detail: "You spotted the rules quickly and kept your logic tidy. Try reaching Gold in Next in Line for a fresh challenge."),
        ],
        isFree: true,
        scoreLabel: "Correct answers"
    )

    static let focus = SelfTest(
        id: "focus",
        title: "Focus Check",
        summary: "How steady is your attention lately?",
        minutes: 3,
        symbol: "scope",
        category: .attention,
        about: "Ten statements about everyday attention. Answer for the last two weeks. Higher scores mean focus has felt harder to hold.",
        whatYouGet: ["Your focus strain score", "What it may point to in daily life", "Simple habits and games that help"],
        questions: [
            TestQuestion(id: 1, symbol: "book", text: "I reread the same paragraph because my mind drifted."),
            TestQuestion(id: 2, symbol: "iphone", text: "I pick up my phone without deciding to."),
            TestQuestion(id: 3, symbol: "list.bullet", text: "I start tasks and leave them half done."),
            TestQuestion(id: 4, symbol: "person.2", text: "I lose the thread of a conversation."),
            TestQuestion(id: 5, symbol: "key", text: "I misplace everyday things like keys or glasses."),
            TestQuestion(id: 6, symbol: "timer", text: "Waiting makes me restless."),
            TestQuestion(id: 7, symbol: "envelope", text: "Small details in my work slip past me."),
            TestQuestion(id: 8, symbol: "speaker.wave.2", text: "Background noise pulls my attention away."),
            TestQuestion(id: 9, symbol: "calendar", text: "I forget appointments or plans."),
            TestQuestion(id: 10, symbol: "moon", text: "My thoughts race when I try to rest."),
        ],
        bands: [
            ResultBand(from: 0, title: "Steady focus", detail: "Your attention has felt steady lately. Keep protecting the routines that help, like single-tasking and regular breaks."),
            ResultBand(from: 14, title: "Some drift", detail: "Focus slips now and then, which is common in busy weeks. Short daily workouts with Ink Clash and Flash Grid make a gentle practice."),
            ResultBand(from: 26, title: "Frequent drift", detail: "Focus has often felt hard to hold. Sleep, screen breaks and fewer interruptions can help; if it affects daily life, a professional can offer proper advice."),
        ],
        isFree: true,
        scoreLabel: "Focus strain"
    )

    static let memory = SelfTest(
        id: "memory",
        title: "Memory Check",
        summary: "How is your everyday memory holding up?",
        minutes: 3,
        symbol: "square.stack.3d.up",
        category: .memory,
        about: "Ten statements about remembering in daily life. Answer for the last month. Higher scores mean more everyday slips.",
        whatYouGet: ["Your memory slip score", "Where slips tend to happen", "Games that train working memory"],
        questions: [
            TestQuestion(id: 1, symbol: "person.crop.circle", text: "I forget a name soon after hearing it."),
            TestQuestion(id: 2, symbol: "door.left.hand.open", text: "I walk into a room and forget why."),
            TestQuestion(id: 3, symbol: "text.bubble", text: "I tell someone the same story twice."),
            TestQuestion(id: 4, symbol: "cart", text: "I forget items I meant to buy."),
            TestQuestion(id: 5, symbol: "number", text: "I struggle to hold a number in mind while dialling or typing it."),
            TestQuestion(id: 6, symbol: "film", text: "I can't recall the plot of something I watched recently."),
            TestQuestion(id: 7, symbol: "map", text: "I forget directions I was just given."),
            TestQuestion(id: 8, symbol: "pills", text: "I am unsure whether I already did a routine task."),
            TestQuestion(id: 9, symbol: "gift", text: "I forget birthdays or dates that matter to me."),
            TestQuestion(id: 10, symbol: "character.cursor.ibeam", text: "A word I know is on the tip of my tongue."),
        ],
        bands: [
            ResultBand(from: 0, title: "Reliable memory", detail: "Everyday slips are rare for you right now. Memory games keep that working memory busy and fun."),
            ResultBand(from: 14, title: "Usual slips", detail: "You notice some slips, like most people. Notes, routines and a few rounds of Flash Grid or Swift Match can help."),
            ResultBand(from: 26, title: "Frequent slips", detail: "Slips happen often. Stress and poor sleep are common causes; if it worries you, talk to a professional."),
        ],
        isFree: false,
        scoreLabel: "Memory slips"
    )

    static let stress = SelfTest(
        id: "stress",
        title: "Mind Load Check",
        summary: "How heavy has your mental load felt?",
        minutes: 3,
        symbol: "cloud.sun",
        category: .speed,
        about: "Ten statements about pressure and recovery. Answer for the last two weeks. Higher scores mean a heavier load.",
        whatYouGet: ["Your mind load score", "Signs of when it builds up", "Ideas for a lighter day"],
        questions: [
            TestQuestion(id: 1, symbol: "checklist", text: "My to-do list feels impossible to finish."),
            TestQuestion(id: 2, symbol: "bed.double", text: "I wake up already tired."),
            TestQuestion(id: 3, symbol: "bolt", text: "Small problems make me snap."),
            TestQuestion(id: 4, symbol: "figure.walk", text: "I skip breaks to keep going."),
            TestQuestion(id: 5, symbol: "cup.and.saucer", text: "I need caffeine to get through the day."),
            TestQuestion(id: 6, symbol: "brain", text: "I find it hard to switch off after work."),
            TestQuestion(id: 7, symbol: "hand.raised", text: "I say yes to things I don't have time for."),
            TestQuestion(id: 8, symbol: "face.dashed", text: "I feel flat about things I usually enjoy."),
            TestQuestion(id: 9, symbol: "heart", text: "I notice tension in my shoulders or jaw."),
            TestQuestion(id: 10, symbol: "clock", text: "I feel behind even on quiet days."),
        ],
        bands: [
            ResultBand(from: 0, title: "Light load", detail: "Your load feels manageable. Keep the habits that give you room to breathe."),
            ResultBand(from: 14, title: "Building up", detail: "Pressure is building in places. Short breaks, a walk or a quick game between tasks can reset your attention."),
            ResultBand(from: 26, title: "Heavy load", detail: "The load has felt heavy. Rest and support matter more than training now; consider talking to someone you trust or a professional."),
        ],
        isFree: false,
        scoreLabel: "Mind load"
    )
}
