import Foundation

/// Bundled journal prompts: general ones first, then ten for each focus.
enum PromptLibrary {
    static let all: [JournalPrompt] = [
        // General
        JournalPrompt(text: "Look around and list five things that make your day easier."),
        JournalPrompt(text: "Who made you smile this week, and how?"),
        JournalPrompt(text: "What small moment from today would you like to remember?"),
        JournalPrompt(text: "What is something you use every day that you are glad to have?"),
        JournalPrompt(text: "Describe a sound, smell, or taste that made you happy recently."),
        JournalPrompt(text: "What went better than you expected this week?"),
        JournalPrompt(text: "Which place feels like a safe, calm spot for you, and why?"),
        JournalPrompt(text: "What made you laugh lately?"),
        JournalPrompt(text: "Name something in nature you noticed today."),
        JournalPrompt(text: "What is a simple comfort you can count on?"),
        JournalPrompt(text: "What are you looking forward to in the next few days?"),
        JournalPrompt(text: "Write about a kind thing a stranger did for you."),

        // Myself
        JournalPrompt(text: "What is one thing you like about the way you think?", focus: .myself),
        JournalPrompt(text: "Name a strength that helped you get through a hard day.", focus: .myself),
        JournalPrompt(text: "What is something you did today that you are proud of?", focus: .myself),
        JournalPrompt(text: "How have you grown in the past year?", focus: .myself),
        JournalPrompt(text: "What is a habit of yours that makes your life better?", focus: .myself),
        JournalPrompt(text: "Write about a time you were kind to yourself.", focus: .myself),
        JournalPrompt(text: "What do the people close to you appreciate about you?", focus: .myself),
        JournalPrompt(text: "Which skill have you learned that you once found hard?", focus: .myself),
        JournalPrompt(text: "What part of your personality do you enjoy the most?", focus: .myself),
        JournalPrompt(text: "List three choices you made recently that your future self will thank you for.", focus: .myself),

        // Health
        JournalPrompt(text: "What is one thing your body did for you today?", focus: .health),
        JournalPrompt(text: "Which meal this week did you enjoy the most?", focus: .health),
        JournalPrompt(text: "How did you rest or recharge recently?", focus: .health),
        JournalPrompt(text: "What kind of movement makes you feel good?", focus: .health),
        JournalPrompt(text: "Write about a moment you felt strong or energized.", focus: .health),
        JournalPrompt(text: "Which of your senses are you most thankful for today?", focus: .health),
        JournalPrompt(text: "Who or what helps you take care of your health?", focus: .health),
        JournalPrompt(text: "What does a good night of sleep make possible for you?", focus: .health),
        JournalPrompt(text: "Name a small healthy habit you kept this week.", focus: .health),
        JournalPrompt(text: "What is something you can do now that you once could not?", focus: .health),

        // Relationships
        JournalPrompt(text: "Who is someone you can always call, and what do they mean to you?", focus: .relationships),
        JournalPrompt(text: "Write about a recent conversation that lifted you up.", focus: .relationships),
        JournalPrompt(text: "What is a family memory that makes you feel warm?", focus: .relationships),
        JournalPrompt(text: "Which friend has taught you something important?", focus: .relationships),
        JournalPrompt(text: "How did someone show they care about you this week?", focus: .relationships),
        JournalPrompt(text: "Name a person who believed in you before you believed in yourself.", focus: .relationships),
        JournalPrompt(text: "What do you love doing with the people closest to you?", focus: .relationships),
        JournalPrompt(text: "Who would you like to thank, and for what?", focus: .relationships),
        JournalPrompt(text: "Describe a small gesture from someone that meant a lot.", focus: .relationships),
        JournalPrompt(text: "What quality do you admire most in someone you love?", focus: .relationships),

        // Career
        JournalPrompt(text: "What part of your work do you enjoy the most?", focus: .career),
        JournalPrompt(text: "Name a coworker who made your week easier, and how.", focus: .career),
        JournalPrompt(text: "What is something you learned at work recently?", focus: .career),
        JournalPrompt(text: "Write about a task you finished that felt good.", focus: .career),
        JournalPrompt(text: "Who has helped you grow in your career?", focus: .career),
        JournalPrompt(text: "What problem did you solve this week?", focus: .career),
        JournalPrompt(text: "Which tool or resource makes your work smoother?", focus: .career),
        JournalPrompt(text: "What opportunity are you glad you said yes to?", focus: .career),
        JournalPrompt(text: "How does your work make a difference for someone else?", focus: .career),
        JournalPrompt(text: "What is a mistake at work that taught you something useful?", focus: .career),

        // Finances
        JournalPrompt(text: "What is something you own that you are truly glad you bought?", focus: .finances),
        JournalPrompt(text: "Name a free thing that brought you joy this week.", focus: .finances),
        JournalPrompt(text: "What money habit are you proud of building?", focus: .finances),
        JournalPrompt(text: "Who taught you something useful about money?", focus: .finances),
        JournalPrompt(text: "What need is met in your life that you sometimes forget about?", focus: .finances),
        JournalPrompt(text: "Write about a time you were able to help someone with what you had.", focus: .finances),
        JournalPrompt(text: "What does having enough look like for you today?", focus: .finances),
        JournalPrompt(text: "Name a small financial win from this month.", focus: .finances),
        JournalPrompt(text: "What simple pleasure costs you little but gives you a lot?", focus: .finances),
        JournalPrompt(text: "What are you saving for, and how does it make you feel?", focus: .finances),

        // Faith & Spirituality
        JournalPrompt(text: "When did you feel a sense of peace recently?", focus: .faith),
        JournalPrompt(text: "What gives your life a sense of meaning?", focus: .faith),
        JournalPrompt(text: "Write about a moment that filled you with wonder.", focus: .faith),
        JournalPrompt(text: "Which belief or value guides you on hard days?", focus: .faith),
        JournalPrompt(text: "Who in your community inspires you, and why?", focus: .faith),
        JournalPrompt(text: "What practice helps you feel grounded?", focus: .faith),
        JournalPrompt(text: "Name something bigger than yourself that you feel connected to.", focus: .faith),
        JournalPrompt(text: "What blessing in your life do you sometimes take for granted?", focus: .faith),
        JournalPrompt(text: "How have you seen hope show up in your life?", focus: .faith),
        JournalPrompt(text: "What quiet moment today helped you feel present?", focus: .faith),
    ]
}
