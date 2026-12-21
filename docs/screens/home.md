# Home screen — agreed layout

Status: layout agreed (final). Next: HomeBloc + first usecase (`get_batch_leaderboard`).

┌──────────────────────────────────────┐
│ المحاضرة 🔔                          │
├──────────────────────────────────────┤
│  [صورة الشخصية]  أهلاً عبدالله!        │
│                  كلية الحاسبات · سنة 2 │
├──────────────────────────────────────┤
│ المستوى 7              🪙 1,240       │
│ ████████████░░░░░░ 2,300 / 2,800     │
│ 500 نقطة للمستوى القادم              │
├──────────────────────────────────────┤
│ ┌───────────────┬───────────────┐    │
│ │ 18            │ #8            │    │
│ │ معارك          │ ترتيب الدفعة   │    │
│ └───────────────┴───────────────┘    │
├──────────────────────────────────────┤
│  [ إيفنتات — PageView يتحرك لوحده ]  │
│  (صور بس دلوقتي، صفحة الإيفنتات لاحقاً) │
├──────────────────────────────────────┤
│ ┌────────────────────────────────┐ │
│ │ كمّل من حيث وقفت               │ │
│ │ هياكل البيانات · الشابتر 2     │ │
│ │ 10 أسئلة                       │ │
│ │ [ ابدأ التحدي ]                │ │
│ └────────────────────────────────┘ │
├──────────────────────────────────────┤
│ أعلى 3 في الدفعة                      │
│ 1. …  2. …  3. …                     │
├──────────────────────────────────────┤
│ bottom nav                           │
└──────────────────────────────────────┘

## Why this shape

- Header title is "المحاضرة" with the notification bell. Bell action is unknown
  for now — no behaviour attached.
- Welcome card keeps "أهلاً عبدالله!" and puts the player's character avatar
  (replacing the logo), plus college name and academic year.
- One level card with a single clear XP bar (level, coins, xp, xp to next level).
- Stat row: battles count + batch rank (streak dropped).
- Auto-sliding events carousel (PageView) right after the stat row — images only
  for now; a real events page comes later.
- "كمّل من حيث وقفت" hero card stays.
- "كمّل مراجعتك" — removed.
- "تحدي اليوم" — replaced by "أعلى 3 في الدفعة".

## Data sources per block

| Block | Source | Formula / notes |
|---|---|---|
| College name | colleges list (CollegeCubit) matched on `users.college_id` | `college.name` |
| Avatar image | character record matched on `users.avatar_key` | image URL from character entity |
| Welcome text | `users.name` | "أهلاً {name}!" |
| Academic year | `users.academic_year` | "سنة {academic_year}" |
| Level | `users.level` | — |
| Coins | `users.coins` | — |
| XP bar | `users.xp` | current = `xp`, target = `50 × (L+1) × L` where L = level |
| XP to next level | `users.xp` | `target − xp` |
| Battles | `users.total_battles` | — |
| Batch rank | `get_batch_leaderboard(college_id, academic_year)` | row where `id = user.id` → `rn` |
| Top 3 in batch | same RPC | first 3 rows |
| "كمّل من حيث وقفت" | `users.last_file_id` → file → subject + question count | null → empty state ("ابدأ أول ملف") |
| Events carousel | static placeholder images for now | auto-scroll PageView — no logic yet |

## Decided

- **Streak — dropped.** Not in the MVP feature list.
- **"تحدي اليوم" — replaced by "أعلى 3 في الدفعة".**
- **Hero duration — dropped.** Hero shows subject + chapter/file + question count.
- **"كمّل من حيث وقفت" — kept**, with `users.last_file_id`, written by
  `start_battle` (v2) when the app opens a file.
- **Notification bell** — icon only, no action for now.
- **Events carousel** — auto-sliding PageView of images; static now, real events
  page later.
- **Ranks** (6): مبتدئ L1–5 · متمرن L6–10 · محترف L11–19 · خبير L20–34 ·
  أسطورة L35–49 · قاهر L50+.
- **Level curve**: cost L→L+1 = `100×L`; cumulative to L = `50·L·(L−1)`.
- **"الدفعة" scope**: same college + same academic year.
- **"كمّل مراجعتك" — removed.**

## Open items

1. `RefreshUserEvent` in AuthBloc (dispatch on BattleFinished) — after battle.
2. Events carousel: which placeholder images to use.
3. `last_seen_at` UI — postponed until streak is revisited.
