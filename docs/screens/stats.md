# Stats screen — layout & data flow

Status: implemented (reads from `HomeCache`, no query, no loading). Last updated: 2026-12-22.

```
┌──────────────────────────────────────┐
│ ←  إحصائياتك                          │   ← رجوع (يمين في RTL) + العنوان
├──────────────────────────────────────┤
│        ╭──────────────╮              │
│        │   الأفاتار    │ [badge]      │   ← حلقة تقدّم الـ XP + بادج الرانك
│        ╰──────────────╯              │
│             عبدالله                  │
│            @abdallah                 │
│         (مبتدئ)  (المستوى 3)          │
│   🎓 حاسبات وعلوم البيانات · سنة 2     │
├──────────────────────────────────────┤
│ المستوى 3                   🪙 135    │
│ 365  / 600 XP                        │
│ ████████████░░░░░░░░  61%            │
│ 235 نقطة للمستوى الجاي                │
├──────────────────────────────────────┤
│ سلّم الرانات                          │
│  ◉ ── ○ ── ○ ── ○ ── ○ ── ○          │
│ مبتدئ متمرن محترف خبير أسطورة قاهر     │
│ 1–5  6–10 11–19 20–34 35–49  50+     │
│ أنت هنا                              │
│ ⬆ الرانك الجاي: متمرن عند المستوى 6    │
├──────────────────────────────────────┤
│ أرقامك                                │
│ ┌──────────┬──────────┐              │
│ │ معارك 7  │ فوز 5    │              │
│ ├──────────┼──────────┤              │
│ │ خسارة 2  │ تعادل 0  │              │
│ ├──────────┼──────────┤              │
│ │ فوز 71%  │ #1 من 15 │              │
│ └──────────┴──────────┘              │
└──────────────────────────────────────┘
```

## Widgets

`StatsScreen` → `Scaffold` شفاف + `SafeArea`:

| الجزء | الودجت | ملاحظات |
|---|---|---|
| الهيدر | `_StatsHeader` | زر رجوع دائري (`context.pop()` وإلا `go(home)`) + العنوان بـ `screenTitle`؛ السهم بيتقلب مع الـ RTL |
| المحتوى | `_StatsContent` | `SingleChildScrollView` + `AppAnimatedEntry` لكل سيكشن (stagger 0/90/180/270ms) |
| الهيرو | `StatsHeroCard` | أفاتار 78px بحلقة `CircularProgressIndicator` = تقدّم الـ XP + بادج الرانك على الحرف + الاسم/النيك + pill الرانك + pill المستوى + سطر الكلية/السنة |
| XP | `StatsXpCard` | نسخة أوسع من `LevelCard`: المستوى + الكوينز، XP كبير، شريط بأنيميشن 1.4s، المتبقي + النسبة |
| السلّم | `RankLadder` | 6 عقد بخط واصل؛ الحالي عليه إطار أكسنت + «أنت هنا»، اللي عدّى عليه ✓ أخضر، اللي جاي رمادي + قفل؛ وتحته الرانك الجاي وليفله |
| الأرقام | `StatsGrid` | `GridView` (2×3، `mainAxisExtent: 122h`) — المعارك/الفوز/الخسارة/التعادل/نسبة الفوز/ترتيب الدفعة؛ الأرقام بتعدّ لفوق (900ms) |

### الرانات

`RankTier` (`presentation/constants/rank_tiers.dart`) — نفس تقسيم `rank_for_level` في `0022`:

| key | الاسم | الليفل | البادج | اللون |
|---|---|---|---|---|
| `beginner` | مبتدئ | 1–5 | `rank_beginner.webp` | برونزي |
| `trainee` | متمرن | 6–10 | `rank_trainee.webp` | فضي |
| `skilled` | محترف | 11–19 | `rank_skilled.webp` | تيل |
| `expert` | خبير | 20–34 | `rank_expert.webp` | بنفسجي |
| `legend` | أسطورة | 35–49 | `rank_legend.webp` | دهبي |
| `conqueror` | قاهر | 50+ | `rank_conqueror.webp` | أحمر |

الرانك الحالي = `RankTier.indexFor(rankKey, level)`: `users.rank_key` الأول، ولو فاضي/مش معروف بيتحسب من الليفل.

## Data flow

- الشاشة بتقرأ `HomeCache.read(auth.user.id)` — مفيش use case ولا loading ولا skeleton.
- كل الأرقام من `HomeUserEntity`: `level, xp, coins, total_battles, won_battles, defeat_battles, draw_battles`.
- `xpTarget = 50 × (level + 1) × level` · `xpProgress = xp / xpTarget` · `xpRemaining` · `winRatePercent` — كلها getters على `HomeUserEntity`.
- `batchTotal` اتضاف لـ `HomeDataEntity` وبيتاخد من **طول نتيجة** `get_batch_leaderboard` الحالية (بترجع كل الدفعة). لما الـ RPC تتغير لـ pagination هيرجع `total` جوه الـ response.
- لو الكاش فاضي (دخول مباشر للراوت) → `_NoDataState` برسالة، والرجوع متاح من الهيدر.

## Navigation

- `AppRoutes.stats = '/stats'` — راوت root **بره** `ShellRoute` (مفيش Bottom Nav)، بـ `buildPageTransition`.
- الفتح من الهوم: عنوان السيكشن «احصائياتك» + `LevelCard` + `StatRow` كلهم `context.push(AppRoutes.stats)`.

## Decided

- شاشة واحدة مشتركة بين كارت المستوى وكارت الأرقام.
- مفيش سجل معارك ولا رسم بياني للـ XP في النسخة دي — لو دخلوا هيكونوا سيكشن lazy لوحده.
- الكوينز داخل كارت الـ XP (مش كارت مستقل) عشان مفيش تكرار.
- البادجات أصول محلية (`assets/images/rank_*.webp`) مش من السيرفر.

## Open items

1. `get_batch_leaderboard` pagination + `total` (migration `0027` مؤجلة) — بدل الاعتماد على طول القائمة.
2. ربط الرانك بصور السيرفر لو البادجات اتحولت لـ `characters`/bucket.
3. سجل المعارك + XP chart (لو دخلوا الـ MVP).
