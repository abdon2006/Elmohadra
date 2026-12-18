# قرارات الباتل — المرجع الثابت

آخر تحديث: 2026-12-18 · المصدر: مراجعة القرارات مع فريق العمل، مقابل `docs/memory/5 - Battle Design.txt`.

## 1. القرارات المتفق عليها

| القرار | القيمة |
|---|---|
| إظهار الصح/الغلط | بعد الاختيار فوراً (مش في الآخر) |
| حالات السؤال | `answered_correct` · `answered_wrong` · `timeout` |
| الـ timeout | يُحسب غلط، وصفر XP منه |
| أسئلة الملف | 10 |
| ثواني السؤال | من عمود `questions.time` (مش ثابت في الكود) |
| نهاية الباتل | لما الاتنين يخلصوا كل الأسئلة |
| الفايز (شخصين) | الأكثر إجابات صح |
| تعادل في عدد الصح | تعادل — الـ XP مش بيفصل |
| السولو | مفيش فوز/خسارة |
| عدّي الملف (سولو) | ≥ 50% صح (5 من 10) |
| تسجيل السولو | صف في `battles` بـ `player2_id = null` |
| جدول `file_attempts` | ملغي — `battles` هو سجل المحاولة |
| `battles.status` | `in_progress` / `completed` / `expired` |
| تسجيل الـ timeout | يتسجل صف في `battle_answers` (مش بيتساب غايب) |
| صف `battles` للسولو | يتعمل **قبل** اللعب بـ `status = 'in_progress'` |
| مكان الحساب | Postgres function (`RPC`)، مش Edge Function |
| التايمر عند الاختيار | بيقف — `time_taken` = الوقت لحد الضغط |
| تغيير الإجابة بعد الاختيار | ممنوع، ضغطة واحدة تقفل السؤال |
| `battles.total_xp` | مجموع XP اللاعبين — للعرض بس |
| محاولة ملغية (`expired`) | صفر XP وصفر coins |
| عدّادات اليوزر | بتتحدث في وضع الصديق بس |
| `time_taken` | بيتحسب على السيرفر من `battle_question_starts.started_at` (فارق 5 ثواني fallback) |
| `start_battle` | تتنادى **بعد** العد التنازلي، لحظة ظهور أول سؤال |
| `start_question` | تتنادى عند ظهور كل سؤال (بما فيهم الأول) — أول نداء بيكسب |
| إعادة المحاولة | `answer_question` idempotent: نفس السؤال يرجع نفس الحكم |
| retry من العميل | عند فشل شبكة/تايم أوت: 3 محاولات، والتوقف عند فشل مش قابل للإعادة |

### فرق عن الـ spec الأصلي

الـ spec (`5 - Battle Design.txt` §06) كان بيقول: الفايز = الأعلى XP، ثم الأقل أخطاء.

اتغيّر إلى: **الأكثر إجابات صح**، ثم تعادل. السبب: لو الفايز اتحدد بالـ XP، لاعب جاوب أسئلة أكثر صح واتعادل معاه في العدد ممكن يخسر بسبب الوقت — وده مش عدل في تجربة لاعبين.

---

## 2. XP — رقمان مختلفان

خلطهم هو أسهل غلطة في الحكاية دي:

| | إيه هو | فين بيتخزن |
|---|---|---|
| **XP الأداء** | مجموع الثواني الفاضلة في الأسئلة الصح | `battles.player1_xp` |
| **XP المكافأة** | الفرق بين الأداء وأحسن أداء سابق | `xp_history.xp_earned` · `users.xp` |

الـ XP الأداء هو اللي بيتعرض على إنه "نتيجتك". المكافأة هي اللي بتدخل الحساب فعلاً.

### القاعدة

```
best_xp    = أعلى XP أداء وصله اللاعب على الملف ده قبل كده
xp_reward  = max(xp_performance - best_xp, 0)
best_xp    = max(best_xp, xp_performance)
```

يعني **مفيش فرق ثابت للإعادة، ومفيش تكرار**. اللي بيتحسن بياخد الفرق، واللي مش بيتحسن بياخد صفر.

### مثال

| المحاولة | صح | XP أداء | أحسن قبلها | المكافأة | أحسن بعدها | كوينز |
|---|---|---|---|---|---|---|
| 1 | 6/10 | 180 | 0 | 180 | 180 | 10 |
| 2 | 8/10 | 240 | 180 | 60 | 240 | 15 |
| 3 | 7/10 | 210 | 240 | 0 | 240 | 0 |
| 4 | 10/10 | 300 | 240 | 60 | 300 | 25 |

السقف الطبيعي لأي ملف = **300 XP** (10 × 30)، مهما لعبت.

### `xp_history`

- صف **لكل محاولة**، حتى لو المكافأة صفر.
- `source_type = 'solo'` · `source_id = battles.id`.
- وجود الصف بصفر بيفرّق بين "محاولة ملهاش XP" و"محاولة مش متسجلة".

---

## 3. الكوينز — سلّم إنجازات، مش محاولات

لو كل محاولة تدّي كوينز، تبقى farming بلا سقف. فالملف عنده 3 درجات، وكل درجة **مرة واحدة في العمر**:

| الدرجة | الشرط | كوينز | `source_type` | `source_id` |
|---|---|---|---|---|
| عدّيت | ≥ 50% | 10 | `solo_pass` | `files.id` |
| متمكن | ≥ 80% | 15 | `solo_good` | `files.id` |
| كامل | 100% | 25 | `solo_perfect` | `files.id` |

المجموع = **50 لكل ملف** مهما لعبت. أول محاولة 10/10 مباشرة بتفتح التلات درجات مع بعض.

**الضمان:** `unique (user_id, source_type, source_id)`. كل درجة بتتحاول تتكتب، والـ unique بيرفض التكرار — والكوينز بتتضاف لـ `users.coins` بس لو الصف اتكتب فعلاً.

> **ليه المفتاح فيه `user_id`؟** لأن `source_id = file_id`، والملف الواحد بيلعبه كل الطلبة. من غير `user_id`، أول لاعب ياخد كوينز الملف وأي حد تاني بيتحطم على الـ unique.

### البوس (Phase 4 — مش مبني)

| الحالة | كوينز | `source_type` | `source_id` |
|---|---|---|---|
| فوز | 30 | `boss_win` | `bosses.id` |
| خسارة | 10 | `boss_loss` | `bosses.id` |

نفس المبدأ: مرة واحدة لكل لاعب على كل بوس.

---

## 4. الوقت — `time_taken`

السيرفر هو اللي بيقيس الوقت، مش العميل.

```
started_at     = battle_question_starts.started_at  (أول start_question للسؤال)
                 fallback: max(battle_answers.answered_at)
                 fallback: battles.created_at

server_elapsed = now() - started_at

time_taken     = clamp(p_time_taken, 0, questions.time)

لو p_time_taken أقل من server_elapsed بـ أكتر من 5 ثواني
   → استخدم server_elapsed (مقصوص على questions.time)
غير كده
   → استخدم p_time_taken
```

- **ليه `start_question`؟** قبل كده كان المرجع آخر `answered_at` — يعني شاشة الـ reveal والوقفة بين الأسئلة كانت بتتحسب على السؤال الجاي. دلوقتي من لحظة ظهور السؤال.
- **أول نداء بيكسب:** `on conflict (battle_id, question_id) do nothing` — مفيش طريقة لتفضي/تأخّر العدّاد بعد ما بدأ.
- **اللاعب الشريف:** رقمه قريب من رقم السيرفر → بيتحسب رقمه.
- **المتلاعب:** بيقول 0 والسيرفر شايف 20 → بيتحسبله 20.
- أقصى غش ممكن = أقل من 5 ثواني في السؤال → **50 XP كحد أقصى** في الملف كله.

الـ 5 ثواني ثابت في الدالة (`c_tolerance`). لو الشبكة عندنا سيئة، يتزوّد — بس كل ثانية زيادة = مساحة غش أوسع.

---

## 5. الحساب على السيرفر — RPC

العميل مبيعملش أي حساب، وميبعتش إجاباته في الآخر.

| الدالة | المدخلات | بترجّع |
|---|---|---|
| `start_battle(p_file_id)` | ملف | `battle_id` |
| `start_question(p_battle_id, p_question_id)` | المحاولة + السؤال | `void` (بتختم `started_at` بس) |
| `answer_question(p_battle_id, p_question_id, p_chosen_key, p_time_taken)` | سؤال + اختيار | `is_correct`, `correct_key`, `time_taken` |
| `finish_battle(p_battle_id)` | المحاولة | `correct_count`, `total_questions`, `passed`, `xp_performance`, `xp_earned`, `coins_earned` |

### المسار

```
start_battle
  → start_question (لكل سؤال عند ظهوره)
  → answer_question × عدد الأسئلة
  → finish_battle
```

### `start_battle`

1. تحقق الهوية
2. الملف موجود؟ وفيه أسئلة؟
3. أي `in_progress` قديمة لنفس اليوزر والملف → `expired`
4. صف جديد: `type = 'solo'`, `status = 'in_progress'`
5. ترجّع `battle_id`

### `start_question`

1. تحقق الهوية + المحاولة + `type = 'solo'` + `status = 'in_progress'`
2. السؤال تابع لملف المحاولة؟
3. `insert ... on conflict do nothing` في `battle_question_starts` — أول نداء بيكسب

### `answer_question`

1. تحقق الهوية + المحاولة + `type = 'solo'` + `status = 'in_progress'`
2. السؤال تابع لملف المحاولة؟
3. لو متسجل قبل كده → ترجّع النتيجة المسجلة (idempotent)
4. تقارن بـ `questions.answer` (العميل مش شايفها)
5. تتحقق من الوقت من `start_question` (فوق)
6. تكتب صف في `battle_answers` وترجّع الحكم

### `finish_battle`

1. تحقق الهوية + المحاولة + `for update`
2. لو `completed` → ترجّع المخزّن واخرج
3. الأسئلة اللي ملهاش صف = timeout → تتكتب `chosen_answer = null`
4. تحسب عدد الصح و`v_xp_perf`
5. تقرأ `best_xp` وتحسب `v_xp_reward`
6. تحدّث `battles` بالأداء الخام و`status = 'completed'`
7. تكتب `xp_history` (دايماً) وتزوّد `users.xp`
8. تفتح درجات الكوينز اللي اتستحقت وتزوّد `users.coins`
9. `user_file_progress` upsert: `best_xp` دايماً · `completed_at` أول مرة يعدّي
10. ترجّع النتيجة

كله في transaction واحد: أي فشل في أي خطوة بيلغي الكل.

### المحاولات المنسية

`pg_cron` كل 15 دقيقة: أي `battles` بـ `in_progress` وأقدم من ساعة → `expired`. من غيرها، الصفوف اللي صاحبها قفل التطبيق تفضل "شغالة" للأبد.

### الأمان

- الدوال الأربع `security definer` + `set search_path = public, pg_temp` — يعني بتتخطى RLS، فكل تحقق من الهوية والملكية جواها.
- `grant execute` لـ `authenticated` بس؛ `battle_question_starts` عليه RLS ومفيش أي grants، الوصول ليه من الدوال بس.
- الـ timeout مش بيتبعت من العميل أبداً.

---

## 6. `user_file_progress`

```sql
user_id      uuid
file_id      uuid
best_xp      integer not null default 0
completed_at timestamptz        -- null = حاول بس ما عدّاش
primary key (user_id, file_id)
```

- الصف بيتعمل مع **أي محاولة** (عشان `best_xp`).
- `completed_at` بيتكتب **أول مرة** يعدّي، ومابيتغيرش بعدها.
- **فتح البوس = `completed_at is not null`**، مش "فيه صف".

---

## 7. الأثر على الداتابيز — مطبّق

| # | التغيير | الملف |
|---|---|---|
| 1 | `unique (source_type, source_id)` على السجلين | `0005` |
| 2 | `check` على `battles.type` → `solo` / `friend` | `0006` |
| 3 | `check` على `battles.status` + default `in_progress` | `0007` |
| 4 | `unique (battle_id, question_id)` على `battle_answers` | `0008` |
| 5 | دالة `start_battle` | `0009` |
| 6 | دالة `answer_question` | `0010` → `0016` |
| 7 | دالة `finish_battle` | `0011` → `0017` |
| 8 | مهمة `expire-stale-battles` (pg_cron) | `0012` |
| 9 | `best_xp` + `completed_at` nullable | `0013` |
| 10 | `unique (user_id, source_type, source_id)` بدل المفتاح القديم | `0014` |
| 11 | `battle_answers.answered_at` | `0015` |
| 12 | جدول `battle_question_starts` (RLS بدون grants) | `0018` |
| 13 | دالة `start_question` | `0019` |
| 14 | `answer_question` v3 — الوقت من `start_question` + fallback | `0016` → `0020` |
| 15 | ملف تجربة ١٠ أسئلة (شابتر الخوارزميات) | `0021` |

## 8. لسه مفتوح

- **البوس**: الدوال والدرجات مش مبنية (Phase 4). الأرقام محسومة فوق.
- **`win_condition_percentage`**: قيمة لكل بوس في الداتابيز، مش قرار في الكود.
- **مؤجل بقرار المستخدم:** شرح كل إجابة، صوت الإجابة الصح، رسالة النتيجة النهائية، لوجو الدارك، عملة PNG — الشرح والصوت هيتظبطوا في سياق البوس (Chapter Boss / Subject Boss).
