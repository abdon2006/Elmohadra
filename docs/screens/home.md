# Home screen — layout & data flow

Status: implemented (domain + data + presentation + cache). Last updated: 2026-12-22.

```
┌──────────────────────────────────────┐
│ [Avatar] أهلاً عبدالله!        🔔     │
│          حاسبات وعلوم البيانات · سنة 2 │
├──────────────────────────────────────┤
│ المستوى 3                     🪙 135  │
│ ████████████░░░░░░ 365 / 600         │
│ 235 نقطة للمستوى الجاي                │
├──────────────────────────────────────┤
│ ┌───────────────┬───────────────┐    │
│ │ 7        │ #2        │ 71%  │    │
│ │ معارك    │ ترتيب الدفعة │ نسبة الفوز │
│ └───────────────┴───────────────┘    │
├──────────────────────────────────────┤
│  [ إيفنتات — PageView يتحرك لوحده ]   │
│  (3 صور: Boss / PvP / Store)          │
├──────────────────────────────────────┤
│ ╭─ (شكل تذكرة) ──────────────────╮   │
│ │ اخر معاركك                     │   │
│ │ هياكل البيانات                 │   │
│ │ [ كمل رحلتك ]                  │   │
│ ╰────────────────────────────────╯   │
├──────────────────────────────────────┤
│ أوائل الدفعة                          │
│ 🥇 الاسم الأول            XP         │
│ 🥈 الاسم الثاني           XP         │
│ 🥉 الاسم الثالث           XP         │
├──────────────────────────────────────┤
│ bottom nav                           │
└──────────────────────────────────────┘
```

## Widgets

`HomeScreen` → `AnimatedSwitcher` بين 3 حالات:

| الحالة | العرض |
|---|---|
| `HomeLoading` | `Skeletonizer` على `HomeContent(homeData: HomeDataEntity.dummy())` |
| `HomeError` | `AppStateMessage` + `AppErrorTitleMapper.toKey(failure).tr()` |
| `HomeLoaded` | `HomeContent(homeData: state.homeData)` |

`HomeContent` (SingleChildScrollView، ترتيب رأسي):

1. **`HomeHeader`** — أفاتار اللاعب (من `characters.image_url`) + «أهلاً {name}!» + «{college} · سنة {year}» + زر الإشعارات (جرس — لسه بدون وظيفة).
2. **`appDivider`**
3. **`LevelCard`** — رقم المستوى + الكوينز + شريط XP بأنيميشن (`TweenAnimationBuilder`) + `xp_label` + `xp_remaining` + أيقونة مائية (`Iconsax.game`).
4. **`StatRow`** — 3 عناصر: عدد المعارك `total_battles`، الترتيب `#rn`، نسبة الفوز `won * 100 ~/ total` (بتحمي من القسمة على صفر) + أيقونة مائية (`Iconsax.medal_star`).
5. **`EventCarousel`** — `PageView` (viewportFraction 0.85) بيتحرك أوتوماتيك كل 5 ثواني + `SmoothPageIndicator`، الصور من `AppAssets.boosEvent/pvpEvent/storeEvent` — الصفحة الفعلية للإيفنتات لسه مش موجودة.
6. **`ContinueCard`** — بشكل تذكرة (`TicketShapeBorder`) + أيقونة مائية (`Iconsax.medal`):
   - لو `lastFile != null`: «اخر معاركك» + اسم المادة + زر «كمل رحلتك» → `context.go('/subjects/${file.subjectId}/chapters', extra: file.subjectTitle)`.
   - لو `lastFile == null`: «ابدأ أول معركة» + زر «استكشف » → `context.go(AppRoutes.subjects)`.
7. **`TopThreeBlock`** — أول 3 في الدفعة من نفس الـ RPC (اسم + XP + ميداليات ذهب/فضة/برونز).

## Data sources (`HomeRemoteDataSourceImpl`)

| البلوك | المصدر | ملاحظات |
|---|---|---|
| اليوزر | `users` where `id = userId` | `name, nickname, level, xp, coins, total_battles, won_battles, defeat_battles, draw_battles, rank_key, college_id, academic_year, avatar_key, last_file_id` |
| الأفاتار | `characters` where `key = avatar_key` | `image_url` |
| الكلية | `colleges` where `id = college_id` | `name` |
| ترتيب الدفعة + أنا | RPC `get_batch_leaderboard(p_college_id, p_academic_year)` | نفس الكلية + السنة، `status='active'`، `xp desc` ثم `created_at asc`؛ بناخد صف `id = user.id` → `ownRank.rn`، وأول 3 → `topThree`، وطول النتيجة → `batchTotal` |
| XP bar | `users.xp` / `users.level` | target = `50 × L × (L+1)` (نفس منحنى `level_for_xp` على السيرفر) |
| نسبة الفوز | `users.won_battles` / `total_battles` | `won * 100 ~/ total` وإلا 0 |
| «كمّل» | `users.last_file_id` → `files` → `file_questions` → `questions_public.subject_id` → `subjects` | `subjectTitle` من `subjects.title`، `questionCount` = عدد أسئلة الملف، `subjectId` للـ navigation |
| الإيفنتات | أصول ثابتة (`boss_event.webp`, `pvp_event.webp`, `store_event.jpg`) | بدون بيانات من السيرفر |

`last_file_id` بيتكتب على السيرفر من `start_battle` (`migrations/0025`) أول ما اللاعب يبدأ محاولة على ملف.

## State management / caching

- `HomeBloc` (`@injectable` — factory لكل route) بياخد `GetHomeUsecase` + `HomeCache`.
- `LoadHomeEvent`:
  1. لو فيه كاش لنفس `userId` → يطلع `HomeLoaded` بالكاش فوراً (مفيش skeleton).
  2. يجيب الداتا الجديدة من السيرفر.
  3. نجاح → يكتب الكاش (`HomeCache.write(fresh.user.id, fresh)`) ويطلع `HomeLoaded` بالجديد.
  4. فشل → لو مفيش كاش يطلع `HomeError`؛ لو فيه كاش يفضل على الكاش بدون ما يزعّج المستخدم.
- `HomeCache` (`@singleton`, `home_cache.dart`) بيحفظ `HomeDataEntity` + `userId` في الذاكرة (مش persistent).
- `AuthBloc` بيفضي الكاش عند نجاح `SignOut` (`HomeCache.clear()`).
- `HomeScreen` بيعمل `_load()` في `initState`، وبـ `BlocListener` بـ `listenWhen` بيحمّل لما اليوزر يتحول لـ `AuthAuthenticated` (أو يتغير `user.id`).
- `loadHomeEvent` مبقتش تمنع التحديث لو الحالة `HomeLoaded` — كل دخول للشاشة بيعمل refresh في الخلفية.

## Decided

- **Streak — dropped.** Not in the MVP feature list.
- **"تحدي اليوم" — replaced by "أوائل الدفعة".**
- **"كمّل مراجعتك" — removed.**
- **"كمّل من حيث وقفت" — kept**, with `users.last_file_id`, written by `start_battle`.
- **Stats:** battles + batch rank + win % (3 items).
- **Stats screen:** عنوان «احصائياتك» + `LevelCard` + `StatRow` بيفتحوا `/stats` (راوت root بره الـ Shell — مفيش Bottom Nav). الشاشة بتقرأ من `HomeCache` على طول؛ التفاصيل في `docs/screens/stats.md`.
- **Notification bell** — icon only, no action for now (`onNotificationTap` is empty + TODO).
- **Events carousel** — auto-sliding PageView of images; static now, real events page later.
- **Ranks** (6): مبتدئ L1–5 · متمرن L6–10 · محترف L11–19 · خبير L20–34 · أسطورة L35–49 · قاهر L50+.
- **Level curve**: cost L→L+1 = `100×L`; cumulative to L = `50·L·(L−1)`.
- **"الدفعة" scope**: same college + same academic year.
- **Win %**: `won_battles / total_battles` (السولو بيدخل في العدّادات من `finish_battle` v3).

## Open items

1. زر الإشعارات (الجرس) — محتاج شاشة/سلوك (`TODO` في `home_screen.dart`).
2. الإيفنتات — صفحة إيفنتات حقيقية بدل الصور الثابتة.
3. `RefreshUserEvent` في `AuthBloc` (dispatch بعد انتهاء الباتل) — عشان الداتا تتحدث فوراً لو الشاشة فضلت مفتوحة.
4. رابط/حالة زر «كمّل» دلوقتي بيودي لشاشات الشابترز بتاعة المادة؛ هل المفروض يفتح الملف نفسه مباشرة (Solo Battle)؟
5. `last_seen_at` UI — postponed until streak is revisited.
