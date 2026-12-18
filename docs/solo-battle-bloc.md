# بلوك الباتل السولو — المرجع الكامل

آخر تحديث: 2026-12-18
الملف: `lib/features/battle/solo/presentation/bloc/solo_battle_bloc.dart`

---

## 1. الفكرة في سطر

**رحلة واحدة = عقل واحد.** البلوك شايل الرحلة كلها (تُجلب الأسئلة → العد → الأسئلة → النتيجة)، والحالة **لقطة** من ذاكرته في لحظة معينة، والسيرفر هو الحكم الوحيد على الصح والنتيجة.

- **البلوك = الذاكرة.** بيحتفظ باللي بيعيش أطول من حالة واحدة.
- **الحالة = اللقطة.** بتشيل اللي الشاشة بترسمه في اللحظة دي بس.
- **الشاشة = المرايا.** بترسم اللي الحالة بتقوله، ومابتقررش حاجة.
- **الخدمة/اليوزكيس = التنفيذ.** النداءات والـ mapping.

---

## 2. الحالة الحالية

| الجزء | الحالة |
|---|---|
| entities / models / params | ✅ |
| repository + datasource (interface + impl) | ✅ |
| 5 usecases (`getQuestions` · `startBattle` · `startQuestion` · `answerQuestion` · `finishBattle`) | ✅ |
| `onLoad` + `RetryLoad` | ✅ |
| `onStart` + `RetryStart` | ✅ |
| `onSubmit` (AnswerSelected + AnswerTimeout + RetryAnswer) | ✅ |
| `sendWithRetry` | ✅ |
| `StartCountdown` | ✅ |
| `Tick` | ✅ |
| `NextQuestion` | ✅ |
| `Finish` + `RetryFinish` | ✅ |
| `ExitBattle` + `close()` | ✅ |
| `_answers` + `BattleFinished.answers` | ✅ |
| الشاشة + الويدجتس (Brief / Question / Result / Sheets) + الراوت + DI | ✅ |
| الترجمة (l10n) لكل نصوص الفلو | ✅ |

---

## 3. الحقول

| الحقل | النوع | بيتكتب امتى | عايش لفين | ليه موجود |
|---|---|---|---|---|
| `_questions` | `List<QuestionEntity>` | في `onLoad` بعد نجاح الجلب | لحد آخر الباتل | `onStart` و`NextQuestion` بياخدوا منه |
| `_fileId` | `String` | في `onLoad` مع الأسئلة | نفس الوقت | `Tick` بيبعته لـ `StartBattle` |
| `_battleId` | `String` | في `onStart` في الـ `(r)` | لحد `finish` | كل `answer_question` محتاجه |
| `_answers` | `List<(QuestionEntity, AnswerResultEntity)>` | في `onStart` (تفضي) و`onSubmit` عند نجاح الـ reveal | لحد `BattleFinished` | ملخص الباتل في شاشة النتيجة |
| `_timer` | `Timer?` | في `StartCountdown` وفي بداية كل سؤال | عضو في البلوك | عشان نقدر نوقفه في أي لحظة |
| `_stopwatch` | `Stopwatch` | اتعمل مرة واحدة مع البلوك | عمر البلوك | بيقيس وقت السؤال |

`_stopwatch` كائن واحد بيتعاد استخدامه: `reset()` بيصفّره، `start()/stop()` بيشغلوه ويوقفوه.

**مالوش حقل:** `remaining` و`index` و`phase` — الاتنين عايشين في الحالة، والبلوك بيقراهم منها. أي حقل بيخزّن نسخة منهم = حقيقتين هتتفرّق.

---

## 4. قاعدة المعالجة

**البلوك بيعالج حدث واحد في المرة.** لو 5 أحداث في الطابور، التاني مايبدأش غير لما الأول يخلص — **حتى لو الأول فيه `await`**. يعني مفيش حاجة بتحصل "في نفس الوقت" جوه البلوك، والـ `state` اللي الحدث بيقراها هي آخر ستيت اتعملت قبله.

دي القاعدة اللي بيقوم عليها الحارس في `onSubmit` والترتيب في `Tick`.

---

## 5. الميثودز — بالترتيب

### 5.1 الكونستركتور

خطوتين:

1. **`super(BattleInitial())`** — الستيت الأولى قبل أي حدث.
2. **`on<Event>(handler)`** — بيسجل في خريطة: "لما الحدث ده يوصل، نادي الدالة دي". التسجيل نفسه مابينفذش حاجة.

الدوال المحلية (`onLoad`, `onStart`, `onSubmit`, `sendWithRetry`) بتتقفل على `this`، فتقدر تقرا `state` وتكتب على الحقول.

> `onLoad() => (event, emit) async {}` معناها "دالة بترجع دالة". `onLoad()` بتنفذها فترجع الكلوزر، والكلوزر هو اللي بيتسجل.

---

### 5.2 `onLoad` — بيجيب الأسئلة

بينفذ لما يوصل `LoadQuestions` أو `RetryLoad`.

1. `emit(BattleLoading())` — الشاشة تعرض لودينج قبل أي انتظار.
2. `await getQuestionsUsecase(event.fileId)` — نداء Supabase. البلوك بيقف هنا.
3. `res.fold(...)`:
   - **`(l)`** → `emit(BattleError(failure: l))`. الحقول مابتتغيرش.
   - **`(r)`**:
     1. `_fileId = event.fileId`
     2. `_questions = r`
     3. `emit(BattleBriefReady(questions: r))`

**الترتيب مهم:** الحفظ قبل الـ emit.

---

### 5.3 `onStart` — بيعمل الباتل على السيرفر

بينفذ لما يوصل `StartBattle` أو `RetryStart`.

1. `emit(BattleStarting())` — دي الحالة اللي الشاشة هتعرض فيها "يلا!".
2. `await Future.delayed(1200ms)` — مدة ثابتة للأنيميشن، والبلوك بيعالج حدث واحد في المرة فمفيش حاجة بتسبقها.
3. `await startBattleUsecase(event.fileId)`.
4. `fold`:
   - **`(l)`** → `emit(BattleStartFailed(failure: l))`.
   - **`(r)`**:
     1. `_battleId = r` — السبب الوحيد لوجود النداء.
     2. `_answers = []` — ذاكرة ملخص الباتل تتفضى مع كل محاولة جديدة.
     3. `stampQuestion(_questions[0].id)` — `start_question` للسؤال الأول (fire-and-forget).
     4. `_stopwatch..reset()..start()` — الساعة تتصفّر وتشتغل من اللحظة دي.
     5. `_timer = Timer.periodic(1s, (_) => add(Tick()))` — تايمر السؤال الأول بيبدأ من هنا، مع الستوب ووتش في نفس اللحظة.
     6. `emit(BattleInProgress(...))` بأول سؤال:
        - `question: _questions[0]` · `index: 0` · `total: _questions.length`
        - `remaining: _questions[0].time`
        - `phase: answering` · `correctCount: 0`
        - `reveal: null` · `failure: null`

من هنا الشاشة بترسم السؤال الأول والتايمر شغال. نفس الخطوة بتتكرر في `NextQuestion` لكل سؤال.

> **`stampQuestion`:** دالة محلية جوه الكونستركتور بتنده `startQuestionUsecase` بـ `unawaited` — مش بتستنى الرد ومش بتغيّر الستيت. لو فشلت، السيرفر بيرجع لآخر `answered_at` في حساب الوقت، فالفشل مش بيكسر الباتل.

> **مخاطرة معلنة:** `_questions[0]` لو الليستة فاضية = crash. تتحل في البريف (زر اللعب يتقفل).

---

### 5.4 `onSubmit` — الرحلة الكاملة للإجابة

بيتنادى من `AnswerSelected` (بمفتاح) أو `AnswerTimeout` (بـ `null`) أو `RetryAnswer` (بمفتاح محفوظ أو `null`).

1. `final s = state` — لقطة.
2. `if (s is! BattleInProgress) return;`
3. `if (s.phase != answering && s.phase != failed) return;` — **الحارس**: يمنع تكرار الضغط، ويسمح بإعادة المحاولة بس من `failed`.
4. `_timer?.cancel()` — من هنا مفيش `Tick` جديد.
5. `_stopwatch.stop()` — `elapsed` بقى ثابت.
6. `timeTaken = _stopwatch.elapsed.inSeconds` — **مرة واحدة، ومش هيتغير** حتى لو فيه إعادة محاولة.
7. `emit(BattleInProgress(... phase: submitting, selectedKey: chosenKey ...))`:
   - نفس السؤال/index/total/correctCount
   - `remaining`: متجمّد للسؤال العادي، و`0` لو `chosenKey == null` (تايم أوت)
   - `reveal: null` · `failure: null`
8. بناء `AnswerQuestionParams` **مرة واحدة**.
9. `final res = await sendWithRetry(params);`
10. **`res.fold(...)`**:
    - **`(l)`** → `emit(... phase: failed, failure: l, selectedKey: chosenKey ...)` — الشاشة تعرض خطأ وإعادة المحاولة تبعت `RetryAnswer` بنفس المفتاح.
    - **`(r)`** → `_answers.add((s.question, r))` ثم `emit(... phase: revealing, reveal: r, correctCount: s.correctCount + (r.isCorrect ? 1 : 0) ...)`

- **الـ timeout (`chosenKey == null`):** `remaining` بيتصفّر، والسيرفر بيسجّل الصف بـ `chosen_answer = null` — و`BattleSummarySheet` بيميّزه إن `!isCorrect && chosenKey == null`.
- **`RetryAnswer`:** نفس `onSubmit` بالظبط — مفيش إعادة تشغيل للتايمر ولا للستوب ووتش، فالوقت المحسوب هو نفسه.

**اللي `onSubmit` مابيعرفوش:** عدد المحاولات ولا مدتها.

---

### 5.5 `sendWithRetry` — الدالة المساعدة

مسؤوليتها الوحيدة: **ترجّع نتيجة نهائية**. مابتلمسش `state`، ومابتطلعش `emit`، ومابتلمسش التايمر.

1. `attempt = 1`
2. `await answerQuestionUsecase(params)` — نفس الـ params بالحرف كل محاولة.
3. `Right` → `return` فوراً.
4. `Left` → خد الـ `failure`.
5. مش `NetworkFailure` ولا `TimeoutFailure` → `return` (إعادة نفس الطلب هتدي نفس الخطأ).
6. `attempt == 3` → `return`.
7. `await Future.delayed(300ms × 2^(attempt-1))` → 300 ثم 600.
8. `attempt++` → ارجع لـ 2.

**الشكل الصح (لوب، مش recursion):**

```dart
Future<Either<Failure, AnswerResultEntity>> sendWithRetry(
  AnswerQuestionParams params,
) async {
  var attempt = 1;

  while (true) {
    final res = await answerQuestionUsecase(params);
    final failure = res.fold<Failure?>((l) => l, (_) => null);

    if (failure == null) return res;                     // نجاح
    if (failure is! NetworkFailure &&
        failure is! TimeoutFailure) return res;          // مش قابل للإعادة
    if (attempt == 3) return res;                        // الميزانية خلصت

    await Future.delayed(
      Duration(milliseconds: 300 * (1 << (attempt - 1))),
    );
    attempt++;
  }
}
```

**ليه لوب مش recursion:** `attempt` متغير محلي؛ في الاستدعاء الذاتي بترجع لقيمته الأولى في كل مرة → الشرط مستحيل يتحقق → تكرار لا نهائي. ولو الاستدعاء الذاتي من غير `await`/`return`، النتيجة بتضيع والدالة الأم بتخلص قبل الطفل.

**الريتري آمن ليه؟** لأن `answer_question` idempotent على `(battle_id, question_id)`. لو المحاولة الأولى نجحت والرد ضاع، الإعادة بترجّع نفس الصف.

**أقصى انتظار إضافي:** 900ms (فوق زمن النداءات نفسها).

---

### 5.6 `StartCountdown` — بداية العد

1. `_timer?.cancel()` — لو فيه تايمر قديم (retry أو محاولة سابقة) يتقفل.
2. `emit(BattleCountdown(secondsLeft: 3))`.
3. `_timer = Timer.periodic(1s, (_) => add(Tick()))` — بيسجل مؤقت ويرجع فوراً. الهاندلر خلص هنا. كل ثانية الـ event loop بينادي الكولباك اللي بيضيف `Tick` للطابور.

---

### 5.7 `Tick` — النبضة

1. `final s = state`.
2. لو `s is BattleInProgress`:
   1. **حارس:** `if (s.phase != AnswerPhase.answering) return;`
      > لازم: لو الستيت `revealing` ووصل `Tick` متأخر (اتضاف قبل الضغط واتنفذ بعد ما الرد رجع)، هيطلع ستيت جديدة بـ `phase: revealing` **بدون `reveal`** → الشاشة تفقد حكم السيرفر.
   2. `next = s.remaining - 1`
   3. `next > 0` → `emit` بنفس الحقول ما عدا `remaining: next`.
   4. `next == 0` → `_timer?.cancel()` ثم `add(AnswerTimeout())`.
      - القفل قبل الإضافة، وإلا التايمر يبعت `AnswerTimeout` كل ثانية.
      - مبنطلعش ستيت بـ 0 — بنسيبها على 1 لحد ما الـ submit يطلع `submitting`.
3. لو `s is BattleCountdown`:
   1. `next = s.secondsLeft - 1`
   2. `next > 0` → `emit(BattleCountdown(next))`
   3. `next == 0` → `_timer?.cancel()` ثم `add(StartBattle(fileId: _fileId))`
4. أي حالة تانية → مفيش حاجة.

---

### 5.8 التسجيلات

```dart
on<LoadQuestions>(onLoad());
on<RetryLoad>(onLoad());
on<StartBattle>(onStart());
on<RetryStart>(onStart());
on<StartCountdown>(...);
on<Tick>(...);
on<AnswerSelected>((e, emit) => onSubmit(e.key, emit));
on<AnswerTimeout>((e, emit) => onSubmit(null, emit));
on<NextQuestion>(...async...);
on<RetryAnswer>((e, emit) => onSubmit(e.key, emit));
on<RetryFinish>((e, emit) => onFinish(emit: emit));
on<ExitBattle>(...);
```

الـ `=>` في `AnswerSelected/AnswerTimeout/RetryAnswer` بيرجّع الـ `Future` من `onSubmit`، فالبلوك بيستناها قبل الحدث اللي بعده.

---

## 6. الرحلة كاملة

```
Brief → StartCountdown → Tick×3 → StartBattle
      → (1200ms) → start_battle → start_question(Q1) → InProgress(Q1)
      → AnswerSelected/Timeout → submitting → [3 محاولات كحد أقصى]
      → revealing | failed ─(RetryAnswer)─┐
      → (الشاشة بعد عرض الـ reveal) NextQuestion
      → start_question(Qx) → InProgress(Qx) … → آخر سؤال → finish_battle
      → BattleFinished(finishResult, answers) → ResultView + BattleSummarySheet
```

---

## 7. اللي اتعمل في الفلو

### 7.1 `NextQuestion`

- **الحارس:** `s is BattleInProgress && s.phase == revealing` — مش هيشتغل قبل تأكيد الإجابة.
- لو `s.index == s.total - 1` → `await onFinish(emit: emit)`.
- غير كده:
  - `index = s.index + 1`
  - `stampQuestion(_questions[index].id)` — `start_question` للسؤال الجديد
  - `_stopwatch..reset()..start()`
  - `_timer?.cancel()` ثم `Timer.periodic(1s, ...)`
  - `emit(BattleInProgress(... answering))` بالسؤال الجديد و`remaining = _questions[index].time`

### 7.2 `onFinish` + `RetryFinish`

- `_timer?.cancel()`
- `emit(BattleFinishing())`
- `await finishBattleUsecase(_battleId)`
- نجاح → `emit(BattleFinished(finishResult: r, answers: _answers))`
- فشل → `emit(BattleFinishFailed(failure: l))`; `RetryFinish` بيعيد النداء (الدالة idempotent: لو `completed` بترجع المخزّن).

### 7.3 `ExitBattle` + `close()`

- `ExitBattle`: `_timer?.cancel()` · `_stopwatch.stop()` → `emit(BattleExited())`. مفيش نداء سيرفر — المحاولة هتتقفل `expired` لما يلعب تاني أو بالـ cron.
- `close()`: `_timer?.cancel()` قبل `super.close()`.

### 7.4 الشاشة

- `AnimatedSwitcher` بمفتاح مميز لكل مرحلة ولكل سؤال.
- `BattleLoading / BattleFinishing / BattleInitial` → لودينج.
- `BattleCountdown` → `CountdownOverlay`.
- `BattleStarting` → «يلا!» + «استعد للمعركة».
- `BattleBriefReady` → `BriefView` (وتحتها `ScoringSheet` «إزاي بنحسب؟»).
- `BattleError` → شاشة خطأ + retry `LoadQuestions`.
- `BattleStartFailed` / `BattleFinishFailed` → خطأ + retry.
- `BattleInProgress`:
  - `failed` → شاشة خطأ + retry `RetryAnswer(key: state.selectedKey ?? '')`.
  - غير كده → `QuestionView` (التايمر، الاختيارات، الـ reveal، زر الخروج + `ExitBattleDialog`).
- `BattleFinished` → `ResultView` وضغطة على كارت النتيجة تفتح `BattleSummarySheet`.
- بعد الـ reveal: الشاشة بتعمل `NextQuestion` بعد تأخير.

### 7.5 الملخص والترجمة

- **`BattleSummarySheet`:** بياخد `BattleFinished.answers` — ليستة `(QuestionEntity, AnswerResultEntity)` بتتجمع في `onSubmit` عند نجاح الـ reveal (وفي `onStart` بتتفضى). الكارت:
  - أخضر = صح · أحمر = غلط · أصفر = تايم أوت (`!isCorrect && chosenKey == null`).
  - الضغط عليه يفتحه: «إجابتك» + «الإجابة الصحيحة» لو غلط، أو رسالة «الوقت خلص قبل ما تجاوب».
- **`ScoringSheet`:** شرح حساب XP (فرق الأداء عن أحسن محاولة) وكوينز السلّم (10 / 15 / 25).
- **l10n:** كل نصوص الفلو في `assets/translations/ar.json` و`en.json` تحت `battle.*` — مفيش عربي مكتوب جوه الكود.

### 7.6 مؤجل بقرار المستخدم

- شرح لكل إجابة جوه السؤال، وصوت الإجابة الصح → هيتظبطوا في سياق البوس (فايبز مختلفة Chapter / Subject Boss).
- رسالة النتيجة النهائية · لوجو الدارك · عملة PNG.
