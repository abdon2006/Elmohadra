# مرجع: الصلاحيات — GRANT و RLS و Policy

> مرجع تفصيلي لمشروع المحاضرة. مبني على:
> - `supabase/migrations/0001` → `0013`
> - سلوك Postgres (RLS) و PostgREST (اللي Supabase بيشتغل فوقه)
>
> **تحديث 2026-12-22:** اللي بعد `0013` (خصوصًا `0022`–`0026`) عدّل grants/دوال
> `users`: `university` اتشال و`college_id` دخل، و`rank_key` اتضاف، ودوال
> `level_for_xp`/`rank_for_level`/`grant_xp`/`start_question`/`get_batch_leaderboard`
> اتضافوا. المرجع الحيّ للوضع الحالي هو `supabase/schema/README.md`.
>
> الهدف: تعرف **مين بيمنع إيه**، وإزاي تشخّص أي مشكلة صلاحيات بسرعة.
> الملف مرتب بالترتيب المنطقي اللي الطلب بيمشي بيه فعلًا.

---

## 0) ليه 4 طبقات مش 3؟

الناس بتقول "RLS و Policy" كأنهم حاجة واحدة. الحقيقة إنهم 3 حاجات + الهوية:

| الطبقة | السؤال | لو اترفضت |
|---|---|---|
| **الهوية (JWT)** | إنت مين؟ | 401 / تعامل كـ `anon` |
| **GRANT** | مسموح لك تلمس الجدول/العمود ده أصلًا؟ | **خطأ** `42501` |
| **RLS** | الجدول ده بيتفلتر؟ | مفيش فلترة (أو منع كامل لو مفعّل) |
| **Policy** | أنهي صفوف بالظبط؟ | **صامت**: 0 صفوف |

ولو خلطت بين GRANT و Policy هتضيع وقت طويل تعدّل policy والسبب أصلًا grant ناقص.

---

## 1) المصطلحات في سطرين

| مصطلح | معناه |
|---|---|
| **role** | مستخدم على مستوى Postgres (`anon` / `authenticated` / `service_role`) |
| **JWT** | التوكن اللي Supabase بيديه للعميل، فيه `role` و`sub` (uid) |
| **GRANT** | صلاحية على كائن (جدول/عمود/دالة/sequence) لـ role |
| **REVOKE** | سحب الصلاحية |
| **RLS** | Row Level Security — تفعيل فلترة الصفوف على جدول |
| **Policy** | قاعدة واحدة تحدد الصفوف المسموحة (جزء من RLS) |
| **`using`** | شرط على **الصفوف الموجودة** (تشوفها/تعدّلها/تمسحها) |
| **`with check`** | شرط على **الصف الجديد** بعد الإدخال/التعديل |
| **PostgREST** | الطبقة اللي بتحوّل REST لـ SQL، وهي اللي بتعمل `set role` |
| **service_role** | role السيرفر، بيعدّي RLS بالكامل |

---

## 2) رحلة الطلب كاملة

```
Flutter (supabase_flutter)
   │  Authorization: Bearer <JWT>
   ▼
PostgREST
   │  يقرأ role من الـ JWT → SET LOCAL ROLE authenticated
   ▼
Postgres
   ├─ 1) USAGE على schema public؟ ──────────── لا ──► permission denied for schema
   ├─ 2) GRANT على العملية (جدول/عمود)؟ ────── لا ──► 42501 permission denied
   ├─ 3) RLS مفعّل على الجدول؟
   │      ├─ لا  ──► كل الصفوف (مفيش فلترة)
   │      └─ نعم ──► 4) اجمع policies للـ command + الـ role
   │                    ├─ مفيش policy ──► منع (SELECT: 0 صفوف / INSERT: error)
   │                    └─ فيه ──► 5) طبّق using (صفوف موجودة)
   │                               6) طبّق with check (صف جديد)
   ▼
JSON response
```

**قاعدة ذهبية:** الفحص **بالترتيب**. أول واحد يفشل بيوقف كل حاجة، والباقي مش بيتنفذ.

---

## 3) الطبقة 0 — الهوية (JWT)

Supabase بيصدر JWT فيه:

```json
{
  "sub": "b1f3...uuid",
  "role": "authenticated",
  "email": "student@example.com"
}
```

والدوال اللي بتستخدمها جوه السياسات:

| دالة | بترجّع إيه |
|---|---|
| `auth.uid()` | الـ uuid من `sub` (أو `null` لو مش مسجل) |
| `auth.role()` | الـ role من الـ JWT (`anon` / `authenticated`) |
| `auth.jwt()` | الـ JWT كامل كـ jsonb (للـ claims الزيادة) |
| `current_user` | الـ role اللي Postgres شغال بيه دلوقتي |

**الأدوار التلاتة:**

| role | مين | صلاحياته |
|---|---|---|
| `anon` | مش مسجل (مفيش توكن) | اللي GRANT/Policy بيسمحوا له بس |
| `authenticated` | مسجل | اللي GRANT/Policy بيسمحوا له بس |
| `service_role` | السيرفر (Edge Function) | **بيعدّي RLS بالكامل** + grants واسعة |

> ⚠️ `service_role` مفتاحه ما ينزلش التطبيق أبدًا. اللي معاه المفتاح ده = أدمن على الداتابيز.

---

## 4) الطبقة 1 — GRANT

### 4.1 أنواع الـ GRANT

| النوع | مثال | بيمنع إيه |
|---|---|---|
| **Schema USAGE** | `grant usage on schema public to authenticated` | الوصول للسكيما أصلًا |
| **Table** | `grant select on public.subjects to authenticated` | العملية كلها |
| **Column** | `grant update (name) on public.users to authenticated` | عمود واحد |
| **Sequence** | `grant usage on sequence ... to ...` | `nextval` (لو بتستخدم serial) |
| **Function** | `grant execute on function ... to authenticated` | استدعاء RPC |

العمليات: `select` / `insert` / `update` / `delete` / `truncate` / `references` / `trigger`.

### 4.2 Column-level — السلاح الوحيد ضد تعديل عمود واحد

```sql
-- الحالة الحالية بعد 0024 (university اتشال و college_id للـ insert بس)
revoke update on public.users from authenticated;
grant update (name, nickname, academic_year, avatar_key, last_file_id, last_seen_at)
  on public.users to authenticated;
```

**ليه ده مهم؟** لأن RLS بيشتغل على **صفوف**، مش أعمدة. مفيش policy تقدر تقول "الصف ده، بس من غير عمود `xp`".

**الثمن:** بعد الـ revoke، `select *` على الجدول هيفشل لو فيه عمود مسحوب من الـ select. عشان كده في حالة `questions` استخدمنا **View** بدل column grants.

### 4.3 Default privileges — النقطة اللي بتلخبط الكل

Supabase بيعمل في مشروعك حاجة زي كده (مرة واحدة، على مستوى السكيما):

```sql
alter default privileges in schema public
  grant all on tables to anon, authenticated, service_role;
```

معناها: **أي جدول جديد** يتعمل في `public` → بياخد `ALL` (select/insert/update/delete) تلقائيًا للـ roles دي.

| الخاصية | التفصيل |
|---|---|
| بتطبق على | الكائنات **الجديدة** بس، مش الموجودة |
| مرتبطة بـ | الـ role اللي عمل الـ `alter` (عادة `postgres`) |
| النتيجة | لو ما عملتش `revoke`، الجدول عنده كتابة للعميل |

**عندنا:** `0001` بيقولها صريح:

```sql
-- Every table is protected. Table-level grants come from Supabase's default
-- privileges (anon and authenticated get full DML on public tables), so RLS
-- is the only thing that actually restricts access.
```

> ⚠️ ودي بالظبط النقطة المتضاربة مع `0008` و`0012` — شوف قسم **14) فجوات محتاجة تحقق**.

### 4.4 REVOKE

```sql
revoke select on public.questions from authenticated, anon;   -- 0001
revoke update on public.users from authenticated;             -- 0002
revoke insert on public.users from authenticated;             -- 0003
```

**مهم:** `revoke` على الجدول بيسحب الصلاحية الجدولية، لكن **مش** بيسحب column grants. ولو فيه grant على مستوى الجدول + grant على مستوى العمود، الاتنين بيتجمعوا (الأوسع بيكسب).

### 4.5 الخطأ اللي بيظهر

```
ERROR: permission denied for table subjects   (SQLSTATE 42501)
```

ده **مش** RLS. ده GRANT. لو شفت الرسالة دي، ابحث في الـ grants مش في الـ policies.

---

## 5) الطبقة 2 — RLS

### 5.1 التفعيل

```sql
alter table public.subjects enable row level security;
```

عندنا كل الجداول الـ 18 مفعّلة (`0001` سطر ~236)، و`user_file_progress` في `0012`.

### 5.2 Default deny — أهم قاعدة

بمجرد ما RLS يتفعّل:

| الحالة | النتيجة |
|---|---|
| مفيش policy للعملية | **ممنوع** (مفيش صفوف) |
| فيه policy والشرط `false` | ممنوع |
| فيه policy والشرط `true` | مسموح |

يعني **RLS مفعّل + صفر policies = جدول مقفول تمامًا**. وده مقصود: الأمان الافتراضي هو المنع.

### 5.3 مين بيعدّي RLS؟

| الحالة | بيعدّي؟ |
|---|---|
| `service_role` (عنده `bypassrls`) | ✅ |
| **مالك الجدول** (عادة `postgres`) | ✅ |
| `authenticated` / `anon` | ❌ (بيتفلتروا) |
| `force row level security` مفعّل | حتى المالك بيتفلتر |

> 🚨 **فخ التشخيص رقم 1:** الـ SQL Editor في Supabase بيشتغل بـ `postgres` = مالك الجدول = **بيتخطى RLS**. فلو جربت استعلام هناك وطلع بيانات، ده **مش** دليل إن العميل هيشوفها.

### 5.4 `force row level security`

```sql
alter table public.users force row level security;
```

بيخلي حتى المالك يخضع للـ policies. نادر الاستخدام، بس مفيد لو عايز تختبر بنفسك من الـ SQL Editor.

---

## 6) الطبقة 3 — Policy

### 6.1 التشريح

```sql
create policy "Users read subjects" on public.subjects
  for select to public
  using (auth.role() = 'authenticated');
```

| جزء | معناه | ملاحظات |
|---|---|---|
| `"Users read subjects"` | اسم السياسة | لازم يكون فريد على الجدول |
| `on public.subjects` | الجدول | — |
| `for select` | العملية (`select`/`insert`/`update`/`delete`/`all`) | `all` = الأربعة |
| `to public` | الـ roles | `public` = كل الـ roles (بما فيهم `anon`) |
| `using (...)` | شرط الصفوف الموجودة | مطلوب لـ select/update/delete |
| `with check (...)` | شرط الصف الجديد | مطلوب لـ insert/update |

### 6.2 `using` مقابل `with check` — الجدول الحاسم

| العملية | `using` | `with check` |
|---|---|---|
| `select` | ✅ يحدد الصفوف اللي تشوفها | ❌ مش مستخدم |
| `insert` | ❌ مش مستخدم | ✅ يحدد الصفوف اللي تقدر تدخلها |
| `update` | ✅ الصفوف اللي تقدر تعدّلها | ✅ شكل الصف **بعد** التعديل |
| `delete` | ✅ الصفوف اللي تقدر تمسحها | ❌ مش مستخدم |

**مثال يوضح الفرق:**

```sql
create policy "student updates own answers"
  on public.battle_answers
  for update to authenticated
  using (auth.uid() = user_id)          -- تقدر تلمس إجاباتك إنت
  with check (auth.uid() = user_id);    -- وما ينفعش تحوّلها لصاحب تاني
```

لو نسيت `with check` في update → المستخدم يقدر يغيّر `user_id` لصف مش بتاعه (سرقة/تزوير). ولو السياسة `for all`، `with check` بتاخد نفس قيمة `using` افتراضيًا.

**فشل `with check` بيطلع error** مش 0 صفوف:

```
ERROR: new row violates row-level security policy for table "battle_answers"
```

### 6.3 `to public` مش معناها "مسموح للكل"

```sql
to public using (auth.role() = 'authenticated')
```
- `to public` = السياسة **موجودة** لكل الـ roles.
- الشرط جوه `using` هو اللي بيمنع `anon`.

**الأنضف:** `to authenticated using (true)` — أوضح ومفيش لبس.

### 6.4 Permissive مقابل Restrictive

| النوع | الافتراضي | التجميع |
|---|---|---|
| `permissive` (افتراضي) | ✅ | **OR** — أي سياسة تسمح → الصف بيعدي |
| `restrictive` | ❌ | **AND** — لازم كل السياسات الـ restrictive توافق كمان |

```sql
create policy "only during battle hours" on public.battle_answers
  as restrictive
  for all to authenticated
  using (now() between '08:00' and '23:00');
```

الـ restrictive **مش** بتسمح لوحدها — محتاجة سياسة permissive واحدة على الأقل. فايدتها إنك تضيف شرط عام على كل السياسات بدون ما تكرره.

### 6.5 تعدد السياسات

عندك سياستين `select` على نفس الجدول → النتيجة **اتحاد (OR)**:

```sql
-- صفوفك
using (auth.uid() = user_id)
-- أو الصفوف العامة
using (is_public = true)
```

النتيجة: صفوفك + الصفوف العامة.

**لكن:** سياسة زيادة **بتوسّع** الوصول، مش بتضيّقه. عشان كده `0006` شال سياسة مكررة على `characters` — مش لأنها خطرة، لأنها بتلخبط التشخيص.

### 6.6 تسمية السياسات

عندنا نمطين في المشروع:

| النمط | مثال |
|---|---|
| جملة وصفية | `"Users read subjects"`, `"Users manage own battles"` |
| snake_case | `"users_select_own"`, `characters_select` |

مش مشكلة، بس الأفضل تختار نمط واحد. الاسم بيظهر في `pg_policies` وبيساعدك وقت التشخيص.

---

## 7) ترتيب التقييم — إيه اللي بيحصل بالظبط

| # | الفحص | لو فشل |
|---|---|---|
| 1 | JWT صالح؟ | 401 / يتعامل كـ `anon` |
| 2 | `usage` على السكيما | `permission denied for schema public` |
| 3 | GRANT على العملية | **`42501 permission denied for table`** |
| 4 | RLS مفعّل؟ | لو لا → كل الصفوف |
| 5 | فيه policy للـ command + role؟ | لو لا → منع |
| 6 | `using` على الصفوف الموجودة | صفوف مستبعدة **بدون error** |
| 7 | `with check` على الصف الجديد | **error** `new row violates row-level security policy` |

### جدول النتيجة النهائية

| السبب | SELECT | INSERT | UPDATE | DELETE |
|---|---|---|---|---|
| GRANT ناقص | **error 42501** | error 42501 | error 42501 | error 42501 |
| RLS مفعّل ومفيش policy | **0 صفوف** | error RLS | 0 صفوف | 0 صفوف |
| Policy موجودة والشرط رافض | 0 صفوف | error RLS | 0 صفوف | 0 صفوف |
| `with check` رافض | — | error RLS | error RLS | — |

> لاحظ: `UPDATE`/`DELETE` اللي الـ `using` بيمنعهم بيرجعوا **0 صفوف بدون error**. عشان كده العميل ممكن يفتكر إن العملية نجحت.

---

## 8) حالات خاصة

### 8.1 Views — أخطر حاجة في الموضوع

الـ View مش جدول. وافتراضيًا (Postgres 15+) بيشتغل بصلاحيات **مالكه**:

```sql
create or replace view public.questions_public as
select id, content, choices, type, subject_id, "time", source, status
from public.questions;
```

| الخاصية | النتيجة |
|---|---|
| الصلاحيات | بصلاحيات **المالك** (`security definer`) |
| RLS على الجدول الأصلي | **مش بيتطبق** على المستدعي (المالك بيعدّي) |
| GRANT | لازم `grant select on <view>` للـ role |
| عمود `answer` | مش موجود في الـ view → مستحيل يوصلك |

**عشان كده الحل شغال:**

```sql
grant select on public.questions_public to authenticated;
revoke select on public.questions from authenticated, anon;
```

العميل ما يقدرش يقرأ الجدول (grant مسحوب)، لكن يقدر يقرأ الـ view اللي بيقرأ الجدول بصلاحيات مالكه.

**لو الأمان مطلوب per-user:** لازم `security_invoker = true` على الـ view عشان RLS بتاعتك تتطبق:

```sql
alter view public.questions_public set (security_invoker = true);
```

> في مشروعنا ده **مش** مطلوب دلوقتي (كل الأسئلة متاحة لكل مسجل)، والكومنت في `0001` بيقول كده صريح.

### 8.2 Functions / RPC

| النوع | بيشتغل بـ | ملاحظة |
|---|---|---|
| `security invoker` (افتراضي) | صلاحيات المستدعي | RLS بتتطبق |
| `security definer` | صلاحيات المالك | **RLS بتتخطى** |

قواعد إجبارية لأي `security definer`:
```sql
create function public.award_xp(...)
returns void
language plpgsql
security definer
set search_path = public, pg_temp   -- إجباري
as $$ ... $$;

revoke execute on function public.award_xp(...) from anon, authenticated;
grant execute on function public.award_xp(...) to service_role;
```

- `set search_path` بيمنع هجوم "دالة مزيفة" بنفس الاسم في سكيما تانية.
- `revoke execute` بيمنع العميل ينادي الدالة اللي بتدي XP.

### 8.3 PostgREST embeds — العدد بيتحسب بمين؟

```dart
supabase.from('subjects').select('*, bosses(count)')
```

الـ `count` ده بيتحسب بالـ **RLS بتاعة `bosses`** (الجدول الابن)، مش بتاعة `subjects`. لو الـ policy على `bosses` مخفية بعض الصفوف، العدد هيطلع أقل من الحقيقة — من غير أي error.

**فخ إضافي:** لو مفيش أبناء، النتيجة `[]` مش `[{count: 0}]`. فلو الكود بيعمل `data.first['count']` هيرمي.

(ده مسجل في `docs/DB_BACKLOG.md` كموضوع شرح مؤجل.)

---

## 9) أدوات التشخيص

### 9.1 هل RLS مفعّل؟

```sql
select relname, relrowsecurity, relforcerowsecurity
from pg_class
where relnamespace = 'public'::regnamespace
  and relkind = 'r'
order by relname;
```

### 9.2 السياسات كلها

```sql
select tablename, policyname, permissive, roles, cmd, qual, with_check
from pg_policies
where schemaname = 'public'
order by tablename, cmd;
```

### 9.3 الـ grants الفعلية

```sql
select table_name, privilege_type
from information_schema.table_privileges
where grantee = 'authenticated' and table_schema = 'public'
order by table_name, privilege_type;
```

```sql
-- column grants
select table_name, column_name, privilege_type
from information_schema.column_privileges
where grantee = 'authenticated' and table_schema = 'public'
order by table_name, column_name;
```

### 9.4 فحص مباشر

```sql
select has_table_privilege('authenticated', 'public.subjects', 'select');
select has_column_privilege('authenticated', 'public.users', 'xp', 'update');
```

### 9.5 محاكاة مستخدم حقيقي (أهم أداة)

```sql
begin;
  set local role authenticated;
  select set_config(
    'request.jwt.claims',
    '{"sub":"<USER_UUID>","role":"authenticated"}',
    true
  );

  select * from public.users;        -- شوف هيظهر إيه
  select * from public.questions;    -- المفروض permission denied
rollback;
```

> `set local` + `rollback` عشان ما تسيبش الجلسة متغيرة.
> `auth.uid()` بيقرأ من `request.jwt.claims` — عشان كده `set_config` بيخليك تختبر كأنك المستخدم ده.

---

## 10) خريطة مشروعنا

> ⚠️ الجدول ده مبني على **الميجريشنز**. فيه نقطة متضاربة (default privileges) — شوف قسم 14 قبل ما تعتمد عليه كحقيقة نهائية.

| الجدول | RLS | GRANT select | GRANT كتابة | Policies | ملاحظات |
|---|---|---|---|---|---|
| `colleges` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `subjects` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `bosses` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `files` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `file_questions` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `questions` | ✅ | ❌ **مسحوب** | — | `"Users read questions"` (ميتة) | القراءة عبر `questions_public` |
| `questions_public` (view) | — | ✅ | — | — | security definer |
| `users` | ✅ | ✅ | insert 7 أعمدة، update 5 أعمدة | `for all` + `select` (مكررين) | ⚠️ delete محتاج تحقق |
| `characters` | ✅ | ✅ | — | `characters_select` لـ anon+auth | مطلوب قبل التسجيل |
| `battles` | ✅ | ✅ `0008` | ؟ | `for all` (own battles) | ⚠️ شوف 14 |
| `battle_answers` | ✅ | ✅ `0008` | ؟ | `for all` (own) | ⚠️ شوف 14 |
| `battle_rooms` | ✅ | ✅ `0008` | ؟ | `for all` (own) | ⚠️ شوف 14 |
| `boss_attempts` | ✅ | ✅ `0008` | ؟ | `for all` (own) | ⚠️ شوف 14 |
| `friendships` | ✅ | ✅ `0008` | ؟ | `for all` (own) | ⚠️ شوف 14 |
| `store_categories` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `store_items` | ✅ | ✅ `0008` | — | read للمسجلين | — |
| `user_purchases` | ✅ | ✅ `0008` | ؟ | `for all` (own) | ⚠️ شوف 14 |
| `xp_history` | ✅ | ✅ `0008` | — | `select` own | المفروض السيرفر بس |
| `coins_history` | ✅ | ✅ `0008` | — | `select` own | المفروض السيرفر بس |
| `user_file_progress` | ✅ `0012` | ✅ `0012` | "مفيش" حسب الكومنت | `select` own | ⚠️ شوف 14 |

---

## 11) الحواديت الحقيقية — أخطاء اتعلمناها من الميجريشنز

### (أ) `0002` — "الـ policy سمحت، بس الـ grant ناقص"

**العَرَض:** تعديل البروفايل بيرفض بـ `permission denied`.

**السبب:** `authenticated` ما كانش عنده `UPDATE` على `users` خالص. الـ policy كانت بتسمح بالصف، بس الفحص بيبدأ بالـ grant.

**الحل الأول (غلط):** `grant update` على الجدول كله → العميل بقى يقدر يكتب `xp` و`coins` و`level`.

**الحل الصح:**
```sql
revoke update on public.users from authenticated;
grant update (name, nickname, university, academic_year, avatar_key)
  on public.users to authenticated;
```

**الدرس:** RLS بيحمي **الصفوف**، GRANT بيحمي **الأعمدة**. لو عايز تحمي عمود → GRANT على مستوى العمود.

### (ب) `0003` — نفس الغلطة في `INSERT`

**العَرَض:** التسجيل كان بيسمح للعميل يكتب `level: 50`, `xp: 99999` وقت إنشاء الحساب.

**السبب:** `INSERT` على الجدول كله. والـ policy `auth.uid() = id` بتمنع صفوف غيرك — لكن مش بتمنع **قيم** جوه صفك.

**الحل:**
```sql
revoke insert on public.users from authenticated;
grant insert (id, name, nickname, email, university, academic_year, avatar_key)
  on public.users to authenticated;
```

**الدرس:** أي عمود مكافأة (`xp`, `coins`, `level`, `status`) ما ينفعش يكون في قائمة الـ insert/update بتاعة العميل.

### (ج) `0004` — قرار "الحذف = ban مش delete"

- مفيش FK من `users.id` لـ `auth.users.id` → البروفايل بيعيش بعد الحساب.
- الحذف = `status = 'deleted'` + ban، من Edge Function بـ `service_role`.
- العميل **مالوش** grant على `status` → مستحيل يكتبه.

**الدرس:** القرارات الأمنية بتتنفذ بـ **غياب الصلاحية**، مش بـ "الكود مش هيبعت الحقل".

### (د) `0006` — سياسة مكررة

كان فيه سياستين `select` على `characters` بنفس الشرط `true`. النتيجة صح، بس مفيش حد يعرف مين اللي شغال.

**الحل:** واحدة بس، `to anon, authenticated` — لأن شاشة اختيار الشخصية بتشتغل قبل التسجيل.

**الدرس:** سياسة زيادة مش خطر، لكنها دين تقني في التشخيص.

### (هـ) `0008` — الجداول بقت "API DISABLED"

**العَرَض:** `permission denied for table subjects` + الداشبورد بيقول الجدول مش متاح للـ API.

**السبب:** الجداول فقدت `SELECT` grant.

**الحل:** `grant select` واسع على 15 جدول. التعليق بيقول السبب:

```sql
-- Read grants are given broadly on purpose: every table already has RLS,
-- and RLS decides which rows a user may see. Writes stay narrow ...
```

**الدرس:** القراءة = واسعة + RLS. الكتابة = ضيقة + صريحة. متعكسش.

### (و) `0012` — الكتابة من السيرفر بس

```sql
grant select on public.user_file_progress to authenticated;  -- قراءة بس
```

الكومنت بيقول: "There is deliberately no insert, update or delete grant: the rows are written by the server."

**الدرس:** لو عايز تمنع الكتابة تمامًا: **متعملش grant** + متعملش policy للكتابة. غياب الصلاحية أقوى من أي شرط.

---

## 12) Recipes جاهزة

### 12.1 محتوى مقروء لكل مسجل

```sql
alter table public.subjects enable row level security;
grant select on public.subjects to authenticated;
create policy "read subjects" on public.subjects
  for select to authenticated using (true);
```

### 12.2 المستخدم يشوف صفوفه بس

```sql
create policy "own battles" on public.battles
  for select to authenticated
  using (auth.uid() = player1_id or auth.uid() = player2_id);
```

### 12.3 منع تعديل أعمدة المكافآت

```sql
revoke update on public.users from authenticated;
grant update (name, nickname, university, academic_year, avatar_key)
  on public.users to authenticated;
```

### 12.4 إخفاء عمود حساس

```sql
create view public.questions_public as
  select id, content, choices, type, subject_id, "time", source, status
  from public.questions;

grant select on public.questions_public to authenticated;
revoke select on public.questions from authenticated, anon;
```

### 12.5 الكتابة من السيرفر بس

```sql
revoke insert, update, delete on public.xp_history from anon, authenticated;
grant select on public.xp_history to authenticated;

create policy "read own xp" on public.xp_history
  for select to authenticated using (auth.uid() = user_id);
```

### 12.6 قراءة قبل التسجيل (anon)

```sql
create policy "characters read" on public.characters
  for select to anon, authenticated using (true);
```

### 12.7 قرار سريع — إمتى أستخدم إيه

| عايز تعمل إيه | الأداة |
|---|---|
| تمنع role من جدول كله | `REVOKE` |
| تمنع عمود واحد | `REVOKE` + `GRANT (columns)` أو View |
| المستخدم يشوف صفوفه بس | RLS + Policy `using` |
| تمنع المستخدم ينقل صف لغيره | `with check` |
| تخلي الكتابة من السيرفر بس | `REVOKE` write + `service_role` |
| تقرأ قبل التسجيل | Policy `to anon` |
| تخفي عمود من القراءة | View + `REVOKE` على الجدول |
| تحسب XP/Coins بأمان | دالة `security definer` أو Edge Function + `service_role` |

---

## 13) الفخاخ الشائعة

1. **RLS مفعّل ومفيش policy** → `[]` فاضي، مش error. أول حاجة تشك فيها.
2. **Grant ناقص** → `42501` — ده مش RLS، ده GRANT.
3. **SQL Editor بيتخطى RLS** لأنه `postgres` (المالك). جرب بـ `set local role authenticated`.
4. **`to public` ≠ `to authenticated`**. `public` معناها كل الـ roles.
5. **نسيان `with check`** في insert/update → المستخدم يكتب صف مش بتاعه.
6. **RLS مش بيحمي عمود**. لو العمود حساس → grant على الأعمدة أو View.
7. **View بيتخطى RLS** (security definer) — وممكن يبقى ثغرة لو نسيت تفلتر جواه.
8. **`service_role` في التطبيق** = الداتابيز مكشوفة بالكامل.
9. **`for all` مش "كل حاجة مسموحة"** — معناها "السياسة دي للعمليات الأربعة".
10. **سياسة زيادة بتوسّع مش بتضيّق** (OR) — بتلخبط التشخيص.
11. **`select *` مع column grants** بيفشل لو فيه عمود مسحوب.
12. **Embeds**: العدد بيتحسب بسياسة الجدول الابن، مش الأب.
13. **`update` ممنوع بـ `using`** بيرجع **0 صفوف بدون error** — العميل يفتكر إنه نجح.
14. **نسيان `grant usage on schema`** → كل حاجة بتفشل برسالة عن السكيما.
15. **`security definer` بدون `set search_path`** → ثغرة استغلال.

---

## 14) فجوات محتملة في مشروعنا — محتاجة تحقق

الميجريشنز فيها **تعارض** في نقطة الـ default privileges:

- `0001` بيقول: "anon and authenticated get full DML on public tables" → يعني كل الجداول عندها كتابة.
- `0008` بيقول: الجداول "فقدت" الـ SELECT grant ورجّعناها → يعني مفيش كتابة.
- `0012` بيقول: "there is deliberately no insert, update or delete grant" → بيفترض إن مفيش كتابة.

**الاتنين مش صح في نفس الوقت.** لازم تتحقق من الحالة الحقيقية بالاستعلامات دي:

```sql
-- كل grants الكتابة لـ authenticated
select table_name, privilege_type
from information_schema.table_privileges
where grantee = 'authenticated'
  and table_schema = 'public'
  and privilege_type in ('INSERT', 'UPDATE', 'DELETE')
order by table_name, privilege_type;
```

### الفجوات المرشحة (لو الـ default privileges شغالة)

| # | الفجوة | الأثر | الأولوية |
|---|---|---|---|
| 1 | `users` عليه `DELETE` + policy `for all` | العميل يمسح صف بروفايله (يخالف قرار `0004`) | 🔴 عالية |
| 2 | `battles` / `battle_answers` عليهم `for all` + كتابة | العميل يكتب نتيجة/إجابة بنفسه (يخالف "النتيجة على السيرفر") | 🔴 عالية |
| 3 | `xp_history` / `coins_history` عليهم `for all`؟ | لو فيه كتابة → العميل يزوّر XP | 🔴 عالية |
| 4 | `user_file_progress` | عكس ما الكومنت بيقول | 🟠 متوسطة |
| 5 | `users` عليه سياستين select (`for all` + `users_select_own`) | تكرار زي `0006` | 🟡 منخفضة |
| 6 | `questions` عليه policy قراءة ميتة (الـ grant مسحوب) | لبس وقت التشخيص | 🟡 منخفضة |
| 7 | `boss_attempts` عليه `for all` | العميل يكتب محاولة فوز بنفسه | 🔴 عالية |

**الإصلاح المقترح (مش منفذ):**

```sql
-- النتيجة والمكافآت: قراءة بس للعميل
revoke insert, update, delete on public.battles        from anon, authenticated;
revoke insert, update, delete on public.battle_answers from anon, authenticated;
revoke insert, update, delete on public.boss_attempts  from anon, authenticated;
revoke insert, update, delete on public.xp_history     from anon, authenticated;
revoke insert, update, delete on public.coins_history  from anon, authenticated;
revoke insert, update, delete on public.user_file_progress from anon, authenticated;
revoke delete on public.users from anon, authenticated;
```

> ده **مش** تنفيذ — ده اقتراح للتحقق. القرار ليك، والتنفيذ في migration جديدة (مش تعديل القديمة).

---

## 15) قواعد المشروع (خلاصة)

1. **القراءة واسعة + RLS**، **الكتابة ضيقة وصريحة**.
2. أي عمود مكافأة (`xp`, `coins`, `level`, `status`) → **مفيش grant** للعميل عليه.
3. النتيجة على السيرفر: العميل يقرأ، السيرفر يكتب (`service_role` / دالة).
4. أي `security definer` → `set search_path` + `revoke execute` من العميل.
5. أي View جديد → حدد `security_invoker` ولا لأ، واكتب السبب في كومنت.
6. سياسة واحدة لكل غرض. لو لقيت اتنين بنفس الشرط → واحدة تكفي.
7. قبل ما تقول "مشكلة RLS" → اتأكد إن الـ GRANT موجود.
8. اختبر دايمًا بـ `set local role authenticated` + `request.jwt.claims`، مش من SQL Editor عادي.
9. أي قرار أمني → migration جديدة، مش تعديل القديمة.
10. `service_role` في السيرفر بس.

---

## 16) أسئلة مراجعة

**1)** لو فيه policy بتسمح للمستخدم يقرأ صفوفه، بس مفيش `GRANT SELECT` على الجدول — العميل هيشوف `[]` ولا error؟ وليه؟

**2)** ليه ما استخدمناش RLS عشان نخفي عمود `answer`؟

**3)** عندك سياستين `select`: واحدة للصفوف بتاعتك وواحدة للصفوف العامة. إيه اللي هيظهر؟ ولو عايز تمنع الصفوف العامة خالص، تعمل إيه؟

**4)** `UPDATE` الـ policy بتمنعه — بيرجع error ولا 0 صفوف؟ وإيه الفرق عن `INSERT`؟

**5)** إنت في SQL Editor وطلعلك كل البيانات، لكن التطبيق بيطلع `[]`. إيه أول تفسيرين محتملين؟

**6)** ليه `questions_public` بيقدر يقرأ `questions` وإنت ما تقدرش؟

---

### الإجابات (ما تبصش قبل ما تجاوب)

<details>
<summary>اضغط للعرض</summary>

**1)** **error** `42501 permission denied`. الـ GRANT بيتفحص قبل الـ RLS خالص، فالـ policy مش بتتقيّم أصلًا.

**2)** لأن RLS بيشتغل على **صفوف**، مش أعمدة. مفيش policy تقدر تخفي عمود. الحل: View بدون العمود + revoke على الجدول.

**3)** **اتحاد (OR)** — صفوفك + الصفوف العامة. لو عايز تمنع العامة: تشيل السياسة التانية، أو تحوّلها لـ `as restrictive` بشرط ينفيها.

**4)** `UPDATE`/`DELETE` → **0 صفوف بدون error** (الـ `using` بيفلتر). `INSERT` → **error** `new row violates row-level security policy` (لأن الـ `with check` بيرفض الصف نفسه).

**5)** (أ) الـ SQL Editor شغال بـ `postgres` = مالك = بيتخطى RLS. (ب) التطبيق شغال بـ `authenticated` وRLS/GRANT بيمنعوه. التشخيص: `set local role authenticated` + `request.jwt.claims`.

**6)** لأن الـ View بيشتغل بصلاحيات **مالكه** (`security definer` افتراضيًا)، والمالك بيعدّي الـ GRANT والـ RLS. إحنا بس ادينا العميل `select` على الـ View.

</details>
