# قاعدة البيانات — المرجع الوحيد

**المشروع:** `deerdvdzrrxqceovbkkj` (Elmohadra) · **آخر تحقق من الحي:** 2026-12-22

الملف ده بيجاوب على سؤال واحد: **إيه الموجود فعلاً في الداتابيز دلوقتي، وليه؟**

- `baseline.sql` — صورة طبق الأصل من الحي وقت 2026-11-30 (بعد تنظيف `0001`–`0017`). مفيش أي تعديل بيتكتب فيه.
- `../migrations/` — كل تعديل جديد بعد الـ baseline: `0018`–`0026` مطبّقين على الحي وفوق الـ baseline.
- `../migrations/_archive/` — الـ 13 migration القديمة (`0001`–`0013`). **متحسبش مرجع** — فيها أوصاف غلط وقرارات اتراجعت عنها. سايبينها للأرشيف بس.
- `../seed.sql` — محتوى المنهج. منفصل تماماً عن السكيما.

---

## 1. ليه الملفات القديمة كانت مضلّلة

الـ migrations القديمة اتكتبت على دفعات، وكل دفعة كانت بتفترض إن اللي قبلها اتشغّل زي ما هو. النتيجة إن الملفات بتحكي قصة تانية غير الواقع:

- `0001` بيقول إن فيه DML كامل بالـ default — **مش صح**.
- `questions.created_at` مكتوب في `0001` لكنه **ما وصلش** الداتابيز.
- أعمدة وجدت في الحي مش في أي ملف: `subjects.sort_order`، `users.last_file_id`، `users.last_seen_at`.
- جدول الـ migrations في Supabase **فاضي** — الملفات كانت بتتلصق في SQL Editor يدوياً. يعني الملفات هي السجل الوحيد، وكانت ناقصة.

عشان كده الـ baseline الجديد اتكتب من الاستعلامات على الحي نفسه، مش من الملفات.

---

## 2. الأرقام

| البند | العدد |
|---|---|
| جداول في `public` | 20 |
| policies | 20 |
| indexes | 59 |
| views | 1 (`questions_public`) |
| functions | 9 (4 دوال لعب · 3 دوال تقدم · `get_batch_leaderboard` · `rls_auto_enable` — platform) |
| triggers | 0 |
| enums | 0 |
| sequences | 0 (كله `gen_random_uuid()`) |

> آخر إضافة: `colleges` بقت مرجع للكلية (`users.college_id` + `colleges.is_active`)، `users.university` اتشال، و`battle_question_starts` و`users.rank_key` اتضافوا في `0018`–`0026`.

---

## 3. مصفوفة الوصول

### الـ default privileges

`anon` و `authenticated` بياخدوا أوتوماتيك `Dxtm` بس:

- `D` = truncate · `x` = references · `t` = trigger · `m` = maintain

**مفيش** SELECT / INSERT / UPDATE / DELETE بالـ default. أي وصول لازم يكون بـ `grant` صريح.

> ملحوظة مهمة: `revoke` على الجدول **بيشيل الـ column grants كمان**. ده مش مذكور صح في `docs/reference-rls-grants-policies.md` (§4.3 و §4.4 فيهم كلام غلط عن النقطة دي).

### grants الفعلية

| الدور | الجدول | الصلاحية |
|---|---|---|
| `anon` | `characters` | SELECT |
| `anon` | `colleges` | SELECT (عشان فيتشر الساين اب تشتغل قبل اللوجين — `0024`) |
| `authenticated` | كل الجداول ما عدا `questions` | SELECT |
| `authenticated` | `users` | INSERT على 7 أعمدة: `id, name, nickname, email, academic_year, avatar_key, college_id` |
| `authenticated` | `users` | UPDATE على 6 أعمدة: `name, nickname, academic_year, avatar_key, last_file_id, last_seen_at` |
| `authenticated` | `questions_public` | SELECT |

**مفيش INSERT/UPDATE/DELETE على أي جدول تاني — لأي دور.** كل الكتابة على جداول اللعب والسجلات والمتجر بتحصل من السيرفر (`service_role`) بس.

الأعمدة المحجوبة عن العميل في `users`: `level, xp, total_battles, won_battles, defeat_battles, draw_battles, coins, rank_key, status` — دي السيرفر بس اللي بيكتبها. و`college_id` بيتكتب INSERT وقت التسجيل بس (مش في UPDATE).

> دوال اللعب والترتيب (`answer_question`/`finish_battle`/`start_question`/`get_batch_leaderboard`) متاحة لـ `authenticated` بس، و`level_for_xp`/`rank_for_level`/`grant_xp` مقفولة تماماً عن العميل (`0022`).

### policies (20)

| النوع | السياسات |
|---|---|
| قراءة محتوى (8) | `colleges` (anon + authenticated) · `subjects` · `bosses` · `files` · `file_questions` · `store_categories` · `store_items` · `questions` (ميتة — شوف §4) |
| `characters` (1) | SELECT لـ `anon` + `authenticated`، `using (true)` |
| `users` (2) | `Users manage own profile` (FOR ALL) + `users_select_own` (SELECT) — **مكررتان** |
| لعب (4) | `battles` · `battle_answers` · `battle_rooms` · `boss_attempts` — كلها `FOR ALL` على صفوف صاحبها |
| تقدم (1) | `user_file_progress` SELECT لصاحبه |
| اجتماعي/متجر/سجلات (4) | `friendships` · `user_purchases` · `xp_history` · `coins_history` |

**كل الـ policies بتتحقق من `auth.uid()`** — و `anon` الـ uid بتاعه `null`، فمستحيل يطابق أي صف. ده اللي كان بيخلي `anon` SELECT على `users` (اللي كان موجود كبقايا) بيرجع صفر صفوف دايمًا — عشان كده سحبه (`0003`) مكانش بيغيّر حاجة.

سياسات `FOR ALL` على جداول اللعب **مش قابلة للاستغلال دلوقتي** لأن مفيش write grant. لكن لو اتضاف write grant يوم، لازم تتحول لسياسة لكل عملية قبلها.

---

## 4. `questions_public` — الحماية الحقيقية للأسئلة

العميل **مش** معاه SELECT على `questions`. بيقرا من الـ view بس، والـ view مش بتعرض `answer`.

الـ view دي **security definer** (المالك `postgres`)، يعني بتتخطى RLS. ده مقصود: هي البوابة الوحيدة للأسئلة، فأي فلترة مستقبلية (زي استبعاد أسئلة معينة من نوع، أو أسئلة مسودة) لازم تكون جواها. لو الفلتر ناقص، الصفوف بتتسرب — مفيش policy هتمنعها.

سياسة `Users read questions` موجودة في الحي لكنها **ميتة**: مفيش grant يوصّلها.

---

## 5. الدوال (RPC) — قلب السولو

العميل **مبيعملش** أي حساب. هو بيبعت، والسيرفر هو اللي يحكم ويكتب.

| الدالة | المدخلات | بترجّع |
|---|---|---|
| `start_battle(p_file_id)` | ملف | `battle_id` (وبيكتب `users.last_file_id = p_file_id` — `0025`) |
| `start_question(p_battle_id, p_question_id)` | المحاولة + السؤال | `void` (بيختم `battle_question_starts.started_at` — أول نداء بيكسب — `0019`) |
| `answer_question(p_battle_id, p_question_id, p_chosen_key, p_time_taken)` | سؤال + اختيار | `is_correct`, `correct_key`, `time_taken` |
| `finish_battle(p_battle_id)` | المحاولة | `correct_count`, `total_questions`, `passed`, `xp_performance`, `xp_earned`, `coins_earned` |

**المسار:** `start_battle` → `start_question` لكل سؤال عند ظهوره → `answer_question` × عدد الأسئلة → `finish_battle`.

### ليه `answer_question` موجودة أصلاً

العميل بيقرا الأسئلة من `questions_public`، والـ view مش فيها `answer`. فالسيرفر هو الوحيد اللي يعرف الإجابة الصح، وبيعرضها **بعد** ما اللاعب يجاوب السؤال ده بس.

كمان هي **اللي بتكتب** الإجابة — مش بترجع حكم وخلاص. لو الإجابات كانت بتتجمع وتبعت في الآخر، العميل كان يقدر يبعت إجابات مثالية بعد ما يعرف كل الأسئلة.

### قواعد مهمة في الدوال

- كلها `security definer` + `set search_path = public, pg_temp`. يعني **بتتخطى RLS** — فكل التحقق من الهوية والملكية جواها، مش في الـ policies.
- `finish_battle` بتاخد قفل `for update` — نداءين متزامنين لنفس المحاولة ما بيحصلوش.
- النداء المتكرر آمن: `answer_question` بترجّع النتيجة المسجلة، و `finish_battle` بترجّع النتيجة القديمة من غير مكافأة زيادة.
- الـ timeout مش بيتبعت من العميل: أي سؤال في الملف مالوش صف في `battle_answers`، `finish_battle` بتكتبه `chosen_answer = null` و `is_correct = false`.
- `time_taken` جاي من العميل، بس `answer_question` بتحسب وقتها هي كمان من `battle_question_starts.started_at` (أول `start_question` — `0018`/`0019`/`0020`، والـ fallback `battle_answers.answered_at` ثم `battles.created_at`) وبتستخدم وقت السيرفر لو رقم العميل أقل بفارق أكبر من 5 ثواني.
- `finish_battle` v3 (`0023`) بيحسب محاولات السولو في عدّادات اليوزر (`total_battles` +1، و`won_battles`/`defeat_battles` حسب `passed` ≥ 50%) وبيكتب XP من خلال `grant_xp` — مش بيكتب `users.xp` بنفسه.
- `battle_question_starts` جدول عليه RLS بدون أي grants — الوصول ليه من الدوال بس.
- `pg_cron` (`expire-stale-battles` كل 15 دقيقة) بيفشّ أي `in_progress` أقدم من ساعة.

### الدوال المساعدة — الليفل والرانك والترتيب

| الدالة | المدخلات | بترجّع | ملاحظات |
|---|---|---|---|
| `level_for_xp(p_xp)` | XP | الليفل | `floor((1 + sqrt(1 + 0.08 × xp)) / 2)` بحد أدنى 1 · المنحنى: تكلفة L→L+1 = `100×L`، والتراكمي لـ L = `50×L×(L−1)` (`0022`) |
| `rank_for_level(p_level)` | الليفل | مفتاح الرانك | `beginner` L1–5 · `trainee` 6–10 · `skilled` 11–19 · `expert` 20–34 · `legend` 35–49 · `conqueror` 50+ |
| `grant_xp(p_user_id, p_amount)` | يوزر + XP | `{xp, level, rank_key}` | المكان الوحيد اللي بيكتب `users.xp/level/rank_key` — `revoke` كامل عن العميل (`0022`) |
| `get_batch_leaderboard(p_college_id, p_academic_year)` | الكلية + السنة | `jsonb` array | نفس الكلية والسنة، `status = 'active'`، الترتيب `xp desc, created_at asc`؛ بيرجّع `{rn, id, name, nickname, xp, level, rank_key}` بس (`0026`) — `security definer` ليتخطى RLS ويقرا أسماء الدفعة |

`users.rank_key` اتضاف في `0022` وقيمته الافتراضية `beginner`، ومعاه باكفيل (update) لكل الصفوف القديمة من `level_for_xp`/`rank_for_level`.

### الأرقام المؤقتة

مفيش. الأرقام كلها محسومة (`docs/battle-decisions.md`):

- XP المكافأة = الفرق عن `best_xp` (مش نسبة ثابتة).
- كوينز السولو = سلّم 10 / 15 / 25 لكل ملف.
- البوس لسه مش مبني — أرقامه (30 / 10) مسجّلة للمرحلة الجاية.

---

## 5.1 Edge Functions

| الدالة | الحالة |
|---|---|
| `check-email-exists` | منشورة، `verify_jwt = true`، بتشتغل بـ `service_role` |
| `delete-account` | **مش موجودة** — ومفيش طريقة تانية تحوّل `status` لـ `'deleted'` |

---

## 6. كائنات المنصة (مش جزء من التصميم)

- `rls_auto_enable` + event trigger `ensure_rls` — بيفعّلوا RLS على أي جدول جديد أوتوماتيك. عشان كده مفيش `enable row level security` في الملفات القديمة كتير.
- **`pg_cron`** — مهمة `expire-stale-battles` كل 15 دقيقة: أي `battles` بـ `in_progress` وأقدم من ساعة → `expired`. من غيرها، المحاولات اللي صاحبها قفل التطبيق بتفضل "شغالة" للأبد.
- `pgsodium` / `vault` — مش مستخدمين.
- `storage` — مش مستخدم.

---

## 7. السجلات (ledgers) — القاعدة

`unique (user_id, source_type, source_id)` على `xp_history` و `coins_history` (`migrations/0014`).

معناها: **نفس الإنجاز بيتحسب مرة واحدة لكل لاعب.** أي retry على نفس `source_id` بيترفض.

**ليه `user_id` في المفتاح؟** لأن الكوينز مربوطة بالملف (`source_id = file_id`)، والملف الواحد بيلعبه كل الطلبة. من غير `user_id`، أول لاعب ياخد كوينز الملف وأي حد تاني بيتحطم على الـ unique.

### `xp_history` — صف لكل محاولة

```
source_type = 'solo' | 'friend' | 'boss'
source_id   = battles.id         (solo / friend)
              boss_attempts.id   (boss)
```

كل إعادة = صف `battles` جديد = `source_id` جديد → مسموح لها XP.
والمكافأة نفسها هي الفرق عن `best_xp`، ممكن تكون صفر — والصف بيتكتب برضه.

### `coins_history` — صف لكل إنجاز

```
source_type = 'solo_pass' | 'solo_good' | 'solo_perfect' | 'boss_win' | 'boss_loss'
source_id   = files.id    (solo_*)
              bosses.id   (boss_*)
```

| النوع | الشرط | الكوينز |
|---|---|---|
| `solo_pass` | ≥ 50% | 10 |
| `solo_good` | ≥ 80% | 15 |
| `solo_perfect` | 100% | 25 |
| `boss_win` | — | 30 |
| `boss_loss` | — | 10 |

⛔ اللي كان قبل كده: مفيش أي قيد، وأي retry في السيرفر كان بيضاعف الـ XP بصمت. القيد اتضاف 2026-12-07، واتعدّل ليشمل `user_id` لما الكوينز اتربطت بالملف.

---

## 8. الفجوات المعروفة

| # | الفجوة | الأثر |
|---|---|---|
| 1 | `users.id` عنده `default gen_random_uuid()` | لو التسجيل نسي يبعت `id`، الصف بيتعمل بـ uuid عشوائي ومحدش يقدر يقراه (`auth.uid() = id` عمره ما هيبقى true) |
| 2 | سياسة `users` مكررة | linter بيزعّق، والقراءة بتعدي على سياستين |
| 3 | `UserStatus` في Dart: `active`/`banned` | الداتابيز `active`/`deleted`. و `fromJson` بيحوّل `deleted` لـ `active` **بصمت** |
| 4 | `delete-account` مش موجودة | `status='deleted'` مفيش حاجة بتكتبه |
| 5 | `users_public` view مش موجودة | لكن ترتيب الدفعة بيتحل دلوقتي بـ `get_batch_leaderboard` RPC (أعمدة آمنة) بدل view — لو احتجنا leaderboard عام لاحقاً نضيف view أو RPC تانية |
| 6 | `subjects_id_sort_order_idx` اسمه مضلّل | فعلاً على `(academic_year, sort_order)`، مش `id` |
| 7 | `docs/reference-rls-grants-policies.md` فيه معلومات غلط | §4.3، §4.4، §14 |
| 8 | `TRUNCATE` موجود في الـ default privileges | مش خطر عملي — PostgREST مبيوفّرش TRUNCATE. تنظيف بس |

---

## 9. التنظيف اللي اتعمل

| # | الحاجة | الملف | الحالة |
|---|---|---|---|
| 1 | إضافة `questions.created_at` | `migrations/0001` | ✅ متشغّل 2026-11-30 |
| 2 | شيل `questions.status` من الجدول والـ view | `migrations/0002` | ✅ متشغّل 2026-11-30 |
| 3 | سحب `anon` SELECT من `users` | `migrations/0003` | ✅ متشغّل 2026-11-30 |
| 4 | `user_file_progress.user_id` → `on delete restrict` | `migrations/0004` | ✅ متشغّل 2026-11-30 |
| 5 | `unique (source_type, source_id)` على `xp_history` + `coins_history` | `migrations/0005` | ✅ متشغّل 2026-12-07 |
| 6 | `check` على `battles.type` → `solo` / `friend` | `migrations/0006` | ✅ متشغّل 2026-12-07 |
| 7 | `check` على `battles.status` + default `in_progress` | `migrations/0007` | ✅ متشغّل 2026-12-07 |
| 8 | `unique (battle_id, question_id)` على `battle_answers` | `migrations/0008` | ✅ متشغّل 2026-12-07 |
| 9 | دالة `start_battle` | `migrations/0009` | ✅ متشغّل 2026-12-07 |
| 10 | دالة `answer_question` | `migrations/0010` | ✅ متشغّل 2026-12-07 |
| 11 | دالة `finish_battle` | `migrations/0011` | ✅ متشغّل 2026-12-07 |
| 12 | مهمة `expire-stale-battles` (pg_cron) | `migrations/0012` | ✅ متشغّل 2026-12-07 |
| 13 | `best_xp` + `completed_at` nullable في `user_file_progress` | `migrations/0013` | ✅ متشغّل 2026-12-07 |
| 14 | `unique (user_id, source_type, source_id)` بدل المفتاح القديم | `migrations/0014` | ✅ متشغّل 2026-12-07 |
| 15 | `battle_answers.answered_at` | `migrations/0015` | ✅ متشغّل 2026-12-07 |
| 16 | `answer_question` v2 — تحقق من الوقت | `migrations/0016` | ✅ متشغّل 2026-12-07 |
| 17 | `finish_battle` v2 — XP بالفرق + سلّم الكوينز | `migrations/0017` | ✅ متشغّل 2026-12-07 |
| 18 | جدول `battle_question_starts` (RLS بدون grants) | `migrations/0018` | ✅ |
| 19 | دالة `start_question` | `migrations/0019` | ✅ |
| 20 | `answer_question` v3 — الوقت من `start_question` + fallback | `migrations/0020` | ✅ |
| 21 | ملف تجربة ١٠ أسئلة (شابتر الخوارزميات) | `migrations/0021` | ✅ |
| 22 | levels/ranks: `level_for_xp` · `rank_for_level` · `grant_xp` · `users.rank_key` + backfill | `migrations/0022` | ✅ |
| 23 | `finish_battle` v3 — عدّادات السولو + `grant_xp` | `migrations/0023` | ✅ |
| 24 | colleges: `is_active` · `users.college_id` not null FK · شيل `university` · قراءة anon · insert grant | `migrations/0024` | ✅ |
| 25 | `start_battle` v2 — بيكتب `users.last_file_id` | `migrations/0025` | ✅ |
| 26 | `get_batch_leaderboard` RPC — ترتيب الدفعة | `migrations/0026` | ✅ |

الـ baseline ثابت على حالة `0017`؛ كل اللي بعده في `migrations/` وفوق الـ baseline. الملفات سايبين مكانهم كسجل لتاريخ التغيير.

`0002` بيعمل `drop view` + `create view` بدل `create or replace` — لأن `CREATE OR REPLACE VIEW` بيسمح بزيادة أعمدة في الآخر بس، مش بحذفها. والـ `drop` بياخد الـ grants معاه، فبنعيد الـ `grant` بعده.

الأسئلة الستة القديمة كلها واخدة نفس `created_at` (وقت تشغيل `0001`) — مفيش تاريخ حقيقي ليها، وأي سؤال جديد هياخد `now()` صح.

---

## 10. قواعد

1. `baseline.sql` = الحي حرفياً. مفيش "نية" ولا "قرار لسه" جواه.
2. أي تعديل جديد → ملف في `migrations/` برقم متسلسل.
3. كل حساب لـ XP/Coins/Level/status على السيرفر. العميل مبيعملش الحساب.
4. `users` صفوفها عمرها ما بتتمسح. الحذف = `status = 'deleted'`.
5. المتجر cosmetics بس — مفيش بيع قوة.
6. أي جدول جديد: RLS بيتفعّل أوتوماتيك، بس **الـ grants مش بتتولد** — لازم تتكتب.
7. لو الـ view بتقرا جدول محمي، الفلترة جواها هي الحماية — مفيش policy هتنفع.

---

## 11. استعلامات التحقق

شغّلهم في SQL Editor بعد أي تعديل، وقارن بالأرقام في §2.

```sql
-- الجداول
select count(*) from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r';

-- الـ policies
select count(*) from pg_policies where schemaname = 'public';

-- الـ indexes
select count(*) from pg_index i
join pg_class c on c.oid = i.indrelid
join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public';

-- grants على جدول معيّن
select grantee, privilege_type
from information_schema.role_table_grants
where table_schema = 'public' and table_name = 'users'
order by grantee, privilege_type;

-- grants على مستوى الأعمدة
select grantee, privilege_type, column_name
from information_schema.column_privileges
where table_schema = 'public' and table_name = 'users'
order by grantee, privilege_type, column_name;

-- صحة الـ baseline: قارن الأعمدة
select table_name, column_name, data_type
from information_schema.columns
where table_schema = 'public'
order by table_name, ordinal_position;
```

> `information_schema.role_table_grants` بيرجع فاضي لو بتقرا بدور مش هو الـ grantee. استخدم `has_table_privilege('authenticated', 'public.users', 'select')` بدلها لو حصل ده.
