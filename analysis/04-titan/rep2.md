# Titan (TITAN.W1), chunk rep2: accounts, cash, customer and supplier balances, profit, and the rest

Program folder: `TITAN.W1/`. Chunk scope: money-side screens and reports (cash, treasury-like screens, capital, trial balance, customer/supplier balances and statements, profit, tax, employee accounts, and other reports not in sales/purchase/stock).

## 0. How to read this file

| Tag | Meaning |
|---|---|
| **[V]** | Read directly from the shipped files (caption text, control names, file bytes). |
| **[I]** | Inferred. Field-to-column mapping, control type, popup vs large window, totals position. |

**Read this first: three hard limits.**

1. **No database schema can be verified for the money tables.** Titan stores data in its own `.phy` files, not SQL. In this repo the files that would hold accounts are **empty templates**: `Files/DBI/customers.w.phy` (4,710,000 bytes), `salesfull.phy` (49,850,000) and `pruchworld.phy` (26,170,000) contain zero or 5 non-zero bytes **[V]**. Only the drug database (`tar.phy`, 52,579 non-zero blocks), suppliers (`MRDINFO.phy`, 1.28 MB), users (`ShogUser.phy`) and a printer file (`PI3.phy`) hold data. So every "DB column" below is **[I]**: a proposed name and type built from the screen captions and the VB6 identifiers in `Phye.exe`.
2. **`Phye.exe` is a native-compiled VB6 program** (imports `MSVBVM60.DLL`, section `.text` 8,007,680 bytes, no P-code, not packed in a way that hides strings) **[V]**. Form layout (Left/Top/Width/Height, control types) lives in binary form data that I did not decode. So "popup vs large window", control types and tab order are **[I]**.
3. **I did not run the program.** Everything comes from static reading of a scratch copy. Nothing in the repo was modified except this file.

## 1. What was verified, and how

### 1.1 `Phye.exe` string tables **[V]**

- **Control and procedure names (ASCII)**, in the VB project order: module names (`ModAccounting`, `ModMony`, `ModDailyQuiod`, `ModAmil`, `ModAmil2`, `ModTamin`, `ModVatReport`, `ModZatca`, `ModEta8`, `ModETA17`, `ModTafqit`, ...), form names, menu names (`mnu_...`), and control names (`LLL...` are labels, `Text...` text boxes, `Btn...`/`Cmd...` buttons, `MSFlexGrid` grids from `msflxgrd.ocx`).
- **Captions (Arabic, Windows-1256, ANSI)**. One block at file offset `0x1F6000` to `0x22FFFF` lists captions form by form (each form begins with its title, then labels, buttons, menu items, then a block of binary form data). Further captions sit at `0x230000` to `0x4E8000` (about 1,700 distinct Arabic strings) and the main menu at `0x4E5A00`.
- A plain-text VB6 **source fragment** is embedded in the exe (around the "customer page" code, `FN = "Files\AmilDetails\" & NOOO`). It shows how the customer-debt text file is written: lines `Drug Sum=`, `Payed=`, `Add to madionia=`, `Previous madionia=`, `Up To Now=`.

Arabic-name key (Titan uses transliterated Arabic in code): `Amil` = customer (عميل), `MRD` = supplier (مورد), `Khazna` = cash drawer/treasury (خزنة), `Rasid` = balance (رصيد), `Madionia` = debt (مديونية), `Agel` = credit sale / owed (آجل), `Safi` = net (صافي), `Ribh`/`Arbah` = profit (ربح/أرباح), `Mony` = money, `Mizan` = trial balance (ميزان), `Quiod` = daily journal entries (قيود), `Tamin` = insurance, `Dariba` = tax, `Hodour` = attendance, `Taslim` = drawer hand-over, `Sharkat` = companies (suppliers).

### 1.2 Data files **[V]**

| File | Size | Finding |
|---|---|---|
| `Files/DBI/MRDINFO.phy` | 1,279,928 | Supplier master. Record starts with a 2-byte length then the Arabic name in cp1256 (e.g. "شراء من غير الموردين", "جرد اولي" are built-in pseudo-suppliers), then zero padding, then 8-byte doubles and small ASCII fields (phones). Name at offset 0 of each record, 128-byte granularity. |
| `Files/DBI/customers.w.phy` | 4,710,000 | All zero. Customer file template (empty). |
| `Files/DBI/salesfull.phy` | 49,850,000 | All zero but 5 bytes. Sales file template. |
| `Files/DBI/pruchworld.phy` | 26,170,000 | All zero but 5 bytes. Purchases file template. |
| `Files/DBI/tar.phy`, `DB/*.phy` | 17-27 MB | Drug master (names, trade/Arabic names, groups). Not in this chunk. |
| `Files/DBI/ShogUser.phy` | 54,586 | User list (557-byte steps). Not in this chunk. |
| `Files/DBI/db-date.txt` | 10 | `2026-09-02351` (date + 3-digit serial). |
| `Files/DBI/titanver.phy` | 4 | `351` (program version). |
| `Files/Flex/FormAmilShow.flx` | 1,865 | **A real customer-balance cache**: see section 2.2. |
| `Files/DB/news.txt` | 2,379 | News feed (caret-separated). Not in this chunk. |

Dates inside Titan files are **OLE/VB `Date` serials** (days since 1899-12-30, stored as numbers like `45348`), plus a text copy `dd-mm-yyyy` **[V]** (seen in `FormAmilShow.flx` and `news.txt`).

## 2. Data shapes that drive these reports

### 2.1 Money model **[I]**

Titan has **two layers**, both visible in captions:

- **Operational money** (cash drawer, "الدرج"): the screen "حركة النقدية" (cash movement) shows today's cash and card (شبكة) in/out, carried-over cash from yesterday, expenses, supplier payments, customer payments, and a closing action "اغلاق وتقفيل اليوم".
- **Accounting layer** (newer): "ميزان المراجعة" (trial balance), "شاشة القيود اليومية" (daily entries), "شاشة المحاسب" (accountant screen), chart of accounts (`FFFHisabatTree`, "شجرة الحسابات"), with account names listed below (section 5).

### 2.2 `FormAmilShow.flx`: customer balance row **[V format, I meaning]**

Plain text, one line per customer, fields separated by `^`:

| # | Example (shape) | Meaning **[I]** | Type **[I]** |
|---|---|---|---|
| 1 | 30-char name, space padded | Customer name | string(30), fixed width |
| 2 | `2`, `-59`, `-42.1`, `-2741.5` | Current balance. Mostly negative. Negative is probably "customer owes the pharmacy" (the grid column is the debt, "المديونية الحالية"). | Double |
| 3 | `26-02-2024` | Date of last movement | text date dd-mm-yyyy |
| 4 | `0` | A flag (probably "stopped" / "points") | integer |
| 5 | `45348` | Same date as OLE serial (26-02-2024) | Double (date serial) |

The file has 33 customer rows. Personal names are not copied into this report.
The file name (`FormAmilShow`) tells us it is the cache for the customer list screen `FormAmilShow` (list of customers with their debt). The code writes also a per-customer text file `Files\AmilDetails\<customer id>` which stores the history lines described in 1.1.

## 3. Screens (as the user sees them)

Common to all screens **[I]**: RTL Arabic UI, VB6 form with `MSFlexGrid` grids, Arabic labels, date pickers labeled "من صباح يوم" (from the morning of day) and "حتي مساء يوم" (to the evening of day), an "اكسيل" (Excel) button/menu ("تصدير الي ملف اكسيل") and a print button. Report windows have a menu strip ("تقارير", "ادوات") above the grid. Most are normal modal child windows. The grid is the main content. Total fields are labels above or below the grid (VB6 flex grids have no totals row), so **totals are shown in separate labels, not a grid footer** **[I]**.

For each screen: caption **[V]**, form name **[V when stated, else I]**, window type **[I]**, fields **[V captions]**, and proposed column and type **[I]**.

### 3.1 Cash movement: "حركة النقدية" (menu: "حركة النقدية اليوم") **[V captions, I rest]**

Form: `FormMoared`/`ModDailyQuiod` family. Large window (many fields) with date navigation "عرض اليوم الاسبق" and "عرض اليوم التالي" and a date field "الحركة المالية في تاريخ" **[V]**.

Captions found, in screen order **[V]**:

| Section | Field caption | Proposed column / type **[I]** |
|---|---|---|
| Carried over | نقدية مرحلة من الامس; نقدية مرحلة - كاش; نقدية مرحلة - بنوك; النقدية عند تقفيل الامس | `CarryCash`, `CarryBank`, `YesterdayClose` : Currency/Double |
| Cash in | نقدية دخلت الصيدلية من خلال شاشة المبيعات; النقدية - كاش المبيعات اليوم; النقدية - شبكة المبيعات اليوم; ما دخل الدرج من نقدية اليوم; اجمالي الكاش اليوم; اجمالي الشبكة اليوم | `SalesCash`, `SalesNet` (LLLSafiCash / LLLSafiNet in code), totals : Double |
| Cash out | نقدية خرجت من خلال شاشة المشتريات (مدفوعات مشتروات اليوم); مصروفات صيدلية في هذا اليوم; حركة مالية هذا اليوم (دخل او خرج); شكك العملاء اليوم (customer cheques/payments); اجمالي السلف حتي اليوم (advances) | Double |
| Tax | اجمالي الضريبة في المشتريات / المصروفات / المبيعات اليوم | Double |
| Net | صافي الكاش اليوم; صافي الشبكة اليوم; صافي هذا اليوم الحالي; اجمالي التغير المالي اليوم; اجمالي حركة المال حتي الان; اجمالي النقدية - كاش حتي الان; اجمالي النقدية - شبكة حتي الان | Double |
| Profit and stock | صافي ربح اليوم; تكلفة الادوية المباعه اليوم; مبيعات الادوية اليوم قبل الخصم; مجموع خصومات اليوم; قيمة العجز او الزيادة اليوم; جرد الصيدلية بسعر الجمهور / الشراء حتي الان; ادوية الصيدلية | Double |
| Debts and capital | اجمالي ديون الصيدلية للشركات حتي الان; مجموع الشكك حتي اليوم; اجمالي راس المال | Double |
| Actions | اغلاق وتقفيل اليوم (close the day); ضبط ارصدة في هذا اليوم; الغاء تقفيلات اليوم الزائدة; معلومات خاصة بالمدير | buttons |
| Table | grid with columns "البيان" (description) and "كاش" (cash) plus "شبكات" (card) | grid, 3 cols |

Display: grid plus labels, large window. Print: via menu "طباعة اليوم المحدد". A separate "تعديل تقفيل اليوم المحدد" (edit closing of selected day, by support or by pharmacy manager) exists **[V captions]**. Code procedures `LLLMoveMadinKhazna`, `LLLMoveDaynKhazna`, `LLLEndMadinKhazna`, `LLLEndDaynKhazna`, `Fill_With_Khaznat` (names mean: move/ending debit/credit of the cash box) **[V names]**.

### 3.2 Capital and pharmacy overview: "احصائيات راس المال ونظرة عامة علي الصيدلية" (`FormRasMal`) **[V captions, I rest]**

Small-to-medium window of label pairs (caption + value) **[I]**. Captions **[V]**:

| Caption | Meaning |
|---|---|
| نقدية في خزينة الصيدلية | cash in the pharmacy cash box |
| نقدية بالدرج | cash in the drawer |
| ادوية الصيدلية بسعر الشراء | stock value at purchase price |
| مجموع قيمة اجل العملاء | total customer credit (receivable) |
| راس مال الصيدلية | pharmacy capital |
| مجموع ما علينا / للشركات عندنا | what we owe / what companies owe us |
| مجموع النقدية والادوية و اجل العملاء | cash + stock + receivables (grand total) |

Reports around it, menu "تقارير حساب راس المال" **[V]**: "راس المال عند التواريخ السابقة" (capital at past dates), "اجمالي راس المال بدون النقدية السائلة", "دائن ومدين", "ديون لصالح الشركات", "اجل طرف العملاء". The by-date capital window has: اجمالي نقدية الكاش حتي هذا التاريخ, اجمالي نقدية الشبكة, اجمالي الاصناف بسعر التكلفة, اجمالي الاصناف بسعر الجمهور, اجمالي مستحقات الموردين حتي تاريخه, اجمالي مديونيات العملاء حتي تاريخه, اجمالي راس المال في هذا التاريخ **[V]**. Totals: capital = cash + card cash + stock at cost + customer debts - supplier dues **[I, from the captions]**.

### 3.3 Annual net profit: "صافي الارباح السنوية" (`FormSafiarbah`) **[V captions, I rest]**

Medium window, a from/to date pair ("من صباح يوم", "حتي مساء يوم") and label values **[I]**:

| Caption **[V]** | Proposed column **[I]** | Type |
|---|---|---|
| عدد الايام | `Days` | Long |
| اجمالي مبيعات الاصناف | `SalesTotal` | Currency |
| اجمالي الارباح | `GrossProfit` | Currency |
| اجمالي مصروفات مهلكة وتخصم من الارباح | `DepreciableExpenses` | Currency |
| صافي الارباح | `NetProfit` (= GrossProfit - expenses) **[I]** | Currency |
| الارباح الموزعة علي اصحاب المشروع خلال السنة | `Distributed` | Currency |
| الارباح المحتجزة وتم ضخها داخل المشروع | `Retained` | Currency |

Code label `LLLSafiRibh` is the net-profit label **[V]**. Window type: large window, no grid **[I]**.

### 3.4 Totals of sales and profit: "تقارير اجمالي المبيعات والارباح" **[V captions]**

- "احصائيات بيع وفقا للوقت من اليوم" (sales by time of day): from/to day, from/to time ("من توقيت / الي توقيت"), and result labels: اجمالي ما تم دفعه كاش, اجمالي ما تم دفعه شبكة, اجمالي ما تم خصمه, اجمالي الربح, الاجمالي المالي بسعر الشراء / بسعر الصرف / بالسعر الرسمي (three money totals at cost, at dispensing price, at official price) **[V]**.
- "سجل احصائيات الايام" (daily stats log): grid sortable by "عدد الفواتير", "اجمالي البيع", "الاجل"; export two Excel formats (modern/traditional) **[V]**.
- "استعلام مبيعات عن فترات العمل" (sales per work shift): per-employee distribution and totals ("توزيع الفترة المختارة علي الموظفين", "احصائيات اجمالية عن فترات العمل") **[V]**.
- "احصائيات المشتريات في فترة محددة" (purchases stats): supplier filter ("كل الموردين"), النقدي (المدفوع نقدا), الاجل, عدد الفواتير, قيمة شراء / بيع الادوية التي تم شراؤها, نسبة هامش ربح الصيدلي (margin %) **[V]**.

### 3.5 Customers: balances, credit and statements **[V captions]**

| Screen (caption) | Type **[I]** | Fields **[V]** |
|---|---|---|
| قائمة العملاء `FormAmilShow` (menu: "تقارير العملاء", "مشاهدة اجمالية") | large window with grid | search by number / name / phone ("بحث بالرقم", "بحث بالاسم او التليفون او رقم العميل"); filters "عملاء نشطون", "كل العملاء"; columns name, current debt, last date, serial (see 2.2). Sub-customers: "العملاء الفرعيين", "بحث في فروع العميل", "الابقاء علي عميل فرعي" |
| اجل العملاء (menu "تقارير مبيعات") | window with grid | customers owing; options "الاجل لنهاية الاسبوع / الشهر / ثلاثة اشهر", "تفاصيل الاجل لشهر محدد", "مستحقات كل الشركات", "الاجل بين قيمتين" |
| المديونية عند تواريخ مختلفة / ارصدة الادوية - مديونيات العملاء - عند تواريخ مختلفة | large window, grid and date picker | debt and stock balances at chosen past dates (time-line "التسلسل الزمني للارصدة والعملاء") |
| كل العملاء ومديونياتهم وبياناتهم | grid report | all customers, debt, data |
| عملاء مديونون / غير مديونين / لهم مستحقات مالية / مديونياتهم اعلي من | filter options in the customer maintenance screen | |
| تتبع تاريخ عميل `FormAmilHistory` | window with grid | one customer's invoice and payment history |
| تقرير الفواتير المؤرشفه لعميل `FormAmilReportsArchiv` | window with grid | archived invoices of a customer, export to Excel |
| تسديدات العملاء | grid report | customer payments |
| نقاط العملاء | grid report | loyalty points per customer (`CMDAMILPOINTS`, statistics report `mnu_reports_ststics_amil_Niqat`) |
| تصحيح مديونية العميل الحالي / مراجعة قيم الاجل في الفواتير | actions | fix customer debt / recheck invoice credit values |
| عرض كشف حساب العميل | in sales invoice screen | customer statement from the invoice screen |
| حساب قيمة الشكك | calculation action | value of cheques for customers over/under a debt threshold |

**Customer ledger fields on the sales screen** (`Amil_itiman_Value`, `LLLAmilrasid`, `ooCustomerRasidNow`, `PreviousMadionia`) **[V names]**: customer credit limit ("itiman"), customer balance now, previous debt, "add to debt" (`LLLFarkRasid` = difference left unpaid), "Payed", "Drug Sum" (invoice total). So an invoice posts: `invoice_total`, `paid`, `unpaid_added_to_debt`, `previous_debt`, `debt_now` **[I]**.

Insurance-customer reports (`FormAmilTamin`, `FormAmilTamin2`, `ModTamin`) **[V captions]**: "عملاء شركات التامين", "عملاء شركات التامين بالاصناف" and "تقرير عملاء شركة بالاصناف": choose customer ("اختر عميل"), company ("شركة التامين"), discount ("خصم"), paid ("مدفوع"), totals "الاجمالي قبل الخصم وبعده", "محلي قبل الخصم وبعده", "مستورد قبل الخصم وبعده" (local vs imported drugs), buttons "طباعة 1" and "طباعة 2", export of table 1 and table 2 to Excel **[V]**. Two grids ("الجدول الاول / الثاني") **[V]**.

Distributor totals: "حسابات اجمالية للموزعين" with two tables, sort by name or by debt ("حسب الاسم / حسب المديونية"), save to Excel **[V]**.

### 3.6 Suppliers: dues and statements **[V captions]**

| Screen | Type **[I]** | Fields **[V]** |
|---|---|---|
| كشف حساب مورد `FormMrdKashf` (menu "كشف حساب مورد", `Mnu_MrdKshfHisab`) | large window, grid | supplier picker; date range "من صباح يوم / الي مساء يوم"; export Excel; print "طباعة كشف الحساب" |
| مستحقات الشركة / تقارير مستحقات الشركات | grid report | supplier dues; options "مستحقات كل الشركات" |
| مسحوبات الشركات | grid | purchases drawn from companies |
| تسديدات الشركات / مدفوعات الموردين | grid | payments to suppliers (`FormMonyDetails`, `ModMony`) |
| دفع مستحقات الشركات والمخازن | action | pay supplier dues, field "دفع نقدية" |
| `FormMRDAgel` (supplier credit) | grid | supplier credit by period |
| `FormMrdAmlManual` | manual entry | manual supplier/customer entry |
| الشركة الموردة / كل الموردين | filter on purchase reports | |

Supplier master (MRDINFO.phy) fields inferred from bytes **[I]**: name (string, length-prefixed), balance or opening value (Double at an 8-byte aligned offset), phone/mobile (ASCII, e.g. a Egyptian mobile and a second number), flags (Integer). Built-in pseudo-suppliers: "الشراء من غير الموردين" (buy from non-suppliers), "جرد اولي" (opening count) **[V]**.

### 3.7 Income and expenses: "الواردات والمصروفات القيود اليومية" (`FormDailyQuiod`, `FormDailyManual`, `FormDailyManual2`) **[V captions]**

Large window with entry area plus grid **[I]**. Fields: account number ("رقم الحساب"), pick item ("اختر بند"), "كل المصروفات", "جاري الشريك" (partner current account), change date of current entry ("تغيير تاريخ العملية الحالية"), define a money-movement type ("تعريف امر حركة مالية") and an expense type ("تعريف امر مصروفات"); buttons: export Excel, print report; help text "وظيفة شاشة الواردات والمصروفات" **[V]**. Proposed row: `Date` Date, `Account` Long, `Item` String, `Amount` Currency, `Cash/Net` flag, `Tax` Currency, `Note` String **[I]**. Built-in expense lists are filled by `Fill_Masrofat` **[V name]**.

### 3.8 Trial balance: "ميزان المراجعة" (`FormMizan`, `FormMizanCreate`, `ModAccounting`; manual version "ميزان المراجعة - ادخال يدوي" `FinanceMizanManual`) **[V captions]**

Large window with a grid, a company name field ("اسم الشركة او المؤسسة"), date range ("من تاريخ / الي تاريخ"), buttons "انشاء ميزان مراجعه" (create), "اعادة تخليق الملفات" (rebuild files), export to Excel, print ("تفصيلي", "مجمل" modes in menu "تقارير") **[V]**.

Grid columns **[V]**: "رصيد اول المدة" (opening balance), "حركة خلال الفتره" (movement), "رصيد اخر المده" (closing balance), account name. Account rows (all verified captions): النقدية كاش; النقدية بنوك (النقدية في البنوك); النقدية في الخزينة; العملاء (مديونيات العملاء); قيمة المخزون; اصول متداولة; اصول ثابته; اهلاكات اصول / مصرفات اهلاك اصول; خصوم ثابته; مستحقات الموردين; مشتريات شامل الضريبه; ضريبة المشتريات; مبيعات كاش; مبيعات شبكة; مبيعات اجله; تكلفة المبيعات (شاملة الضريبة); ضريبه المبيعات; مصروفات شامل الضريبة كاش / شبكه; ضريبة المصروفات; مدفوعات الموردين كاش / شبكة; جاري الشريك (ايداع / سحب, كاش / شبكه); راس المال; ضريبة القيمة المضافة. Totals row: not captioned; a debit/credit pair is shown under the grid **[I]**.

### 3.9 Accountant screen and links: "المحاسب" (`FormAccReports`, `FormAcclocalmain`, `FormAccUploader`, `FormAccAddQueed`) **[V captions]**

- "المحاسب" window: reports menu and grid, with "اضافة قيد محاسبي" (add journal entry) **[V]**.
- "شجرة الحسابات" (chart of accounts, `FFFHisabatTree`): tree/grid, "البيانات المغذية لشجرة الحسابات" (feed data) with export to Excel and print on plain paper ("طباعة علي ورق تصوير عادي") **[V]**.
- "ربط مع برنامج المحاسبة" (link to accounting program Tracer / "تريسر"): options "الغاء الربط", "ربط العمليات القديمة بين تاريخين", "تغير عدد العمليات مسموح رفعها" **[V]**.
- "متابعة عمليات الربط للفاتورة الالكترونية": reports "فواتير تم ربطها عن فترة", "فواتير غير مربوطه عن فتره" **[V]**.

### 3.10 Tax: "ضريبة القيمة المضافة" (`FormVat`, `FormVat2`, `ModVatReport`; also "برنامج حساب الضرائب") **[V captions]**

Medium window, from/to day, quarter shortcuts ("العام الحالي", "الربع الاول ... الاخير", "العام الماضي") **[V]**. Fields: الاصناف الصفرية (zero-rated), مستحق الضريبة (tax due), اجمالي الضريبة, الاجمالي, الاجمالي شامل الضريبة. Detailed reports (menu "تقارير"): purchases (zero-rated and taxable) and sales (zero-rated and taxable) **[V]**. Note on screen: small differences with the previous screen come from invoices where value and tax were typed by hand **[V]**. Extra actions: change VAT on old invoices, remove tax from one item in a period, "المبيعات المربوطة الكترونيا" (invoices sent to the e-invoice authority) **[V]**.

### 3.11 Employee accounts and shifts **[V captions]**

- "حسابات الموظفين" (`FormUsersMony`): menu "تقارير"; options "العمليات بين تاريخين", "حسابات الموظفين بالشهر", "مستحقات الموظفين حتي تاريخه" **[V]**.
- "الحضور والانصراف" (`FormHodour`, `FormHodour19`): detailed and total report; units minute / hour / day / month / year; fields "ايام العمل الواجبه", "حضر دقائق فعليه", "سعر الساعة الشهرية"; Excel export **[V]**.
- "تقارير تسليم الدرج بين الفترات" (`FormTaslimReport`) and "تقفيل الشفتات" (`FormShiftFawateer`, `FormShiftInput`): "كل الفترات حديثا", "كل الموظفين حديثا" **[V]**.

### 3.12 Other reports in this chunk

- **General reports list** `FormReportsGeneral` ("تقارير عامة"), with from/to day and "حتي تاريخ اليوم". A pick-list of reports **[V]**: Expiry reports for suppliers; items unlinked to invoices; drug movement in sales invoices; drug balance corrections; balances at start of months; balance-edit log vs database; items with different fi-code; sales invoices for a period (and with tax detail); invoices for customers only; returns only; customer payments; invoices edited after creation; sales on days edited after closing; invoices with correct prices; parallel entry log; invoices with date out of sequence; purchase invoices for a period; purchases of a given supplier; sales of items of a given supplier (versions 1, 2, and for a given customer, 1 and 2); returns only; purchase invoices entered manually; purchase invoices by number; items whose price differs from item card; all customers with debts and data; customer points; employee invoices for a period; login log; incentive lists (3 versions); supplier payments; **bank account statement by transaction; cash box statement by transaction; cash and card monthly statement**; flash-drive presence times; record list; monthly report; all sales without "وصفتي" (prescription) **[V]**. Each opens as a grid (sort: "ترتيب رقمي / ابجدي للعمود الحالي", "حفظ الجدول في ملف اكسيل سريع", "طباعة الجدول الحالي", "عرض عدد الصفوف في الجدول", "شرح هذه الشاشة") **[V]**.
- **Chain reports** "تقارير السلسة" (`FormSilsila`, multi-branch): Accounts: all transactions per day for all branches; per month for all branches; monthly totals; "اجماليات الاصول والخصوم" (assets and liabilities). Sales: latest sales by invoice. Purchases: latest purchases. Customers: all customer debts. Suppliers: all supplier dues. Expenses: show expenses. Shortages (3 methods). Items: balance in branches; last manually corrected balances; Excel; add branch pharmacies; reload **[V]**.
- **Invoice search window** (credit sales) `FormMRDAgel`-like: filters returns, credit invoices, points customer, new search, contains drug / drug group, between dates, between sale values, specific customer, credit between two values; totals row labels: اجمالي الربح, اجمالي المخصوم, اجمالي السعر الرسمي, اجمالي سعر الصرف, مجموع المدفوع نقدا, مجموع الاجل **[V]**.
- **Lost sales** "المبيعات المفقودة" (today / between dates) **[V]**.
- **Deliveries** "شاشة التوصيل" (`Formdeliver`, `Moddelivery`): pilot picker, from/to day, export Excel; pilot list "قائمة الطيارين" **[V]**.
- **Drawer count** "عداد النقود" (cash counter) in tools menu **[V caption]**.
- **Monthly data** "قراءاة البيانات الشهرية" (`FormReadMonthlyData`): save to Excel, rebuild files **[V]**.
- **Purchases summary** "تجميع اخر فواتير مشتريات"; **invoice totals** "تدمجع قيم الفواتير": counts and total of chosen invoices **[V]**.
- **Shortage deficit/surplus** "نتائج البحث": قيمة العجز, قيمة الزيادة, "حساب قيمة العجز والزيادة الناتجة عن شاشة تعديل الارصدة" (value of deficit/surplus produced by the balance-adjust screen), date range, total **[V]**.
- **Slow movers** "شاشة الرواكد": red items are more stagnant than blue ones, sort by trade name or manufacturer, export Excel **[V]**.
- **Plug-ins/online**: "التكامل مع المنصات الاخري", "الربط مع مواقع التجارة الالكترونية", "الربط مع هانجرستيشن", cloud sync number, "الاصناف في الفروع" **[V captions, not analysed]**.
- **Purchase-discount checks**: "مراقبة خصم الشراء" shows items where highest discount minus pooled discount is above a threshold **[V]**.

## 4. Reports table (name, columns, totals, display type)

Titan has no separate report engine (no .rpt files, no Crystal/ActiveReports string). Reports are **grids filled by code**, with Excel export and a "print current table" action. So for every report: display = **grid** (plus print and Excel) **[I from the ".exe has no report engine" fact and captions]**; totals = **labels above or beside the grid, not a footer row** **[I]**.

| Report (caption) | Columns **[V where captioned, else I]** | Totals **[V captions]** | Display |
|---|---|---|---|
| حركة النقدية | البيان, كاش, شبكات | صافي هذا اليوم, اجمالي الكاش/الشبكة اليوم | window + labels, print day |
| ميزان المراجعة | account, رصيد اول المدة, حركة خلال الفتره, رصيد اخر المده | debit/credit pair [I] | grid, print |
| كشف حساب مورد | date, details, debit, credit, running balance [I] | closing balance [I] | grid, print, Excel |
| كشف حساب البنوك / الصندوق بالعملية | date, operation, amount, balance [I] | closing [I] | grid |
| كشف حساب النقدية كاش و شبكة شهري | month, cash, card [I] | totals [I] | grid |
| تسديدات العملاء / مدفوعات الموردين | date, party, amount [I] | sum [I] | grid |
| اجل العملاء | customer, debt, last date | مجموع الاجل | grid |
| عملاء لهم مستحقات / مديونون | customer, balance | count, sum [I] | grid |
| المديونية عند تواريخ مختلفة | date, debt, stock value [I] | per date [I] | grid |
| صافي الارباح السنوية | n/a | see 3.3 | labels |
| احصائيات بيع وفقا للوقت | n/a | see 3.4 | labels |
| سجل احصائيات الايام | day, عدد الفواتير, اجمالي البيع, الاجل [I order] | none seen | grid, sortable, Excel |
| ضريبة القيمة المضافة | invoice list per tax class [I] | الاجمالي, اجمالي الضريبة, مستحق الضريبة | grid + labels |
| تقارير راس المال | see 3.2 | اجمالي راس المال | labels |
| حسابات الموظفين | operation, employee, amount [I] | per month, dues to date | grid |
| الحضور والانصراف | employee, days required, actual minutes, hour price | totals [I] | grid |
| تقرير الفواتير المؤرشفة لعميل | invoice no, date, total [I] | none seen | grid, Excel |

## 5. Proposed DB mapping for the money data **[I, not verifiable]**

The original uses fixed-record `.phy` files. If you rebuild it in SQL, the screens above imply these tables:

| Table | Columns (proposed type) |
|---|---|
| `customers` | `id` int, `name` varchar(30), `phone` varchar, `balance` decimal(18,3), `credit_limit` decimal, `points` int, `parent_id` int (sub-customer), `active` bool, `last_date` date, `discount` decimal |
| `suppliers` | `id` int, `name` varchar(40), `balance` decimal, `phone` varchar, `mobile` varchar |
| `cash_day` | `date` date, `carry_cash` dec, `carry_bank` dec, `sales_cash` dec, `sales_net` dec, `expenses` dec, `supplier_payments` dec, `customer_payments` dec, `tax_sales` dec, `tax_purchases` dec, `tax_expenses` dec, `shortage_or_excess` dec, `closed` bool |
| `journal` | `id`, `date`, `account` int, `item` varchar, `amount` dec, `is_cash` bool, `tax` dec, `note` varchar |
| `accounts` (trial balance rows) | the 30 account names in 3.8 as seeds |
| `employee_moves` | `employee`, `date`, `type`, `amount` |
| `attendance` | `employee`, `in`, `out`, `required_days`, `hour_price` |

## 6. Gaps and what would close them

1. **No real data in the money files.** An actual Titan data folder (`customers.w.phy`, `salesfull.phy`, `pruchworld.phy` with content, plus the daily-cash and journal files) would give the true record layouts. Only `MRDINFO.phy` has records, and only about 18 non-zero blocks.
2. **Form geometry** (popup or large window, control types, tab order) needs a VB6 form decoder on the form data blocks, or screenshots of the running program.
3. **Printed layouts** (exact columns of each report and whether a total sits in a footer) need either a run of the program or screenshots. The program has no report-definition files in the repo.
4. **Sign convention of balances** (negative = customer owes) is guessed from sample values; confirm by running a sale on credit.
5. **Form-to-caption assignment** for the captions outside `0x1F6000-0x22FFFF` is by meaning and nearby form names; a few could belong to a neighbouring form.
6. `Phye.exe` was not executed and nothing was decompiled; the string and file reading is static. `emerg.w.exe` (an emergency/recovery tool, 245,760 bytes) was not analysed.
