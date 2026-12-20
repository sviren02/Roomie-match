# Roomie-match

**Find a roommate you can actually live with for a year.**

Roomie-match is a small web app for students choosing who to share a hostel room with. You describe how you live, it compares that with your batchmates, and it shows your top 5 matches with the reasons behind each one.

**Live site:** https://sviren02.github.io/Roomie-match/

## How to use it

1. **My details:** fill in the form and submit. You need the class code for your first submission. Your passcode is then shown to you: the first 3 letters of your name and 3 random digits, for example `pri482`. Note it down.
2. **Best match:** see your top 5, what you match on and what to talk about first.
3. **Pick:** agree with the person, then pick them. They see the request when they sign in and open Best match, where they accept or decline. No email or message is sent, so tell them to check.
4. **Roomies:** once accepted, you both leave the pool and appear here as a pair.

You can sign in with your Roll No and passcode and edit your details as often as you like. Either roommate can cancel a pairing, which puts both back in the pool.

## What it looks at

| Area | Factors |
|---|---|
| Sleep | Bedtime, wake-up time, lights and screens, snoring, alarms |
| Study | Where you study, noise, late calls and group work |
| Cleanliness | Tidiness, cleaning routine |
| Room | Temperature, music and videos, food, sharing belongings |
| People | Friends visiting, overnight guests, social energy, friendship expectations, weekends |
| Habits | Smoking and vaping, drinking |
| Living together | Handling disagreements, splitting expenses |
| Preferences | Division (A, B or C) and hometown |

Every field must be filled before an entry can be submitted. There is also a section on hobbies, free time, plans during and after the MBA, and favourite sports leagues (pick as many as you follow, with a team for each). It helps start a conversation and **never changes the score**.

## How matching works

- You are only matched with people of the same gender.
- For each factor you say how much it matters: **Don't care** (not counted), **Nice to have** (weight 1), **Very important** (weight 3) or **Dealbreaker** (weight 5).
- For some habits you also say the most you would accept in a roommate. For the others, closer answers score higher.
- Fit is checked in both directions: how well they suit you, and how well you suit them. The score is 70% the average of the two and 30% the lower one, so a one-sided match does not look better than it is.
- A clash on a dealbreaker flags the person and ranks them below everyone without one.

| Score | Meaning |
|---|---|
| 85 and above | Strong match |
| 70 to 84 | Workable with ground rules |
| Below 70 | Risky for a full year |

The score compares what people say about themselves. It helps you shortlist, but it does not replace a conversation.

## When a pairing locks

A pairing locks only when **both people pick each other**. All of these must be true:

- Both have submitted, are of the same gender and are not the same person.
- Neither is already paired or has ticked "I already have a roommate".
- Each confirms with their own passcode.

A one-sided pick is only a request: nobody leaves the pool, and it can be withdrawn or declined. You can have one request out at a time. Once a pair locks, other requests to or from either person are dropped. **Undoing a pair needs both partners:** each asks from Best match, and until both have, they stay paired. Deleting an entry also releases anyone paired with it. A dealbreaker clash is flagged but does not block a pairing.

## Privacy

- **Classmates of your gender who register can see the details you enter.** Only add what you are comfortable sharing.
- **The Roomies page is public.** It shows names and Roll Nos of pairs, never answers or reasons.
- Passcodes are stored hashed. There is no lockout after wrong tries, and a generated passcode has only 1,000 possibilities for a given name, so someone determined could guess one. Do not enter anything you would mind a stranger editing or reading.
- The website cannot read the database tables directly. It goes through a few server functions that check the passcode or class code.

## Built with

- A single `index.html` file: plain HTML, CSS and JavaScript, with no build step
- [Supabase](https://supabase.com) (Postgres) for the shared database
- GitHub Pages for hosting

The Supabase URL and publishable key in `index.html` are meant to be public. The secret and `service_role` keys must never be added to this repository.

If the two Supabase values in `index.html` are left empty, the app runs in **demo mode**: entries stay in the browser and made-up classmates are shown.

## For the organiser

- **Share the class code privately.** Do not write it in this repository.
- **Forgotten passcode or wrong registration:** delete that row in the Supabase `profiles` table, and the person can submit again.
- **Roll numbers** are 3 digits and must be unique across all divisions.
- **Inactivity:** a free Supabase project can pause after about a week without use. Restore it from the Supabase dashboard.

## Set up your own copy

1. Create a free project at [supabase.com](https://supabase.com).
2. Open [`setup.sql`](setup.sql), replace `CHANGE-ME` with your class code, and run it once in the Supabase **SQL Editor**. Do not commit your real code.
3. Put your project URL and publishable key in the `SUPABASE_URL` and `SUPABASE_KEY` line of `index.html`.
4. In your GitHub repository, open **Settings → Pages** and deploy from the `main` branch.
