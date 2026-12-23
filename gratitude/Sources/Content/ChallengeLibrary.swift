import Foundation

/// Bundled multi-day challenges, in the order they appear in the Challenges tab.
nonisolated enum ChallengeLibrary {
    static let all: [Challenge] = [
        Challenge(
            id: "gratitude-7",
            title: "7-Day Gratitude Challenge",
            subtitle: "Best for beginners",
            art: "ch-gratitude7",
            summary: "A gentle week of short prompts to help you notice the good in everyday life.",
            highlights: [
                ChallengeHighlight(symbol: "sun.max", text: "A new topic every day"),
                ChallengeHighlight(symbol: "sparkles", text: "Five minutes or less"),
                ChallengeHighlight(symbol: "lightbulb", text: "Tips and examples to get you started"),
            ],
            days: gratitude7Days,
            isFree: true
        ),
        Challenge(
            id: "thank-you-10",
            title: "10-Day Thank You Challenge",
            subtitle: "Thank the people you love",
            art: "ch-thankyou",
            summary: "Write one short thank-you note a day to someone who has made a difference in your life.",
            highlights: [
                ChallengeHighlight(symbol: "envelope", text: "A new person to thank each day"),
                ChallengeHighlight(symbol: "heart", text: "Notes you can keep or send"),
                ChallengeHighlight(symbol: "lightbulb", text: "Ideas for what to say"),
            ],
            days: thankYou10Days
        ),
        Challenge(
            id: "kindness-14",
            title: "14-Day Kindness Challenge",
            subtitle: "Step up your practice",
            art: "ch-kindness14",
            summary: "Two weeks of small, doable acts of kindness, with a moment each day to reflect on them.",
            highlights: [
                ChallengeHighlight(symbol: "hands.sparkles", text: "One simple act of kindness a day"),
                ChallengeHighlight(symbol: "person.2", text: "For others and for yourself"),
                ChallengeHighlight(symbol: "lightbulb", text: "Easy ideas you can try today"),
            ],
            days: kindness14Days
        ),
        Challenge(
            id: "fresh-start-7",
            title: "7-Day Fresh Start",
            subtitle: "A new week, a new you",
            art: "ch-newstart15",
            summary: "A week of light resets to clear your head, set intentions and take a first step forward.",
            highlights: [
                ChallengeHighlight(symbol: "sunrise", text: "A small reset every day"),
                ChallengeHighlight(symbol: "leaf", text: "Let go of what weighs you down"),
                ChallengeHighlight(symbol: "flag", text: "End the week with a clear next step"),
            ],
            days: freshStart7Days
        ),
        Challenge(
            id: "happiness-21",
            title: "21-Day Happiness Challenge",
            subtitle: "Appreciate the little things",
            art: "ch-happiness21",
            summary: "Three weeks of noticing the everyday moments that make life feel good.",
            highlights: [
                ChallengeHighlight(symbol: "sun.max", text: "A fresh little thing to notice daily"),
                ChallengeHighlight(symbol: "face.smiling", text: "Light, playful prompts"),
                ChallengeHighlight(symbol: "calendar", text: "Build a lasting gratitude habit"),
            ],
            days: happiness21Days
        ),
        Challenge(
            id: "self-care-30",
            title: "30-Day Self-Care Challenge",
            subtitle: "Invest in your well-being",
            art: "ch-selfcare30",
            summary: "A month of small, kind ways to look after yourself, one day at a time.",
            highlights: [
                ChallengeHighlight(symbol: "heart", text: "A simple self-care idea every day"),
                ChallengeHighlight(symbol: "moon.stars", text: "Rest, movement, connection and more"),
                ChallengeHighlight(symbol: "sparkles", text: "Find what works for you"),
            ],
            days: selfCare30Days
        ),
    ]

    // MARK: - 7-Day Gratitude

    private static let gratitude7Days: [ChallengeDay] = [
        ChallengeDay(
            topic: "Little Things",
            prompt: "What small thing made today a little better?",
            pointers: ["Think about the last few hours.", "Nothing is too small to count.", "Try to name three things."],
            examples: ["My first sip of coffee this morning.", "A text from my sister that made me laugh.", "I found a parking spot right away."],
            note: "Gratitude starts with the little moments that are easy to miss. Today, slow down and notice a few of them. You might be surprised how many there are."
        ),
        ChallengeDay(
            topic: "People Around You",
            prompt: "Who is someone you are glad to have in your life right now?",
            pointers: ["Think of family, friends, or coworkers.", "Write what they do that you appreciate.", "Be specific about one moment."],
            examples: ["My friend Sam, who always checks in on me.", "My neighbor, who waters my plants when I travel.", "My dad, for his terrible jokes that still make me smile."],
            note: "The people around us shape our days in big and small ways. Taking a moment to name one of them helps you see how supported you are."
        ),
        ChallengeDay(
            topic: "Your Body",
            prompt: "What is one thing your body helped you do today?",
            pointers: ["Think about everyday actions.", "Notice your senses too.", "Be kind and curious, not critical."],
            examples: ["My legs carried me on a nice walk.", "My hands made a warm breakfast.", "My ears let me enjoy my favorite song."],
            note: "Your body does a lot of quiet work for you every day. Today is a chance to say thanks for what it makes possible."
        ),
        ChallengeDay(
            topic: "Home Comforts",
            prompt: "What do you love about the place you live?",
            pointers: ["Think about a favorite room or corner.", "Notice small comforts like light or sounds.", "Your neighborhood counts too."],
            examples: ["The morning light in my kitchen.", "My soft blanket on the couch.", "I love the bakery down the street."],
            note: "Home is where we rest and recharge. Noticing what you love about it can make it feel even more like yours."
        ),
        ChallengeDay(
            topic: "Lessons Learned",
            prompt: "What challenge taught you something valuable?",
            pointers: ["Pick something from the past that feels settled.", "Focus on what you learned.", "Notice how you have grown."],
            examples: ["Moving to a new city taught me I can make friends anywhere.", "A tough project showed me how to ask for help.", "Losing a job pushed me to try something new."],
            note: "Hard moments can leave us with useful lessons. Looking back with gratitude helps you see your own strength."
        ),
        ChallengeDay(
            topic: "Simple Pleasures",
            prompt: "Which everyday pleasure would you miss the most?",
            pointers: ["Think about your daily routine.", "Consider tastes, sounds, and textures.", "Write why it matters to you."],
            examples: ["I would miss a hot shower after a long day.", "I love reading in bed before sleep.", "I love the smell of rain on the sidewalk."],
            note: "Some joys are so familiar that we forget they are there. Today, give one of them the attention it deserves."
        ),
        ChallengeDay(
            topic: "Looking Ahead",
            prompt: "What are you looking forward to in the coming week?",
            pointers: ["Big or small plans both count.", "Include simple things like a favorite meal.", "Notice how it feels to look forward."],
            examples: ["I am having dinner with an old friend on Friday.", "I am looking forward to a slow Sunday morning.", "I get to start a new book."],
            note: "Gratitude can point forward as well as back. Ending the week with something to look forward to is a lovely way to finish this challenge."
        ),
    ]

    // MARK: - 10-Day Thank You

    private static let thankYou10Days: [ChallengeDay] = [
        ChallengeDay(
            topic: "Thank a Parent",
            prompt: "What would you like to thank a parent or parent figure for?",
            pointers: ["Think of anyone who raised or guided you.", "Name a specific memory.", "Keep it short and honest."],
            examples: ["Thank you for driving me to every early practice.", "Thank you for teaching me how to cook.", "Thank you for always believing in me."],
            note: "Today, write a short thank-you note to a parent or someone who cared for you like one. You can send it or keep it for yourself."
        ),
        ChallengeDay(
            topic: "Thank a Teacher",
            prompt: "What would you say in a thank-you note to a teacher who shaped you?",
            pointers: ["Think of a teacher, coach, or mentor.", "Mention something they taught you.", "Share how it still helps you."],
            examples: ["Thank you for making math feel possible for me.", "Thank you for telling me my writing mattered.", "Thank you for your patience with me every week."],
            note: "Good teachers stay with us long after class ends. Write a few lines to one who made a difference for you."
        ),
        ChallengeDay(
            topic: "Thank a Friend",
            prompt: "What do you want to thank a close friend for today?",
            pointers: ["Pick a friend who has been there for you.", "Recall a time they showed up.", "Tell them what they mean to you."],
            examples: ["Thank you for staying on the phone with me that night.", "Thank you for always making me laugh.", "Thank you for helping me move, twice."],
            note: "Friends are the family we choose. Today, put into words why you are grateful for one of yours."
        ),
        ChallengeDay(
            topic: "Thank Your Family",
            prompt: "What would you thank a sibling, cousin, or other relative for?",
            pointers: ["Choose a relative you feel close to.", "Think of shared memories.", "Add a hope for the future."],
            examples: ["Thank you for being my partner in crime growing up.", "Thank you for always hosting the holidays for my family.", "Thank you for the advice you gave me last year."],
            note: "Family members often know us best. Write a thank-you note to one who has made your life richer."
        ),
        ChallengeDay(
            topic: "Thank a Coworker",
            prompt: "What would you thank a coworker or classmate for?",
            pointers: ["Think about who makes your days easier.", "Mention a specific moment of help.", "Keep the tone warm and simple."],
            examples: ["Thank you for covering for me when I was sick.", "Thank you for sharing your notes with me.", "Thank you for always keeping my days light."],
            note: "The people we work or study with see us on busy days. A short thank-you can brighten their week."
        ),
        ChallengeDay(
            topic: "Thank a Stranger",
            prompt: "Which stranger would you thank for a kindness, and what would you say?",
            pointers: ["Think of a small kindness from someone you did not know.", "Describe what happened.", "It is fine if you cannot send it."],
            examples: ["Thank you for helping me carry my bags up the stairs.", "Thank you for returning my lost wallet.", "Thank you for your kind smile on my hard day."],
            note: "Strangers sometimes show up for us when we least expect it. Today, write a note to one of them, even if they will never read it."
        ),
        ChallengeDay(
            topic: "Thank a Neighbor",
            prompt: "What would you write in a thank-you note to someone in your neighborhood?",
            pointers: ["Think of neighbors, local shop owners, or community members.", "Mention how they make your area better.", "Keep it friendly and short."],
            examples: ["Thank you for always saying good morning to me.", "Thank you for shoveling my walk last winter.", "Thank you for making my favorite bread in town."],
            note: "The people near us help make a place feel like home. A few kind words can strengthen those everyday connections."
        ),
        ChallengeDay(
            topic: "Everyday Helpers",
            prompt: "Who helps your days run smoothly, and what would you tell them?",
            pointers: ["Think of drivers, cashiers, caregivers, or delivery workers.", "Notice the work they do that often goes unseen.", "Share how it helps you."],
            examples: ["Thank you for always getting my packages here safely.", "Thank you for greeting me so cheerfully at the store.", "Thank you for taking such good care of my kids."],
            note: "Many people help us every day without much thanks. Today, write a note to one of them."
        ),
        ChallengeDay(
            topic: "Someone You Miss",
            prompt: "Who from your past deserves a thank-you you never got to say?",
            pointers: ["Think of someone you have lost touch with.", "Write what you wish you had said.", "Let it be gentle and honest."],
            examples: ["Thank you for being my first real friend.", "Thank you for giving me my first job.", "Thank you for teaching me to be brave."],
            note: "Some thank-yous are long overdue. Writing one down can feel warm and meaningful, whether or not you send it."
        ),
        ChallengeDay(
            topic: "Thank Yourself",
            prompt: "What would you thank yourself for in a short note?",
            pointers: ["Think about what you have handled lately.", "Speak to yourself like a good friend would.", "Include something you are proud of."],
            examples: ["I thank myself for not giving up this year.", "I thank myself for taking time to rest.", "I thank myself for finishing this challenge."],
            note: "You deserve thanks too. End this challenge by writing a kind note to the person who showed up every day: you."
        ),
    ]

    // MARK: - 14-Day Kindness

    private static let kindness14Days: [ChallengeDay] = [
        ChallengeDay(
            topic: "Kind Words",
            prompt: "Who could you give a sincere compliment to today?",
            pointers: ["Choose something real you admire.", "Be specific rather than general.", "Say it in person or send a message."],
            examples: ["I told my coworker her presentation was really clear.", "I thanked the barista for remembering my order.", "I told my partner I love how patient they are."],
            note: "A kind word costs nothing and can stay with someone all day. Today, share one honest compliment and notice how it feels."
        ),
        ChallengeDay(
            topic: "Small Favors",
            prompt: "What small favor could you do for someone without being asked?",
            pointers: ["Look for small needs around you.", "Keep it simple and quick.", "Do it without expecting anything back."],
            examples: ["I took out the trash before my roommate had to.", "I held the elevator for a neighbor.", "I made an extra cup of tea for my mom."],
            note: "Little favors show people that you notice them. Today, find one small way to make someone's day easier."
        ),
        ChallengeDay(
            topic: "Listening Well",
            prompt: "Who could use someone to really listen to them today?",
            pointers: ["Put your phone away during the conversation.", "Ask a follow-up question.", "Listen to understand, not to reply."],
            examples: ["I called my grandma and let her tell me about her week.", "I listened to my friend vent without giving advice.", "I asked my child about their day and really listened."],
            note: "Being heard is a gift. Today, give someone your full attention for a few minutes."
        ),
        ChallengeDay(
            topic: "Kindness Within",
            prompt: "How can you be gentle with yourself today?",
            pointers: ["Notice how you talk to yourself.", "Give yourself one small break.", "Treat yourself like a good friend."],
            examples: ["I let myself rest without feeling guilty.", "I forgave myself for a mistake at work.", "I made my favorite dinner just for me."],
            note: "Kindness includes you. Today, offer yourself the same warmth you give to others."
        ),
        ChallengeDay(
            topic: "Random Acts",
            prompt: "What is a simple, surprising kindness you could do for a stranger?",
            pointers: ["Keep it small and safe.", "Think about everyday places you visit.", "It does not need to cost money."],
            examples: ["I left a kind note on a library book.", "I let someone go ahead of me in line.", "I helped a tourist find their way."],
            note: "Small surprises can brighten a stranger's day. Today, try one and see how it changes yours too."
        ),
        ChallengeDay(
            topic: "Reach Out",
            prompt: "Who have you not talked to in a while that you could check in on?",
            pointers: ["Think of an old friend or relative.", "A short message is enough.", "Let them know you thought of them."],
            examples: ["I texted my college roommate to say hi.", "I called my aunt just to catch up.", "I sent an old coworker a funny photo that reminded me of her."],
            note: "A simple hello can mean a lot to someone. Today, reach out to one person you miss."
        ),
        ChallengeDay(
            topic: "Share Credit",
            prompt: "Who helped you recently that deserves some recognition?",
            pointers: ["Think of help that went unnoticed.", "Mention it to them or to others.", "Be specific about what they did."],
            examples: ["I thanked my teammate in our group chat for her idea.", "I told my boss how much my coworker helped me.", "I thanked my brother for fixing my bike."],
            note: "Giving credit is a quiet kind of kindness. Today, make sure someone knows their help mattered."
        ),
        ChallengeDay(
            topic: "Patience Practice",
            prompt: "Where could a little extra patience make a difference today?",
            pointers: ["Think about moments that usually frustrate you.", "Take a breath before reacting.", "Assume good intentions."],
            examples: ["I waited calmly while my dad learned a new app.", "I stayed kind on a long customer service call.", "I gave my kids extra time to get ready."],
            note: "Patience is kindness in slow motion. Today, try to offer a little more of it than usual."
        ),
        ChallengeDay(
            topic: "Giving Freely",
            prompt: "What could you share or give away to someone who would enjoy it?",
            pointers: ["Look for things you no longer use.", "Sharing time or skills counts too.", "Think about who would enjoy it most."],
            examples: ["I gave a book I loved to a friend.", "I donated warm clothes I no longer wear.", "I shared my garden tomatoes with my neighbor."],
            note: "Giving something away can feel just as good as receiving. Today, share something with someone who will appreciate it."
        ),
        ChallengeDay(
            topic: "Kind Messages",
            prompt: "How could you spread kindness online or by message today?",
            pointers: ["Leave an encouraging comment.", "Send a thank-you message.", "Share something uplifting."],
            examples: ["I left a kind review for a small local shop.", "I sent my friend a message cheering her on.", "I commented something supportive on a friend's post."],
            note: "Kindness travels well through screens too. Today, use your phone to lift someone up."
        ),
        ChallengeDay(
            topic: "Community Care",
            prompt: "What could you do to care for your neighborhood or a shared space?",
            pointers: ["Notice small things that need attention.", "Keep it simple and safe.", "Invite a friend if you like."],
            examples: ["I picked up litter on my walk.", "I wiped down the shared kitchen at work.", "I returned a stray shopping cart."],
            note: "Shared spaces belong to all of us. Today, do one small thing to care for a place you share with others."
        ),
        ChallengeDay(
            topic: "Forgive Gently",
            prompt: "Is there a small grudge you are ready to let go of?",
            pointers: ["Start with something small.", "Forgiving does not mean forgetting.", "Notice how it feels to set it down."],
            examples: ["I let go of being annoyed at my friend for canceling.", "I stopped replaying an old argument with my sister.", "I forgave a coworker for a careless comment."],
            note: "Letting go of a small grudge can make room for lighter feelings. Today, see if there is one you are ready to release."
        ),
        ChallengeDay(
            topic: "Notice Kindness",
            prompt: "What kindness did you notice someone else do this week?",
            pointers: ["Think about things you saw or heard.", "Notice kindness toward others, not only you.", "Write how it made you feel."],
            examples: ["I saw a teen help an older man with his groceries.", "My coworker brought snacks for the whole team.", "I watched a driver stop to let a family cross the street."],
            note: "Kindness is all around us when we look for it. Today, notice and celebrate someone else's."
        ),
        ChallengeDay(
            topic: "Keep Going",
            prompt: "Which act of kindness from these two weeks would you like to keep doing?",
            pointers: ["Look back at the past days.", "Pick one that felt natural.", "Think about how to make it a habit."],
            examples: ["I want to keep checking in on old friends.", "I want to keep giving honest compliments.", "I want to keep being patient with myself."],
            note: "You have spent two weeks practicing kindness. Today, choose one act to carry forward into your everyday life."
        ),
    ]

    // MARK: - 7-Day Fresh Start

    private static let freshStart7Days: [ChallengeDay] = [
        ChallengeDay(
            topic: "Clear Space",
            prompt: "What is one small space you could tidy to feel lighter?",
            pointers: ["Pick something you can finish in ten minutes.", "A drawer or desk is a great start.", "Notice how you feel afterward."],
            examples: ["I cleared off my nightstand.", "I sorted the pile of mail by the door.", "I cleaned out my bag."],
            note: "A fresh start often begins with a little space. Clearing one small area can help your mind feel clearer too."
        ),
        ChallengeDay(
            topic: "Let Go",
            prompt: "What is something you are ready to let go of?",
            pointers: ["It could be a thought, habit, or object.", "Be gentle with yourself.", "Write why you are ready."],
            examples: ["I am letting go of comparing myself to others online.", "I am letting go of an old shirt I never wear.", "I am letting go of a worry I cannot control."],
            note: "Letting go makes room for something new. Today, name one thing you are ready to release."
        ),
        ChallengeDay(
            topic: "Fresh Intentions",
            prompt: "What intention would you like to carry into this week?",
            pointers: ["Keep it short and positive.", "Focus on how you want to feel.", "Write it somewhere you will see it."],
            examples: ["I want to be more present with my family.", "I want to move my body every day.", "I want to speak kindly to myself."],
            note: "An intention is a gentle guide for your days. Choose one that feels meaningful and doable."
        ),
        ChallengeDay(
            topic: "Tiny Habits",
            prompt: "What tiny habit would make your days a little better?",
            pointers: ["Make it small enough to do easily.", "Attach it to something you already do.", "Start today."],
            examples: ["I will drink a glass of water after brushing my teeth.", "I will stretch for two minutes after waking up.", "I will write one line in my journal before bed."],
            note: "Small habits add up over time. Today, choose one tiny change and try it out."
        ),
        ChallengeDay(
            topic: "Good Energy",
            prompt: "Who or what gives you energy, and how can you make more room for it?",
            pointers: ["Think about people, places, and activities.", "Notice what leaves you feeling lighter.", "Plan one small way to add more of it."],
            examples: ["Walks with my dog give me energy, so I will take a longer one.", "Calls with my best friend lift me up.", "Cooking new recipes makes me happy."],
            note: "Knowing what fills you up helps you plan your days with care. Today, make a little more room for it."
        ),
        ChallengeDay(
            topic: "Kind Reset",
            prompt: "What would you say to yourself as encouragement for a fresh start?",
            pointers: ["Write as if to a dear friend.", "Acknowledge what you have been through.", "End with something hopeful."],
            examples: ["I have done hard things, and I can do this too.", "It is okay to begin again as many times as I need.", "I am proud of myself for trying."],
            note: "Encouragement works best when it comes from within. Today, write yourself a few kind words for the road ahead."
        ),
        ChallengeDay(
            topic: "First Steps",
            prompt: "What first step can you take today toward something you want?",
            pointers: ["Choose one goal that matters to you.", "Make the step small and clear.", "Do it today if you can."],
            examples: ["I signed up for a beginner yoga class.", "I wrote the first page of my story.", "I asked a friend to join me for weekly walks."],
            note: "Every new chapter starts with a single step. End this week by taking one toward something you care about."
        ),
    ]

    // MARK: - 21-Day Happiness

    private static let happiness21Days: [ChallengeDay] = [
        ChallengeDay(
            topic: "Morning Moments",
            prompt: "What made this morning pleasant, even a little?",
            pointers: ["Think about your first hour awake.", "Small moments count.", "Notice sights, sounds, and smells."],
            examples: ["I enjoyed the quiet before everyone else woke up.", "I had warm toast with butter.", "Birds singing outside my window."],
            note: "How we notice our mornings can color the rest of the day. Start this challenge by finding something good in yours."
        ),
        ChallengeDay(
            topic: "Favorite Foods",
            prompt: "What did you eat recently that you really enjoyed?",
            pointers: ["Think about taste, smell, and texture.", "Who made it or shared it with you?", "Remember where you were."],
            examples: ["My grandma's soup recipe.", "I ate a perfectly ripe peach.", "I shared tacos with friends after work."],
            note: "Food brings comfort and connection. Today, savor the memory of a meal you loved."
        ),
        ChallengeDay(
            topic: "Good Music",
            prompt: "Which song lifts your mood, and why?",
            pointers: ["Think of a song you love to play.", "Recall a memory tied to it.", "Play it today if you can."],
            examples: ["An old song that reminds me of summer road trips.", "A song my best friend and I always sing together.", "A calm piano piece I listen to while I cook."],
            note: "Music can carry us straight to a good feeling. Today, appreciate a song that brings you joy."
        ),
        ChallengeDay(
            topic: "Fresh Air",
            prompt: "What did you notice the last time you stepped outside?",
            pointers: ["Think about the sky, trees, or weather.", "Notice the sounds around you.", "Step outside now if you can."],
            examples: ["I noticed the sky turn a soft pink at sunset.", "I smelled fresh-cut grass in the air.", "I heard kids laughing in the park."],
            note: "The outdoors offers small gifts every day. Today, take a moment to notice them."
        ),
        ChallengeDay(
            topic: "Cozy Corners",
            prompt: "Where do you feel most relaxed at home?",
            pointers: ["Picture your favorite spot.", "Describe what makes it cozy.", "Spend a few minutes there today."],
            examples: ["My reading chair by the window.", "My bed with fresh sheets.", "The back steps where I drink my tea."],
            note: "Having a calm place to rest is something to be thankful for. Today, enjoy your favorite corner."
        ),
        ChallengeDay(
            topic: "Shared Laughter",
            prompt: "What made you laugh recently?",
            pointers: ["Think of funny moments with others.", "A silly video or joke counts.", "Write it down so you can smile again later."],
            examples: ["My dog chasing his tail for a full minute.", "My friend's terrible impression of our teacher.", "A typo in a group chat that had us all laughing."],
            note: "Laughter lightens even busy days. Today, remember a moment that made you laugh out loud."
        ),
        ChallengeDay(
            topic: "Kind Strangers",
            prompt: "Did a stranger make your day a little brighter lately?",
            pointers: ["Think of small kindnesses in public.", "A smile or kind word counts.", "Notice how it felt."],
            examples: ["Someone held the door when my hands were full.", "A cashier complimented my jacket.", "A driver waved me into traffic."],
            note: "Strangers can surprise us with kindness. Today, appreciate one who made your day a bit better."
        ),
        ChallengeDay(
            topic: "Favorite Things",
            prompt: "What object do you own that always makes you smile?",
            pointers: ["Look around your space.", "Think about where it came from.", "Write why it matters to you."],
            examples: ["A mug my niece painted for me.", "My old, comfy sweater.", "A photo from my best vacation."],
            note: "Some objects hold happy memories. Today, notice one that brings you joy."
        ),
        ChallengeDay(
            topic: "Little Wins",
            prompt: "What small win did you have today?",
            pointers: ["Tiny wins count just as much.", "Think about tasks you finished.", "Celebrate yourself a little."],
            examples: ["I finally replied to all my emails.", "I made my bed this morning.", "I tried a new recipe and it worked."],
            note: "Small wins add up to a good day. Today, give yourself credit for one."
        ),
        ChallengeDay(
            topic: "Stories You Love",
            prompt: "What book, show, or film brought you joy?",
            pointers: ["Think of something you return to often.", "Name a favorite character or scene.", "Share why it stays with you."],
            examples: ["A cozy mystery series I read every winter.", "A cartoon I loved as a kid.", "A film that always makes me cry happy tears."],
            note: "Stories let us laugh, dream, and feel less alone. Today, appreciate one that means something to you."
        ),
        ChallengeDay(
            topic: "Animal Friends",
            prompt: "What animal has brought joy to your life?",
            pointers: ["Think of pets, past or present.", "Wildlife and neighborhood animals count too.", "Recall a favorite moment."],
            examples: ["My cat curling up on my lap every evening.", "The ducks at the pond near my office.", "My childhood dog who followed me everywhere."],
            note: "Animals have a way of making life feel simpler. Today, remember one that made you smile."
        ),
        ChallengeDay(
            topic: "Seasons Change",
            prompt: "What do you love about the current season?",
            pointers: ["Think about weather, food, and traditions.", "Notice what you see outside.", "Name one thing you look forward to each year."],
            examples: ["Crunchy leaves under my shoes.", "I love long summer evenings.", "I enjoy warm drinks on cold mornings."],
            note: "Every season has its own small pleasures. Today, notice what you love about this one."
        ),
        ChallengeDay(
            topic: "Happy Memories",
            prompt: "What childhood memory still makes you smile?",
            pointers: ["Picture a happy day from when you were young.", "Recall who was there.", "Notice the details you remember."],
            examples: ["Building forts out of blankets with my brother.", "Summer days at the lake with my cousins.", "Baking cookies with my mom."],
            note: "Happy memories stay with us for a reason. Today, revisit one and let it warm your day."
        ),
        ChallengeDay(
            topic: "Helping Hands",
            prompt: "Who helped you recently, even in a small way?",
            pointers: ["Think about the past few days.", "Small help counts.", "Consider thanking them."],
            examples: ["My partner made dinner when I was tired.", "A coworker helped me fix a problem.", "My neighbor lent me a ladder."],
            note: "We all rely on others in big and small ways. Today, notice the people who lend a hand."
        ),
        ChallengeDay(
            topic: "Quiet Time",
            prompt: "When did you enjoy a peaceful moment this week?",
            pointers: ["Think of a time you felt calm.", "Where were you, and what were you doing?", "Try to make room for another one today."],
            examples: ["Sitting in my car before going into work.", "I took a slow walk with no music.", "I drank tea while the house was quiet."],
            note: "Quiet moments help us recharge. Today, appreciate a peaceful pause."
        ),
        ChallengeDay(
            topic: "Something New",
            prompt: "What new thing did you learn or try recently?",
            pointers: ["Big or small both count.", "Think about skills, places, or foods.", "Notice how it felt to try."],
            examples: ["I learned how to make bread.", "I visited a new coffee shop.", "I tried a dance class for the first time."],
            note: "Trying new things keeps life interesting. Today, celebrate something new you experienced."
        ),
        ChallengeDay(
            topic: "Your Senses",
            prompt: "What did you see, hear, or smell today that you enjoyed?",
            pointers: ["Go through each sense one at a time.", "Notice small details.", "Pause and take in your surroundings now."],
            examples: ["I loved the smell of fresh laundry.", "I saw sunlight on the kitchen floor.", "I heard rain tapping on the window."],
            note: "Our senses connect us to the world around us. Today, notice the small pleasures they bring."
        ),
        ChallengeDay(
            topic: "Good Conversations",
            prompt: "What conversation made you feel connected lately?",
            pointers: ["Think of a talk that stayed with you.", "Recall what made it special.", "Consider telling the person."],
            examples: ["A long call with my sister about our favorite memories.", "I chatted with a new coworker who has the same hobby.", "A late-night talk with my partner."],
            note: "Good conversations help us feel seen. Today, appreciate one that meant something to you."
        ),
        ChallengeDay(
            topic: "Comfort Rituals",
            prompt: "What small ritual makes your day feel cozy?",
            pointers: ["Think about routines you enjoy.", "Morning or evening rituals both count.", "Write why it matters to you."],
            examples: ["Lighting a candle while I read.", "I make coffee the slow way on weekends.", "Calling my mom every Sunday."],
            note: "Small rituals give our days rhythm and comfort. Today, appreciate one that you love."
        ),
        ChallengeDay(
            topic: "Moments of Pride",
            prompt: "What did you do recently that you feel good about?",
            pointers: ["Think about effort as well as results.", "Small moments count.", "Let yourself feel proud."],
            examples: ["I spoke up in a meeting.", "I kept my promise to call my friend.", "I finished a project I had been putting off."],
            note: "Feeling good about our choices is a quiet kind of happiness. Today, notice something you are proud of."
        ),
        ChallengeDay(
            topic: "Joy Ahead",
            prompt: "What little things will you keep appreciating after this challenge?",
            pointers: ["Look back at the past three weeks.", "Pick a few favorites.", "Think about how to keep noticing them."],
            examples: ["I will keep noticing the sky on my walks.", "I will keep savoring my morning coffee.", "I will keep writing down funny moments."],
            note: "You have spent three weeks noticing the little things. Today, choose a few to keep appreciating every day."
        ),
    ]

    // MARK: - 30-Day Self-Care

    private static let selfCare30Days: [ChallengeDay] = [
        ChallengeDay(
            topic: "Gentle Start",
            prompt: "How would you like to feel at the end of these 30 days?",
            pointers: ["Think about how you want your days to feel.", "Keep it simple and kind.", "There is no wrong answer."],
            examples: ["I want to feel more rested.", "I want to feel more at ease in my own skin.", "I want to feel like I have time for myself."],
            note: "Self-care looks different for everyone. Today, set a gentle hope for the month ahead."
        ),
        ChallengeDay(
            topic: "Rest Well",
            prompt: "What helps you wind down at the end of the day?",
            pointers: ["Think about what makes you feel relaxed.", "Notice what keeps you up.", "Choose one thing to try tonight."],
            examples: ["I read a few pages of a book.", "I take a warm shower.", "Putting my phone in another room."],
            note: "Rest is a simple way to care for yourself. Tonight, give yourself a calm end to the day."
        ),
        ChallengeDay(
            topic: "Nourish Yourself",
            prompt: "What meal or snack makes you feel cared for?",
            pointers: ["Think about foods you enjoy.", "Notice how you feel after eating.", "Make or enjoy it this week."],
            examples: ["I love a big bowl of soup on a cold day.", "I feel cared for with fresh fruit and yogurt.", "A home-cooked meal with my family."],
            note: "Food is one of the ways we look after ourselves. Today, enjoy something that feels nourishing to you."
        ),
        ChallengeDay(
            topic: "Move Gently",
            prompt: "What kind of movement do you enjoy most?",
            pointers: ["Any movement counts.", "Choose something that feels fun.", "Try a few minutes today."],
            examples: ["Dancing around my kitchen.", "I enjoy a slow walk around the block.", "Stretching while I watch TV."],
            note: "Moving your body can be playful and kind. Today, find a way to move that you enjoy."
        ),
        ChallengeDay(
            topic: "Screen Breaks",
            prompt: "When could you take a short break from your phone today?",
            pointers: ["Pick a time that feels doable.", "Fill it with something you enjoy.", "Notice how it feels."],
            examples: ["I can skip my phone during breakfast.", "On my walk home.", "The first half hour after I wake up."],
            note: "A little time away from screens can feel refreshing. Today, give yourself a short break."
        ),
        ChallengeDay(
            topic: "Cozy Comforts",
            prompt: "What makes you feel cozy and safe?",
            pointers: ["Think about textures, smells, and sounds.", "Picture your coziest moment.", "Add one cozy thing to today."],
            examples: ["I wrap up in a soft blanket.", "I light my favorite candle.", "I wear warm socks fresh from the dryer."],
            note: "Comfort is a form of care. Today, surround yourself with something cozy."
        ),
        ChallengeDay(
            topic: "Healthy Boundaries",
            prompt: "Where could a gentle no give you more room today?",
            pointers: ["Think about what drains your time or energy.", "A kind no can still be warm.", "Start small."],
            examples: ["I said no to an extra task at work.", "I skipped a late plan so I could rest.", "I asked for time before answering a request."],
            note: "Boundaries protect your time and energy. Today, notice where a gentle no could help."
        ),
        ChallengeDay(
            topic: "Nature Time",
            prompt: "Where could you spend a few minutes outside this week?",
            pointers: ["A park, garden, or balcony all count.", "Leave your phone in your pocket.", "Notice what you see and hear."],
            examples: ["The park near my office at lunch.", "My back porch in the morning.", "A trail I have been meaning to try."],
            note: "Time outdoors can feel grounding. Today, plan a few minutes in nature."
        ),
        ChallengeDay(
            topic: "Creative Play",
            prompt: "What creative activity have you been missing?",
            pointers: ["Think about what you loved as a kid.", "It does not need to be good.", "Give it ten minutes today."],
            examples: ["I miss drawing in a sketchbook.", "I want to play the guitar again.", "I would like to try a new recipe for fun."],
            note: "Creativity is for everyone, not just artists. Today, make something just for the joy of it."
        ),
        ChallengeDay(
            topic: "Kind Self-Talk",
            prompt: "What would you say to a friend who felt the way you do today?",
            pointers: ["Notice how you feel right now.", "Write as you would to someone you love.", "Read it back to yourself."],
            examples: ["I would tell them it is okay to feel tired, and they are doing their best.", "I would remind them they do not have to have it all figured out.", "I would say they have gotten through hard days before."],
            note: "We are often kinder to friends than to ourselves. Today, turn that kindness inward."
        ),
        ChallengeDay(
            topic: "Tidy Space",
            prompt: "What small corner could you tidy to make your space feel calmer?",
            pointers: ["Choose one small area.", "Set a timer for ten minutes.", "Enjoy the result."],
            examples: ["My desk at work.", "The shelf by my bed.", "I could clear the kitchen counter."],
            note: "A tidy space can make it easier to relax. Today, give one corner a little care."
        ),
        ChallengeDay(
            topic: "Treat Yourself",
            prompt: "What small treat would make today feel special?",
            pointers: ["Keep it simple.", "It does not need to cost much.", "Enjoy it without guilt."],
            examples: ["A fancy coffee on my way to work.", "I will take a bubble bath with music.", "Fresh flowers for my table."],
            note: "Small treats remind us that we matter. Today, give yourself one."
        ),
        ChallengeDay(
            topic: "Deep Breaths",
            prompt: "When during the day could you pause for a few slow breaths?",
            pointers: ["Pick a moment you can easily remember.", "Breathe in slowly and out even slower.", "Notice how you feel afterward."],
            examples: ["Before I open my laptop in the morning.", "While waiting for my coffee.", "Before I walk into my home after work."],
            note: "A few slow breaths can be a gentle reset. Today, find a moment to pause and breathe."
        ),
        ChallengeDay(
            topic: "Connect Often",
            prompt: "Who could you reach out to just to say hello?",
            pointers: ["Think of someone who makes you feel good.", "A short message is enough.", "Let it be easy."],
            examples: ["My best friend from school.", "My grandpa.", "I could message a coworker who moved away."],
            note: "Connection is part of caring for yourself. Today, reach out to someone you enjoy."
        ),
        ChallengeDay(
            topic: "Halfway Check",
            prompt: "What has felt good so far in this challenge?",
            pointers: ["Look back at the past two weeks.", "Notice what you want to keep.", "Let go of anything that did not fit."],
            examples: ["I liked taking breaks from my phone.", "I enjoyed my evening routine.", "I felt good reaching out to friends."],
            note: "You are halfway through. Today, notice what has been working for you."
        ),
        ChallengeDay(
            topic: "Morning Routine",
            prompt: "What would make your mornings feel a little easier?",
            pointers: ["Think about what usually feels rushed.", "Prepare one thing the night before.", "Add a small moment of calm."],
            examples: ["Laying out my clothes the night before.", "I could wake up ten minutes earlier.", "Drinking my coffee before checking messages."],
            note: "A gentle morning can set the tone for your day. Today, plan one small change."
        ),
        ChallengeDay(
            topic: "Evening Calm",
            prompt: "How would you like to spend the last hour of your day?",
            pointers: ["Think about what helps you relax.", "Lower the lights if you can.", "Keep it simple."],
            examples: ["I would read in bed.", "I would journal a few lines.", "I would listen to calm music."],
            note: "The end of the day is a chance to slow down. Tonight, make your last hour feel calm and kind."
        ),
        ChallengeDay(
            topic: "Curious Mind",
            prompt: "What topic would you love to learn more about?",
            pointers: ["Think about what makes you curious.", "Find one short article or video.", "Learn just for fun."],
            examples: ["I want to learn how bees make honey.", "The history of my hometown.", "I would love to grow herbs indoors."],
            note: "Learning something new can be a joyful form of self-care. Today, follow your curiosity."
        ),
        ChallengeDay(
            topic: "Letting Go",
            prompt: "What worry could you set down for today?",
            pointers: ["Name the worry on paper.", "Ask if it is in your control.", "Give yourself permission to rest from it."],
            examples: ["I am setting down my worry about next week's meeting.", "I am letting go of what others might think.", "I am putting aside my to-do list for tonight."],
            note: "Some worries can wait. Today, give yourself a break from one of them."
        ),
        ChallengeDay(
            topic: "Body Thanks",
            prompt: "What part of your body would you like to thank today?",
            pointers: ["Think about what your body does for you.", "Focus on appreciation, not appearance.", "Be kind and specific."],
            examples: ["My feet for carrying me all day.", "My arms for hugging the people I love.", "My eyes for letting me read."],
            note: "Your body works hard for you. Today, offer it a little gratitude."
        ),
        ChallengeDay(
            topic: "Music Break",
            prompt: "Which songs make you feel like yourself?",
            pointers: ["Make a short playlist.", "Include songs from different times in your life.", "Listen to it today."],
            examples: ["The songs I loved in high school.", "My favorite road trip album.", "I have a calm playlist for rainy days."],
            note: "Music can bring us back to ourselves. Today, enjoy a few songs that feel like you."
        ),
        ChallengeDay(
            topic: "Slow Down",
            prompt: "Where could you slow down and do one thing at a time today?",
            pointers: ["Pick an everyday task.", "Give it your full attention.", "Notice the details."],
            examples: ["Eating lunch without my phone.", "I can wash the dishes slowly.", "I can walk without rushing."],
            note: "Doing one thing at a time can make a day feel less hurried. Today, try it with one small task."
        ),
        ChallengeDay(
            topic: "Asking for Help",
            prompt: "What is one thing you could ask someone to help you with?",
            pointers: ["Think about what feels heavy right now.", "Pick someone you trust.", "Remember that people often like to help."],
            examples: ["I asked my partner to cook dinner tonight.", "I asked a coworker to review my work.", "I asked a friend to walk with me."],
            note: "Asking for help is a strength, not a weakness. Today, let someone lend you a hand."
        ),
        ChallengeDay(
            topic: "Celebrate Wins",
            prompt: "What have you accomplished lately that deserves a celebration?",
            pointers: ["Think about big and small wins.", "Effort counts as much as results.", "Celebrate in a way that feels good."],
            examples: ["I finished a hard week at work.", "I kept up with this challenge.", "I finally fixed the leaky faucet."],
            note: "Celebrating wins helps us notice our progress. Today, give yourself some credit."
        ),
        ChallengeDay(
            topic: "Future Dreams",
            prompt: "What is something you dream of doing someday?",
            pointers: ["Let yourself dream freely.", "Write what draws you to it.", "Think of one tiny step toward it."],
            examples: ["I dream of visiting the ocean in Portugal.", "I want to write a children's book.", "I would love to learn to play the piano."],
            note: "Dreams give us something to look forward to. Today, spend a few minutes with one of yours."
        ),
        ChallengeDay(
            topic: "Simple Joys",
            prompt: "What simple thing brings you joy every time?",
            pointers: ["Think about everyday moments.", "Notice what makes you smile.", "Make time for it today."],
            examples: ["I love the first warm day of spring.", "Clean sheets on my bed.", "I always enjoy a good cup of tea."],
            note: "Simple joys are always within reach. Today, make room for one of yours."
        ),
        ChallengeDay(
            topic: "Forgive Yourself",
            prompt: "What could you forgive yourself for today?",
            pointers: ["Start with something small.", "Speak to yourself kindly.", "Remember that everyone makes mistakes."],
            examples: ["I forgive myself for missing my workout.", "I forgive myself for snapping when I was tired.", "I forgive myself for not having it all together."],
            note: "Forgiving yourself makes room to move forward. Today, offer yourself a little grace."
        ),
        ChallengeDay(
            topic: "Your Values",
            prompt: "What matters most to you right now?",
            pointers: ["Think about what guides your choices.", "Name two or three values.", "Notice where they show up in your life."],
            examples: ["I value family, honesty, and kindness.", "I care most about learning and adventure.", "I value health and time with friends."],
            note: "Knowing what matters helps you care for yourself in meaningful ways. Today, name the values that guide you."
        ),
        ChallengeDay(
            topic: "Your Toolkit",
            prompt: "Which self-care ideas from this month will you keep?",
            pointers: ["Look back at the past days.", "Pick the ones that felt best.", "Write them down somewhere easy to find."],
            examples: ["I will keep my evening walks and screen breaks.", "I will keep calling a friend every week.", "Treating myself to fresh flowers."],
            note: "You have tried many ways to care for yourself this month. Today, gather your favorites into a simple toolkit."
        ),
        ChallengeDay(
            topic: "Looking Forward",
            prompt: "What promise would you like to make to yourself going forward?",
            pointers: ["Keep it kind and realistic.", "Focus on how you want to treat yourself.", "Revisit it when you need a reminder."],
            examples: ["I promise to rest without guilt.", "I promise to keep making time for what I love.", "I promise to be patient with myself."],
            note: "This challenge is ending, but caring for yourself goes on. Today, make yourself a gentle promise for the days ahead."
        ),
    ]
}
