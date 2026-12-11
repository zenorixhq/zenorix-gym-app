# Unit 45 Fitness: Design Rules

Read this file before changing any UI. If a request conflicts with it, say so and ask first.

## 1. Principles

1. Black and white do the work. Violet is a rare accent (about 10% of any screen).
2. Flat surfaces. No gradients, glows, blurred blobs, colored shadows or overlays.
3. One filled primary button per screen.
4. Members use this in a gym, one-handed, with poor signal. Speed of logging beats decoration.
5. Every number has a unit. Every empty, loading and error state is designed.

### 60-30-10 check (use to self-review every screen)
- 60% dominant neutral: white / light grey surfaces (dark mode: black).
- 30% secondary: black (text, primary buttons, dark cards) in light mode; white and grey in dark mode.
- 10% accent: violet only. If violet fills more than about a tenth of a screen, it is over budget.
- Guideline, not law. Contrast and readability win over the percentages.

## 2. Tokens

Define once (CSS variables or theme file). Never hardcode hex values in components.

| Token | Light | Dark |
|---|---|---|
| `--bg` | #FFFFFF (login), #F2F2F7 (app) | #000000 |
| `--surface` | #FFFFFF | #1C1C1E |
| `--surface-2` | #F2F2F7 | #2C2C2E |
| `--label` | #000000 | #FFFFFF |
| `--label-2` | #6C6C70 | #98989F |
| `--label-3` | #8E8E93 | #636366 |
| `--separator` | #E5E5EA (0.5px) | #38383A (0.5px) |
| `--accent` | #7C3AED | #8B5CF6 |
| `--primary-bg` | #000000 | #FFFFFF |
| `--primary-fg` | #FFFFFF | #000000 |
| `--card-dark` | #0B0B0B | #0B0B0B |
| `--danger` | #D70015 | #FF453A |
| `--success` | #1F8A4C | #30D158 |

Violet is allowed ONLY for: focus rings, text links, selected or active state, progress fills, PR badges, unread dots.
Violet is NOT allowed for: backgrounds, large surfaces, button fills, icon tiles, tinted chips.
Red/green only for error/success and body-metric deltas.

### Typography
Font: `ClashDisplay` (headings/display) and `Satoshi` (body/UI), with tabular numbers for stats and timers.

| Style | Size / line | Weight |
|---|---|---|
| Large title | 34 / 41 | 700 |
| Title | 28 / 34 | 700 |
| Headline | 17 / 22 | 600 |
| Body | 17 / 22 | 400 |
| Subhead | 15 / 20 | 400 |
| Footnote | 13 / 18 | 400 |
| Caption | 12 / 16 | 400 |

Text must scale with system font size. Layout must not clip at 200%.

### Spacing and shape
- 4/8 grid. Screen side margin 20px. Section gap 20-28px. Card gap 12px.
- Radii: controls 12-14, cards 16, hero/membership card 20, pills 999.
- Minimum tap target 44x44 (gym controls: 48).
- Borders 0.5px `--separator`. No drop shadows on cards.
- Press state: scale 0.97 or row fill, 100ms. Transitions 200ms ease-out. Respect reduced motion.

## 3. Components

- **Button primary**: 50-54px tall, 14px radius, `--primary-bg`, 16-17px/600. Loading: spinner replaces label, width fixed.
- **Button secondary**: same size, `--surface-2` fill, `--label` text.
- **Button outline**: 1px `--separator-strong`, transparent.
- **Text link**: 14-15px, `--accent`, 600, 44px hit area.
- **Grouped field**: one container, 12px radius, rows 52px, 0.5px inset separators, NO leading icons. Focus = 2px `--accent` outline on the container.
- **Card**: `--surface`, 0.5px border, 16px radius, 16px padding.
- **Dark card**: `--card-dark`, white text, 20px radius (membership, today's workout).
- **List row**: min 52px (64px with subtitle), 22px secondary-colored icon with no colored tile, 17px title, 13px subtitle, chevron 13px.
- **Segmented control**: 3 segments, selected = surface fill + semibold.
- **Tab bar**: 4 tabs (Home, Workout, Nutrition, Body), flat, 0.5px top border, 24px icons, 11px labels. Active = `--label` semibold; inactive = `--label-3`. No gold border, no glow, no pill highlight. Respect safe-area inset.
- **Stepper** (logging): 48px buttons, 32px/700 value, unit caption below.
- **Snackbar with Undo** for destructive swipes. Confirmation sheet for irreversible actions (log out, delete account, finish workout with open sets).

## 4. Banned patterns

- Gradients, glows, blurred background shapes, lavender or pastel tinted chips and cards.
- Colored icon tiles behind list icons.
- Maroon, gold, brown and blue as brand colors.
- All-caps field labels (small caps section labels only, 12-13px).
- Duplicate controls for the same action on one screen (e.g. Pause in both card and list).
- Stock or mismatched exercise images. Use correct images or none.
- Raw backend names in UI copy (e.g. "Supabase").
- Demo logins in production builds.
- Grid or line-pattern backgrounds, curved swirl overlays, blurred purple corner blobs.
- Headings with negative letter-spacing tighter than -0.3px (words must never touch).
- Disabled-looking primary buttons that are actually tappable, or noisy/textured button fills.
- Two different form styles in one flow (floating-label outlined vs pill fields). Use the grouped field everywhere.

## 5. Screens

### 5.1 Login
- Flat `--bg`. Logo: 64px black circle with "45" (24/600 white), "UNIT 45 FITNESS" 12px letter-spaced below. Centered, 64px from top safe area.
- Title "Welcome back" (28/700), subtitle 15px `--label-2`: "Sign in to your Unit 45 account".
- Grouped field: Email, Password (eye toggle 44px). Keyboard types and autocomplete: `email`, `username`, `current-password`.
- "Forgot password?" right-aligned, accent link, 6px under fields.
- Primary "Sign in" (black). Then "or" divider. Then "Continue with Google" and "Continue with phone number" as outline buttons (use official Google logo). Show "Continue with Apple" on iOS only, same prominence.
- Legal line 13px grey: "By continuing, you agree to our Terms and Privacy Policy" with semibold plain links (real pages required).
- Bottom: "New to Unit 45? Create account" (accent link).
- Errors: 13px `--danger` line under the field group ("Incorrect email or password."). Validate on submit. No disabled-looking button.
- REMOVE all demo/quick login buttons and the Admin console button.

### 5.2 Profile
- Large title "Profile" collapsing on scroll. Header row: 64px avatar (initials fallback), name 22/600, "Unit 45 · Vyttila, Kochi", "Edit" text link.
- Membership dark card: plan name 17/600, member ID 13px grey, "Renews 26 Dec", 4px progress bar (violet fill), "N days left". Two buttons: "Show pass" (white fill, QR icon) and "Manage" (outline). Pause and Upgrade live inside Manage.
- "Verify your ID" banner only while unverified (52px, violet icon).
- Grouped lists with 13/600 headers: TRAINING (Classes and trainers, Achievements, Community, Progress photos), ACCOUNT (Personal details, Notifications, Connected devices, Units, Invite a friend), SUPPORT (Help and contact, Terms and privacy).
- Log out in own group (confirmation sheet). "Delete account" red centered text (confirmation sheet, required by Google Play). Footnote with app version.
- Notifications opens a settings page (not a single toggle). Invite code must be personal per member.
- Coach Studio / Admin entries appear ONLY when the server confirms the role. Never a client-side toggle.

### 5.3 Home
- Header: 44px avatar (opens Profile), date 13px grey, "Good morning, {first name}" 22/700, gym-pass QR button and notification bell (violet dot only if unread).
- Today card (dark): "TODAY" caption, workout title 24/700, meta line, full-width white "Start workout". States: not started / "Resume workout" / "Done, 52 min". Empty: "No workout planned" + "Start empty workout" + "Pick a routine". Rest day: say so, no start button.
- Week strip: 7 circles 28px. Done = black with check. Today = 2px violet outline. Future = empty outline.
- Next class card (time 22/700, divider, name, spots left). Empty: "Book a class".
- Nutrition card: kcal remaining 28/700, 6px bar (violet), macros row, "Log meal" link.
- Body card: three stats (body fat, muscle, weight) with deltas vs previous scan. Empty: "No scan yet" + "Book a scan".
- Remove: top InBody tile grid, trainers promo, floating community button.

### 5.4 Workout tab
- Large title "Workout", segmented control: Plan | Library | History.
- Plan: "Start empty" (black) + "New routine" (outline); Today (coach plan, Start button, violet "FROM COACH" label); My routines (name, exercise count, last done); Recent (name, date, duration, volume, violet PR badge).
- Library: search + muscle filter chips + exercise rows (thumbnail, equipment, muscle).
- History: grouped by week.
- Swipe left to remove an exercise or routine row, with Undo snackbar. No always-visible trash icons.
- Exercise info sheet: Overview / Technique / Overload tabs. Show "3 sets × 10 reps" (never "10/3"). Hide max lift and 1RM until a real set exists, or label them "Planned".

### 5.5 Focus mode (active workout)
- Default view when a workout starts. A "Log" toggle shows the full list.
- Top bar: collapse chevron, workout name + elapsed timer, "Finish" (accent text button, confirmation if sets are open).
- Five-segment progress bar (done = black, current = violet), "Exercise 2 of 5".
- Exercise title 26/700, target "3 × 10 at 22 kg", info button.
- Completed sets as compact rows with "Last time". Current set: weight stepper and reps stepper (tap number to type), pre-filled from last session.
- Primary "Complete set" (54px, black): saves, starts rest timer, light haptic, advances.
- Rest bar: time (tabular), +15s, Skip. Defaults: 90s compound, 60s isolation, editable.
- "Up next" line at bottom. Heart-rate chip only when a device is connected.
- Back minimizes the workout; show "Resume workout, mm:ss" bar above the tab bar app-wide.
- Save each set locally first, sync after. Never lose data offline. Flag entries far from target (likely typos).

### 5.6 Onboarding and sign-up
Flow (5 steps, one progress bar covering all of them, labelled Goal, Schedule, Body, Branch, Account):
1. **Goal**: training goal (Build muscle / Get stronger / Lose fat) and experience (Beginner / Intermediate / Advanced). Plain labels, no jargon (not "Focus / Rhythm / Baseline").
2. **Schedule**: training days (chips, at least 1) and "How will you train?" with a one-line explanation under each option (Self-directed / Trainer-guided).
3. **Body**: one screen. Units as a single Metric / Imperial segmented control at the top (default from locale, India = metric). Fields: weight, height, date of birth (or age), sex (Male / Female / Prefer not to say). Offer "Use my InBody scan" as a secondary link, see rule below.
4. **Branch**: radio cards (pre-select if only one branch). Ask once only. Never ask for the branch again on the account screen.
5. **Account**: name, email, phone (separate +91 prefix), password with show toggle (no confirm field), "Continue with Google". Terms and Privacy line. Primary "Create account".

Rules:
- Remove the "Member studio / Log in" top bar and the grid/gradient background. Use the Login screen's flat surface and logo. A single "Log in" text link at top right is enough.
- Fill the empty top area: either remove it so content sits higher, or use it for one short sentence of context. Never leave a blank hero.
- Back is a text button on the left, Next/Continue is the primary button on the right. Next is always enabled once the step is valid; if invalid, show why under the field instead of a grey button.
- **InBody lookup must be verified.** Fetching a scan by phone number alone exposes someone's body data. Require an OTP to that phone number (or login) before showing any values. Never show sample values (78 kg, 29%) before a successful lookup.
- Placeholders are examples in grey (name@email.com), never pre-filled stock data or a stock profile photo. Avatar placeholder is initials or a camera icon.
- Trainer sign-up is a separate "I'm a trainer" link, not a note under the member email field.
- Health Connect and ID verification (QR gate pass) are not sign-up steps. Offer them after first login as dismissible cards on Home. Do not use a "set up later" checkbox.
- Save answers locally between steps so back/forward and app restarts lose nothing. Write to the server only after the account exists.
- Social sign-in order and buttons match section 5.1.

## 6. Accessibility and quality

- Contrast: secondary text 4.5:1 minimum.
- Icon-only buttons need `aria-label`s (e.g. "Show password").
- Skeleton loaders over spinners. Pull to refresh on Home and lists.
- Support dark mode on every screen.
- Remove dummy data (placeholder emails, phone numbers, mismatched metrics) before release.

## 7. Security and data (not visual, but required)

- Remove demo and admin quick-login buttons from production builds.
- Role access (coach, admin) enforced server-side (e.g. row-level security), never by client toggles.
- Terms and Privacy pages must exist and be linked. Account deletion must work in-app.

## 8. How to work

1. Build shared tokens and base components first. Screens use only those.
2. One screen per task. Match the reference image in `/design/` plus this file.
3. After each screen, list anything in this spec you did not implement.
4. Do not change business or auth logic unless the task says so.
