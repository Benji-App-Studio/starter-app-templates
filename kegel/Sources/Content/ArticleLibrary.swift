import Foundation

/// Everything the Learn tab reads. Written for general education, not medical advice: claims stay
/// modest and every article points to a doctor for symptoms.
enum ArticleLibrary {
    static let all: [Article] = [
        Article(
            id: "pelvic-floor", category: .basics, title: "Meet your pelvic floor",
            summary: "The hammock of muscle you never think about, and why it is worth training.",
            cover: "artPelvis", minutes: 3, isPremium: false,
            sections: [
                ArticleSection(heading: nil, body: "Your pelvic floor is a group of muscles that runs from your pubic bone to your tailbone, like a hammock under your organs. It helps you hold urine, supports your core and plays a part in sexual function."),
                ArticleSection(heading: "Why it gets weak", body: "Long hours of sitting, heavy lifting with poor breathing, getting older, some surgeries and simply never using it on purpose can all leave these muscles weaker than they could be."),
                ArticleSection(heading: "What training can do", body: "Like any muscle, the pelvic floor responds to regular, specific practice. Research on pelvic floor training in men has looked at bladder control and sexual function, with encouraging but varied results. Think of it as a habit that supports your body, not a quick fix."),
                ArticleSection(heading: "When to see a doctor", body: "Pain, blood in urine, sudden changes in erections or bladder control deserve a proper check-up. Training is a good companion to medical care, never a replacement for it."),
            ]
        ),
        Article(
            id: "find-muscle", category: .technique, title: "Finding the right muscle",
            summary: "Three simple ways to feel the lift, and the mistakes that waste your effort.",
            cover: "artArm", minutes: 3, isPremium: false,
            sections: [
                ArticleSection(heading: nil, body: "The hardest part of Kegels is the first week: knowing you are squeezing the right thing. The muscle you want is the one you would use to stop the flow of urine or hold in gas."),
                ArticleSection(heading: "Try this", body: "Imagine lifting your testicles slightly without using your hands, or pulling the base of your penis in toward your body. You should feel a gentle lift and tightening between your legs."),
                ArticleSection(heading: "Common mistakes", body: "Clenching your buttocks, squeezing your thighs together, holding your breath or pulling your belly in hard. Put a hand on your belly and one on your buttock: both should stay mostly relaxed."),
                ArticleSection(heading: "Don't train on the toilet", body: "Stopping urine midstream is fine once to find the muscle, but don't make it a habit. It can upset normal emptying of the bladder."),
            ]
        ),
        Article(
            id: "flicks-holds", category: .technique, title: "Quick flicks and long holds",
            summary: "Two kinds of squeeze, two jobs. Here is why your sessions mix both.",
            cover: "coverHourglass", minutes: 4, isPremium: false,
            sections: [
                ArticleSection(heading: nil, body: "Your pelvic floor has fibres for quick reactions and fibres for endurance. Holdfast trains both in every session."),
                ArticleSection(heading: "Quick flicks", body: "Fast one-second squeezes followed by a full release. They train the muscle to react quickly, for example when you cough, laugh or lift something."),
                ArticleSection(heading: "Long holds", body: "Slow squeezes held for a few seconds while you keep breathing. Your hold time grows with your level, from three seconds up to eight."),
                ArticleSection(heading: "The release matters", body: "Letting go fully is half the exercise. A muscle that never relaxes gets tired and tight. Every relax phase in the player is as long as the squeeze for that reason."),
            ]
        ),
        Article(
            id: "consistency", category: .basics, title: "Why little and often wins",
            summary: "Short daily sessions beat a heroic once-a-week effort.",
            cover: "artKegel", minutes: 3, isPremium: true,
            sections: [
                ArticleSection(heading: nil, body: "Muscle strength builds from repeated practice spread over weeks. Most training programs studied ask for a few short sessions a day for at least six to twelve weeks."),
                ArticleSection(heading: "Anchor it to a habit", body: "Pair a session with something you already do: your morning coffee, the commute, brushing your teeth at night. A reminder helps for the first few weeks."),
                ArticleSection(heading: "Don't overdo it", body: "More is not always better. If you feel soreness, fatigue or pain, take a rest day. Your plan levels up gradually for a reason."),
            ]
        ),
        Article(
            id: "breathing", category: .technique, title: "Breathing and the pelvic floor",
            summary: "Your diaphragm and pelvic floor move together. Use that.",
            cover: "artBreath", minutes: 4, isPremium: true,
            sections: [
                ArticleSection(heading: nil, body: "When you breathe in, your diaphragm drops and your pelvic floor gently lowers with it. When you breathe out, both rise. Working with this rhythm makes training smoother."),
                ArticleSection(heading: "Never hold your breath", body: "Holding your breath while squeezing raises pressure in your belly and pushes down on the muscles you are trying to lift. Keep breathing through every hold."),
                ArticleSection(heading: "Belly breathing to relax", body: "Slow belly breathing with a long exhale is a simple way to calm your body and let tight muscles release. The breathing step in your plan uses a longer out-breath than in-breath."),
            ]
        ),
        Article(
            id: "sleep-stress", category: .lifestyle, title: "Sleep, stress and stamina",
            summary: "How rest and tension show up below the belt.",
            cover: "coverRest", minutes: 4, isPremium: true,
            sections: [
                ArticleSection(heading: nil, body: "Poor sleep and constant stress affect hormones, energy and mood, and they can show up in your sex life too. Training helps most when the rest of you is looked after."),
                ArticleSection(heading: "Protect your sleep", body: "Aim for a regular bedtime, a dark cool room and fewer screens in the last hour. Seven to nine hours is the usual recommendation for adults."),
                ArticleSection(heading: "Let tension go", body: "Some men carry stress as a clenched pelvic floor. If your muscles feel tight or sore, spend more time on the relax phases and the breathing step."),
            ]
        ),
        Article(
            id: "core-glutes", category: .lifestyle, title: "Glutes, core and hips",
            summary: "The muscles around your pelvic floor deserve attention too.",
            cover: "coverBridge", minutes: 3, isPremium: true,
            sections: [
                ArticleSection(heading: nil, body: "Your pelvic floor works as part of a team with your deep abdominal muscles, glutes and hips. Strengthening the team helps posture, lifting and stability."),
                ArticleSection(heading: "Five moves, no equipment", body: "The core step in your plan uses glute bridges, bird dogs, squats, dead bugs and side planks. Move slowly, breathe out on the effort and stop if anything hurts."),
            ]
        ),
        Article(
            id: "habits", category: .lifestyle, title: "Everyday habits that help",
            summary: "Small changes that support your training.",
            cover: "coverWalk", minutes: 3, isPremium: true,
            sections: [
                ArticleSection(heading: nil, body: "Training is one piece. Daily habits around movement, food and drink make a difference to energy, circulation and bladder comfort."),
                ArticleSection(heading: "Move more", body: "Regular walking and breaking up long periods of sitting are good for circulation and overall health."),
                ArticleSection(heading: "Eat and drink sensibly", body: "Fibre and enough water help avoid constipation and straining, which puts pressure on your pelvic floor. Smoking and heavy drinking are linked to poorer blood flow."),
                ArticleSection(heading: "Talk to someone", body: "If something has changed and it worries you, a doctor or a pelvic health physiotherapist can help. It is a common conversation for them."),
            ]
        ),
    ]
}
