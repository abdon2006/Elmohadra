# قرارات الباتل — المرجّع الثابت

آخر تحديث: 2026-12-05 · المصدر: مراجعة القرارات مع فريق العمل، مقابل `docs/memory/5 - Battle Design.txt`.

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
| الـ XP | مجموع الثواني الفاضلة في الأسئلة اللي اتحلت صح |
| السولو | مفيش فوز/خسارة |
| عدّي الملف (سولو) | ≥ 50% صح (5 من 10) |
| تسجيل السولو | صف في `battles` بـ `player2_id = null` |
| جدول `file_attempts` | ملغي — `battles` هو سجل المحاولة |
| `battles.status` | `in_progress` / `completed` / `expired` |
| تسجيل الـ timeout | يتسجل صف في `battle_answers` (مش بيتساب غايب) |
| `xp_history.source_type` | `solo` / `friend` / `boss` |
| معنى `battles.total_xp` | مجموع XP اللاعبين (للعرض بس، مش بيحدد فايز) |
| شرط فوز البوس | `score_percentage >= win_condition_percentage` |
| `unique (source_type, source_id)` | يتضاف على `xp_history` و `coins_history` |
| أول مرة للعب ملف/بوس | XP كامل + coins |
| إعادة اللعب | XP أقل + صفر coins (الحساب على السيرفر) |
| محاولة ملغية (`expired`) | صفر XP |
| عدّادات اليوزر | بتتحدث في وضع الصديق بس |
| صف `battles` للسولو | يتعمل **قبل** اللعب بـ `status = 'in_progress'` |
| مكان الحساب | Postgres function (`RPC`)، مش Edge Function |
| التايمر عند الاختيار | بيقف — `time_taken` = الوقت لحد الضغط |
| تغيير الإجابة بعد الاختيار | ممنوع، ضغطة واحدة تقفل السؤال |

### فرق عن الـ spec الأصلي

الـ spec (`5 - Battle Design.txt` §06) كان بيقول: الفايز = الأعلى XP، ثم الأقل أخطاء.

اتغيّر إلى: **الأكثر إجابات صح**، ثم تعادل. السبب: لو الفايز اتحدد بالـ XP، لاعب جاوب أسئلة أكثر صح واتعادل معاه في العدد ممكن يخسر بسبب الوقت — وده مش عدل في تجربة لاعبين.

## 2. الأثر على قاعدة البيانات

### `battles.type`

قيمتين بس:

```
'solo'    → اللاعب لوحده
'friend'  → تحدي مع صديق
```

### صف السولو

```
battles
  player1_id = اللاعب
  player2_id = null
  file_id    = الملف
  type       = 'solo'
  player1_xp = مجموع الثواني الفاضلة
  player2_xp = 0
  total_xp   = player1_xp
```

الإجابات بتتحفظ في `battle_answers` عادي لأن `battle_id` موجود.

### `battles.status`

ثلاث قيم:

```
'in_progress'  → اللعب شغال
'completed'    → اللاعب خلّص كل الأسئلة
'expired'      → المحاولة اتقفلت من غير إكمال (سبها أكتر من اللازم)
```

### تسجيل الـ timeout

بيتسجل صف في `battle_answers`:

```
chosen_answer = null
time_taken    = questions.time   (استهلك الوقت كله)
is_correct    = false
```

ليه بنسجله: **الغياب غامض.** صف مش موجود ممكن يكون timeout، أو إجابة الشبكة قطعت، أو الكلاينت رمى — التلاتة شكلهم واحد. التسجيل بيخلّي الحالة معروفة، وبيسمح بقياس الأسئلة اللي نسبة الـ timeout فيها عالية.

### `xp_history`

```
source_type = 'solo' | 'friend' | 'boss'
source_id   = id بتاع الصف المصدر
              'solo' / 'friend'  → battles.id
              'boss'             → boss_attempts.id
```

`source_id` بيخلّي السؤال "فيه XP متسجل للـ battle دي قبل كده؟" ممكن. وده مربط بالفجوة في `supabase/schema/README.md` §7: مفيش UNIQUE على `(source_type, source_id)`، فلما يتضاف يبقى الضمان مضمون.

### الإعادة والـ UNIQUE — مفيش تعارض

`unique (source_type, source_id)` بيمنع إن **نفس المحاولة** تتسجل مرتين، مش إن اللاعب يلعب تاني.

- كل إعادة = صف `battles` جديد = `source_id` جديد → مسموح لها XP
- الـ retry على نفس المحاولة = نفس `source_id` → مرفوض

السيرفر بيعرف إنها إعادة إزاي: بيبص على `user_file_progress` — لو فيه صف `(user_id, file_id)` يبقى اللاعب خلّص الملف قبل كده.

الحساب كله على السيرفر، مش في التطبيق: التطبيق بيبعت الإجابات، والسيرفر هو اللي يقرر كامل ولا أقل.

### مؤشر "أول مرة" و`user_file_progress`

`user_file_progress` مفتاحها مركّب `(user_id, file_id)` — يعني صف واحد لكل ملف، و`completed_at` بتسجل **أول** إكمال. فبتشتغل كعلامة "أول مرة" من غير أي عمود زيادة.

### ليه مش `file_attempts`

`boss_attempts` موجودة لأن البوس مش battle (ليه مراحل وشرط فوز بالنسبة). أما الملف فهو battle كامل، فصف في `battles` بيغطي: مين لعب، وأنهي ملف، والنتيجة، وإمتى، والإجابات.

## 3. الحساب على السيرفر — RPC

دالة Postgres واحدة بتاخد محاولة السولو وبتقفلها. لازم تلمس 5 جداول في **transaction واحد**:

```
begin
  -- 1. اتأكد إن الـ battle بتاعة اللاعب فعلاً ولسه in_progress
  -- 2. اكتب battle_answers (الإجابات + الـ timeouts)
  -- 3. احسب XP = مجموع الثواني الفاضلة في الصح
  -- 4. حدّث battles (player1_xp, total_xp, status='completed')
  -- 5. اكتب xp_history (source_type='solo', source_id=battles.id)
  -- 6. حدّث users.xp
  -- 7. لو عدّى 50%: اكتب user_file_progress
commit
```

ليه مش Edge Function: نفس الشغل من بره الداتابيز محتاج 5 رحلات شبكة، وأي فشل في النص بيسيب داتا نص-نص. الـ RPC بتعمل ده كله ذرّياً.

الـ RPC هي اللي بتقرر "أول مرة ولا إعادة" (بص على `user_file_progress`)، وهي اللي بتقرر كامل ولا XP أقل — مش التطبيق.

## 4. مفتوح — أرقام business مؤجلة

هياكل القرارات اتقفلت. اللي فاضل أرقام بس، مش قواعد:

1. **نسبة الـ XP في الإعادة** — إيه بالظبط "أقل"؟ (نص؟ 25%؟) — يتحسم مع أرقام الـ coins.
2. **أرقام الـ coins** — Perfect / فوز / خسارة.
3. **`win_condition_percentage` لكل بوس** — القيمة بتتحط في الداتابيز لكل صف، مش قرار في الكود.

## 5. الأثر على الداتابيز (لسه ما اتعملش)

| # | التغيير | ليه |
|---|---|---|
| 1 | `unique (source_type, source_id)` على `xp_history` + `coins_history` | منع تكرار المكافأة (README §7) |
| 2 | `check (type in ('solo','friend'))` على `battles.type` | قيمتين بس |
| 3 | `check (status in ('in_progress','completed','expired'))` على `battles.status` | بدل الـ default `'active'` الحالي |

التلاتة دول محتاجين migration، وما اتنفذوش على الحي.
