# Roomie-match

**Find a roommate you can actually live with for a year.**

Roomie-match is a web app for one class group choosing who to share a room with. You describe how you live, it compares that with your classmates, and it shows your top 5 matches with the reasons behind each one.

**Live site:** https://sviren02.github.io/Roomie-match/

## Contents

- [How to use it](#how-to-use-it)
- [The whole flow in one picture](#the-whole-flow-in-one-picture)
- [Rules for picking a roommate](#rules-for-picking-a-roommate)
- [Signing in and lockout](#signing-in-and-lockout)
- [What it looks at](#what-it-looks-at)
- [How matching works](#how-matching-works)
- [Privacy and limits](#privacy-and-limits)
- [For the organiser](#for-the-organiser)
- [How it is built](#how-it-is-built)
- [Set up your own copy](#set-up-your-own-copy)

## How to use it

1. **My details:** fill in **every field** and press Submit. The class code is `SPJ-023` and is filled in for you. If you already have a roommate, tick **I already have a roommate** instead and skip the questions: you give your name, gender, division and Roll No, plus your roommate's name and Roll No.
2. **Note your passcode.** It is created for you: the first 3 letters of your name and 3 random digits, for example `pri482`.
3. **Best match:** see your top 5, what you match on and what to talk about first. Press **View their full profile and answers** on any card for a compact, colour-coded summary of everything that person filled in: green where they fit you, amber where they are close, red where they clash, and grey for plain information. Hobbies and leagues you share are green. A dealbreaker is marked on its tile. After you are paired, the same link stays on your pairing card, so you can still read your roomie's full profile and answers. Only the two of you see each other's profile this way.
4. **Pick one person.** If they do not reply, withdraw the request from Best match and pick someone else.
5. **They respond.** They sign in, open Best match and press Accept or Decline. No email or message is sent, so tell them to check.
6. **Roomies:** once accepted, you both leave the pool and appear as a pair, in the Men or Women section.

You can sign in with your Roll No and passcode and edit your details as often as you like.

## The whole flow in one picture

Every path a student can take: signing in, naming an existing roommate, sending and answering requests, withdrawing, and undoing a locked match.

![Flowchart of every path through Roommate Match](flowchart.png)

## Rules for picking a roommate

| Situation | What happens |
|---|---|
| You pick someone | A request is sent. You are both still in the pool |
| You want to pick someone else while it is open | Withdraw it first |
| They do not reply | Withdraw it from Best match. You are free to pick anyone who has not declined you |
| You receive a request while yours is open | You can decline it. To accept it, withdraw yours first |
| They accept | The pair locks and you both leave the pool. Other requests to either of you are dropped |
| They decline | You can pick someone else, but cannot ask that person again. They can still pick you later |
| They pair with someone else | Your request is dropped and you can pick again |
| One partner wants to undo a pair | They ask from Best match. You stay paired |
| Both partners ask to undo | Both return to the pool |

- You can only pick someone of the same gender.
- A dealbreaker clash is shown as a warning. It does not block a pairing.
- **I already have a roommate** (under My details) takes you out of the pool and drops open requests to and from you. The pair then shows on the Roomies page.
  - If your roommate has an entry too, they are taken out of the pool as well. They can confirm by ticking the same box and naming you, or press **That is not right** on Best match, which cancels your claim.
  - Your roommate must be of the same gender and cannot already have a roommate.

## Signing in and lockout

- Your **Roll No and passcode** open your entry. Capital letters in the passcode do not matter.
- **5 wrong passcodes in a row lock that Roll No for 15 minutes.** While locked, even the right passcode is refused, and anyone signed in to it is signed out the next time the page checks.
- The count resets after a correct sign-in.

## What it looks at

| Area | Factors |
|---|---|
| Sleep | Bedtime, wake-up time (5 to 8 am, 8 to 11 am or after 11 am), lights and screens, snoring, alarms |
| Study | Where you study, noise, late calls and group work |
| Cleanliness | Tidiness, cleaning routine |
| Room | Temperature, music and videos, vegetarian or non-vegetarian, food brought into the room, sharing belongings |
| People | Friends visiting, overnight guests, social energy, the kind of roommate who suits you, weekends |
| Habits | Whether you smoke or vape, where you do it, drinking |
| Living together | Handling disagreements, splitting expenses |
| Preferences | Division (A, B or C) and hometown |
| About you | Hobbies, how you spend free time, plans during the MBA, main plan after the MBA, sports leagues and teams (these earn common-ground points) |

The form also asks for your date of birth (your age is worked out for you), languages, background before the MBA, work experience in years, the companies you have worked at (free text, so you can list several) and a fun fact. These help start a conversation and **do not change the score**.

## How matching works

- For each factor you say **how important it is in a roommate** (not how important the habit is in your own life): **Don't care** (not counted), **Nice to have** (weight 1), **Very important** (weight 3) or **Dealbreaker** (weight 5).
- For some habits you also say the most you would accept in a roommate, and importance then measures how much you care that they stay within it. For example, a vegetarian can choose **Vegetarian only** and mark it **Dealbreaker**.
- For the roommate who suits you, choosing the same option scores highest.
- For the others, answers closer to yours score higher.
- **What counts as a dealbreaker clash.** It depends on the kind of question:
  - *Scale questions* (for example tidiness, bedtime, wake-up time, noise): a clash is an answer **two or more steps away from yours**, in either direction. If you are "Mostly tidy" and mark it a dealbreaker, "Spotless" and "Lived in" are one step away, so they do not clash (they just score a little lower than "Mostly tidy"). "Messy" is two steps away and does clash. Being tidier than you is not treated as better or worse, only as different.
  - *Limit questions* (for example snoring, guests, smoking, diet): you say the most you would accept, and a clash is anyone **above** that limit. Anyone at or below it is fine. A vegetarian who sets the limit at "Vegetarian only" clashes with anyone who eats non-veg.
  - *Roommate type* ("the kind of roommate that suits you"): any different answer clashes.
  - Both directions are checked, using each person's own importance settings, so you can clash with someone who does not clash with you.
- Fit is checked in both directions: how well they suit you, and how well you suit them. The score is 70% the average of the two and 30% the lower one, so a one-sided match does not look better than it is.
- A clash on a dealbreaker flags the person and ranks them below everyone without one.
- **Common ground makes up 30% of the score, and lifestyle fit the other 70%.** You earn points for everything you share:

| Shared | Points each |
|---|---|
| A hobby | 2 |
| A way of spending free time | 2 |
| A plan during the MBA | 2 |
| A sports league | 2 |

  12 points fills the common-ground bar, so more than that earns nothing extra. Each card lists exactly what you share and the points it earned. If either person has not filled in this section, only lifestyle fit counts.

| Score | Meaning |
|---|---|
| 85 and above | Strong match |
| 70 to 84 | Workable with ground rules |
| Below 70 | Risky for a full year |

The score compares what people say about themselves. It helps you shortlist, but it does not replace a conversation.

## Privacy and limits

**Share the link with your class group only.** The class code is written in this repository and in the page, so it does not keep anyone out.

- Anyone who registers can see the details of everyone of the gender they chose. Gender and Roll No are not verified.
- The Roomies page is public. It lists pairs in a Men section and a Women section side by side, with names and Roll Nos only, never answers or reasons.
- The roommate you name is not verified. They can reject the claim, and the organiser can delete an entry that is wrong.
- **Organisers see only the About you answers** (hobbies, free time, plans, sports leagues and teams, plus name, Roll No, division and gender) on the Admin tab, to help form groups. They never see habits, cleanliness answers, dates of birth or passcodes there.
- **The organiser can read every passcode** in the database, to help students who lose theirs. No page or public function returns it.
- A generated passcode has only 1,000 possibilities for a given name. The lockout slows guessing and does not make it impossible.
- Anyone who knows your Roll No can lock you out for 15 minutes by entering wrong passcodes.
- Someone who bypasses the page and writes to the database directly cannot save an object or list where text belongs (a name, a note, a team): the database refuses it, and the page treats any such value that is already stored as blank, so it cannot break Best match for others.

## For the organiser

**The Admin tab.** An entry whose `is_admin` flag is true sees a fourth tab, **4. Admin**, after signing in with its Roll No and passcode. For everyone else the tab is hidden, and the database refuses to return the list to any Roll No that is not flagged, even if someone calls it by hand. It has:

- **One drop-down** with every sports league, hobby, way of spending free time, plan during the MBA and main plan after the MBA, each with the number of people who chose it. Pick one, for example IPL or Marketing, and everyone who chose it is listed. The first entry, **All interests**, lists everyone (for the chosen gender) with all their interests on each card.
- **A Gender drop-down** (Male, Female or Both). Both lists everyone who chose the interest, sorted by Roll No.
- **One card per person**, sorted by Roll No, then division, then name: the name, a Roll No chip, a coloured division chip (A blue, B green, C purple) and, for sports, the team they back in amber. There is no full profile view, only what the selected interest needs.
- **Copy for Excel**, which copies the list as tab-separated rows with a header, so it pastes straight into Excel cells. For one interest the columns are Name, Roll No, Division, Gender, Preference (and Team for sports). For **All interests** they are Name, Roll No, Division, Gender, Sports leagues and teams, Hobbies, How you spend free time, Plans during the MBA and Main plan after the MBA, with several choices in one cell separated by `;`. People who already have a roommate are not listed. A value that starts with = + - or @ gets a leading apostrophe so Excel cannot run it as a formula. Excel may drop the leading zero of a Roll No such as 032 on paste: format that column as Text first to keep it.

**Who is an organiser.** The `is_admin` column in **Table Editor > profiles**. Roll No 167 is set to true. To add another organiser, tick `is_admin` on their row (or run `update public.profiles set is_admin = true where roll = '042';`). To remove one, untick it. The change applies the next time that person signs in, and their open Admin tab closes at the next refresh. A new entry with Roll No 167 is made an organiser automatically, which is why you should register 167 yourself as soon as the site is live: Roll Nos are first come, first served.

**Activity columns.** Each row in `profiles` also records:

| Column | What it holds |
|---|---|
| `updated_date` | The date of the last save, India time |
| `updated_time` | The time of the last save, India time |
| `login_count` | How many times the person signed in. Opening the page again with a saved session, switching tabs and the automatic refresh do not count, and neither do wrong passcodes |
| `update_count` | How many times they saved their details after the first submit. A refused save does not count |
| `is_admin` | True for organisers |

So one session with a sign-in and three edits adds 1 to `login_count` and 3 to `update_count`.

The rest is done in the Supabase dashboard of the project.

- **See the data:** open **Table Editor**. `profiles` holds the entries and `settings` holds the class code.
- **Forgotten passcode:** open **Table Editor > profiles** and read the `passcode` column for their Roll No. Check it is really them first. A blank means the entry predates this column; it fills in the next time they sign in, or you can set a new one in the SQL Editor:
  ```sql
  update public.profiles set passcode = 'abc123', pin_hash = extensions.crypt('abc123', extensions.gen_salt('bf')),
    fails = 0, locked_until = null where roll = '000';
  ```
- **Wrong registration:** delete that row in `profiles`, and the person can submit again. This also releases anyone paired with them or waiting on them.
- **End a lockout early:**
  ```sql
  update public.profiles set fails = 0, locked_until = null where roll = '000';
  ```
- **Roll numbers** are 3 digits, one per student.
- **Inactivity:** a free Supabase project can pause after about a week without use. Restore it from the dashboard.

## How it is built

- A single `index.html` file: plain HTML, CSS and JavaScript, with no build step
- [`logo.svg`](logo.svg) is the logo: two overlapping circles, blue and yellow, with the shared middle in black. The same drawing sits in the top bar and is the browser-tab icon
- [Supabase](https://supabase.com) (Postgres) for the shared database
- GitHub Pages for hosting
- [`setup.sql`](setup.sql) holds the database tables and the rules. The website cannot read the tables directly: it goes through server functions that check the passcode or class code

The Supabase URL and publishable key in `index.html` are meant to be public. The secret and `service_role` keys must never be added to this repository.

If the two Supabase values in `index.html` are left empty, the app runs in **demo mode**: entries stay in the browser, made-up classmates are shown, and there is no lockout.

## Set up your own copy

1. Create a free project at [supabase.com](https://supabase.com).
2. Run [`setup.sql`](setup.sql) once in the Supabase **SQL Editor**. To use a different class code, change `SPJ-023` there and in `index.html`.
3. Put your project URL and publishable key in the `SUPABASE_URL` and `SUPABASE_KEY` line of `index.html`.
4. In your GitHub repository, open **Settings → Pages** and deploy from the `main` branch.
