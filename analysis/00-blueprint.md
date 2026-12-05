# Blueprint: برنامج صيدلية واحد يغطّي الأربعة

**الملف ده إيه:** تصميم قابل للتنفيذ للبرنامج الجديد اللي بيحل محل الأربعة. مش وصف ليهم، ومش تقييم ليهم — ده موجود في `00-combined.md` والـ20 ملف اللي في `analysis/01..04`. أي جملة هنا عن الأربعة مصدرها الملفات دي، وأي جملة عن التصميم الجديد هي **اقتراح**، مش كلام عن برنامج موجود.

**الوسوم:**
- **[V]** متأكد من دليل في الريبو، ومكتوب جنبه الملف والقسم اللي فيه الدليل.
- **[I]** قرار تصميم من عندي، أو استنتاج من غير دليل قاطع.
- **اختصارات الملفات:** `01` = Easy Pharmacy (الصدارة)، `02` = PharmaCare، `03` = E-Stock، `04` = TITAN.W1. والملفات جوه كل فولدر: `main` / `master` / `rep1` / `rep2` / `schema`. يعني `[V: 01/schema §5.1]` = اتأكدت من `analysis/01-easy-pharmacy/schema.md` القسم 5.1.

**قاعدة الأرقام:** كل رقم في الملف ده موجود في الـchunks أو في `00-combined.md`. لو الـchunks اختلفوا على رقم أو على layout، باخد حل `00-combined.md` §5، ولو لسه مفتوح بكتب "مش معروف" ومش بخترع رقم.

**الـstack المقترح [I]:** PostgreSQL 16 + .NET (ASP.NET Core API + واجهة WPF أو WinForms، ونفس الـAPI يخدم أي موبايل بعدين). ده اقتراح مبني على إن صاحب البرنامج بيشتغل بـASP.NET وPostgreSQL، مش مستنتج من الأربعة — الأربعة بيتوزعوا على VB6/SQL Server و.NET/MySQL و.NET/SQL Server وVB6/files [V: 00-combined §1]. كل الـDDL تحت مكتوب بأنواع PostgreSQL؛ لو اختار SQL Server، الأنواع بتتحول زي ما هي (`numeric`→`decimal`، `timestamptz`→`datetime2`، `jsonb`→`nvarchar(max)`) [I].

---

## 0. القرارات في 12 سطر

1. **المستند (document) هو السند الوحيد.** كل حاجة ليها رقم وتاريخ ومستخدم: فاتورة، مرتجع، جرد، تحويل، صرف، مصروف، قبض. كل مستند بيولّد سطور، والسطور بتولّد حركات في **3 دفاتر بس**: مخزون، طرف، خزينة [I].
2. **مفيش عمود رصيد في أي جدول.** رصيد الصنف = `SUM` على حركات المخزون. رصيد الطرف = `SUM` على دفتر واحد للعملاء والموردين. رصيد الخزنة = `SUM` على حركات الخزينة. ده اللي Easy Pharmacy بيعمله فعلاً، وهو الوحيد اللي بينجو من الحذف والتاريخ الرجعي [V: 01/schema §5.1, §5.3]، والتلاتة التانيين مش بيعملوه [V: 02/schema §5.1، 03/schema §7.2-7.3، 04/schema §8].
3. **المخزون بالدفعة (batch/lot) مش بالصنف.** الهوية الحقيقية للرصيد هي (صنف + مخزن + صلاحية + رقم دفعة)، وكل حركة بتشاور على `batch_id` حقيقي. PharmaCare بتخزّن batch لكن بمفتاح (صنف+مخزن+شهر صلاحية) ومن غير unique [V: 02/schema §6.8]، وE-Stock عندها الـlot صح (`counter_id` + `exp_date`) [V: 03/schema §7.3]، وTITAN مفيش عندها ملف دفعات ظاهر [V: 00-combined §3.1].
4. **التكلفة بتتخزن على الدفعة، وتتاخد snapshot على سطر البيع.** قيمة المخزون = مجموع (كمية الدفعة × تكلفة الدفعة)، ومفيش "متوسط سعر" متخزن بيتصلّح بإيد — PharmaCare عندها 4 متوسطات متخزنة ومحدش بيرجع يحسبها [V: 02/schema §5.1]، وE-Stock عندها جدولين تصحيح أرصدة [V: 03/schema §7.7].
5. **المستند المرحّل مايتعدلش.** التصحيح بمستند جديد (مرتجع أو إلغاء مسجّل)، والفاتورة الأصلية بتفضل زي ما طُبعت. مفيش واحد من الأربعة عنده مستند immutable [V: 00-combined §3.2].
6. **فترة مقفولة (period lock) من أول يوم.** مفيش واحد من الأربعة عنده period مقفولة ولا lock date [V: 00-combined §3.2].
7. **الترحيل (posting) في transaction واحد** بيغطي المستند + السطور + الدفاتر التلاتة + الكاش. ولا واحد من الأربعة بيعمل كده [V: 00-combined §3.2].
8. **الفلوس `numeric` مش `float`.** Easy Pharmacy `real`/`float` [V: 01/schema §2.2]، PharmaCare `double` في 60 عمود [V: 02/schema §6.1]، TITAN أرقام IEEE خام [V: 04/schema §3]، E-Stock `decimal(18,4)` في صيغة الـXML بتاعتها [V: 03/schema §7].
9. **الباسورد hash، والصلاحيات صفوف مش أعمدة.** الأربعة plaintext [V: 00-combined §3.2]، والصلاحيات عندهم أعمدة (Easy Pharmacy ~100 عمود، E-Stock 178-188، TITAN بايت واحد) [V: 01/schema §3.8، 03/schema §8، 04/schema §4].
10. **العربي RTL من أول شاشة، والباركود والطابعة الحرارية حقول من الدرجة الأولى** — الأربعة عرب وعندهم باركود وليبل [V: 04/schema §3 CP1256، 03/master §1.6، 02/rep1 §6.1].
11. **التقارير تعريفات مقروءة في الريبو** (view/query مسمّى + جدول تسجيل)، مش مولّدة وقت التشغيل ولا مدفونة في binary. الأربعة كلهم فاشلين في النقطة دي [V: 00-combined §3.2].
12. **الترحيل من الأربعة مش مشروع واحد.** البرنامج اللي بيشتغل عند الصيدلية هو اللي هتستورد منه؛ التلاتة التانية بتاخد منها الشكل والفكرة [I، وده نفس استنتاج 00-combined §0.9].

---

## 1. النطاق والمبادئ

### 1.1 اللي البرنامج لازم يعمله من أول يوم (day one) [I]

الشرط: صيدلية واحدة تقدر تقفل يومها بالبرنامج ده، وترجع تفتح تاني، وتلاقي أرقامها زي ما سابتها.

| المجال | اللي لازم يشتغل من أول يوم |
|---|---|
| الأصناف | كارت صنف + باركود (أكتر من باركود للصنف) + وحدات بمعامل تحويل + حد الطلب + صلاحية (has_expiry) + بدائل |
| المخزون | دفعات بصلاحية وتكلفة، رصيد افتتاحي كمستند، جرد (stocktake) بيفرق ويولّد تسوية، تحويل بين المخازن، هالك/تالف |
| البيع | فاتورة بيع بباركود وسطر بدفعة وصلاحية، دفع كاش/شبكة/آجل، خصم سطر وخصم فاتورة، مرتجع بيع على السطر الأصلي، فاتورة معلّقة |
| الشراء | فاتورة مشتريات برقم فاتورة المورد وبونص وخصم شراء وضريبة لكل سطر وصلاحية، مرتجع مشتريات، مرتجع صلاحية (إلى المورد) |
| الأطراف | عميل/مورد في جدول واحد بدفتر واحد، سداد وقبض، كشف حساب، حد ائتمان |
| الخزينة | درج/خزنة، فتح وقفل شفت بعدّ فعلي، مصروفات، مرتبات، تحويل بين الخزائن |
| الإدارة | مستخدمين وصلاحيات، إعدادات، audit لكل تغيير، نسخ احتياطي، فترة مقفولة |
| التقارير | 18 تقرير (شوف §4.3) — الباقي مرحلة تانية |
| اللغة والطبع | عربي RTL، فاتورة A4 + إيصال 80mm، ليبل باركود |

### 1.2 اللي مؤجل بوعي (later) [I]

الفاتورة الضريبية الإلكترونية والربط بمنظومة الضرائب المصرية (TITAN عنده ZATCA السعودي مش المصري [V: 00-combined §1.4])، تعدد الفروع مع المزامنة، قوائم تعارض الأدوية، تقارير الوصفة الإلكترونية، إرسال تقارير بالإيميل بجدولة (PharmaCare عنده [V: 02/rep1 §5])، تطبيق الموبايل، إدارة دفاتر شيكات كاملة (PharmaCare عنده حدود وجدولة وإنذار [V: 02/rep1 §6.9]).

### 1.3 الـnon-negotiables — الخمسة اللي طلبها، ومعاها دليلها

**1) الأرصدة مشتقة من دفتر واحد.**
Easy Pharmacy: رصيد الطرف = `SUM(Amount * (InOut - 2))` على `ClientsSupplierAccounts` — دفتر واحد للعملاء والموردين، والرصيد بيتحسب كل مرة [V: 01/schema §5.1]. المخزون كذلك مشتق من الحركات بمعادلة `Qty * UnitFactor / DefaultFactor` [V: 01/schema §5.3]. وفي المقابل: PharmaCare الخزينة والكاشير والمخزون والمتوسطات متخزنة ومفيش procedure بترجع تحسبها [V: 02/schema §5.1]، وE-Stock كل حاجة متخزنة + جدول `Tuning_accounts` للتصحيح بالإيد [V: 03/schema §7.7]، وTITAN `Rasid` متخزن وبيتصلح بـ`LLLRasidCorrect` [V: 04/schema §8].
**القرار:** دفتر طرف واحد + دفتر مخزون واحد + دفتر خزينة واحد، ومفيش عمود رصيد. أي cache للسرعة بيتبني من الدفاتر بأمر SQL واحد، ومش مصدر حقيقة.

**2) Foreign keys حقيقية.**
Easy Pharmacy هي الوحيدة اللي عندها FK على جداول الحركة والـlookups [V: 01/schema §4]. PharmaCare 7 FK clauses على 4 جداول و47 جدول من غير PK [V: 02/schema §1]، E-Stock صفر FK وصفر unique [V: 03/schema §5]، TITAN ولا واحد [V: 04/schema §7].
**القرار:** كل علاقة FK، وكل lookup في جدول، و`CHECK` على الاتجاهات (كمية موجبة، مدين/دائن واحد بس، مبلغ موجب).

**3) مفيش كاش ولا مخزون مكتوب بإيد.**
الدليل إن التصميم نفسه بيعترف بده: `Tuning_accounts` + `Tuning_accounts_reason` في E-Stock وظيفتهم تصحيح رصيد طرف بإيد [V: 03/schema §7.7]، و`FormDrugRasidCorrectCalc` / `LLLRasidCorrect` ("تصحيح رصيد") في TITAN [V: 04/schema §8]. Easy Pharmacy كذلك بتمنع الحذف بكود (`sp_*CanDelete*`، 9 procs `ReturnLock/UpdateLock`) لأن الحذف بيكسر الأرقام [V: 01/main §10].
**القرار:** الأرصدة الافتتاحية والتسويات بتتدخل كمستندات بترحّل حركات، مش بتعديل رقم. الجرد بيولّد مستند تسوية بالفرق. مفيش شاشة بتكتب رصيد.

**4) مفيش باسورد plaintext.**
Easy Pharmacy `User_Accounts.Password nvarchar(20)` [V: 01/schema §3.8]، PharmaCare `users.Password varchar(45)` وباسورد SMTP كذلك [V: 02/rep1 §6 / 02/schema §6.15]، E-Stock `Employee.pass` [V: 03/schema §8]، TITAN نص صريح عند `+123` [V: 04/schema §4]. وكمان Easy Pharmacy بتدخل بـ`sa` والباسورد في الـexe [V: 01/schema §1.4].
**القرار:** `password_hash` (Argon2id أو bcrypt)، والـapp بيدخل بـDB user محدود الصلاحيات مش `sa`.

**5) العربي RTL أول حاجة، مش ترجمة بعدين.**
TITAN كل نصوصه CP1256 [V: 04/schema §3]، E-Stock كابشناته العربية اتسترجعت من الـresources [V: 03/master §0]، PharmaCare عنده `Ar/Pharmacare.resources.dll` بـ2,350 مفتاح عربي [V: 02/rep2 §5.1]، Easy Pharmacy الـmanual عربي والشاشات عربية [V: 01/main §2]. أربعتهم بيعملوا الواجهة عربي RTL، وفاتورتهم عربية.
**القرار:** اتجاه الواجهة RTL في الـlayout نفسه (مش mirroring بعدين)، والفاتورة والإيصال والليبل عربي أول إصدار، والأرقام لاتينية.

### 1.4 خمس قواعد زيادة، من الفجوات المشتركة بين الأربعة

دي مش من عندي — دي حاجات الأربعة **كلهم** ناقصينها، وكل واحدة منهم بتولّد غلط مالي حقيقي [V: 00-combined §3.2]:

| القاعدة | الفجوة اللي بتسدّها |
|---|---|
| **الترحيل في transaction واحد** لكل مستند | PharmaCare `add_sales_bill` بيكتب في 5 جداول من غير `START TRANSACTION`، وبياخد الـid بـ`SELECT MAX(B_ID)` [V: 02/schema §5.3]. Easy Pharmacy بيكتب 3 أماكن (master+detail، `StoreTransactions`، `ClientsSupplierAccounts`) من غير trigger [V: 01/schema §5.6] |
| **مستند مرحّل immutable** + إلغاء مسجّل | الأربعة بيعدلوا في المستند نفسه أو بيخزّنوا إجمالياته [V: 00-combined §3.2] |
| **فترة مقفولة** | مفيش جدول ولا عمود بيقفل فترة في أي واحد [V: 00-combined §3.2] |
| **تعريف تقرير مقروء** | EP بيولّد SQL وقت التشغيل، PharmaCare Crystal مدفون، E-Stock مفيش rpt، TITAN مفيش تعريف خالص [V: 00-combined §3.2] |
| **audit لـ"مين غيّر إيه"** | EP عنده audit حذف بس (`ItemsDeletedFromInvoices` بـ`MacName` + `User_Id`) [V: 01/schema §3.7]، PharmaCare `user_logs` 45 حرف [V: 02/rep2 §1.7]، E-Stock `insert_uid/update_uid` من غير rowversion [V: 03/schema §7.6] |

---

## 2. Data model

### 2.0 القرارات اللي بتحكم الموديل

**قرار 1: `document` هو السند (spine)، وكل حاجة بتشاور عليه بـFK واحد.**
المشكلة اللي بيحلها: الأربعة كلهم عندهم مؤشرات polymorphic من غير جدول هدف. PharmaCare `customeraccounts.bill_ID` و`treasury_transaction.tr_Operation_ID` [V: 02/schema §6.6]، E-Stock `Gedo_Financial` بـ`gf_from_type/gf_from_id/gf_to_type/gf_to_id` [V: 03/main §4.13]، Easy Pharmacy `Master_ID` + `Invoice_Type` [V: 01/schema §3.4]. النتيجة إن مفيش FK ممكن يتحط، فالمرجع بيموت بصمت. بجدول `document` واحد، `party_ledger` و`cash_movement` و`stock_movement` كلهم بيشاوروا على `doc_id` بـFK حقيقي [I].

**قرار 2: مستند واحد لكل نوع حركة، وكل نوع له `doc_type` صف في جدول مش enum في الكود.**
الأربعة بيستخدموا نص عربي حر كنوع (`'فاتوره بيع'`، `'فاتوره شراء'`، `'فاتوره مرتجع بيع'`، `'فاتوره هالك'` مكررة في ~30 استعلام عند PharmaCare) [V: 02/rep1 §7.4]، وEasy Pharmacy بتستخدم `InOut` رقمي بمعنى مقلوب (`InOut - 2` → 1 يعطي −1 و3 يعطي +1) [V: 01/schema §5.1].
**القرار:** `doc_type` صفوف (code + affects_stock + sign)، والاتجاه في الدفاتر عمود موقّع (`+`/`−`) مش رقم سحري [I].

**قرار 3: الكمية بتتخزن بالوحدة اللي اتكتبت، ومعامل التحويل بيتخزن معاها، والكمية الأساسية عمود محسوب.**
Easy Pharmacy بيخزّن `UnitFactor`/`DefaultFactor` على كل سطر حركة عشان تغيير معامل الوحدة بكرة ما يغيّرش تاريخ النهاردة — وده أحسن حاجة في الـschema بتاعه [V: 01/schema §5.3]. PharmaCare بتنسخ `medicine_Type`/`medicine_Units` وقت الفاتورة بس المخزون بيستخدم القيم الحالية، فالخلط بيحصل [V: 02/rep1 §7.5].
**القرار:** `qty` + `unit_factor` snapshot + `qty_base` = `qty × unit_factor` (generated column)، والدفاتر بتشتغل بـ`qty_base` بس [I].

**قرار 4: التكلفة على الدفعة، والـsnapshot على السطر.**
`batch.cost_unit` هي تكلفة الوحدة الأساسية في الدفعة دي، وسطر البيع بياخد `cost_unit` snapshot وقت الحركة. ده بيخلّي الربح محسوب من دليل (`unit_price − cost_unit`) مش من رقم متخزن اسمه `Invoice_Profit` [ضد: 02/schema §5.1، 03/schema §7.1] [I].

**قرار 5: 3 دفاتر، ومفيش رابع.**
`stock_movement` (كمية موقّعة + دفعة + مخزن)، `party_ledger` (مدين/دائن + طرف)، `cash_movement` (مبلغ موقّع + خزنة + طريقة دفع). كل مستند بيرحّل سطور في الدفاتر دي حسب نوعه [I].

**قرار 6: أنواع الأرقام.**
- الفلوس: `numeric(14,2)` — الجنيه المصري قرشين.
- سعر/تكلفة الوحدة: `numeric(14,4)` — عشان التحويل بين العلبة والشريط ما ياكلش كسور (E-Stock بتستخدم `decimal(18,4)` [V: 03/main §4.1]).
- الكميات: `numeric(14,3)` — Easy Pharmacy بتقرّب المخزون لـ3 خانات (`ROUND(...,3)`) [V: 01/schema §5.3].
- التواريخ: `date` لتاريخ المستند، `timestamptz` لوقت الإنشاء/الترحيل.

---

### 2.1 المستخدمين والصلاحيات

> **ملاحظة على ترتيب الإنشاء:** الـDDL تحت مكتوب بترتيب المنطق مش بترتيب التنفيذ. في الـmigrations، `employee` و`store` و`cash_box` و`doc_type` و`party` و`item` و`batch` الأول، وبعدهم `document`، وبعدهم الدفاتر (`party_ledger`، `stock_movement`، `cash_movement`) اللي بتشاور عليه. و`item.default_unit_id` بيتضاف بـ`ALTER TABLE` بعد `item_unit` (علاقة دائرية).

```sql
create table ph.employee (
  employee_id  bigserial primary key,
  name_ar      varchar(120) not null,
  phone        varchar(20),
  job_title    varchar(60),
  hire_date    date,
  salary       numeric(14,2),
  active       boolean not null default true,
  created_at   timestamptz not null default now(),
  created_by   bigint not null,
  updated_at   timestamptz,
  updated_by   bigint,
  row_version  integer not null default 1
);

create table ph.app_user (
  user_id       bigserial primary key,
  username      varchar(40) not null unique,
  password_hash text not null,                  -- Argon2id/bcrypt، مش نص
  must_change   boolean not null default false,
  employee_id   bigint not null references ph.employee(employee_id),
  is_admin      boolean not null default false,
  active        boolean not null default true,
  failed_count  smallint not null default 0,
  locked_until  timestamptz,
  last_login_at timestamptz,
  created_at    timestamptz not null default now(),
  created_by    bigint not null,
  updated_at    timestamptz,
  updated_by    bigint,
  row_version   integer not null default 1
);

create table ph.permission (
  permission_code varchar(60) primary key,      -- screen.sales_invoice | report.sales_by_item | action.discount_over
  area            varchar(10) not null check (area in ('screen','report','action')),
  name_ar         varchar(120) not null
);

create table ph.role (
  role_id  bigserial primary key,
  name_ar  varchar(60) not null unique,
  is_system boolean not null default false
);
create table ph.role_permission (
  role_id         bigint not null references ph.role(role_id) on delete cascade,
  permission_code varchar(60) not null references ph.permission(permission_code),
  primary key (role_id, permission_code)
);
create table ph.user_role (
  user_id bigint not null references ph.app_user(user_id) on delete cascade,
  role_id bigint not null references ph.role(role_id),
  primary key (user_id, role_id)
);
-- استثناء فردي فوق الدور (سحب صلاحية أو منحها لمستخدم واحد)
create table ph.user_permission (
  user_id         bigint not null references ph.app_user(user_id) on delete cascade,
  permission_code varchar(60) not null references ph.permission(permission_code),
  allowed         boolean not null,
  primary key (user_id, permission_code)
);
```

**ليه كده:** PharmaCare أقرب واحد للصح — صلاحية لكل زرار (`forms` → `formbuttons` → `group_permission`) [V: 02/main §4]، بس مبني على 107 عمود في `user_group` القديم جنب `usergroup2` الجديد [V: 02/schema §6.12]. Easy Pharmacy ~100 عمود bit في نفس جدول المستخدم [V: 01/schema §3.8]، وE-Stock عمود لكل شاشة/حركة (178 عند `schema`، 188 عند `master`، والفرق مش محسوم) [V: 03/schema §8؛ 00-combined §5.2 #11]. **القرار [I]:** جدول `permission` صفوف + ربط بالدور + استثناء فردي؛ إضافة شاشة بقت صف مش `ALTER TABLE` + نشر client جديد. وكل تقرير له `permission_code` مستقل — الأربعة بيعملوا كده (Easy Pharmacy ~40 عمود `Report*`، PharmaCare زرار `Show`، E-Stock عمود لكل شاشة) [V: 00-combined §3.1].

### 2.2 البيانات الأساسية

```sql
create table ph.store (
  store_id      bigserial primary key,
  code          varchar(10) not null unique,
  name_ar       varchar(60) not null,
  is_sale_point boolean not null default false,
  is_quarantine boolean not null default false,  -- مخزن الحجر للمنتهي/التالف
  active        boolean not null default true
);

create table ph.cash_box (
  cash_box_id  bigserial primary key,
  name_ar      varchar(60) not null,
  store_id     bigint references ph.store(store_id),
  kind         smallint not null check (kind in (0,1,2)),  -- 0 درج، 1 خزنة، 2 بنك
  bank_account varchar(60),
  active       boolean not null default true
);

create table ph.doc_type (
  doc_type      smallint primary key,
  code          varchar(24) not null unique,       -- sale | sale_return | purchase | ...
  name_ar       varchar(60) not null,
  affects_stock boolean not null default false,
  party_sign    smallint not null default 0 check (party_sign in (-1,0,1)),
  cash_sign     smallint not null default 0 check (cash_sign in (-1,0,1)),
  needs_batch   boolean not null default false,
  needs_source  boolean not null default false      -- لازم يشاور على مستند أصلي (مرتجع)
);

create table ph.setting (
  setting_key    varchar(60) primary key,
  value_text     text not null,
  value_type     varchar(10) not null check (value_type in ('int','decimal','bool','text','date')),
  group_ar       varchar(40),
  description_ar varchar(200),
  updated_at     timestamptz not null default now(),
  updated_by     bigint not null
);

create table ph.period_lock (
  period_lock_id bigserial primary key,
  lock_through   date not null unique,     -- أي مستند بتاريخ <= ده بيترفض
  locked_at      timestamptz not null default now(),
  locked_by      bigint not null references ph.app_user(user_id),
  note           varchar(200)
);
```

**ملاحظة على الإعدادات:** Easy Pharmacy `Options` فيه ~60 عمود [V: 01/schema §2.6]، E-Stock `setting.ini` فيه مفاتيح لكل حاجة تقريبًا (`exp_allarm=4`، `shortcoming_days=5`، `print_bill_a4_type=3`، `ask_print=0`، `cash_disk=1`) [V: 03/rep1 §8]، PharmaCare `general_setting` لكل مستخدم [V: 02/main §6.1]. **القرار [I]:** key/value ب`value_type`، وكل تغيير إعداداته بتتسجل في الـaudit — الإعدادات بقت بتغيّر أرقام التقارير، فلازم تبقى ليها ذاكرة.

### 2.3 الأطراف والدفتر

```sql
create table ph.party (
  party_id          bigserial primary key,
  code              varchar(20) not null unique,
  name_ar           varchar(200) not null,
  name_en           varchar(200),
  is_customer       boolean not null default false,
  is_supplier       boolean not null default false,
  constraint ck_party_role check (is_customer or is_supplier),
  tax_number        varchar(30),
  phone             varchar(20),
  mobile            varchar(20),
  address           varchar(300),
  city              varchar(60),
  credit_limit      numeric(14,2) not null default 0 check (credit_limit >= 0),
  payment_terms_days smallint not null default 0,
  discount_pct      numeric(5,2) not null default 0 check (discount_pct between 0 and 100),
  contract_discount_pct numeric(5,2) not null default 0,
  active            boolean not null default true,
  deleted_at        timestamptz,
  created_at        timestamptz not null default now(),
  created_by        bigint not null,
  updated_at        timestamptz,
  updated_by        bigint,
  row_version       integer not null default 1
);
create unique index ux_party_name on ph.party (lower(name_ar)) where deleted_at is null;

create table ph.party_ledger (
  entry_id    bigserial primary key,
  party_id    bigint not null references ph.party(party_id),
  entry_date  date not null,
  doc_id      bigint not null references ph.document(doc_id),
  debit       numeric(14,2) not null default 0 check (debit  >= 0),
  credit      numeric(14,2) not null default 0 check (credit >= 0),
  constraint ck_ledger_one_side check ( (debit > 0 and credit = 0) or (credit > 0 and debit = 0) ),
  note        varchar(200),
  created_at  timestamptz not null default now(),
  created_by  bigint not null
);
create index ix_party_ledger_party on ph.party_ledger (party_id, entry_date, entry_id);
create index ix_party_ledger_doc   on ph.party_ledger (doc_id);
```

**معنى الإشارة [I]:** `debit` = زاد اللي علينا ليه أو نقص اللي له علينا حسب نوع المستند؛ والصافي في الـview:

```sql
create view ph.v_party_balance as
select party_id,
       sum(credit - debit)::numeric(14,2) as balance,
       case when sum(credit - debit) > 0 then 'دائن'
            when sum(credit - debit) < 0 then 'مدين'
            else 'خالص' end as balance_name
from ph.party_ledger
group by party_id;
```

**ليه جدول واحد للطرفين:** Easy Pharmacy بيعمل كده بالظبط (`ClientsSupplier` + `ClientSupplier` = 1 مورد / 2 عميل / 3 الاتنين، ودفتر واحد) [V: 01/schema §3.3, §2.3]. PharmaCare منفصلين (`customers` / `delegate` + دفاتر منفصلة) [V: 02/rep2 §1.1-1.2]، وده بيضاعف كل تقرير أرصدة. **القرار [I]:** جدول واحد + دورين، ودفتر واحد. المورد اللي بيشتري منه وبيبيع له بيبقى صف واحد برصيد واحد.

### 2.4 الأصناف والباركود والوحدات

```sql
create table ph.company (company_id bigserial primary key, code varchar(20) unique,
  name_ar varchar(120) not null, name_en varchar(120), active boolean not null default true);
create table ph.item_group (group_id bigserial primary key, code varchar(20) unique,
  name_ar varchar(120) not null, parent_group_id bigint references ph.item_group(group_id));
create table ph.dose_form (dose_form_id bigserial primary key, name_ar varchar(60) not null);

create table ph.item (
  item_id         bigserial primary key,
  code            varchar(30) not null unique,       -- كود الصنف (يتطبع على الليبل)
  name_ar         varchar(200) not null,
  name_en         varchar(200),
  scientific_name varchar(200),
  company_id      bigint references ph.company(company_id),
  group_id        bigint references ph.item_group(group_id),
  dose_form_id    bigint references ph.dose_form(dose_form_id),
  is_drug         boolean not null default true,
  is_controlled   boolean not null default false,     -- دواء جدول
  has_expiry      boolean not null default true,
  default_unit_id bigint,                             -- FK لـitem_unit، بيتضاف بعد الإنشاء
  tax_rate        numeric(5,2) not null default 0 check (tax_rate between 0 and 100),
  reorder_level   numeric(14,3) not null default 0,
  max_level       numeric(14,3),
  shelf           varchar(40),
  allow_discount  boolean not null default true,
  max_discount_pct numeric(5,2) not null default 100,
  active          boolean not null default true,
  deleted_at      timestamptz,
  created_at      timestamptz not null default now(),
  created_by      bigint not null,
  updated_at      timestamptz,
  updated_by      bigint,
  row_version     integer not null default 1
);
create index ix_item_name on ph.item using gin (to_tsvector('simple', name_ar || ' ' || coalesce(name_en,'')));

create table ph.item_unit (
  item_unit_id bigserial primary key,
  item_id      bigint not null references ph.item(item_id) on delete cascade,
  unit_name    varchar(30) not null,                 -- علبة / شريط / قرص
  factor       numeric(14,4) not null check (factor > 0),  -- كام وحدة أساسية في الوحدة دي
  is_base      boolean not null default false,
  is_purchase_unit boolean not null default true,
  sale_price   numeric(14,2) not null default 0 check (sale_price >= 0),
  unique (item_id, unit_name),
  unique (item_id, factor)
);
create unique index ux_item_unit_base on ph.item_unit (item_id) where is_base;
alter table ph.item add constraint fk_item_default_unit
  foreign key (default_unit_id) references ph.item_unit(item_unit_id);

create table ph.item_barcode (
  barcode_id   bigserial primary key,
  barcode      varchar(50) not null,
  item_id      bigint not null references ph.item(item_id) on delete cascade,
  item_unit_id bigint not null references ph.item_unit(item_unit_id),
  expiry_month date,          -- باركود مربوط بشهر صلاحية معيّن
  source       smallint not null default 0 check (source in (0,1)), -- 0 من الشركة، 1 مطبوع عندنا
  is_primary   boolean not null default false,
  created_at   timestamptz not null default now(),
  unique (barcode)
);
create index ix_item_barcode_item on ph.item_barcode (item_id);

create table ph.item_supplier (
  item_id     bigint not null references ph.item(item_id) on delete cascade,
  party_id    bigint not null references ph.party(party_id),
  vendor_code varchar(30),
  last_cost   numeric(14,4),
  discount1   numeric(5,2) not null default 0,
  discount2   numeric(5,2) not null default 0,
  is_preferred boolean not null default false,
  primary key (item_id, party_id)
);

create table ph.item_ingredient (
  item_id    bigint not null references ph.item(item_id) on delete cascade,
  ingredient varchar(120) not null,
  primary key (item_id, ingredient)
);

create table ph.item_alternative (
  item_id            bigint not null references ph.item(item_id) on delete cascade,
  alternative_item_id bigint not null references ph.item(item_id),
  rank               smallint not null default 1,
  primary key (item_id, alternative_item_id),
  constraint ck_alt_not_self check (item_id <> alternative_item_id)
);

create table ph.item_price_history (
  price_history_id bigserial primary key,
  item_id          bigint not null references ph.item(item_id),
  item_unit_id     bigint references ph.item_unit(item_unit_id),
  old_price        numeric(14,2),
  new_price        numeric(14,2),
  reason           varchar(120),
  changed_at       timestamptz not null default now(),
  changed_by       bigint not null
);
```

**الباركود [I]:** جدول مستقل مش عمود على الصنف، لأن:
- PharmaCare بتطبع باركود لكل شهر صلاحية (`newbarcode` = `M_ID` + `E_Date`) جنب `medicine.Parcode` [V: 02/rep1 §6.1]،
- E-Stock عندها 15 كود داخلي (`product_int_code1..15`) وطباعة ليبل بـ28-29 class [V: 03/master §1.2, §3.8]،
- TITAN بتقرا الـEAN كـ`double` في سجل الصنف [V: 04/schema §3].
`unique (barcode)` هو اللي بيمنع نفس الباركود على صنفين — وده حاجة الأربعة كلهم ناقصينها (مفيش unique على الباركود في PharmaCare نصًا) [V: 02/schema §6.8].

**الوحدات [I]:** `factor` هو "كام وحدة أساسية في الوحدة دي" — نفس فكرة `UnitFactor`/`DefaultFactor` عند Easy Pharmacy [V: 01/schema §5.3] بس في مكان واحد على الصنف، والسطر بياخد نسخة.

### 2.5 الدفعات (batches) والصلاحية

```sql
create table ph.batch (
  batch_id      bigserial primary key,
  item_id       bigint not null references ph.item(item_id),
  store_id      bigint not null references ph.store(store_id),
  expiry_date   date,                       -- null لو الصنف مش بيتتبّع بالصلاحية
  batch_no      varchar(30) not null default '',
  cost_unit     numeric(14,4) not null check (cost_unit >= 0),  -- تكلفة الوحدة الأساسية في الدفعة
  received_date date,
  supplier_id   bigint references ph.party(party_id),
  created_at    timestamptz not null default now(),
  created_by    bigint not null,
  constraint ux_batch unique nulls not distinct (item_id, store_id, expiry_date, batch_no)
);
create index ix_batch_expiry on ph.batch (store_id, expiry_date);
create index ix_batch_item   on ph.batch (item_id, expiry_date);
```

**ليه ده أهم جدول بعد `document` [I]:**

- **الهوية الكاملة:** (صنف + مخزن + صلاحية + رقم دفعة) بمفتاح unique. PharmaCare بتطابق على (صنف + مخزن + سنة + شهر) في مكان وعلى اليوم في مكان تاني، فصنفين بنفس شهر الصلاحية بيتلخبطوا [V: 02/rep1 §7.8]، ومفيش unique على (M_ID, S_ID, Expirydate) [V: 02/rep1 §6]. `unique nulls not distinct` (PostgreSQL 15+) بتخلي الدفعة اللي بدون صلاحية برضه واحدة مش متكررة.
- **التكلفة على الدفعة** هي اللي بتخلي قيمة المخزون دقيقة من غير أي "متوسط" متخزن. E-Stock عندها `Product_Amount` صف لكل lot (`counter_id, product_id, store_id, vendor_id, amount, buy_price, sell_price, tax_price, exp_date`) — أقرب موديل للصح، بس الكمية فيه متخزنة [V: 03/schema §7.3].
- **مخزن الحجر:** PharmaCare عندها `store.Expired='True'` كمخزن منتهي و`ConvertExpiredToStore` بينقل له [V: 02/main §6.8]. عندنا `store.is_quarantine`، والتحويل له مستند عادي، فالمنتهي بيتشاف في تقرير ومش بيتباع بالغلط.

**كمية الدفعة مشتقة:**

```sql
create view ph.v_batch_qty as
select b.batch_id, b.item_id, b.store_id, b.expiry_date, b.batch_no, b.cost_unit,
       coalesce(sum(m.qty_base), 0)::numeric(14,3) as qty_base
from ph.batch b
left join ph.stock_movement m on m.batch_id = b.batch_id
group by b.batch_id;
```

### 2.6 المستند والسطور

```sql
create table ph.doc_counter (          -- ترقيم لكل نوع لكل سنة، من غير MAX()
  doc_type smallint not null references ph.doc_type(doc_type),
  yr       smallint not null,
  last_no  bigint not null default 0,
  primary key (doc_type, yr)
);

create table ph.document (
  doc_id        bigserial primary key,
  doc_type      smallint not null references ph.doc_type(doc_type),
  doc_no        bigint not null,
  doc_date      date not null,
  store_id      bigint not null references ph.store(store_id),
  party_id      bigint references ph.party(party_id),
  shift_id      bigint references ph.shift(shift_id),
  user_id       bigint not null references ph.app_user(user_id),
  status        smallint not null default 0 check (status in (0,1,2)), -- 0 مسودة، 1 مرحّل، 2 ملغي
  source_doc_id bigint references ph.document(doc_id),   -- مرتجع/تسوية → المستند الأصلي
  external_ref  varchar(40),                              -- رقم فاتورة المورد
  notes         varchar(500),
  total_lines    integer,          -- cache
  total_discount numeric(14,2),    -- cache
  total_tax      numeric(14,2),    -- cache
  total_amount   numeric(14,2),    -- cache
  created_at    timestamptz not null default now(),
  posted_at     timestamptz,
  voided_at     timestamptz,
  voided_by     bigint references ph.app_user(user_id),
  void_reason   varchar(200),
  unique (doc_type, doc_no)
);
create index ix_document_date  on ph.document (doc_date, doc_type);
create index ix_document_party on ph.document (party_id, doc_date);
create index ix_document_shift on ph.document (shift_id);

create table ph.document_line (
  line_id       bigserial primary key,
  doc_id        bigint not null references ph.document(doc_id),
  line_no       integer not null,
  item_id       bigint not null references ph.item(item_id),
  batch_id      bigint references ph.batch(batch_id),
  item_unit_id  bigint not null references ph.item_unit(item_unit_id),
  qty           numeric(14,3) not null check (qty > 0),
  unit_factor   numeric(14,4) not null check (unit_factor > 0),   -- snapshot
  qty_base      numeric(14,3) generated always as (round(qty * unit_factor, 3)) stored,
  bonus_qty     numeric(14,3) not null default 0 check (bonus_qty >= 0),
  unit_price    numeric(14,4) not null check (unit_price >= 0),
  discount_pct  numeric(5,2) not null default 0 check (discount_pct between 0 and 100),
  discount_amount numeric(14,2) not null default 0 check (discount_amount >= 0),
  tax_rate      numeric(5,2) not null default 0 check (tax_rate between 0 and 100),
  tax_amount    numeric(14,2) not null default 0 check (tax_amount >= 0),
  cost_unit     numeric(14,4) not null default 0,   -- snapshot من الدفعة وقت الحركة
  line_total    numeric(14,2) not null,             -- صافي السطر بعد الخصم والضريبة
  source_line_id bigint references ph.document_line(line_id),  -- مرتجع → سطر الفاتورة
  note          varchar(200),
  unique (doc_id, line_no)
);
create index ix_document_line_item  on ph.document_line (item_id, doc_id);
create index ix_document_line_batch on ph.document_line (batch_id);
create index ix_document_line_src   on ph.document_line (source_line_id);
```

**الأنواع (`doc_type`) من أول يوم [I]:**

| code | name_ar | affects_stock | party_sign | cash_sign | ملاحظة |
|---|---|---|---|---|---|
| `sale` | فاتورة بيع | ✔ (خارج) | + | + | دفع كاش/شبكة/آجل |
| `sale_return` | مرتجع عملاء | ✔ (داخل) | − | − | `needs_source` |
| `purchase` | فاتورة مشتريات | ✔ (داخل) | − | − | بونص + صلاحية لكل سطر |
| `purchase_return` | مرتجع إلى مورد | ✔ (خارج) | + | + | `needs_source` |
| `expiry_return` | مرتجع صلاحية / هالك | ✔ (خارج) | + | 0 | هالك وتالف |
| `opening_stock` | أرصدة افتتاحية | ✔ (داخل) | 0 | 0 | مرة واحدة لكل مخزن |
| `stocktake` | جرد | ✔ (الفرق) | 0 | 0 | بيولّد تسوية |
| `adjustment` | تعديل رصيد | ✔ | 0 | 0 | بسبب مكتوب إلزامي |
| `transfer` | تحويل بين المخازن | ✔ (خارج+داخل) | 0 | 0 | سطرين حركة |
| `receipt` | قبض من عميل | ✘ | − | + | |
| `payment` | سداد لمورد | ✘ | + | − | |
| `expense` | مصروف | ✘ | 0 | − | بند مصروف |
| `salary` | مرتب | ✘ | 0 | − | |
| `cash_transfer` | تحويل بين الخزائن | ✘ | 0 | ± | حركتين |
| `cash_count` | جرد الخزينة | ✘ | 0 | 0 | مقارنة فعلي/دفتري |
| `void` | إلغاء مستند | ✘ | عكس الأصل | عكس الأصل | `needs_source` |

**ليه `total_*` موجودة على الـheader وأنا قلت مفيش إجماليات متخزنة [I]:**
دي **cache** مش مصدر حقيقة، وشرطها إنها تتكتب في نفس الـtransaction من السطور. الفرق عن E-Stock (14 عمود إجمالي على `Sales_header` مكتوبين وقت الحفظ ومحدش بيرجع يحسبهم) [V: 03/schema §7.1] إن:
1. مصدرها سطور المستند نفسه بس، مش حسابات برّه؛
2. فيه أمر إعادة بناء واحد بيقارنها بالسطور وبيرفع إنذار لو اختلفت (شوف §2.10)؛
3. المستند المرحّل مايتعدلش، فالرقم مش هيتقادم بعد الترحيل.

### 2.7 الدفاتر التلاتة

```sql
create table ph.stock_movement (
  move_id    bigserial primary key,
  doc_id     bigint not null references ph.document(doc_id),
  line_id    bigint not null references ph.document_line(line_id),
  item_id    bigint not null references ph.item(item_id),
  batch_id   bigint not null references ph.batch(batch_id),
  store_id   bigint not null references ph.store(store_id),
  move_date  date not null,
  qty_base   numeric(14,3) not null check (qty_base <> 0),   -- + داخل، − خارج
  cost_unit  numeric(14,4) not null,
  created_at timestamptz not null default now(),
  created_by bigint not null
);
create index ix_move_item_store on ph.stock_movement (item_id, store_id, move_date);
create index ix_move_batch      on ph.stock_movement (batch_id, move_date);
create index ix_move_doc        on ph.stock_movement (doc_id);

create table ph.cash_movement (
  cash_move_id   bigserial primary key,
  cash_box_id    bigint not null references ph.cash_box(cash_box_id),
  shift_id       bigint references ph.shift(shift_id),
  doc_id         bigint not null references ph.document(doc_id),
  move_date      date not null,
  amount         numeric(14,2) not null check (amount <> 0),  -- + داخل، − خارج
  payment_method smallint not null default 0 check (payment_method in (0,1,2,3)), -- كاش/شبكة/شيك/تحويل
  reference      varchar(60),
  created_at     timestamptz not null default now(),
  created_by     bigint not null
);
create index ix_cash_move_box on ph.cash_movement (cash_box_id, move_date);
create index ix_cash_move_doc on ph.cash_movement (doc_id);
create index ix_cash_move_shift on ph.cash_movement (shift_id);

create table ph.payment_allocation (      -- سداد فاتورة معيّنة
  allocation_id  bigserial primary key,
  payment_doc_id bigint not null references ph.document(doc_id),
  invoice_doc_id bigint not null references ph.document(doc_id),
  amount         numeric(14,2) not null check (amount > 0),
  created_at     timestamptz not null default now(),
  unique (payment_doc_id, invoice_doc_id),
  constraint ck_alloc_diff_docs check (payment_doc_id <> invoice_doc_id)
);
```

**ليه `stock_movement` بس هو المخزون:** ده نفس فكرة `StoreTransactions` عند Easy Pharmacy (دفتر حركات مسطّح بيربط كل الفواتير) — بس عندهم الجدول بيتكتب بالكود من غير trigger وممكن يخرج عن السطور [V: 01/schema §3.6, §5.6]، وعندنا الجدول **هو** المصدر والسطور بتستمد منه. وكل حركة بتشاور على `batch_id` (فكرة E-Stock) وعلى `line_id` (عشان أي رقم في تقرير ترجع منه للسطر اللي عملّه) [I].

**التحويل بين المخازن:** مستند واحد، سطرين حركة (سالبة من المصدر، موجبة للهدف). PharmaCare عندها `convert_between_store` كجدول مستقل بلا اتجاه موقّع [V: 02/main §6.8]، و`Merge_stores` بيدمج المخازن من غير ما يكتب أي سجل تحويل [V: 02/schema §5.3]. عندنا التحويل حركة إجبارية، والدمج ممنوع في الـschema (مفيش دالة بتعمل delete لـstore).

### 2.8 الخزينة والشفتات

```sql
create table ph.shift (
  shift_id      bigserial primary key,
  store_id      bigint not null references ph.store(store_id),
  cash_box_id   bigint not null references ph.cash_box(cash_box_id),
  user_id       bigint not null references ph.app_user(user_id),
  opened_at     timestamptz not null default now(),
  closed_at     timestamptz,
  opening_cash  numeric(14,2) not null default 0,
  counted_cash  numeric(14,2),
  handed_to     bigint references ph.employee(employee_id),
  note          varchar(200),
  status        smallint not null default 0 check (status in (0,1)),  -- 0 مفتوح، 1 مقفول
  constraint ck_shift_closed check ( (status = 0 and closed_at is null and counted_cash is null)
                                  or (status = 1 and closed_at is not null and counted_cash is not null) )
);
create unique index ux_shift_open on ph.shift (cash_box_id) where status = 0;  -- شفت واحد مفتوح لكل درج

create view ph.v_shift_cash as
select s.shift_id, s.cash_box_id, s.opening_cash,
       coalesce(sum(m.amount), 0)::numeric(14,2) as net_movement,
       (s.opening_cash + coalesce(sum(m.amount), 0))::numeric(14,2) as expected_cash,
       s.counted_cash,
       (s.counted_cash - (s.opening_cash + coalesce(sum(m.amount), 0)))::numeric(14,2) as difference
from ph.shift s
left join ph.cash_movement m on m.shift_id = s.shift_id
group by s.shift_id;
```

**الدليل على الشكل ده:** E-Stock `Cash_disk_close` عندها بالظبط: `cdc_shift_start_time`، `cdc_start_cash`، `cdc_curr_cash` (المتوقع)، `cdc_act_cash` (المعدود)، `cdc_to_emp_id` (مين استلم)، `cdc_trans_value`، `cdc_notice`، `insert_uid/insert_date` [V: 03/rep2 §3.1]. الفرق إن عندهم المتوقع متخزن [V: 03/schema §7.7]، وعندنا محسوب في `v_shift_cash` [I]. PharmaCare بتربط الخزينة بالمستخدم مش بالدرج (`treasury.Tr_U_ID = U_ID`، خزنة لكل مستخدم) وبتخزن رصيد جاري على `treasury.Tr_Amount` + snapshot لكل حركة في `treasury_transaction` [V: 02/rep2 §2] — ده بالظبط اللي مش بنعمله.

### 2.9 الـaudit والفترات

```sql
create table ph.audit_log (
  audit_id    bigserial primary key,
  at          timestamptz not null default now(),
  user_id     bigint,
  table_name  varchar(60) not null,
  row_pk      text not null,
  action      char(1) not null check (action in ('I','U','D')),
  doc_id      bigint,
  before_row  jsonb,
  after_row   jsonb,
  machine_name varchar(60),
  app_version  varchar(20)
);
create index ix_audit_doc on ph.audit_log (doc_id, at);
create index ix_audit_row on ph.audit_log (table_name, row_pk, at);
```

**الطريقة [I]:** trigger واحد على كل جدول (`after insert/update/delete`) بيكتب `before_row`/`after_row` كـ`jsonb`، والمستخدم جاي من `current_setting('app.user_id')` اللي الـAPI بيحطها أول كل transaction. ده بيغطي الفجوة اللي الأربعة كلهم فيها: Easy Pharmacy بيسجل حذف السطور بس (باسم المستخدم واسم الجهاز `MacName`) [V: 01/schema §3.7]، PharmaCare `user_logs` فيه 45 حرف وصف [V: 02/rep2 §1.7]، E-Stock عنده `insert_uid/update_uid` من غير rowversion [V: 03/schema §7.6].

**الفترة المقفولة:** trigger `before insert or update` على `document` بيرفض أي `doc_date <= (select max(lock_through) from period_lock)`. الاستثناء الوحيد: مستخدم عنده `action.reopen_period` بيعمل مستند فتح فترة مسجّل في الـaudit.

### 2.10 قواعد الاشتقاق: إيه اللي بيتحسب، من إيه، وإيه اللي snapshot

دي أهم جدول في الملف كله. **كل رقم في العمود الأول بيتحسب من العمود التاني، ومفيش رقم بيتكتب بإيد.**

| الرقم | بيتحسب من | القاعدة | ملاحظة |
|---|---|---|---|
| رصيد صنف في مخزن | `stock_movement` | `SUM(qty_base)` | الأساس لكل تقرير مخزون |
| رصيد دفعة | `stock_movement` | `SUM(qty_base)` بالـ`batch_id` | |
| قيمة المخزون | رصيد الدفعة × `batch.cost_unit` | `SUM(qty_base × cost_unit)` | مفيش متوسط متخزن |
| رصيد الطرف | `party_ledger` | `SUM(credit − debit)` | موجب = له، سالب = عليه |
| رصيد الخزنة | `cash_movement` | `SUM(amount)` | |
| المتوقع في الشفت | `shift.opening_cash` + حركات الشفت | `v_shift_cash` | الفرق = المعدود − المتوقع |
| صافي السطر | سطر المستند | `qty_base × unit_price × (1 − discount_pct/100) − discount_amount + tax` | `line_total` محسوب مرة واحدة وقت الحفظ ومحفوظ لأنه **حقيقة تاريخية** للسطر |
| إجمالي المستند | سطوره | `SUM(line_total)` | `document.total_amount` cache |
| المدفوع على فاتورة | `cash_movement` + `payment_allocation` | مجموع الحركات المرتبطة + التخصيصات | |
| المتبقي على فاتورة | الإجمالي − المدفوع | | |
| ربح السطر | السطر | `(unit_price بعد الخصم − cost_unit) × qty_base` | التكلفة snapshot من الدفعة |
| ربح المستند | سطوره | `SUM(ربح السطر)` − خصم على مستوى الفاتورة | |
| ربح الفترة | المستندات المرحّلة | مجموع ربح المستندات − المرتجعات − الهالك | |
| متوسط سعر الشراء | سطور المشتريات | `SUM(qty_base × unit_price) / SUM(qty_base)` على فترة | **بيتحسب وقت التقرير**، مش متخزن |
| معدل الصرف (sales rate) | سطور البيع | كمية ÷ عدد أيام الفترة | يغذّي النواقص وتقرير الصلاحية |
| اقتراح الطلب | معدل الصرف × مدة التوريد − الرصيد | | الحد الأدنى `item.reorder_level` |
| الضريبة المستحقة | سطور المستندات | `SUM(tax_amount)` حسب الفترة | |
| تعرض العميل للخطر | رصيد الطرف + متبقي الفواتير المفتوحة | | مقابل `credit_limit` |
| تكلفة البضاعة المباعة | سطور البيع | `SUM(cost_unit × qty_base)` | |

**الـsnapshots المسموحة، وشرط إبطالها [I]:**

| الـsnapshot | ليه مسموح | إمتى يبقى غلط | إزاي يتصلّح |
|---|---|---|---|
| `document_line.unit_factor` | تغيير معامل الوحدة بكرة ما يغيّرش تاريخ النهاردة (درس Easy Pharmacy) [V: 01/schema §5.3] | لو حد عدّل السطر بعد الترحيل | ممنوع بالتعديل؛ التصحيح مستند جديد |
| `document_line.cost_unit` | التكلفة وقت البيع حقيقة تاريخية | لو اتحسب من غير الدفعة | يتكتب من `batch.cost_unit` في نفس الـtransaction |
| `document_line.line_total` | هو اللي اتدفع فعلاً | تعديل سطر بعد الترحيل | ممنوع |
| `document.total_*` | سرعة الطباعة والتقارير | أي تغيير في السطور | إعادة حساب فورية في نفس الـtransaction + فحص يومي |
| `batch.cost_unit` | تكلفة الدفعة | تعديل تكلفة شراء قديمة | مستند `adjustment` بتكلفة، مسجّل |
| `shift.opening_cash` / `counted_cash` | العد الفعلي حقيقة | — | مستند `cash_count` جديد |

**الـsnapshots الممنوعة تمامًا** (دي اللي بتولّد الجداول اللي بتصلّح نفسها في الأربعة): رصيد طرف على المستند (`S_Balance`/`C_BalanceAfter`/`BalanceBefore` في Easy Pharmacy) [V: 01/schema §5.2]، `PrevStock` على السطر [V: 01/schema §3.1]، رصيد خزنة جاري (`treasury.Tr_Amount`, `pointofsale_Account`) [V: 02/schema §5.1]، `customer_current_money` / `vendor_current_money` [V: 03/schema §7.2]، `medicine.QTY` جنب `medicinstoreqtyprice.QTY` [V: 02/schema §5.1]، `Rasid` [V: 04/schema §8].

**فحص السلامة اليومي (integrity check) [I]:** 5 استعلامات بتقارن الـcaches بالدفاتر، وبتشتغل بعد تقفيل اليوم وبتطلع في شاشة "سلامة البيانات" (TITAN عنده `مراقبة سلامة المخزون` و`مطابقة الارصدة مع الفواتير` كشاشة [V: 04/main §7] — الفكرة موجودة، بس عندهم بتصلّح، وعندنا بتقارن):

```sql
-- 1. إجماليات المستندات
select d.doc_id, d.total_amount, sum(l.line_total) as from_lines
from ph.document d join ph.document_line l on l.doc_id = d.doc_id
group by d.doc_id having d.total_amount <> sum(l.line_total);
-- 2. كل سطر مرحّل له حركة مخزون (لو نوعه بيأثر على المخزون)
select l.line_id from ph.document_line l join ph.document d on d.doc_id = l.doc_id
join ph.doc_type t on t.doc_type = d.doc_type
where d.status = 1 and t.affects_stock
  and not exists (select 1 from ph.stock_movement m where m.line_id = l.line_id);
-- 3. مفيش رصيد سالب في دفعة
select batch_id, sum(qty_base) from ph.stock_movement group by batch_id having sum(qty_base) < 0;
-- 4. كل مستند له أثر مالي لو نوعه مالي
-- 5. أي مستند بتاريخ داخل فترة مقفولة (لازم يكون صفر)
```

### 2.11 الترحيل (posting): الخطوات بالترتيب

كل مستند بيترحّل في **transaction واحد** [I]:

```
BEGIN;
  set local app.user_id = :user_id;                        -- للـaudit trigger
  1) تحقق: المستند مسودة، تاريخه مش في فترة مقفولة، المستخدم عنده الصلاحية،
           لو needs_source: المستند الأصلي مرحّل ومش ملغي.
  2) خد رقم المستند:  update ph.doc_counter set last_no = last_no + 1
                       where doc_type = :t and yr = :y returning last_no;
  3) أدخل document (status = 0 مسودة).
  4) لكل سطر:  تحقق من الكمية المتاحة في الدفعة لو الحركة خارجة
                 (select ... for update على batch أو على صفوف الحركة)؛
               احسب line_total؛ اكتب cost_unit من الدفعة؛ اكتب السطر.
  5) حرّك المخزون: صف stock_movement لكل سطر (واحد للخارج، اتنين للتحويل).
  6) الطرف: صف party_ledger (مدين للفاتورة، دائن للسداد... حسب doc_type).
  7) الكاش: صف cash_movement لكل جزء مدفوع (كاش/شبكة)، مربوط بالشفت المفتوح.
  8) التخصيصات: payment_allocation لو المستند سداد على فاتورة.
  9) حدّث caches: total_* على المستند.
 10) status = 1 (مرحّل)، posted_at = now().
COMMIT;
```

**اللي بيتفرض على مستوى الـDB مش الكود [I]:**
- `document` و`document_line` و`stock_movement` و`party_ledger` و`cash_movement`: مفيش `UPDATE` ولا `DELETE` لو المستند `status = 1`. Trigger بيرفض، والصلاحية على الجداول محدودة (الـapp بياخد `INSERT` + `SELECT` بس على الدفاتر).
- رقم المستند من `doc_counter` بـ`UPDATE ... RETURNING` — مش `SELECT MAX(...)` زي PharmaCare اللي بيعرّض رقمين يتكرروا [V: 02/schema §5.3].
- قفل الدفعة: `SELECT ... FOR UPDATE` على صفوف الحركات بتاعة الدفعة قبل الحساب، أو `advisory lock` على `batch_id`، عشان تمنع بيع آخر علبة مرتين من جهازين [I].

### 2.12 الفهارس والقيود اللي بتشيل التقارير

| التقارير | الفهرس |
|---|---|
| مبيعات فترة | `document (doc_date, doc_type)` + `document_line (item_id, doc_id)` |
| حركة صنف | `stock_movement (item_id, store_id, move_date)` |
| صلاحيات/دفعات | `batch (store_id, expiry_date)` + `batch (item_id, expiry_date)` |
| كشف حساب | `party_ledger (party_id, entry_date, entry_id)` |
| خزينة/شفت | `cash_movement (cash_box_id, move_date)` + `(shift_id)` |
| فواتير طرف | `document (party_id, doc_date)` |

**اللي بنصلحه:** PharmaCare مفيش فهرس على أي عمود تاريخ، وكل استعلام بيلف العمود بـ`DATE(bill.BillDate)` فمفيش فهرس ينفع [V: 02/rep1 §7.3]. E-Stock جداول الحركة من غير PK [V: 03/schema §5]. القاعدة عندنا: **التاريخ بيتفلتر كـrange على العمود نفسه** (`doc_date between :from and :to`)، ومفيش `DATE(col)` في أي استعلام [I].

---

## 3. الشاشات

نفس انضباط الملفات: **[V]** يعني الأربعة (أو واحد منهم) بيثبتوا إن الشغّالين بيتوقعوا الشاشة دي بالحقول دي — والدليل مكتوب؛ **[I]** يعني تفصيلة تصميم من عندي (ترتيب، سلوك، حقول زيادة). الشاشة نفسها عندنا بتتكتب من الأول، فمفيش "نقل" — فيه "إعادة بناء لما أثبته الدليل".

### 3.1 نقطة البيع (Sales / POS)

| # | الشاشة | بتعمل إيه | الحقول الأساسية | الدليل |
|---|---|---|---|---|
| S1 | **فاتورة بيع** (الشاشة الرئيسية، بتفتح مكبّرة) | باركود → سطر → دفع → ترحيل. هي الشاشة اللي البرنامج بيفتح عليها | رقم الفاتورة (auto)، التاريخ/الوقت، العميل (فاضي = بيع نقدي)، المخزن، الباركود/الصنف، الوحدة (علبة/شريط)، الكمية، الدفعة والصلاحية، السعر، خصم %، خصم مبلغ، الضريبة، الإجمالي، المدفوع كاش/شبكة/آجل، الباقي، ملاحظات | Easy Pharmacy: الفاتورة مركّبة دايمًا على الشاشة الرئيسية [V: 01/schema §6.1]؛ PharmaCare `FormSales` 166 control وفوتر دفع بثلاث تابات (كاش/آجل/فيزا) [V: 02/main §6.1]؛ E-Stock: سطر الفاتورة شايل `counter_id` + `exp_date` (اختيار الدفعة جزء من الإدخال) [V: 03/main §4.1]؛ TITAN: شبكة أسطر + بلوك إجماليات (المجموع/الخصم/الضريبة/الصافي/مدفوع/باقي) [V: 04/main §4.3-4.4] |
| S2 | **اختيار الدفعة/الصلاحية** (popup أو عمود في الشبكة) | بيقول للسطر يخرج من أنهي دفعة، وبيعرض المتاح | الصنف، الدفعة، الصلاحية، المتاح بالوحدة الأساسية، التكلفة | E-Stock: `counter_id` + `exp_date` على كل سطر [V: 03/schema §7.3]؛ PharmaCare `cmbStoreAndExpiry` [V: 02/main §6.1]؛ TITAN شريط كمية/صلاحية popup [V: 04/main §4.5]. **سياسة الإخراج (FEFO) قرارنا** [I] |
| S3 | **فواتير معلّقة (parked)** | أكتر من فاتورة مفتوحة في نفس الوقت، والرجوع لواحدة | قائمة الفواتير المفتوحة، العميل، الإجمالي، الوقت | PharmaCare sessions/tabs [V: 00-combined §3.1]؛ TITAN `MNuSaveAll` بيحفظ كل الفواتير المفتوحة [V: 04/main §4.1]؛ E-Stock `sales_unsaved_bill_rpt` بيقرأ `Sales_header_Temp` [V: 03/rep1 §2.1] |
| S4 | **مرتجع بيع** | بترجع كمية من فاتورة أصلية، سطر بسطر | رقم الفاتورة الأصلية، العميل، السطور القابلة للرجوع (الكمية المباعة − المرتجع قبل كده)، سبب المرتجع، الاسترداد (كاش/رصيد) | PharmaCare: شبكة مصدر + شبكة هدف، والكمية القابلة للرجوع محسوبة `QTY − CEIL(SUM(returned_item.QTY)/units)` [V: 02/main §6.2]؛ Easy Pharmacy مستند مرتجع + شاشة مقاصة مرتجع مع بيع [V: 01/schema §6.1]؛ TITAN نفس الشاشة بنوع فاتورة مختلف [V: 04/main §6] |
| S5 | **إضافة عميل سريع** (من غير ما تسيب الفاتورة) | عميل جديد في 3 حقول | الاسم، الموبايل، حد الائتمان | PharmaCare `btnAddCustomer` جوه شاشة البيع [V: 02/main §6.1]؛ TITAN `mnucustomeraddbnew` [V: 04/main §4.1] |
| S6 | **نظرة سريعة على الصنف** (المخزون، آخر شراء، البدائل) | قبل ما تبيع أو تشتري | الصنف، الرصيد في كل مخزن، آخر سعر شراء، البدائل | Easy Pharmacy `frmFindItem`/`frmAlternativs` + تعارض الأصناف [V: 01/schema §6.3]؛ E-Stock `product_history_rpt` من قائمة السياق [V: 03/rep1 §4.1]؛ TITAN popup على السطر فيه رصيد/حركة/تعديل صلاحية [V: 04/main §4.1] |

**سلوكيات لازمة على S1 [I]، كل واحدة ليها دليل إن الشغّالين متوقعينها:**
- سعر السطر قابل للتعديل، **بس** محدود بـ`item.max_discount_pct` وصلاحية المستخدم — PharmaCare عندها `Employee.max_disc_per`/`max_disc_money` + `Products.product_allow_disc`/`product_max_disc` [V: 03/main §4.1]، وEasy Pharmacy `MaxDiscountIN` و`CanExceedAddDiscount` [V: 01/schema §3.2, §3.8].
- تحذير "بتبيع بأقل من التكلفة" — E-Stock `buy_warn=1` [V: 03/main §4.1].
- حاسبة الباقي على الشاشة — E-Stock `money_change=1` [V: 03/main §4.1].
- منع بيع دواء جدول لمستخدم مش مصرّح — Easy Pharmacy `CanSaleDrugItems`/`CanSaleRareItems` [V: 01/schema §3.8].
- تحذير "آخر علبة في الدفعة" — E-Stock `last_unit_warn=1` [V: 03/main §4.1].
- لو الفاتورة آجلة وعدّت `credit_limit`، تحذير + صلاحية `action.override_credit_limit` — Easy Pharmacy بتقارن `Total < -1 * TrustLimit` [V: 01/schema §3.3].

### 3.2 المشتريات

| # | الشاشة | بتعمل إيه | الحقول الأساسية | الدليل |
|---|---|---|---|---|
| P1 | **فاتورة مشتريات** | إدخال بضاعة واردة، بتحدّد التكلفة والصلاحية والبيع | المورد، رقم فاتورة المورد، المندوب، المخزن، الصنف/الباركود، الكمية، البونص، سعر الشراء، سعر البيع، خصم الشراء %، الضريبة، الصلاحية، الرف/المكان، الإجمالي، المدفوع، ملاحظات | Easy Pharmacy: `InvoiceID` (رقم فاتورة المورد) + `AgentName` + `Tax`/`TaxPercent` + `AddDiscount` [V: 01/schema §3.1]؛ PharmaCare `PurBill` 188 control بـ`Customer_Bill_Number` و`S_Place`/`S_Shelf` وبونص [V: 02/main §6.3]؛ E-Stock `bouns` و`gain_price` و`co_tax_price` [V: 03/main §4.4]؛ TITAN قائمة `تسعير` و"نسخ السعر لكارت الصنف" [V: 04/main §5.1] |
| P2 | **مرتجع إلى مورد** | بيرجّع بضاعة أو صلاحية للمورد ويخصم من حسابه | المورد، الفاتورة الأصلية، السطور، الكمية، سعر الشراء، السبب | Easy Pharmacy FK من سطر مرتجع الموردين للفاتورة الأصلية [V: 01/schema §4]؛ PharmaCare `Returnedsale` بشبكتين [V: 02/main §6.5]؛ TITAN `مرتجع مشتريات` + `مرتجع اكسبير` [V: 04/main §6] |
| P3 | **هالك وتالف / مرتجع صلاحية** | إخراج بضاعة من المخزون لسبب (منتهي/تالف) وتحميلها على المورد أو على الصيدلية | المخزن، المورد (اختياري)، السطور، السبب، القيمة | Easy Pharmacy `StoresDamagedItems` + تقرير [V: 01/schema §2.3]؛ PharmaCare `ReturnedHalek` بيكتب `returned TYPE='فاتوره هالك'` وبيقيّد للمورد [V: 02/main §6.6] |
| P4 | **أمر شراء (order)** | طلبية للمورد من النواقص، وبتتحول لفاتورة عند الاستلام | المورد، السطور (صنف + كمية)، الحالة | Easy Pharmacy `OrderMaster`/`OrderDetails` + تحويل لفاتورة [V: 01/schema §2.3]؛ PharmaCare `PurInvoiceOrder` + `PurInvoiceOrderDeliver` (مرحلتين) [V: 02/main §6.4]؛ E-Stock `Order_header/details` + XML استيراد [V: 03/main §4.6]؛ TITAN `النواقص` بشاشة طلب [V: 04/main §7] |

### 3.3 المخزون

| # | الشاشة | بتعمل إيه | الحقول الأساسية | الدليل |
|---|---|---|---|---|
| I1 | **قائمة الأصناف** | بحث وتصفية وفتح كارت | بحث بالاسم/الكود/الباركود، المجموعة، الشركة، له رصيد/بدون، دواء/غير دواء، موقوف | E-Stock: شاشة أصناف بفلاتر (دواء/غير دواء/موقوف/التعامل بها) + عدّاد أسفل الشاشة [V: 03/master §1.1]؛ Easy Pharmacy `frmItems`/`frmItemManagment` [V: 01/schema §6.3] |
| I2 | **كارت الصنف** | إنشاء/تعديل صنف ووحداته وباركوده وأسعاره | الاسم عربي/إنجليزي، المادة الفعالة، الشركة، المجموعة، الشكل الدوائي، دواء جدول، حد الطلب/الأقصى، الضريبة، الرف، الوحدات + معاملات التحويل، الأسعار، الباركودات، حد الخصم، البدائل | Easy Pharmacy: `ItemsUnits` (معاملات) + `ItemsMaterials` + `ItemsDose` + `ItemsSuppliers` [V: 01/schema §2.1]؛ E-Stock: 3 وحدات + معاملين + 15 كود دولي + `product_allow_disc`/`product_max_disc` [V: 03/master §1.2]؛ PharmaCare: باقة/وحدة + `PacketsNum` [V: 02/rep1 §6] |
| I3 | **طباعة باركود / ليبل** | ليبل للصنف بشريط وصلاحية | الصنف، الوحدة، عدد النسخ، الصف/العمود، حجم الليبل | Easy Pharmacy: حوار "طباعة الأصناف بداية من" (عدد/صف/عمود) [V: 01/rep1 §3.4]؛ E-Stock: 28-29 class ليبل بطابعات Zebra/Xprinter/Bixolon/Intermec [V: 03/rep1 §4.1]؛ PharmaCare: باركود لكل شهر صلاحية [V: 02/rep1 §6.1] |
| I4 | **الدفعات والصلاحيات** | كل دفعة برصيدها وصلاحيتها وتكلفتها، بحث بالتاريخ | الصنف، المخزن، الصلاحية، الدفعة، المتاح، التكلفة، القيمة | Easy Pharmacy: `vwItemsGetCountByStoreDate` مجمّع بـ`Item_ID, Store_ID, ExpireDate` [V: 01/rep1 §3.5]؛ E-Stock `Product_Amount` [V: 03/schema §7.3]؛ PharmaCare `medicinstoreqtyprice` [V: 02/rep1 §6] |
| I5 | **جرد (stocktake)** | عدّ فعلي لكل دفعة، والفرق بيتحوّل لتسوية | رقم الجرد، التاريخ، المخزن، السطور: المتاح دفتريًا / المعدود / الفرق / قيمة الفرق | PharmaCare `StoreSettlement` بيخزّن الاتنين (دفتري ومعدود) والفرق بيتحسب في التقرير [V: 02/main §6.8]؛ E-Stock `Product_amount_reg_update` مستند بعدة سطور [V: 03/main §4.8]؛ TITAN `جرد الأدوية` + `تعديل الارصدة` كطلب موافقة [V: 04/main §7] |
| I6 | **تعديل رصيد بسبب** | تصحيح دفعة مع سبب إلزامي | الصنف، الدفعة، الكمية قبل/بعد، السبب، المستخدم | Easy Pharmacy `StoreItemsBalanceChange` بـ`OldCount`/`NewCount` [V: 01/schema §5.3]؛ E-Stock `Product_amount_update` بـ`old_amount`/`new_amount`/`notes` [V: 03/main §4.8]؛ TITAN `mnutadil` (طلب) + `mnutadilAsTask` (مراجعة) [V: 04/main §7] |
| I7 | **تحويل بين المخازن** | نقل دفعة من مخزن لمخزن | من مخزن، إلى مخزن، السطور، الكمية | Easy Pharmacy `StoreIncomingMasterInterchange` بـ`InOut` لكل سطر [V: 01/schema §2.3]؛ PharmaCare `ConvertToStore` + `ConvertExpiredToStore` لمخزن الحجر [V: 02/main §6.8]؛ E-Stock `Store_convert_header/details` [V: 03/main §4.9] |
| I8 | **النواقص / إعادة الطلب** | أصناف تحت الحد، بكمية طلب مقترحة | الصنف، الرصيد، الحد، معدل الصرف، كمية الطلب، المورد | Easy Pharmacy: `WantedItems` + تقرير حد الطلب [V: 01/schema §2.1, 01/rep1 §3.1]؛ E-Stock `Shortcoming` بـ`shortcoming_days=5` [V: 03/rep1 §4.3]؛ TITAN `النواقص` بثلاث أنظمة (حد الطلب/يدوي/مجمّع) [V: 04/main §7] |
| I9 | **تغيير سعر** | تعديل سعر بيع/شراء مع سجل | الصنف، السعر القديم/الجديد، السبب | E-Stock `Product_Changes` (سجل كامل بالقديم والجديد) [V: 03/main §4.11]؛ TITAN "نسخ السعر لكارت الصنف" من شاشة المشتريات [V: 04/main §5.1] |

### 3.4 العملاء والموردون

| # | الشاشة | بتعمل إيه | الحقول الأساسية | الدليل |
|---|---|---|---|---|
| C1 | **قائمة الأطراف** | عملاء وموردين في قائمة واحدة بفلاتر | النوع (عميل/مورد)، الاسم، الموبايل، الرصيد، حد الائتمان، الحالة | Easy Pharmacy جدول واحد بدور (1/2/3) [V: 01/schema §3.3]؛ E-Stock قائمتين منفصلتين + `customer_rpt`/`vendor_rpt` [V: 03/rep2 §3.2-3.3] |
| C2 | **كارت الطرف** | بيانات + حد ائتمان + خصم + شروط سداد | الاسم، الموبايل، العنوان، النوع، حد الائتمان، مدة السداد، خصم، الرقم الضريبي | Easy Pharmacy `TrustLimit`/`MonthFinancialStrat` [V: 01/schema §3.3]؛ PharmaCare `LimitedCredit`/`Stopdefer` [V: 02/rep2 §1.1]؛ E-Stock `customer_max_credit`/`customer_contracts` [V: 03/rep2 §3.2] |
| C3 | **كشف حساب** | كل حركة بتاريخها ومدين/دائن والرصيد الجاري | الطرف، الفترة، التاريخ، البيان، مدين، دائن، الرصيد، رقم المستند | Easy Pharmacy: تسميات البيان ("قيمة فاتورة بيع"، "قيمة المحصل من فاتورة البيع"، "خصم مستحق لعميل"...) [V: 01/rep2 R12]؛ PharmaCare `CustomerAccountCrystalReport` [V: 02/rep2 §4.2]؛ TITAN `كشف حساب مورد` [V: 04/rep2 §3.6] |
| C4 | **قبض / سداد** | استلام نقدية من عميل أو دفع لمورد | الطرف، المبلغ، طريقة الدفع (كاش/شيك/شبكة)، التاريخ، الخزنة، البيان | Easy Pharmacy `frmCSAPayments`/`frmCSAReceived` [V: 01/schema §6.2]؛ PharmaCare `insert_customeraccounts` بـ`Details='قبض'` بيحدد الاتجاه [V: 02/rep2 §2] |
| C5 | **سداد فواتير (allocation)** | تخصيص دفعة على فواتير معيّنة | الطرف، الفواتير المفتوحة والمتبقي، المبلغ المخصص | Easy Pharmacy شاشة "سداد الفواتير" بتحدّث `TotalPayed` (وصلاحية `WritePaidInvocie`) [V: 01/schema §6.1]؛ PharmaCare `bill.cus_paid`/`cus_remain` [V: 02/rep1 §6] |
| C6 | **أطباء محوّلين** | دليل أطباء لربط البيع بالطبيب | الاسم، التخصص، الموبايل | Easy Pharmacy `RefDoctors` + FK من فاتورة البيع [V: 01/schema §2.2]؛ تقرير مبيعات حسب الأطباء [V: 01/rep1 §3.8] |
| C7 | **شيكات** (مرحلة تانية) | شيك داخل/خارج، استحقاق، تحصيل | الرقم، الطرف، المبلغ، تاريخ الاستحقاق، الحالة | PharmaCare دفتر شيكات كامل بحدود شهرية وإنذار قبل الاستحقاق [V: 02/rep1 §6.9]؛ E-Stock `Checks` بـ`out_in`/`ch_status` [V: 03/main §4.14] |

### 3.5 الخزينة والمصروفات

| # | الشاشة | بتعمل إيه | الحقول الأساسية | الدليل |
|---|---|---|---|---|
| T1 | **فتح شفت** | بداية وردية: درج + عهدة افتتاحية | الخزنة/الدرج، الموظف، العهدة الافتتاحية | E-Stock `Cash_disk_close.cdc_start_cash` [V: 03/rep2 §3.1]؛ PharmaCare `sessions` + `pointofsale_Beginning_Balance` [V: 02/rep2 §1.7] |
| T2 | **قفل شفت** | عدّ فعلي + فرق + تسليم | المتوقع، المعدود، الفرق، المستلم، ملاحظة | E-Stock `cdc_curr_cash`/`cdc_act_cash`/`cdc_to_emp_id` [V: 03/rep2 §3.1]؛ TITAN `تقفيل اليوم` + `تقارير تسليم الدرج` [V: 04/main §8] |
| T3 | **حركة خزينة (وارد/صادر)** | أي حركة نقدية مش من فاتورة | الخزنة، النوع، المبلغ، البيان، التاريخ | Easy Pharmacy `CashBoxInOut` [V: 01/schema §3.5] |
| T4 | **جرد الخزينة** | مقارنة الفعلي بالدفتري | الخزنة، التاريخ، الفعلي، الدفتري، الفرق | Easy Pharmacy `CashBoxValues.Box_Value` + تقرير جرد [V: 01/schema §3.5, 01/rep2 R7] |
| T5 | **مصروف** | صرف ببند مصروف | البند، المبلغ، الخزنة، الموظف، التاريخ، ملاحظات | Easy Pharmacy `Expenses` + `lkExpensesItems` [V: 01/schema §3.5]؛ PharmaCare `export` [V: 02/rep2 §1.7] |
| T6 | **مرتب** | صرف مرتب/سلفة ببند | الموظف، البند، المبلغ، الخزنة، الشهر | Easy Pharmacy `EmployeeSalaries` + `lkSalaryItems` [V: 01/schema §3.5]؛ E-Stock `employee_salary_rpt` [V: 03/rep2 §3.5] |
| T7 | **خدمات** | بيع خدمة (قياس ضغط/وزن) | الخدمة، السعر، العميل، الموظف | Easy Pharmacy `ServiceTrans` + `lkServices` [V: 01/schema §2.4] |

### 3.6 مركز التقارير

شاشة واحدة فيها كل التقارير مقسّمة بمجموعات (مبيعات/مشتريات/مخزون/أطراف/خزينة/إدارة)، وكل تقرير ليه `permission_code`، وكل تقرير بياخد فلاتر موحّدة (من/إلى، المخزن، المستخدم) وبيرجع شبكة + طباعة + تصدير Excel/CSV.
**الدليل:** TITAN عنده hub اسمه `FormReportsGeneral` ("تقارير عامة") فيه ~40 شاشة، كلها `MSFlexGrid` واحد + طباعة + تصدير Excel [V: 04/rep1 §2]؛ PharmaCare عنده منيو تقارير بـ`forms` rows وصلاحية لكل زرار [V: 02/main §4]؛ Easy Pharmacy قائمة "التقارير" بفلاتر قبل كل تقرير [V: 01/schema §7.2]؛ E-Stock كل التقارير في `Stock_pharmacy` namespace بـCrystal viewer [V: 03/rep2 §3].

### 3.7 الإدارة والإعدادات

| # | الشاشة | بتعمل إيه | الحقول الأساسية | الدليل |
|---|---|---|---|---|
| A1 | **المستخدمون** | إنشاء مستخدم، ربطه بموظف، تعطيل | المستخدم، كلمة المرور (تتغيّر مش تتقرأ)، الموظف، الحالة | الأربعة عندهم مستخدمين مربوطين بموظف [V: 01/schema §3.8، 03/schema §8، 04/master §4.4] |
| A2 | **الأدوار والصلاحيات** | شجرة صلاحيات: شاشة/تقرير/إجراء × دور | الدور، الصلاحيات، الاستثناءات الفردية | PharmaCare `group_permission` لكل زرار [V: 02/main §4] |
| A3 | **الإعدادات** | كل مفاتيح السلوك | الشركة/الفرع، الطابعات (A4/إيصال/ليبل)، بادئة أرقام الفواتير، حدود الخصم، مدة التوريد، أيام الإنذار للصلاحية | E-Stock `setting.ini` [V: 03/rep1 §8]؛ Easy Pharmacy `Options` + `Labels` [V: 01/schema §2.6]؛ PharmaCare `general_setting` [V: 02/main §6.1] |
| A4 | **إقفال فترة** | منع الترحيل قبل تاريخ | التاريخ، المستخدم، ملاحظة | مفيش عند الأربعة [V: 00-combined §3.2] |
| A5 | **سجل التغييرات (audit)** | مين غيّر إيه وإمتى، وقبل/بعد | التاريخ، المستخدم، الجدول، السجل، قبل/بعد، الجهاز | Easy Pharmacy سجل حذف السطور باسم الجهاز [V: 01/schema §3.7]؛ PharmaCare `user_logs` [V: 02/rep2 §1.7] |
| A6 | **سلامة البيانات** | 5 فحوصات §2.10 بتشتغل وتتعرض | نتيجة كل فحص، عدد الصفوف المخالفة، رابط للسجل | TITAN شاشة "مراقبة سلامة المخزون" [V: 04/main §7] |
| A7 | **نسخ احتياطي واسترجاع** | نسخة يومية + استرجاع مع تأكيد | المسار، التاريخ، آخر نسخة ناجحة | E-Stock شاشة backup [V: 03/master §6]؛ TITAN نسخة تلقائية كل ساعتين + فلاشة [V: 04/master §4.7] |

---

## 4. التقارير

### 4.1 القائمة الرئيسية (master list)

العمود "الدليل" بيقول مين من الأربعة بيثبت إن التقرير ده بيتستخدم فعلاً، وبأي أعمدة. العمود الأخير: **D1** = لازم في أول إصدار، **L** = مرحلة تانية.

| # | التقرير | الأعمدة | الإجماليات | الدليل | |
|---|---|---|---|---|---|
| R01 | مبيعات الأصناف (إجمالي / حسب العميل / حسب الطبيب) | كود الصنف، الاسم، النوع، الكمية، الإجمالي | صف `إجمالي البيع` أسفل الجدول | Easy Pharmacy: 3 أنواع بنفس الشاشة والأعمدة دي بالظبط [V: 01/rep1 §3.8] | **D1** |
| R02 | مبيعات يومية / يومية الفواتير | التاريخ، عدد الفواتير، شراء، بيع، مرتجع عملاء، مرتجع موردين | إجمالي لكل عمود + إجمالي عام | Easy Pharmacy `usp_InvDaPub` (4 تجميعات لكل يوم) [V: 01/rep1 §3.12]؛ PharmaCare `SellDetailsReport` [V: 02/rep1 §5 #2]؛ E-Stock `sales_daily_rpt` [V: 03/rep2 §3.4] | **D1** |
| R03 | مبيعات بالساعة | الساعة، عدد الفواتير، إجمالي المبيعات | صف إجمالي | Easy Pharmacy (الساعة 24 = منتصف الليل) [V: 01/rep1 §3.11]؛ PharmaCare `FormReportTotalSalesTime` [V: 02/rep1 §5 #5] | L |
| R04 | فواتير البيع (قائمة/تفصيلي) | رقم الفاتورة، التاريخ، العميل، الإجمالي، المدفوع، المتبقي | إجمالي المبيعات/المدفوع/المتبقي | Easy Pharmacy تاب "فواتير البيع" [V: 01/rep1 §3.11]؛ PharmaCare `AllSalesInvoicesReport` 26 عمود [V: 02/rep1 §5 #3] | **D1** |
| R05 | مرتجعات البيع | التاريخ، الفاتورة الأصلية، العميل، الصنف، الكمية، القيمة، السبب | إجمالي المرتجع | Easy Pharmacy `إجمالي المرتجع` [V: 01/rep1 §3.14]؛ PharmaCare `ReturnedReport` 14 عمود [V: 02/rep1 §5 #7]؛ E-Stock `r_sales_rpt` [V: 03/rep1 §2.1] | **D1** |
| R06 | مبيعات حسب الشركة/المجموعة | الشركة/المجموعة، الكمية، القيمة | إجمالي لكل مجموعة | E-Stock `company_sale_rpt`/`group_product_rpt` [V: 03/rep2 §3.4] | L |
| R07 | ربحية الفواتير | رقم الفاتورة، التاريخ، العميل، نوع الفاتورة، قيمة الفاتورة، قيمة الجمهور، عدد الأصناف، الربح، النسبة | `إجمالي الأرباح` | Easy Pharmacy [V: 01/rep1 §3.19أ]؛ PharmaCare `get_InvoicesProfit` [V: 02/rep2 §4.3] | **D1** |
| R08 | أرباح الأصناف | كود، اسم، الشركة، إجمالي الحركة، إجمالي الربح | إجمالي العمودين | Easy Pharmacy [V: 01/rep1 §3.19ب]؛ PharmaCare `drugs_profits` [V: 02/rep2 §4.3] | **D1** |
| R09 | صافي الربح (أرباح/خسائر) | خسائر: مصروفات، مرتبات، خصومات عملاء، هالك. أرباح: بيع، خدمات، خصم شراء، خصومات موردين. ثم الصافي | شاشة أرقام مش جدول | Easy Pharmacy R4.3 (أرقام ثابتة غير قابلة للتعديل) [V: 01/rep2 R4.3]؛ TITAN `صافي الارباح السنوية` [V: 04/rep2 §3.3] | **D1** |
| R10 | الوارد / المشتريات | كود الصنف، الاسم، الشركة، النوع، الكمية، الإجمالي | `إجمالي الوارد` | Easy Pharmacy (3 أنماط إظهار) [V: 01/rep1 §3.10]؛ PharmaCare `PurchaseReport` [V: 02/rep1 §5 #17] | **D1** |
| R11 | فواتير الشراء (قائمة/تفصيلي) | رقم الفاتورة، التاريخ، المورد، رقم فاتورة المورد، الإجمالي، المدفوع، المتبقي | إجمالي | E-Stock `purchase_header_rpt`/`purchase_details_rpt` [V: 03/rep2 §3.3]؛ PharmaCare `All Purchases` [V: 02/rep2 §4.5] | **D1** |
| R12 | مرتجعات الموردين | التاريخ، المورد، الصنف، الكمية، السعر، القيمة | `إجمالي المرتجع` | Easy Pharmacy [V: 01/rep1 §3.15]؛ E-Stock `total_buy_return_rpt` [V: 03/rep1 §3.1] | **D1** |
| R13 | مقارنة حركة الشراء | اسم المورد، قيمة الجمهور، قيمة الفواتير، جملة الخصم، الحساب الحالي | إجمالي التلاتة | Easy Pharmacy (فورمولا `(Qty+Bonus)*UnitPrice*UF/DF` للجمهور) [V: 01/rep1 §3.22] | L |
| R14 | جرد المخزون الحالي | الرقم، الاسم، النوع، الشركة، الرصيد، سعر الجمهور، إجمالي القيمة | `الإجمالي` | Easy Pharmacy [V: 01/rep1 §3.4]؛ PharmaCare `CurrentMedicen` 11 عمود [V: 02/rep1 §5 #22]؛ E-Stock `print_stock_rpt` [V: 03/rep1 §4.1] | **D1** |
| R15 | جرد بالصلاحية | الرقم، الاسم، الشركة، الصلاحية، الكمية، السعر، جملة الجمهور، الخصم، جملة بعد الخصم | `الإجمالي` | Easy Pharmacy (سطر لكل دفعة) [V: 01/rep1 §3.5]؛ PharmaCare `Expiredate` [V: 02/rep1 §5 #23]؛ E-Stock `product_exp_rpt` [V: 03/rep1 §4.1] | **D1** |
| R16 | المنتهي وقرب الانتهاء | الصنف، الدفعة، الصلاحية، الكمية، القيمة، المورد | إجمالي القيمة | PharmaCare "منتهية خلال فترة" بتتبع المورد [V: 02/rep1 §5 #24]؛ E-Stock `exp_allarm=4` [V: 03/rep1 §4.1]؛ TITAN `الكشف عن الاكسبير` [V: 04/main §7] | **D1** |
| R17 | تحت حد الطلب / النواقص | الرقم، الاسم، حد الطلب، سعر الجمهور، نسبة الخصم، الرصيد، الإجمالي | `الإجمالي` | Easy Pharmacy [V: 01/rep1 §3.1]؛ E-Stock `shortcoming_rpt` [V: 03/rep1 §4.1]؛ TITAN `النواقص` [V: 04/main §7] | **D1** |
| R18 | الأصناف الراكدة / بدون حركة | الرقم، الاسم، النوع، الشركة، الرصيد، السعر، القيمة، آخر حركة | عدد الأصناف + إجمالي القيمة | Easy Pharmacy [V: 01/rep1 §3.7]؛ PharmaCare `ProductNotMoved` [V: 02/rep1 §5 #26]؛ E-Stock `product_notsales_amount_rpt` [V: 03/rep2 §3.4] | L |
| R19 | تاريخ حركة صنف | التاريخ، المستند، نوع الحركة، داخل، خارج، الرصيد | إجمالي لكل نوع مستند | Easy Pharmacy [V: 01/rep1 §3.2]؛ PharmaCare `ItemMovement` (view `itemmovement`) [V: 02/main §6.8]؛ E-Stock `product_history_rpt` [V: 03/rep1 §4.1] | **D1** |
| R20 | تحليل حركة الصنف | رصيد أول المدة، وارد، مبيعات، مرتجع عملاء، مرتجع موردين، هالك، تعديل، تحويل، رصيد آخر المدة | إجمالي كل عمود | Easy Pharmacy [V: 01/rep1 §3.3] | L |
| R21 | تعديلات الأرصدة | رقم الحركة، الصنف، التاريخ، الكمية قبل/بعد، الفرق، القيمة، المخزن | عدد الأصناف + إجمالي قيمة التعديل | Easy Pharmacy [V: 01/rep1 §3.16]؛ E-Stock `product_stock_update_rpt` [V: 03/rep1 §4.1] | L |
| R22 | التحويل بين المخازن | التاريخ، من مخزن، إلى مخزن، الصنف، الكمية، السعر، الإجمالي | إجمالي | Easy Pharmacy [V: 01/rep1 §3.17]؛ PharmaCare `ConvertBetweenReport` [V: 02/rep1 §5 #30]؛ E-Stock `store_convert_rpt` [V: 03/rep1 §4.1] | L |
| R23 | الهالك والتالف | التاريخ، الصنف، النوع، الكمية، التكلفة، إجمالي الهالك | إجمالي | Easy Pharmacy [V: 01/rep1 §3.18] | L |
| R24 | كشف حساب طرف | التاريخ، البيان، مدين، دائن، الرصيد، رقم المستند | رصيد أول/آخر المدة | Easy Pharmacy (بتسميات البيان العربية) [V: 01/rep2 R12]؛ PharmaCare [V: 02/rep2 §4.2]؛ TITAN [V: 04/rep2 §4] | **D1** |
| R25 | أرصدة العملاء والموردين (إجمالي) | الاسم، النوع، مورد/عميل، الحساب السابق، حساب الفترة، الحساب الحالي | إجمالي التلاتة | Easy Pharmacy R9.1 (7 جداول staging) [V: 01/rep2 R9]؛ PharmaCare `Customer_Order` [V: 02/rep2 §4.2] | **D1** |
| R26 | أرصدة تحليلية | الاسم، النوع، الحساب السابق، فواتير بيع، فواتير شراء، نقدية مسددة، خصم، مرتجعات، نقدية محصلة، حساب الفترة، الإجمالي العام | `الإجمالي العام` | Easy Pharmacy R10 [V: 01/rep2 R10] | L |
| R27 | حركة/حجم تعامل الأطراف | الاسم، حجم التعامل، النوع، الحساب الحالي | إجمالي حجم التعامل + الحساب | Easy Pharmacy R11 [V: 01/rep2 R11]؛ PharmaCare `CR_CustomerOrder` [V: 02/rep2 §4.2] | L |
| R28 | مديونية/أعمار ديون | الطرف، المديونية، تاريخ آخر حركة، الأجل | مجموع الاجل | TITAN `اجل العملاء` بفترات (أسبوع/شهر/3 شهور) [V: 04/rep2 §3.5]؛ PharmaCare `Credit Report` [V: 02/rep2 §4.2] | L |
| R29 | يومية الخزينة (ملخص + تفصيلي) | مدفوعات (شراء، أجل، صادر) + مقبوضات (خدمات، مقبوضات، وارد) + صافي + رصيد | إجمالي المدفوعات/المقبوضات + صافي + رصيد | Easy Pharmacy R6 (4 مناطق + 5 شاشات تفصيلي) [V: 01/rep2 R6]؛ PharmaCare `get_treasury_transaction` [V: 02/rep2 §4.1] | **D1** |
| R30 | جرد الخزينة (فعلي vs دفتري) | التاريخ، الخزنة، قيمة الجرد، قيمة البرنامج، الفرق | إجمالي | Easy Pharmacy R7 [V: 01/rep2 R7]؛ E-Stock `cash_disk_close_rpt` [V: 03/rep2 §3.1] | **D1** |
| R31 | حركة النقدية اليوم (كاش/شبكة) | البيان، كاش، شبكة | صافي اليوم + إجماليات | TITAN `حركة النقدية` [V: 04/rep2 §3.1]؛ E-Stock `money_status_rpt` [V: 03/rep2 §3.1] | **D1** |
| R32 | تحويل بين الخزائن | من، إلى، المبلغ، الملاحظات، التاريخ، المستخدم | إجمالي المبلغ | PharmaCare `T_Conversion` [V: 02/rep2 §4.1]؛ Easy Pharmacy `CashBoxTransfer` [V: 01/schema §2.4] | L |
| R33 | المصروفات (إجمالي/تفصيلي) | البند، القيمة (تفصيلي: + التاريخ، الموظف) | إجمالي قيمة الصرف | Easy Pharmacy R13 [V: 01/rep2 R13]؛ PharmaCare `ImportAndExportReport` [V: 02/rep2 §4.5] | **D1** |
| R34 | المرتبات | الموظف، إجمالي المرتب (تفصيلي: + التاريخ، البند، الخزنة) | إجمالي | Easy Pharmacy R14 [V: 01/rep2 R14]؛ E-Stock `employee_salary_rpt` [V: 03/rep2 §3.5] | L |
| R35 | الميزانية / الموقف المالي | مدينون، جرد الأصناف، أصول، إجمالي الأصول، دائنون، خزينة، الموقف الحالي | سطر `الموقف الحالي` = (دائنون + جرد + خزينة + أصول) − مدينون | Easy Pharmacy R5 (الخزينة والأصول قابلين للتعديل بالإيد — وهنشيلهم) [V: 01/rep2 R5] | **D1** |
| R36 | رأس المال | نقدية الدرج، نقدية الخزينة، مخزون بسعر الشراء، أجل العملاء، رأس المال | إجمالي رأس المال | TITAN `FormRasMal` [V: 04/rep2 §3.2] | L |
| R37 | ميزان المراجعة | الحساب، رصيد أول المدة، حركة الفترة، رصيد آخر المدة | مدين/دائن | TITAN `FormMizan` + شجرة حسابات ثابتة [V: 04/rep2 §3.8-3.9] | L |
| R38 | التعاقدات | المسلسل/التاريخ، المستلم، قبل الخصم، بعد الخصم، المدفوع، المتبقي، مستورد، محلي | إجمالي | Easy Pharmacy (تقسيم مستورد/محلي من `Items.IsLocal`) [V: 01/rep1 §3.21] | L |
| R39 | الضريبة (VAT) | فاتورة، تاريخ، أساس الضريبة، قيمة الضريبة | إجمالي | TITAN `FormVat` + تقارير مشتريات/مبيعات صفرية وخاضعة [V: 04/rep2 §3.10] | L |
| R40 | سجل المحذوفات/التعديلات | التاريخ، المستخدم، الجهاز، المستند، الصنف، الكمية | — | Easy Pharmacy `ItemsDeletedFromInvoices` [V: 01/schema §3.7] | **D1** |
| R41 | سجل الدخول | المستخدم، الوقت، الجهاز | عدد الجلسات | E-Stock `user_login_rpt` [V: 03/rep2 §3.5]؛ TITAN `login log` [V: 04/rep2 §3.12] | L |
| R42 | الباركود/الليبل | (طباعة مش تقرير) الصنف، الوحدة، السعر، الباركود | — | E-Stock 28-29 class [V: 03/rep1 §4.1]؛ Easy Pharmacy ليبل [V: 01/rep1 §3.4] | **D1** |
| R43 | مقارنة معدل البيع بالرصيد | الصنف، النوع، الشركة، معدل البيع، الرصيد الحالي، نسبة التغطية | إجمالي | Easy Pharmacy [V: 01/rep1 §3.9] | L |
| R44 | مخزون آخر كل شهر / أرصدة عند تواريخ | التاريخ، الصنف، الرصيد، القيمة | لكل تاريخ | TITAN "balances at start of months" + التسلسل الزمني للأرصدة [V: 04/rep2 §3.12, §3.5] | L |
| R45 | مخاطر الصلاحية حسب معدل الصرف | الصنف، الصلاحية، الكمية، معدل الصرف، الأشهر المتبقية، القيمة المعرضة للخطر | إجمالي القيمة المعرضة | TITAN (من أنفع تقارير الصيدلية عمليًا) [V: 00-combined §4.4] | L |
| R46 | فحص سلامة البيانات | نتيجة 5 فحوصات §2.10 | — | TITAN شاشة سلامة [V: 04/main §7] | **D1** |
| R47 | المبيعات المفقودة (فواتير غير محفوظة/ملغاة) | الوقت، المستخدم، القيمة | إجمالي | TITAN `المبيعات المفقودة` [V: 04/rep2 §3.12]؛ E-Stock `sales_unsaved_bill_rpt` [V: 03/rep1 §2.1] | L |

### 4.2 قواعد مشتركة لكل تقرير [I]

1. **الفلاتر الموحّدة:** من/إلى (تاريخ)، المخزن، المستخدم، الطرف. التاريخ بيتفلتر كـrange على العمود مباشرة.
2. **الإجماليات دايمًا في صف أسفل الجدول**، مش في labels حواليه. TITAN بيعرض الإجماليات في labels فوق/جنب الشبكة لأن `MSFlexGrid` ملهاش footer [V: 04/rep2 §3]، وEasy Pharmacy/PharmaCare/E-Stock بيعرضوها كصف [V: 01/rep1 §3.4؛ 02/rep1 §5؛ 03/rep2 §3.1]. **القرار:** صف إجمالي دايمًا + عمود "عدد الصفوف" في نفس الشاشة.
3. **كل تقرير بيطبع وبيتصدّر** Excel/CSV بنفس الأعمدة. الأربعة كلهم عندهم تصدير Excel (TITAN زر "اكسيل"، E-Stock viewer، Easy Pharmacy `usp_IH*CSV*`) [V: 01/schema §7.2، 03/rep1 §2.2، 04/rep2 §3].
4. **كل تقرير وراه صلاحية** `report.<code>`.
5. **مفيش تقرير بيغيّر بيانات.** PharmaCare عندها "جرد المخازن" و"تحويل لمخزن منتهي" جوه منيو التقارير وبصلاحيات حفظ/تعديل/حذف [V: 02/rep1 §7.9] — دي شاشات حركة، وهنفصلها (I5/I6/I7).
6. **تعريف التقرير في الريبو** كـ`report.v_<code>` أو query مسمّى + صف في `ph.report_registry(report_code, name_ar, category, permission_code, sql_object, is_day_one)`. عشان أي حد يقرا اللي التقرير بيحسبه بدل ما يفك binary [V للفجوة: 00-combined §3.2].

### 4.3 الـ18 تقرير بتوع أول إصدار

**R01، R02، R04، R05، R07، R08، R09، R14، R15، R16، R17، R19، R24، R25، R29، R30، R31، R33** — 18 تقرير [I].

فيهم كل اللي بيقفل يوم في صيدلية: مبيعات وفواتيرها، مرتجعها، ربحها، مخزونها وصلاحيتها، نواقصها، حركة صنف، كشف حساب وأرصدة، وخزنة يومها وجردها ومصروفها.

**بيزيدوا عليهم في نفس أول إصدار** (بس مع المرحلة بتاعتهم، شوف §6): R10، R11، R12 مع المشتريات (المرحلة 2)، وR35 (الميزانية) وR40 (سجل المحذوفات) وR42 (الباركود) وR46 (فحص السلامة) مع مرحلة الإدارة (المرحلة 5). يعني أول إصدار قابل للتشغيل بيطلع بـ25 تقرير [I].

**اللي مؤجل بوعي:** R03، R06، R13، R18، R20، R21، R22، R23، R26، R27، R28، R32، R34، R36، R37، R38، R39، R41، R43، R44، R45، R47 — كلهم مفيدين (وبعضهم بيشتغل في صيدليات فعلًا زي تقرير الصلاحية حسب معدل الصرف R45)، بس مش شرط عشان تقفل يوم.

**اللي مش هيتعمل خالص:** تقارير بتولّد view/proc لكل جهاز، تقارير بتحقن فلتر المستخدم في نص الـSQL، تقارير نسخة `Cached*` مكررة، و46 جدول `tinyint` placeholders عشان Crystal يربط شكل نتيجة [V: 00-combined §4.5، 02/schema §6.13].

---

## 5. الترحيل (migration)

> في جداول القسم ده: عمود المصدر (أسماء الجداول والأعمدة) **[V]** من ملفات الـschema، وقواعد التحويل **[I]** إلا لو مكتوب غير كده.

### 5.0 القاعدة اللي بتحكم كل حاجة

1. **الملف المصدر بيتقرا read-only، ومايتعدلش.** نسخة شغّالة على سيرفر منفصل، والبرنامج القديم بيفضل شغّال لحد لحظة التحويل [I]. ده نفس الشرط اللي اشتغل عليه التحليل كله: مفيش database اتفتحت للكتابة [V: 00-combined §6].
2. **الترحيل على مرحلتين:** `staging` (جداول بنفس شكل المصدر) ثم `transform` (جداولنا). أي صف مش فاهمه بيروح لجدول `staging.rejected` بسببه، ومش بيتشال بالسكوت [I].
3. **بعد كل تحويل، 3 تقارير مطابقة:** رصيد كل صنف/دفعة، رصيد كل طرف، رصيد كل خزنة. الفرق لازم يبقى صفر أو مبرر بسطر مكتوب [I].
4. **الأرصدة الافتتاحية مستندات:** `opening_stock` و`opening_balance` بتاريخ التحويل. مفيش رقم بيتكتب في عمود [I].
5. **الباسوردات مش بتترحّل.** كل مستخدم بياخد باسورد مؤقت ويتغيّره أول دخول — الأربعة كلهم بيخزنوا plaintext [V: 00-combined §3.2].

### 5.1 من Easy Pharmacy (SQL Server، database `AITPharma`)

**الوضع:** الـbackup موجود في الريبو (`Data/Pharmatrackerp_Backup.bak` و`backup.Bak`)، الـDDL مقروء، والـFK موجودة [V: 01/schema §1]. **بس هل فيه بيانات فعلية ولا schema-only — مش معروف:** `main.md` بيذكر 8,340 فاتورة بيع / 16,407 سطر / 3,751 صنف / 18,024 سطر حساب، و`rep2.md` بيقول الـ`.bak` schema-only من غير صفوف ولا نص عربي، و`00-combined §5.2 #3` سايب النقطة مفتوحة. فالتقدير الواقعي: **الترحيل من نسخة الصيدلية الحقيقية، مش من الـbackup اللي في الريبو** [I].

| جدول Easy Pharmacy [V] | بيروح فين | قاعدة التحويل |
|---|---|---|
| `Items` | `item` | `Code`→`code`، `Name`→`name_ar`، `NameE`→`name_en`، `Price`→سعر الوحدة الأساسية، `DemandLimit`→`reorder_level`، `HasExpired`→`has_expiry`، `Enabled`→`active` |
| `ItemsUnits` | `item_unit` | `UnitFactor`/`DefaultFactor` → `factor` = `UnitFactor / DefaultFactor` (اتأكد من الاتجاه على بيانات حقيقية؛ الفورمولا الأصلية `Qty*UF/DF`) [V: 01/schema §5.3] |
| `ItemsMaterials` | `item_ingredient` | صف لكل مادة فعالة |
| `ItemsSuppliers` | `item_supplier` | `RankID`→`is_preferred` لو 1 |
| `ClientsSupplier` | `party` | `ClientSupplier` 1→`is_supplier`، 2→`is_customer`، 3→الاتنين [V: 01/schema §3.3]؛ `TrustLimit`→`credit_limit` |
| `ClientsSupplierAccounts` | `party_ledger` | `InOut` 1→مدين، 3→دائن (بعد اختبار القيم على بيانات حقيقية؛ `InOut-2` معناها 1→−1 و3→+1) [V: 01/schema §5.1]. **`BalanceBefore` بيتشال** |
| `StoreIncomingMaster/Details` | `purchase` + سطور | `InvoiceID`→`external_ref`، `Tax`/`TaxPercent`/`AddDiscount` كما هي، `Qty`+`Bonus`، `UnitFactor`/`DefaultFactor` على السطر |
| `StoresOutToCustomer/Details` | `sale` + سطور | `BuyPrice`→`cost_unit` snapshot، `ExpireDate`→`batch` |
| `StoreIncomingMasterReturnCustomer` / `StoreReturnCustomerDetails` | `sale_return` | `source_doc_id` من `Master_ID` الأصلي لو موجود |
| `StoresReturnToSuppliersMaster/Details` | `purchase_return` | عندهم FK للفاتورة الأصلية فعلًا → `source_doc_id` [V: 01/schema §4] |
| `StoresDamagedItems(Details)` | `expiry_return` | |
| `StoreIncomingMasterInterchange` / `StoreInterchangeDetails` | `transfer` | سطرين حركة من `InOut` |
| `StoreItemsBalanceChange` | `adjustment` (أو `opening_stock` لو أول مرة) | `OldCount`/`NewCount` → حركة بالفرق + سبب |
| `CashBoxInOut`, `CashBoxTransfer`, `Expenses`, `EmployeeSalaries`, `ServiceTrans` | `cash_movement` (+ `party_ledger` للخدمات) | |
| `CheckTrans` | جدول شيكات (مرحلة 2) | |
| `User_Accounts` | `app_user` + `role` | ~100 عمود صلاحية → `permission` rows بترجمة مكتوبة، مش نسخ أعمدة |
| `StoreTransactions` | **يتشال** | دفتر مكرر؛ الحركات بتتبني من جداول التفاصيل مباشرة [V: 01/schema §3.6] |
| `S_Balance`, `C_Balance(After)`, `PrevStock`, `BalanceBefore` | **يتشالوا** | snapshots بتقدم [V: 01/schema §5.2] |
| `*<MACHINENAME>` temp/report tables | **يتشالوا** | 5 أجهزة × كل تقرير [V: 01/schema §1.1] |

**مخاطر خاصة بـEP:** الفلوس `real`/`float` [V: 01/schema §2.2] — التحويل لـ`numeric(14,2)` لازم يتعمل بـ`ROUND(x, 2)` في نقطة واحدة، ومقارنة الإجماليات بعد التحويل لازم تبقى بالقرش. ومفيش rowversion، فمفيش طريقة تعرف إن صف اتغيّر بعد نسخة معيّنة [V: 01/schema §8].

### 5.2 من PharmaCare (MySQL، database `pharmacy`)

**الوضع:** dump كامل، 117 جدول و140 procedure [V: 02/schema §1]. الترتيب المهم: **الدفتر (customeraccounts/delegateaccount) هو المصدر للمديونية، والخزينة المتخزنة مش مصدر.**

| جدول PharmaCare [V] | بيروح فين | قاعدة التحويل |
|---|---|---|
| `medicine` | `item` + `item_unit` | `Type` (Package/Unit) + `PacketsNum` → وحدة أساسية + وحدة علبة بـ`factor = PacketsNum`؛ `PriceWZOUTdiscount`→`sale_price`، `PriceWZdiscount`→آخر تكلفة |
| `medicine.Parcode`, `newbarcode(M_ID, New_Barcode, E_Date)` | `item_barcode` | الباركود العادي + باركود لكل شهر صلاحية (`expiry_month`) [V: 02/rep1 §6.1] |
| `medicinstoreqtyprice` | `batch` | (M_ID, S_ID, Expirydate) → دفعة؛ التكرارات بنفس الشهر بتتحول لدفعات بـ`batch_no` متسلسل، **مش بتتجمع** [V: 02/rep1 §7.8] |
| `medicine.QTY` / `AllPacketswzQTY` | **يتشالوا** | الرصيد بيتبني من الدفعات؛ الفرق بين الاتنين بيتحوّل لمستند `adjustment` بسبب "فرق بين رصيد الصنف ورصيد الدفعات" — مش بيتشال بالسكوت [I] |
| `bill` + `billmedical` (TYPE='فاتوره بيع'/'فاتوره شراء') | `sale` / `purchase` | `BillfullDateTime` هو التاريخ الحقيقي (`BillDate` بيتكتب `NOW()`) [V: 02/schema §5.3]؛ `Dis`/`Tax` نسب مئوية [V: 02/rep1 §7.2] |
| `returned` + `returned_item` | `sale_return` / `purchase_return` / `expiry_return` | حسب `TYPE`؛ `returned_item.BM_ID` → `source_line_id` [V: 02/rep1 §6] |
| `billmedical.Returned_B_ID`, `Returned_Count` | سطور المرتجع | لو مفيش مستند مرتجع مقابل، يتولّد مستند مرتجع بالكمية دي [I] |
| `customeraccounts` / `delegateaccount` | `party_ledger` | `Debit`/`Credit` كما هي |
| `treasury`, `pointofsale.pointofsale_Account` | **مش مصدر** | أرصدة متخزنة بتتحدّث increment ومحدش بيرجع يحسبها [V: 02/schema §5.1]؛ الرصيد الفعلي بياخد من عدّ فعلي في `cash_count` يوم التحويل |
| `treasury_transaction` | `cash_movement` (تقريبي) | مفيد للتاريخ لكن `tr_Date` بيتكتب `NOW()` مش تاريخ المستند [V: 02/schema §5.3] |
| `export` (مصروفات) | `expense` | |
| `cheques`, `chequelimit` | شيكات (مرحلة 2) | |
| `users` + `usergroup2` + `formbuttons` + `group_permission` | `app_user` + `permission` | أنضف موديل صلاحيات في الأربعة [V: 02/main §4] |
| 46 جدول `tinyint` + `halek`/`tmp`/`purchasebillorder`… | **يتشالوا** | placeholders للـCrystal [V: 02/schema §6.13] |
| `medicine.Avg_*` (4 متوسطات) + `bill.Invoice_Profit` | **يتشالوا** | متخزنين ومحدش بيرجع يحسبهم [V: 02/schema §5.1] |

**مخاطر خاصة بـPharmaCare:** الفلوس `double` في 60 عمود [V: 02/schema §6.1] — التحويل لازم يمر على `numeric` و`ROUND`. مفيش unique على رقم الفاتورة ولا الباركود [V: 02/schema §6.8]، فالتكرار بيحصل: قبل الاستيراد لازم كشف تكرارات على (`TYPE`, `Bill_Num`) و(`Parcode`)، والقرار بيتكتب في تقرير مش في الكود. و`AllPacketswzQTY = -1` sentinel معناه كمية سالبة بالتصميم [V: 02/schema §6.18] — أي صف بالقيمة دي بيروح `rejected`.

### 5.3 من E-Stock (SQL Server، `stock_Data.MDF`)

**الوضع:** الـlot متتبّع كويس (`Product_Amount` صف لكل lot) [V: 03/schema §7.3]، وده بيخلي ترحيل المخزون أسهل واحد في التلاتة. بس الأرصدة والإجماليات كلها متخزنة [V: 03/schema §7.1-7.2].

| جدول E-Stock [V] | بيروح فين | قاعدة التحويل |
|---|---|---|
| `Products` | `item` | `product_code`→`code`، 3 وحدات + `product_unit1_2`/`product_unit1_3`→`item_unit.factor`، `product_int_code1..15`→`item_barcode` |
| `Product_Amount` | `batch` | `counter_id`→`batch_no`، `exp_date`→`expiry_date`، `buy_price`→`cost_unit`، `store_id`، `vendor_id`→`supplier_id` |
| `Sales_header/details` | `sale` | `Sales_details.counter_id` + `exp_date` → `batch_id` مباشرة [V: 03/main §4.1] |
| `Purchase_header/details` | `purchase` | `bouns`→`bonus_qty`، `tax_price`/`co_tax_price`، `gain_price` |
| `Back_purchase_header/details` | `purchase_return` | |
| `Sales_details.back_*` / `Purchase_details.back_*` | `sale_return` / `purchase_return` | **مفيش مستند مرتجع ومفيش تاريخ مرتجع** [V: 03/schema §7.4] → بنولّد مستند لكل سطر `back_amount > 0`، بتاريخ الفاتورة الأصلية + ملاحظة "تاريخ المرتجع غير مسجل"، والتقرير لازم يعرضهم في قائمة منفصلة لحد ما تتأكد [I] |
| `Customer`, `Vendor` | `party` | |
| `customer_current_money`, `vendor_current_money` | **مش مصدر** | رصيد جاري متخزن [V: 03/schema §7.2]؛ بيتحسب من المستندات، والفرق بيتحوّل لمستند `opening_balance` بسبب "رصيد مرحّل" |
| `Gedo_Financial` + `Gedo_customers/Vendors/employee/branches` | `cash_movement` + `party_ledger` | `gf_from_type`/`gf_to_type` → (خزنة، طرف، بنك، موظف)؛ هنا polymorphic مقصود، وبيتحوّل لـFKs حقيقية |
| `Tuning_accounts` | `adjustment` بسبب مكتوب | ده أثر التصحيح اليدوي — لازم يتحوّل مستند، مش يتشال [V: 03/schema §7.7] |
| `Start_stock_header/details` | `opening_stock` | |
| `Product_amount_reg_update` | `stocktake` | |
| `Store_convert_header/details` | `transfer` | |
| `Cash_disk_close` | `shift` | `cdc_curr_cash` (المتوقع) **مش بيتخزن** — بيتحسب؛ `cdc_act_cash` هو المعدود [V: 03/rep2 §3.1] |
| `EMP_CONTROL` (178-188 عمود) | `role` + `permission` | ترجمة مكتوبة، مش نسخ أعمدة [V: 03/schema §8] |
| `Branches_*`, `*_edit`, `*_Temp`, `*_online`, `item_purchasing` | **يتشالوا** | طبقات فرع/سجل تغيير/نسخ مكررة [V: 03/schema §7.5] |

**مخاطر خاصة بـE-Stock:** الـreplication بالـhigh-water mark معناها إن أي تعديل أو حذف قديم مش موجود في `Branches_*` [V: 03/schema §7.6] — لو الصيدلية عندها أكتر من فرع، الفروع مش متطابقة والأرقام هتختلف حسب أنهي فرع اتقرا. لازم سؤال لصاحب الصيدلية قبل الترحيل.

### 5.4 من TITAN (`.phy`) — إيه اللي مستحيل وليه

**مستحيل نستورد منه فواتير ولا أرصدة.** الأسباب، كلها من الدليل:

1. **مفيش schema.** كل ملف مصفوفة سجلات ثابتة الطول من غير أي جدول حقول؛ المواضع مضغوطة جوه `Phye.exe` [V: 04/main §2]. يعني مفيش طريقة تعرف "ده عمود المبلغ" من الملف نفسه.
2. **هوية الصنف = رقم الـslot.** `Drug(VVV(I).MaNo)` — الصنف هو ترتيبه في `tar.phy`، فحذف slot أو إعادة ترتيبه بيغيّر هوية الصنف في كل الفواتير القديمة [V: 04/schema §3].
3. **layout الفاتورة مش معروف.** `salesfull.phy` و`pruchworld.phy` في الريبو فاضيين (5 بايت غير صفرية في كل ملف)، والـstride مختلف عليه (997 × 50,000 عند `schema` مقابل ~1,000 عند `main`)، و`00-combined §5.2 #1` سايبه **مفتوح** لأن الملف فاضي فمفيش boundary تتأكد عليه [V: 00-combined §5.2]. `MRDINFO.phy` كذلك (806 مقابل 128، مش محسوم).
4. **الأرصدة متخزنة وبتتحدّث increment، ومفيش إعادة حساب.** `Rasid` بيتزوّد/بيتقل وقت الحفظ، والتصحيح بدالة `LLLRasidCorrect` [V: 04/schema §8]. يعني حتى لو قريت الأرقام، الأرقام نفسها مش مشتقة من دليل تقدر تعيد بناءه.
5. **إجماليات الفاتورة متخزنة جوه الفاتورة** (`GomhorSum`, `SaidalSum`, `Sum` لكل سطر) و"مش بتتحسب من الأصناف عند إعادة الفتح" [V: 04/schema §5, §8].

**اللي بينفع نستورده من TITAN:**

| الحاجة | ينفع؟ | ليه |
|---|---|---|
| دليل الأدوية المصري (`tar.phy` / `egypt.phar.phy`) | **أيوه** | stride 856 مثبت على 32,000 سجل، الاسم عند 0-129، والتصنيف عند 796 [V: 00-combined §5.1 #1-#2: الخريطة المطلقة في `main.md` هي اللي بتتطابق مع البايتات]. يتحوّل لـ`item` + `item_ingredient` كبيانات مرجعية |
| المستخدمين (`ShogUser.phy`, stride 557) | الأسماء بس | الباسوردات plaintext عند `+123` — مش بتترحّل [V: 04/schema §4] |
| الموردين (`MRDINFO.phy`) | جزئي | stride مش محسوم، واللي مقروء أسماء وحقول هواتف [V: 00-combined §5.1 #7] |
| قوائم تعارض الحمل/الأدوية (`AvoidPreg.ebw`, `DisList.ebw`, `GN.ebw`) | **أيوه** | ملفات ElevateDB فيها نصوص length-prefixed مقروءة [V: 04/schema §6] |
| الفواتير والأرصدة والمخزون | **لأ** | الأسباب 1-5 فوق |

**يعني لو الصيدلية شغالة على TITAN:** الترحيل = **جرد فعلي** و`opening_stock` + `opening_balance` مستندات بتاريخ التحويل، ودليل الأدوية بيتستورد من الملفات. مش استخراج بيانات [I].

### 5.5 خطة التحويل (cutover) — نفسها للتلاتة

1. **قبل أسبوع:** نسخة من المصدر على سيرفر منفصل + تشغيل الـimporters + تقارير المطابقة، وإصلاح كل `rejected`.
2. **قبل يوم:** إقفال اليوم في البرنامج القديم، وأخذ نسخة نهائية.
3. **يوم التحويل:** عدّ فعلي للمخزون بالدفعات (أو الاعتماد على رصيد البرنامج القديم لو صاحب الصيدلية واثق فيه، والقرار مكتوب)، عدّ فعلي للدرج والخزائن، ورصيد كل طرف.
4. **استيراد** الأرصدة الافتتاحية كمستندات `opening_stock` / `opening_balance` / `cash_count`.
5. **تشغيل متوازي 3-7 أيام:** فاتورة في الاتنين، ومقارنة يومية من R02 وR25 وR30.
6. **بعد الاستقرار:** البرنامج القديم يبقى read-only أرشيف (نسخة + طباعة كشوف الحسابات القديمة PDF).

---

## 6. ترتيب البناء (build order)

كل مرحلة بتسلم حاجة تشتغل لوحدها، وكل مرحلة ليها أخطر بند واحد [I].

| المرحلة | بتسلّم إيه | أخطر بند فيها |
|---|---|---|
| **P0 — الهيكل** | Schema + migrations، تسجيل دخول وباسورد hash، صلاحيات صفوف، إعدادات، audit triggers، إقفال فترة، نسخ احتياطي، shell عربي RTL، doc_counter | **الـaudit + منع التعديل على المرحّل**: لو اتأجلوا، كل الجداول هتتكتب قبل ما القاعدة تتفرض، والرجوع ليهم بعد كده بيكسر كل الكود |
| **P1 — الأصناف والمخزون** | I1-I4، I5-I9، `opening_stock`، الدفعات، R14/R15/R16/R17/R19 | **معامل الوحدة + هوية الدفعة**: أي غلط هنا بيفضل في التاريخ للأبد (درس Easy Pharmacy إن السطر لازم يشيل نسخة المعامل) |
| **P2 — المشتريات** | P1-P4، دفتر المورد، R10/R11/R12، جزء من R24/R25 | **حساب التكلفة والبونص والخصم والضريبة** — PharmaCare عندها 4 قراءات مختلفة لنفس عمودين (Dis/Tax) وده اللي بيعمل أرقام متضاربة [V: 02/rep1 §7.2] |
| **P3 — نقطة البيع** | S1-S6، مرتجع البيع، فتح/قفل الشفت، R01/R02/R04/R05/R07/R08/R31 | **السرعة + الطبع**: البيع لازم يخلص في أقل من ثانية على شبكة الصيدلية، والإيصال 80mm والليبل لازم يطلعوا صح من أول مرة (E-Stock عندها 18 layout إيصال و29 class ليبل — ده حجم الشغل الحقيقي) [V: 03/rep1 §2.1, §4.1] |
| **P4 — الفلوس والأطراف** | C4/C5، T1-T7، R29/R30/R33/R09، الميزانية R35 | **حقيقة الكاش عند التحويل**: الخزينة عند التلاتة متخزنة [V: 02/schema §5.1، 03/schema §7.2]، فالرصيد الافتتاحي لازم ياخد من عدّ فعلي مش من رقم البرنامج القديم |
| **P5 — الإدارة والسلامة** | A1-A7، R40/R42/R46، الـaudit screen، فحص السلامة، الـbackup | **ترجمة الصلاحيات القديمة**: ~100 عمود في Easy Pharmacy و178-188 في E-Stock بترجمة مكتوبة، والغلط فيها بيدي صلاحية زيادة أو بيمنع شغل |
| **P6 — الترحيل** | Importers للتلاتة + staging + تقارير مطابقة + بروفة كاملة على نسخة | **الثقة في إجماليات المصدر**: الأرقام المتخزنة في المصدر غلط بنسبة معروفة، فالمطابقة لازم تبقى على المستوى الأدق (دفعة/طرف/درج) مش على الإجمالي |
| **P7 — بعد الإطلاق** | الفاتورة الإلكترونية المصرية، تعدد الفروع، الشيكات، التوصيل، API للموبايل | **الفاتورة الإلكترونية**: TITAN عنده ZATCA سعودي [V: 00-combined §3.1]، والمصري منظومة تانية — مش هيتنقل، هيتكتب |

**ترتيب مقترح للتشغيل الحقيقي [I]:** ما تحاولش تعمل P1-P5 كلهم قبل ما تجرب على صيدلية واحدة. أول صيدلية تستخدم P0-P3 في وضع "بيع بس + مخزون" وتفضل تسجّل الشراء والفلوس على القديم، وبعد أسبوعين تدخل P4 وتقفل القديم. ده بيخلي أخطر بند في كل مرحلة يتجرب لوحده.

---

## 7. اللي متروحش تبنيه

كل بند هنا له دليل من الأربعة، ومكتوب جنبه البديل [I].

| متبنيهوش | ليه (الدليل) | البديل |
|---|---|---|
| توليد view/proc لكل جهاز واسم جهاز في اسم الجدول | Easy Pharmacy بتعمل `<Object><MACHINENAME>` و5 أجهزة سايبة 220 proc و66 view معظمهم مكرر، ونفس التقرير ممكن يطلع رقمين على جهازين [V: 01/schema §1.1] | تقرير واحد بتعريف واحد في الريبو |
| فلتر المستخدم محقون في نص الـSQL | نفس المصدر [V: 01/schema §1.1] | فلاتر parameters في الـquery |
| جداول temp/report جوه schema التشغيل | EP `SalesStockReportEHAB`، PharmaCare 46 جدول `tinyint`، E-Stock `*_Temp`/`*_online` [V: 00-combined §4.5] | staging منفصل بيتشال، أو CTE |
| إجماليات متخزنة على الهيدر كأعمدة كتير | E-Stock عندها 14 عمود إجمالي على `Sales_header` كلهم مكتوبين وقت الحفظ [V: 03/schema §7.1] | cache واحد بيتبني من السطور + فحص يومي |
| رصيد متخزن على الفاتورة/السطر (`S_Balance`, `PrevStock`, `BalanceBefore`) | بتقدم مع أي تعديل رجعي [V: 01/schema §5.2] | رصيد قبل/بعد يتحسب وقت العرض من الدفتر |
| رصيد جاري على صف الطرف/الخزنة | PharmaCare `treasury.Tr_Amount` + `pointofsale_Account`، E-Stock `customer_current_money`، TITAN `Rasid` [V: 02/schema §5.1، 03/schema §7.2، 04/schema §8] | `SUM` على الدفتر |
| جداول تصحيح أرصدة (`Tuning_accounts`, روتين "تصحيح رصيد") | وجودها دليل إن التصميم بيعرف إنه بيغلط [V: 03/schema §7.7، 04/schema §8] | مستند `adjustment` بسبب إلزامي + تقرير |
| هوية الصنف = رقم slot | TITAN: إعادة الترتيب بتغيّر هوية الصنف في كل الفواتير القديمة [V: 00-combined §4.5] | `item_id` ثابت + `code` فريد |
| sentinel زي `AllPacketswzQTY = -1` | PharmaCare بتستخدمه فالمخزون ممكن يبقى سالب بالتصميم [V: 02/schema §6.18] | `NULL` + `CHECK` |
| نوع المستند كنص عربي حر | PharmaCare: 5 أنواع عربية متكررة في ~30 استعلام [V: 02/rep1 §7.4] | `doc_type` صفوف + `smallint` |
| فلوس `float`/`double`/`real` | التلاتة كلهم [V: 01/schema §2.2، 02/schema §6.1، 04/schema §3] | `numeric` |
| باسورد plaintext (ولا باسورد SMTP في جدول) | الأربعة [V: 00-combined §3.2] | hash + vault للإعدادات الحساسة |
| صلاحية = عمود لكل شاشة | ~100 عمود EP، 178-188 E-Stock، بايت واحد TITAN [V: 01/schema §3.8، 03/schema §8، 04/schema §4] | `permission` صفوف |
| تقارير بتكتب بيانات (جرد/تحويل جوه منيو التقارير) | PharmaCare: `BeginingBalances` و`ConvertExpiredToStore` جوه التقارير وبصلاحيات حفظ/تعديل/حذف [V: 02/rep1 §7.9] | شاشات حركة منفصلة |
| تعريف تقرير مدفون في binary | Crystal في PharmaCare/E-Stock، SQL مولّد في EP، ولا حاجة في TITAN [V: 00-combined §3.2] | view مسمّى + `report_registry` |
| مزامنة/تكرار بالـhigh-water id | E-Stock: أي تعديل أو حذف لصف قديم تحت الـwatermark مش بيتنقل [V: 03/schema §7.6] | مزامنة بالتغييرات (updated_at + outbox) أو قاعدة واحدة |
| تعدد العملاء والموردين في جدولين ودفترين | PharmaCare منفصلين فكل تقرير أرصدة بيتضاعف [V: 02/rep2 §1.1-1.2] | جدول طرف واحد + دفتر واحد (زي Easy Pharmacy) |
| مؤشر polymorphic من غير جدول هدف (`bill_ID`, `gf_to_id`) | PharmaCare/E-Stock [V: 02/schema §6.6، 03/main §4.13] | `doc_id` بـFK لجدول `document` |
| إجماليات وتقارير بتحقن نصوص جاهزة للطبع في الـSQL | PharmaCare بتحقن `'Depreciation invoice' as TYPE` في تقرير [V: 02/rep1 §7.4] | تنسيق في طبقة العرض |

---

## 8. المفتوح

### 8.1 حاجات مش معروفة من الريبو (مش قرار)

1. **stride `salesfull.phy` و`pruchworld.phy` و`MRDINFO.phy`** — 997/1,000، 806/128، والملفات فاضية. `00-combined §5.2` سايبها مفتوحة، ومش هتتحل من غير نسخة بيانات حقيقية من صيدلية شغالة على TITAN [V: 00-combined §5.2].
2. **هل Easy Pharmacy الـbackup فيه بيانات فعلية؟** `main.md` بيدي row counts و`rep2.md` بيقول schema-only. مش معروف، ومش بنى أي رقم في الملف ده على أي من الرقمين [V: 00-combined §5.2 #3].
3. **محرك تقارير Easy Pharmacy** — DataReport ولا grid forms؟ الأرجح الاتنين موجودين [V: 00-combined §5.2 #4].
4. **عدد تقارير E-Stock** — 117/120/122 class، و28-29 class باركود. عمليًا "120+" [V: 00-combined §5.2 #5].
5. **عدد جداول E-Stock** — 107 بقائمة أعمدة مقابل 139 اسم؛ والفرق في طريقة العدّ [V: 00-combined §5.2 #6].
6. **عدد أعمدة صلاحيات E-Stock** — 178 مقابل 188 [V: 00-combined §5.2 #11].
7. **خريطة بت الصلاحيات في TITAN** — 400 بايت بلوك مقروء إنه موجود، بس أي بت بيفتح أنهي شاشة مضغوط في الكود [V: 04/master §6.2].
8. **مفيش برنامج منهم اتشغّل** — كل كلام عن السلوك وقت التشغيل استنتاج [V: 00-combined §6].

### 8.2 قرارات لازم تيجي من صاحب البرنامج (مش من الريبو)

دي أسئلة مالهاش إجابة في الملفات، ومحتاجة كلمة منه قبل ما التصميم يتقفل [I]:

1. **أي برنامج شغال عنده فعلًا النهاردة؟** الترحيل بيبدأ من واحد بس (§5.0). ده بيحدد أنهي importer يتكتب الأول.
2. **الضريبة:** نسبة الضريبة الحالية، وهل محتاج الفاتورة الإلكترونية المصرية من أول يوم ولا مرحلة تانية؟ TITAN بيثبت إن الفاتورة الضريبية ممكن تكون first-class [V: 00-combined §3.1]، بس المنظومة المصرية غير السعودية.
3. **مخزن واحد ولا أكتر؟** التصميم بيشيل `store_id` في كل حاجة من أول يوم (زي Easy Pharmacy) [V: 01/schema §8]، بس لو مخزن واحد بس، شاشات المخازن والتحويل ممكن تتأجل.
4. **الشبكة:** كام جهاز على نفس القاعدة؟ وهل البيع لازم يشتغل لو الشبكة قطعت (offline)؟ ده قرار كبير: offline بيحتاج مزامنة، والمزامنة بالـid فاشلة بنص الدليل [V: 03/schema §7.6].
5. **سياسة المرتجع:** كم يوم مسموح؟ TITAN بيطبع على الفاتورة "البضاعة المباعة لا ترد إلا بالفاتورة الأصلية وخلال ثلاثة أيام" [V: 04/main §6]. ده سياسة ولا مجرد نص؟
6. **الائتمان:** هل البيع الآجل موجود فعلًا؟ حد الائتمان بيتفرض ولا بينبّه بس؟
7. **الأجهزة:** درج نقدية، شاشة عميل، ميزان، طابعة إيصال 80mm، طابعة ليبل. الأربعة بيدعموا الدرج والطابعات (PharmaCare `customer_display` بـport/baud، E-Stock `[Print] print_sale=POS-80C`، TITAN إعدادات درج على المنفذ) [V: 02/main §6.1، 03/rep1 §2.3، 04/main §8] — أنهي أجهزة عنده؟
8. **طبقة محاسبية كاملة (ميزان مراجعة/قيود) ولا كفاية دفتر الأطراف والخزينة؟** TITAN عنده شجرة حسابات وميزان مراجعة [V: 04/rep2 §3.8-3.9]، والتلاتة التانيين لأ. ده بيغيّر حجم المرحلة P4.
9. **الفترة المقفولة:** شهر ولا يوم؟ ولا أسبوع؟
10. **مين هيستخدم البرنامج:** صيدلي واحد ولا كذا كاشير بورديات؟ ده بيحدد تفاصيل الشفت والصلاحيات.

---

## 9. إزاي تقرا الملف ده وتستخدمه

- **لو هتبدأ تكتب كود:** §2 هو المرجع (الجداول والدفاتر وقواعد الاشتقاق)، و§6 هو الترتيب. ابدأ من P0 وما تعديش لـP1 قبل ما الـaudit ومنع التعديل شغالين.
- **لو هتقارن بالبرامج القديمة:** §3 و§4 فيهم العمود "الدليل" — كل شاشة وكل تقرير مكتوب جنبه مين من الأربعة بيثبته، فتقدر ترجع للـchunk وتشوف التفاصيل.
- **لو هتحاسب على الأرقام:** §2.10 هي القائمة اللي بتقول كل رقم بيتحسب من إيه. أي رقم مش موجود فيها ومش متخزن كـsnapshot مسموح، يبقى فيه حاجة غلط في التصميم.
- **الملف ده proposal.** مش بيقول إن الأربعة بيعملوا كده — بيقول إيه اللي الدليل عليهم بيثبته، وإيه اللي أنا مقترحه فوقه. الوسوم بتفرّق بين الاتنين.
