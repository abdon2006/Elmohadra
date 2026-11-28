# مرجع: الـ DI (injectable) والـ Router (GoRouter)

> مرجع تفصيلي — مش جزء من `learning-topics.md` (اللي فيه الفكرة في سطر).
> كل جدول هنا مبني على الكود الفعلي في المشروع + سلوك المكتبة نفسها
> (`injectable 3.0.0` / `go_router`).

---

# الجزء الأول — DI / injectable

## 1. الفكرة في 3 سطور

بدل ما الكلاس يعمل `new` للي محتاجه، بيطلبه من **كونتينر** (get_it).
الكونتينر هو اللي يعرف: يعمل نسخة إمتى، وكام نسخة، وتعيش قد إيه.

- **الفايدة:** تبديل التنفيذ (Interface → Impl)، تيست سهل، ونسخة واحدة مشتركة
  لما تكون مطلوبة.
- **الثمن:** التسجيل لازم يتولد (`build_runner`)، ولو النوع غلط الأخطاء تظهر
  وقت التشغيل مش وقت الـ compile.

## 2. أنواع التسجيل — الجدول الأساسي

| annotation | get_it equivalent | النسخة بتتعمل إمتى | كام نسخة | بتعيش قد إيه | استخدمه إمتى |
|---|---|---|---|---|---|
| `@injectable` | `registerFactory` | كل ما حد يطلبها | جديدة كل مرة | لحد ما صاحبها يخلص | usecases، blocs/cubits اللي عايزين حالة جديدة كل شاشة، helpers بلا حالة |
| `@lazySingleton` | `registerLazySingleton` | أول ما حد يطلبها | واحدة | طول عمر التطبيق | datasources، repositories، clients، blocs اللي حالتهم لازم تفضل |
| `@singleton` | `registerSingleton` | **فورًا** وقت `configureDependencies()` | واحدة | طول عمر التطبيق | نفس lazySingleton بس لازم تبقى جاهزة من أول لحظة (نادر) |
| `@factoryParam` | `registerFactoryParam` | كل طلب | جديدة | لحد ما صاحبها يخلص | الكلاس محتاج parameter وقت الإنشاء (`id`، `config`) |
| `@injectable` + `cache: true` | `registerCachedFactory` | أول طلب | واحدة (مخزّنة) | لحد `reset` | عايز factory بس بنفس النسخة (نادر) |
| `@module` + method عليها `@lazySingleton`/`@singleton`/`@factoryMethod` | حسب الـ annotation | حسب النوع | حسب النوع | حسب النوع | أنواع من مكتبات خارجية مش بنقدر نحط عليها annotation |
| `@preResolve` | `*Async` + انتظار | وقت `configureDependencies()` | حسب النوع | حسب النوع | لازم تنتظر `Future` قبل تشغيل التطبيق (`SharedPreferences`) |

> **ملاحظة إصدار:** `@provides` اتشالت في injectable 3 — بدالها `@factoryMethod`.

## 3. `lazySingleton` مقابل `singleton` — الفرق اللي بيتلخبط

| | `@lazySingleton` | `@singleton` |
|---|---|---|
| وقت الإنشاء | أول `getIt<T>()` | أول `configureDependencies()` |
| لو مش مستخدمة | مش بتتعمل خالص | بتتعمل وتاخد وقت/ذاكرة |
| لو إنشاؤها فشلت | تفشل وقت الاستخدام | تفشل **وقت بدء التطبيق** (أوضح) |
| الاستخدام النموذجي | أغلب الحاجات | حاجة أساسية لازم تتأكد إنها شغالة بدري |

## 4. باراميترات الـ annotation نفسها

| باراميتر | معناه |
|---|---|
| `as:` | سجّل النسخة تحت **نوع تاني** (عادة Interface). من غيره النوع المسجل هو الكلاس نفسه |
| `env:` / `@Environment('dev')` | التسجيل في بيئة معينة بس (`dev` / `prod` / `test`) |
| `order:` | ترتيب التهيئة بين الـ singletons (اللي بيتعتمد على غيره يتأخر) |
| `scope:` | تسجيل جوه scope في get_it (تشيله وتعيده بـ scope) |
| `dispose:` | callback يتنادى وقت `getIt.dispose()` (تنضيف موارد) |
| `signalsReady:` / `dependsOn:` | لـ `@singleton` — إشارات الجاهزية والاعتماديات |
| `cache:` | لـ `@injectable` بس — يخلي الـ factory يحتفظ بأول نسخة |

## 5. في مشروعنا: مين مسجل إيه

| الطبقة | النوع | مثال |
|---|---|---|
| Data sources | `@LazySingleton(as: XDatasource)` | `ChapterDatasourceImpl` |
| Repositories | `@LazySingleton(as: XRepository)` | `ChapterRepositoryImpl` |
| Usecases | `@injectable` | `GetChaptersUsecase` |
| Auth bloc | `@lazySingleton` | `AuthBloc` (لازم حالة واحدة لكل التطبيق) |
| شاشات المحتوى blocs | `@lazySingleton` | `ChapterBloc`, `FileBloc`, `CharacterBloc` |
| Sign-in/Sign-up blocs + Cubits | `@injectable` | `SignInBloc`, `SignUpBloc`, `SignupCubit` |
| SubjectBloc | `@injectable` | لكن بيتعمله provider مرة واحدة في `main.dart` |
| Locale/Theme cubits | `@LazySingleton()` | `LocaleCubit`, `ThemeCubit` |
| `SupabaseClient` | `@lazySingleton` جوه `@module` | `RegisterModule` |
| `SharedPreferences` | `@preResolve` جوه `@module` | `RegisterModule` |

## 6. الحقن في شجرة الودجتس

```dart
BlocProvider(create: (_) => getIt<ChapterBloc>())
```

**مهم:** `BlocProvider(create:)` بيعمل `close()` للبلوك لما الـ provider يتشال من
الشجرة. فلو البلوك `@lazySingleton` والـ provider جوه شاشة (مش في `main.dart`)،
أول ما الشاشة تتقفل البلوك بيتقفل — والنسخة الـ singleton بقت **ميتة** وأي
استخدام بعد كده بيرمي.

- عندنا الـ providers في `main.dart` → عايشين طول عمر التطبيق → مفيش المشكلة.
- لو عملت provider لبلوك singleton جوه شاشة → استخدم `BlocProvider.value` بدل
  `create` عشان ما يتقفلش بالغلط.

## 7. الفخاخ اللي وقعنا فيها فعليًا

1. **الحالة القديمة:** بلوك `@lazySingleton` بيفضل شايل `Success` من شاشة قبلها →
   أول فريم في شاشة تانية بيعرض داتا غلط. الحل اللي عملناه: `_loadedFor`
   (البلوك يعرف الداتا بتاعة مين).
2. **`SubjectBloc` عليه `@injectable`** لكنه بيتعمله provider مرة واحدة في
   `main.dart` → عمليًا نسخة واحدة. مفيش ضرر، بس الـ annotation بيوحي بحاجة
   والواقع حاجة تانية.
3. **نسيان الـ regenerate:** `injection.config.dart` **مولّد** — أي تغيير في
   الـ annotations مش هيبان غير بعد `build_runner`.

## 8. أوامر

```bash
dart run build_runner build --delete-conflicting-outputs   # توليد injection.config.dart
dart run build_runner watch                                # أثناء التطوير
```

```dart
getIt<X>()                 // اطلب نسخة
getIt.isRegistered<X>()    // متسجل؟
getIt.reset()              // في التيست: شيل كل التسجيلات
getIt.resetLazySingleton<X>()
```

---

# الجزء الثاني — GoRouter

## 1. `GoRouter` — باراميترات المستوى الأعلى

| parameter | النوع | وظيفته | عندنا |
|---|---|---|---|
| `initialLocation` | `String` | أول مسار لما التطبيق يفتح | `/splash` |
| `routes` | `List<RouteBase>` | شجرة الراوتس | `ShellRoute` + 5 راوتس برّه |
| `redirect` | `FutureOr<String?> Function(BuildContext, GoRouterState)` | يتنفذ **قبل** كل تنقل؛ ترجّع مسار بديل أو `null` | منطق الـ auth كله |
| `refreshListenable` | `Listenable` | لما يتنبّه، GoRouter يعيد تقييم الـ `redirect` من غير تنقل | `AuthNotifier` |
| `errorBuilder` | `Widget Function(BuildContext, GoRouterState)` | شاشة المسار الغلط | مش مستخدم (بيظهر الخطأ الافتراضي) |
| `errorPageBuilder` | `Page Function(...)` | نفس الحاجة بس بـ Page | مش مستخدم |
| `navigatorKey` | `GlobalKey<NavigatorState>` | مفتاح الـ Navigator الجذري (للتنقل من غير context) | مش مستخدم |
| `observers` | `List<NavigatorObserver>` | مراقبة التنقل (تحليلات، RouteObserver) | مش مستخدم |
| `debugLogDiagnostics` | `bool` | يطبع كل تنقل في الـ console | مش مستخدم |
| `redirectLimit` | `int` | أقصى عدد redirects متتالية (حماية من الحلقات) | الافتراضي (5) |
| `initialExtra` | `Object?` | `extra` أول مسار | مش مستخدم |
| `restorationScopeId` | `String` | استعادة حالة التنقل بعد إعادة تشغيل النظام | مش مستخدم |
| `onException` | `void Function(BuildContext, GoRouterState, GoException)` | التقاط أخطاء التنقل | مش مستخدم |

## 2. `GoRoute` — باراميترات الراوت

| parameter | النوع | وظيفته | ملاحظة |
|---|---|---|---|
| `path` | `String` | المسار | **نسبي** جوه راوت أب (`:subjectId/chapters`)، **مطلق** في الجذر (`/signin`) |
| `name` | `String?` | اسم للاستخدام في `goNamed`/`pushNamed` | عندنا كل الراوتس ليها اسم في `AppRoutes` |
| `builder` | `Widget Function(BuildContext, GoRouterState)` | يرجّع Widget، وFlutter يعمل `MaterialPage` افتراضي | مستخدم في splash/reset/newPass |
| `pageBuilder` | `Page Function(BuildContext, GoRouterState)` | انت اللي تعمل الـ `Page` (انتقالات مخصصة، `pageKey`) | عندنا `buildPageTransition` |
| `routes` | `List<RouteBase>` | أطفال (nested) — الـ path بيتراكم | `/subjects` → `chapters` → `files` |
| `redirect` | `FutureOr<String?> Function(...)` | redirect خاص بالراوت (بعد الـ global) | مش مستخدم |
| `parentNavigatorKey` | `GlobalKey<NavigatorState>?` | يفتح الشاشة على navigator الأب (تغطي الـ BottomNav) | مش مستخدم |
| `onExit` | `ExitCallback?` | تأكيد قبل الخروج من الشاشة (زي `WillPopScope`) | مش مستخدم |
| `caseSensitive` | `bool` | حساسية حالة الحروف في المسار | الافتراضي `true` |

### `builder` مقابل `pageBuilder`
- `builder` = "اديني الودجت" → أبسط، لكن مفيش تحكم في الانتقال.
- `pageBuilder` = "اديني الـ Page كاملة" → تحكم في `key`, `transitionDuration`,
  `transitionsBuilder`. عشان كده كل شاشاتنا الكبيرة بتستخدمه.

## 3. `ShellRoute` — الغلاف الثابت

| parameter | وظيفته | عندنا |
|---|---|---|
| `builder` | `(context, state, child)` → الـ shell حوالين الشاشة الحالية | `MainShell` (BottomNav + FAB) |
| `routes` | الراوتس اللي بتعيش جوه الـ shell | home / subjects (+أطفالها) / vault / profile |
| `navigatorKey` | Navigator خاص بالـ shell | مش مستخدم |
| `observers` | مراقبين للـ shell | مش مستخدم |
| `parentNavigatorKey` | مين الأب | مش مستخدم |

**نتيجة عملية:** أي شاشة جوه `ShellRoute` بيفضل الـ BottomNav تحتها → لازم
`padding` سفلي (عندنا `120.h`) عشان آخر عنصر ما يتغطاش.

## 4. `GoRouterState` — إيه اللي بيوصل للشاشة

| property | معناه | مثال عندنا |
|---|---|---|
| `uri` | الـ URI الكامل | `/subjects/x/chapters?q=...` |
| `matchedLocation` | المسار اللي اتطابق فعليًا | `/subjects/x/chapters` |
| `fullPath` | المسار الكامل بعد تركيب الأب | نفس الشكل |
| `pathParameters` | قيم `:params` | `{'subjectId': 'x', 'chapterId': 'y'}` |
| `queryParameters` | قيم `?a=b` | `{'email': ...}` في signup |
| `extra` | أي object بيتبعت مع التنقل | `subjectTitle` |
| `name` | اسم الراوت | `AppRoutes.chapters` |
| `pageKey` | مفتاح الصفحة (لازم في `CustomTransitionPage`) | مستخدم |
| `error` | خطأ التنقل لو فيه | — |

### ⚠️ `extra` مش جزء من الـ URL
- مش بيتحفظ، ومش بيتعمله restore.
- لو التطبيق اتقفل وفتح تاني على نفس المسار، أو الرابط اتفتح من برّه →
  `extra` = `null`.
- عشان كده دايماً لازم يكون فيه **fallback** من الداتا نفسها (زي ما عملنا في
  عنوان المادة).

## 5. طرق التنقل

| method | بتعمل إيه | امتى تستخدمها |
|---|---|---|
| `context.go(path)` | **تستبدل** المسار الحالي | التبويبات (BottomNav) |
| `context.goNamed(name)` | نفس الحاجة بالاسم | نفس الحاجة |
| `context.push(path)` | **تضيف** فوق، وسهم رجوع | الشاشات الداخلية (شابتر → ملفات) |
| `context.pushNamed(name)` | نفس الحاجة بالاسم | نفس الحاجة |
| `context.pushReplacement(path)` | تستبدل الحالي بالجديد (مفيش رجوع للأول) | splash → home |
| `context.replace(path)` | تستبدل أعلى صفحة | حالات خاصة |
| `context.pop()` | ترجع | سهم الرجوع |
| `context.canPop()` | فيه حاجة تحتها؟ | قبل pop آمن |

### `push` بترجع `Future`
```dart
await context.push('/...');   // بيخلص لما الشاشة اللي فوق تتقفل
```
ودي اللي استخدمناها للـ refresh بعد الرجوع.

## 6. شجرة الراوتس عندنا

```
GoRouter(initialLocation: /splash, refreshListenable: AuthNotifier)
│
├─ ShellRoute → MainShell(child, state)     ← BottomNav + FAB
│  ├─ /                    (home)
│  ├─ /subjects            (SubjectsScreen)
│  │  └─ :subjectId/chapters        (ChaptersScreen)   ← extra: subjectTitle
│  │     └─ :chapterId/files        (FilesScreen)
│  ├─ /vault               (placeholder)
│  └─ /profile             (ProfileScreen)
│
├─ /signin      (SignInBloc)
├─ /signup      (SignupCubit + SignUpBloc)
├─ /splash
├─ /newPass
└─ /resetPass
```

`AppRoutes` فيه كمان `battle` و`friends` — **معرّفين بس مش متسجلين** في الشجرة
(هيتسجلوا في Phase 6).

## 7. الـ `redirect` عندنا — جدول الحالات

| حالة `AuthBloc` | النتيجة |
|---|---|
| `AuthInitial` / `AuthLoading` | `null` — عدّي (⚠️ دي نقطة الخطر اللي اتكلمنا عنها) |
| `AuthAuthenticated` | لو رايح signin/signup/reset/newPass أو splash → `/` |
| `AuthNewUser` | لو رايح auth route → `null`، غير كده → `/signup?email=..&id=..` |
| `AuthUnAuthenticated` | لو رايح auth route → `null`، غير كده → `/signin` |
| `AuthError` | نفس `UnAuthenticated` |
| `ResetPasswordLinkSent` | `null` |
| `ResetPasswordLinkReceived` | `/newPass` |
| `PasswordUpdated` | `null` |

### قواعد الـ redirect
- بيرجّع **مسار** (String) — ممنوع تعمل `context.go` جواه.
- بيتنفذ قبل كل تنقل، **وبعد** أي `refreshListenable` notification.
- لو بيرجّع نفس المسار اللي إنت رايحه → مفيش تنقل جديد (مفيش حلقة).
- `redirectLimit` بيمنع الحلقات اللانهائية.

## 8. ليه `refreshListenable` موجود؟

الـ `redirect` بيتنفذ وقت **التنقل**. لو إنت واقف على شاشة والـ auth اتغير
(مثلاً الجلسة انتهت)، مفيش تنقل → مفيش redirect → الشاشة تفضل زي ما هي.

`AuthNotifier` بيحوّل `AuthBloc.stream` لـ `Listenable`:
```dart
authBloc.stream.listen((_) => notifyListeners());
```
فلما الحالة تتغير، GoRouter يعيد تقييم الـ redirect فورًا. و`AuthNotifier`
بيعمل subscribe → لازم `dispose()` وإلا الـ stream subscription يتسرب.

## 9. فخاخ GoRouter

1. **نسبي مقابل مطلق:** `GoRoute.path` جوه أب = نسبي (`chapters`)، و
   `context.push` = مطلق (`/subjects/x/chapters`).
2. **`extra` مش persisted** (شوف فوق) — دايماً fallback.
3. **`pageKey`:** لو نسيت `key: state.pageKey` في `CustomTransitionPage`،
   الانتقالات/الـ state ممكن تتبهدل.
4. **`ShellRoute` + `push`:** الشاشة الجديدة بتفضل جوه الـ shell (BottomNav
   ظاهر). لو عايزها تغطيه → `parentNavigatorKey` أو راوت برّه الـ shell.
5. **`context.push` لنفس المسار** بيكرر الشاشة (مفيش dedupe).
6. **`redirect` مش async آمن:** لو محتاج تنتظر حاجة، ارجّع `Future` من الـ
   redirect بس متعملش navigation جواه.
7. **الـ `state` في `MainShell`:** `currentIndex` بيتحسب من
   `state.matchedLocation` — ولو أضفت راوت جديد جوه الـ shell، لازم تضيفه في
   الـ switch وإلا هيقع على `0`.

## 10. قواعد المشروع (خلاصة)

1. كل مسار له اسم ثابت في `AppRoutes`.
2. التبويبات بـ `go`، الشاشات الداخلية بـ `push`.
3. أي شاشة جوه الـ shell → `padding` سفلي `120.h`.
4. أي بيانات مش في الـ URL → `extra` + fallback من الداتا.
5. الشاشات الكبيرة → `pageBuilder` بـ `buildPageTransition`.
6. أي تغيير في annotations → `build_runner` قبل التشغيل.
