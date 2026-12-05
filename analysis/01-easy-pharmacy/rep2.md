# Easy Pharmacy ("الصدارة 1") — Part 2: Accounts, Cash, Balances, Profit, and the rest of the report suite

Chunk: **reports on accounts, cash, customers/suppliers balances, profit and everything else that is not item/sales movement.**
Program folder in repo: `Easy Pharmacy/`. Companion chunks: `01-easy-pharmacy/schema.md` (DB), `main.md` (menus/screens), `master.md` (summary/DB comparison), `rep1.md` (item & sales reports).

Evidence used (all read-only copies, nothing modified):

| Source | What it gave |
|---|---|
| `Easy Pharmacy/Help.pdf` (10 MB, Arabic, 340+ pages) | Every menu item, report screen, filter field and result column, in the vendor's own words. Chapter 10 = reports, chapters 6–7 = accounts & internal cash screens. |
| `Easy Pharmacy/EasyPharmacy.exe` (18.5 MB, PE32, VB6 — imports `MSVBVM60.DLL`) | The app's own UI strings (2,743 Arabic strings: captions, grid headers, message boxes) and SQL fragments. |
| `Easy Pharmacy/backup.Bak` (55 MB, SQL Server backup) | Object definitions stored in `sys.sql_modules`: 220 procedures, 66 views, 9 temp-table scripts — including every report procedure and view. Extracted by string-scanning the backup (the DB is not restorable here). |

Legend used below: **[V]** = verified — read directly in SQL text, the manual, or the exe strings. **[I]** = inferred — consistent with the evidence but not proven (usually an exact SQL data type, or a screen's visual shape).

---

## 1. How reporting is built in this program (matters for every report below)

- Client: **VB6 desktop** app, 1024×768 minimum, right-to-left Arabic UI. Backend: **SQL Server**, DB restored from `Data/Pharmatrackerp_Backup.bak`; a `Server.7z` ships the SQL Server instance. **[V]**
- There is **no report designer and no report file**. Every report is a VB form: a filter panel + a `DataGrid`/`MSHFlexGrid` + a print/preview form (`ReportPreview`, `ReportPreviewSales`, `ReportPreviewIncoming`, `ReportPreviewRec`, `ReportPreviewSmallRC`, `ReportPreviewSmallSales`) + optional CSV export (`... .csv` strings, e.g. `تقرير حسابات العملاء و الموردين إجمالى.csv`). **[V]**
- Data for the heavy reports is staged in **per-workstation temp tables** in the customer DB, named `tblState…<MACHINE>`, e.g. `tblStateCSListInfoReportEHAB`, `tblStateCSABalanceListEHAB`, `tblStateSalesAllEHAB`, `tblStateLastInfoCSAEHAB`. Suffixes are the machine name of the client (`EHAB`, `MASTERPC`, `MANAERPC`, `DESKTOPPDL7VUK`, `AITSERVER`, `ASD`, `PC1`, `SERVER`). The report pipeline is: `usp_tblState…InsertData` → `usp_…ReportFile` (joins the staging tables) → grid/print. **[V]**
- Report **permissions** are one checkbox per report in `User_Accounts` (screen: حسابات المستخدمين ← سماحيات التقارير). Every report section in the manual ends with "سماحية تقرير …". **[V]**
- Money is stored as **float/real** and every aggregate is `ROUND(…,2)` (some `,3` for quantities). No `money`/`decimal` type appears anywhere in the SQL. **[V]**
- Date columns are `TrDate`/`TrTime` pairs plus `FirstDate/FirstTime/LastDate/LastTime` audit pairs. **No rowversion / no audit trigger** was found. **[V]**

---

## 2. The accounting data model behind these reports

### 2.1 Tables (columns verified from SQL; types marked)

**`ClientsSupplier`** — one row per customer *and* supplier (single table). **[V]**

| Column | Meaning | Type |
|---|---|---|
| `ID` | PK, used everywhere as `CS_ID` | int **[I]** |
| `Name` | Arabic name (also `Name0`/`NameE` variants used in some queries) | nvarchar(80) **[I]** |
| `ClientSupplier` | 1 = عميل, 2 = مورد, 3 = عميل/مورد (both). Verified by filters `ClientSupplier = 2` for suppliers and `IN (1,3)` for customers | tinyint **[V values / I type]** |
| `Type_ID` | FK → `lkDiscountType` (the "نوع" dropdown: شركات، تعاقدات…) | int **[V]** |
| `trustLimit` | حد الائتمان (credit limit) | float **[V in SQL: compared numerically, shown in report]** |
| `Tel`, `Mobile`, `Fax` | contacts, printed in the CS report | nvarchar(50) **[I]** |
| `Enabled` | 0/1 active flag; every report has "إظهار العامل فقط" | bit/tinyint **[V]** |

**`ClientsSupplierAccounts`** — the **single ledger for customers and suppliers**. Every invoice, return, payment, receipt and discount lands here as one signed row. **[V]**

| Column | Meaning | Type |
|---|---|---|
| `ID` | movement number (رقم الحركة), auto | bigint/int **[V]** |
| `TrDate` | movement date (the only date used by all reports) | smalldatetime **[V — `@DateFrom smalldatetime` is compared to it]** |
| `CS_ID` | FK → `ClientsSupplier.ID` | int **[V]** |
| `Amount` | movement value; **always positive**, direction is in `InOut` | float **[V]** |
| `InOut` | direction code; balance math is `Amount * (InOut - 2)` → 1 = −1 (مدين/عليه), 3 = +1 (دائن/له), 2 = 0 | tinyint **[V]** |
| `Invoice_Type` | voucher type, FK → `lkCSTransTypes` (see 2.3) | smallint **[V]** |
| `Master_ID` | invoice number this movement belongs to (0 = none) | bigint **[V]** |
| `CashBox` | 1 = this movement moved cash, 0 = on-account only | bit **[V]** |
| `Box_ID` | FK → `lkCashBox` when `CashBox = 1` | int **[V]** |
| `Store_ID` | pharmacy/warehouse (multi-branch) | int **[V]** |
| `Employee_ID` | the employee (اسم الموظف) | int **[V]** |
| `AgentName` | مندوب المورد / مندوب العميل (free text) | nvarchar(50) **[V]** |
| `User_ID` | who entered it (مدخل البيانات) | int **[V]** |
| `Notes` | ملاحظات | nvarchar **[V]** |

**The balance formula** — used identically by the balance list, the supplier-balance proc and the "account before" proc: **[V]**

```sql
CSBalance = ROUND(SUM(Amount * (InOut - 2)), 3)   -- >0 = دائن (له), <0 = مدين (عليه)
```

with the opening-balance variant `sp_GetCSAccountBefore(@CS_ID, @TrDate, @TrID, @CS_ACCOUNT real OUTPUT)` adding `TrDate <= @TrDate AND ID < @TrID` so the statement can be cut at a movement, not just a date. **[V]**

**`lkCSTransTypes`** — voucher-type lookup joined to `Invoice_Type` (`ClientsSupplierAccounts.Invoice_Type = lkCSTransTypes.ID`), `Name` is what the "نوع السند" dropdown shows. **[V]**

**Cash side**

| Table | Columns seen in SQL | Use |
|---|---|---|
| `lkCashBox` | `id`, `Name` | the treasuries/cash boxes (الخزائن) **[V]** |
| `CashBoxInOut` | `TrDate`, `Amount`, `InOut` (1 = صادر, else وارد — `CASE WHEN InOut = 1 THEN N'صادر' ELSE N'وارد'`), `Box_ID`, `Store_ID`, plus a type FK to `lkBoxInOutItems` and description/employee **[V]** | حركة الخزينة (صادر/وارد) |
| `CashBoxTransfer` | `TrDate`, `Amount`, `Box_IDFrom`, `Box_IDTo`, `Type_ID` → `lkBoxTransferType`, `Store_IDFrom`, `Store_IDTo` | الحركة بين الصناديق **[V]** |
| `CashBoxValues` | physical count rows, FKs `lkCashBox` + `Employees` | جرد الخزينة الفعلى **[V — FK names found in the backup]** |
| `Expenses` | `TrDate`, `ExpenseValue`, `CashBox`, `Box_Id`, `Store_Id`, item FK → `lkExpensesItems`, employee, description | حركة المصروفات **[V]** |
| `EmployeeSalaries` | `TrDate`, `ExpenseValue`, `Employee_ID`, `Item_Id` → `lkSalaryItems`, `CashBox`, `Box_ID`, `Store_Id`, `Who_ID` (الصراف), `User_ID`, `Description`, `TrTime` | حركة المرتبات **[V]** |

**`vwBoxValueComp`** (`Box_Id`, `Box_Value`) — the computed value of one treasury, read by `sp_CashBoxGetTotalByBox_Id` with `ROUND(SUM(Box_Value),2)`. **[V]**

### 2.2 The cash-box balance formula (the heart of every cash report)

`usp_GetCofferBalanceByDay…` sums **seven** components for one box and one date: **[V]**

```sql
-1 * SUM(Expenses.ExpenseValue)                      -- مصروفات
-1 * SUM(EmployeeSalaries.ExpenseValue)              -- مرتبات
  + SUM(CSA.Amount * (CSA.InOut - 2))  where Invoice_Type NOT IN (10,11)   -- حسابات العملاء والموردين
  + SUM(CSA.Amount)                    where Invoice_Type = 10             -- خصم مكتسب من مورد
  - SUM(CSA.Amount)                    where Invoice_Type = 11             -- خصم مستحق لعميل
  - SUM(CashBoxTransfer.Amount)  where Box_IDFrom = @Box               -- تحويل خارج
  + SUM(CashBoxTransfer.Amount)  where Box_IDTo   = @Box               -- تحويل داخل
  + SUM(CashBoxInOut.Amount * (CashBoxInOut.InOut - 2)) where Box_ID = @Box  -- صادر/وارد
```

All of it filtered by `TrDate`, `Box_Id`, `Store_Id`; the "daily treasury" report just groups this by treasury and by date.

### 2.3 Voucher types (`Invoice_Type`) — verified mapping

| Code | Meaning (Arabic, as the app names it) | Verified by |
|---|---|---|
| 1 | فاتورة بيع (sales invoice value) | `vwGetCSAnalysisSalesEHAB` = `Invoice_Type = 1` |
| 2 | فاتورة مرتجع من عملاء | `vwGetCSAnalysisReturnCustEHAB` = 2 |
| 3 | فاتورة الوارد / شراء | `vwGetCSAnalysisIncomingEHAB` = 3 |
| 4 | فاتورة مرتجع إلى مورد | `vwGetCSAnalysisReturnSuppEHAB` = 4 |
| 5, 8, 12 | مقبوضات (تحصيل / متحصل نقدي / محصل من خدمة) | `vwGetCSAnalysisMoneyIncomingEHAB` `IN (5,8,12)` |
| 6, 7, 13 | مدفوعات (مسدد لفاتورة / مسدد لمرتجع / سداد نقدى) | `vwGetCSAnalysisMoneyPaidEHAB` `IN (6,7,13)` |
| 10 | خصم مكتسب من مورد | `vwTotalDiscountFromSuppEHAB` = 10 |
| 11 | خصم مستحق لعميل | `vwGetCSAnalysisMoneyDiscForCSEHAB` = 11 |
| 1 and 14 | حجم التعامل (sales + service collections) | `vwTotalTransactionsEHAB` `IN (1,14)` |
| 9 | قيمة خدمة (service charge, no item) | manual, "قيمة خدمة" — **[I]** on the code |

The manual (ch. 6) explains each voucher in business terms, including the two that **must not** touch the treasury: "خصم مستحق لعميل" and "خصم مكتسب من مورد" are settlement/rounding entries ("يجب أن لا تخرج من الخزينة"). **[V]** This is exactly the trap the `CashBox` flag guards: if a user ticks the treasury on a discount voucher, the treasury balance is wrong.

### 2.4 Fixed assets

The exe has a full assets data screen (strings: `بيانات الأصول`, `هل تريد حذف الأصل الحالى من بيانات الأصول ؟`, `لا يجوز حذف البند الحالى لوجود أصول خاصة بهذا البند`, `قيمة الأصول الحاليه`), but **no assets table appears anywhere in the backup's SQL** and the balance-sheet screen still lets the user type the assets figure. **[V for the strings, gap for the table]** — either the feature came after this backup, or assets live in a settings table the extracted SQL never touches. Flagged in §7.

---

## 3. Report screens (this chunk)

Every report below is a **large window** (not a modal popup) made of: a filter block on the right (RTL), a result grid in the middle, and a toolbar with `موافق` (run), `طباعة` (print), sometimes `تصدير` (CSV) and `إظهار الملخص`. Result display is either the on-screen grid, a print-preview window, or both. Where the manual shows a figure without saying "grid", I mark the display **[I]**.

Common shortcut: reports open from `قائمة التقارير` (Reports menu); several also have a key (e.g. `Shift+F4` = الأصناف المنتهية الرصيد).

---

### R1 — تقرير يومية الفواتير (daily invoices report)

- **Type:** large window, filter + grid; print. **[V manual]**
- **Filters:** `الصيدلية/المخزن` (Store_ID), `التاريخ` from/to (TrDate), invoice type (كل الأنواع / بيع / شراء / مرتجع عملاء / مرتجع موردين / هالك وتالف — matches the exe strings `تقرير يومية الفواتير (كل الأنواع)`, `… فواتير البيع`, `… فواتير الشراء`, `… مرتجع العمـلاء`, `… مرتجع الموردين`, `… الهالك و التالف`, `تقرير يومية الصيدلية`). **[V]**
- **Columns:** date, invoice count per type, invoice totals per type. **[I — the manual describes it as "ملخص لحركة الفواتير خلال اليوم وإجمالى هذه الفواتير"; the exact grid columns are not printed]**
- **Totals:** a per-day total plus a grand total at the bottom. **[I]**
- **Display:** grid + print.

### R2 — حركة اليومية المالية / تقرير حركة المتاجرة (financial daily movement = trade movement)

- **Type:** large window, filter + grid. **[V]**
- **Filters:** store, date range. **[V]**
- **Data source (verified):** `usp_InvDa<MACHINE>` / `usp_InvDaPub<MACHINE>`:

```sql
SELECT TrDate,
       ROUND(SUM(TotalIncoming),2)   AS TotalIncoming,
       ROUND(SUM(TotalSales),2)      AS TotalSales,
       ROUND(SUM(TotalReturnCust),2) AS TotalReturnCust,
       ROUND(SUM(TotalReturnSupp),2) AS TotalReturnSupp
FROM ( StoreIncomingMaster               → TotalInvoice as TotalIncoming
 UNION StoresOutToCustomer               → TotalInvoice as TotalSales
 UNION StoreIncomingMasterReturnCustomer → TotalInvoice as TotalReturnCust
 UNION StoresReturnToSuppliersMaster     → TotalInvoice as TotalReturnSupp ) vwMoneyTrans
GROUP BY TrDate ORDER BY TrDate
```

- **Columns (one row per day):** التاريخ `TrDate`; وارد/مشتريات `TotalIncoming`; مبيعات `TotalSales`; مرتجع عملاء `TotalReturnCust`; مرتجع موردين `TotalReturnSupp`.
- **`usp_InvDaPub…`** is the same report with a fifth column family built from **سعر الجمهور** (public price) — used by the "حسب سعر الجمهور" checkbox. **[V]**
- **Totals:** none inside SQL (no `WITH ROLLUP`); the grid's last row is a client-side sum. **[I]**
- **Display:** grid + print + chart (`MSChrt20.ocx` is shipped, and the exe has `تصغير الرسم` / `تكبير الرسم` strings). **[V for the chart control, I for which reports use it]**

### R3 — تقرير إجمالى الفواتير اليومية للصيدلية (invoice totals per day)

- **Type:** large window + chart. **[V exe strings: `تقرير إجمالى الفواتير اليومية للصيدلية`, `حسب سعر الجمهور`, `إجمالى فواتير الشراء يوميا`, `إجمالى فواتير البيع يوميا`, `إجمالى فواتير م العملاء يوميا`, `إجمالى فواتير م الموردين يوميا`]**
- **Filters:** `الصيدلية/المخزن`, `التاريخ` (` في الفترة من` / ` إلي`), checkbox `حسب سعر الجمهور`. **[V]**
- **Columns:** one row per day × 4 series (شراء / بيع / مرتجع عملاء / مرتجع موردين). **[V labels]**
- **Totals:** the manual says "ثم الإجمالى لكل نوع من الفواتير" — a totals band under the daily rows. **[V manual]**
- **Display:** grid + bar chart + print.

### R4 — تقارير الأرباح (profit reports) — **three screens in one window**

The window has a `نوعية الأرباح` radio block that swaps between three panels; all three share `الصيدلية` (store) and `التاريخ` (from/to, default = today) and the checkbox `تجاهل الفواتير عديمة الربح و الخسارة`. **[V manual]**

**R4.1 أرباح الفواتير (profit per invoice)**
- Filters: `نوع الفاتورة`, `رقم الفاتورة` (range on `Master_ID`), `نوع العميل` (`ClientsSupplier.Type_ID`), `العميل` (`CS_ID`), `الموظف` (`Employee_ID`), `مدخل البيانات` (`User_ID`). **[V manual]**
- Columns (manual, in order): رقم الفاتورة (`Master_ID`), تاريخ الفاتورة (`TrDate`), اسم العميل (`ClientsSupplier.Name`), نوع الفاتورة (`Invoice_Type`), قيمة الفاتورة (`TotalInvoice`), قيمة الجمهور (public-price total), عدد الأصناف, ربحية الفاتورة نقديا, نسبة ربحية الفاتورة, **إجمالى الربح نقديا**. **[V manual]**
- Totals: last column `إجمالى الربح نقديا` repeated per row and summed at the end of the grid. **[V manual]**

**R4.2 أرباح الأصناف (profit per item)**
- Filters: `الشركة المنتجه`, `العميل`, `نوع الصنف`, `مكان الصنف`, `الموظف`, `الطبيب`, `مدخل البيانات`, `اسم الصنف`, `اسم الصنف (عربى/أجنبى)`. **[V manual]**
- Columns: رقم الصنف, كود الصنف, اسم الصنف, الشركة المنتجة, إجمالى الحركة (signed: negative = the item lost money), إجمالى الربح. **[V manual]**
- Totals: bottom sum of the last two columns. **[I]**

**R4.3 صافى الربح (net profit) — one screen, figures only, not editable**
- Result rows, exactly as the exe prints them: **[V exe strings]**

| Losses side (خسائر) | Profit side (أرباح) |
|---|---|
| المصروفات (`Expenses.ExpenseValue`) | أرباح البيع |
| المرتبات (`EmployeeSalaries.ExpenseValue`) | أرباح الخدمات |
| خصومات العملاء (`Invoice_Type = 11` total) | خصم الشراء الاضافى |
| **إجمالى الخسائر** | خصومات الموردين (`Invoice_Type = 10` total) |
| | خدمة التوصيل (`StoresOutToCustomer.IsDelivery`) |
| | **إجمالى الأرباح** |
| | **صافى الأرباح = إجمالى الأرباح − إجمالى الخسائر** |

- The manual lists the same concept with slightly older labels (اجمالى الهالك, خصم مستحق للعملاء, اجمالى مرتجع العملاء, اجمالى الخدمات) — the **exe labels are the ones on screen today**. **[V both, exe wins]**
- Display: read-only form + `طباعة`. The manual states plainly: "لا يتاح لك التعديل فى القيم … ويمكنك فقط الطباعة". **[V]**
- Permission: `سماحية تقرير الرباح` (one checkbox also hides the "ربحية" button inside invoices). **[V]**

### R5 — تقرير الميزانية / تقرير الموقف المالى للصيدلية (balance sheet)

- **Type:** small window (store + 3 buttons: `موافق`, `إلغاء`, `طباعة`), result rendered as a labelled value list, not a grid. **[V manual + exe strings `تقرير الميزانية`, `تقرير الموقف المالى للصيدلية`, ` لصالح الصيدلية : `]**
- **Filters:** `الصيدلية / المخزن` (`Store_ID`). **[V]**
- **Rows, in screen order:** **[V exe strings]**

| Screen label | Formula |
|---|---|
| حساب مدينون (debtors) | Σ negative CS balances = `SUM(Amount*(InOut-2))` where < 0 |
| جرد الأصناف (stock value) | Σ qty × **average purchase price** from the item card (`Items.PriceInAvg`) at report time |
| الأصول الثابته (fixed assets) | manual entry, editable in the screen |
| إجمالى الأصول | مدينون + جرد الأصناف + الأصول |
| حساب دائنون (creditors) | Σ positive CS balances |
| الخزينة (cash) | Σ cash-box balances (`vwBoxValueComp`) — editable in the screen |
| **الموقف الحالي** | (دائنون + جرد + خزينة + أصول) − مدينون |

- **Totals row:** the last row `الموقف الحالي` **is** the total; the manual gives the formula in words: `الموقف الحالي = (حساب دائن + جرد المخزن + الخزينة + الأصول) − حساب مدين`. **[V]**
- Display: form + print. Two fields (`الخزينة`, `الأصول`) are **editable by the user** even though they are computed — a deliberate manual override. **[V]**

### R6 — تقرير يومية الخزينة (treasury daily) — the biggest report in the program

- **Type:** large window with **four stacked zones**: (1) `بنود الخزينة` check-list, (2) `بيانات أساسية`, (3) `خيارات تفصيلى` (5 sub-screens), (4) `ملخص يومية الخزينة` + `إظهار الملخص` button. **[V manual]**
- **Zone 1 — بنود الخزينة** (tick which families to include): `حسابات الموردين والعملاء`, `حسابات المصروفات`, `حسابات المرتبات`, `الحركة بين الصناديق`, `حركة الخزينة (الصادر/الوارد)`. Each tick enables its detail filter below. **[V]**
- **Zone 2 — بيانات أساسية:** `المخزن` (`Store_ID`), `الموظف` (`Employee_ID`), `مدخل البيانات` (`User_ID`), `الخزينة` (`Box_ID`, default from program options), `التاريخ` (`TrDate`, default today). **[V]**
- **Zone 3 — خيارات تفصيلى**, one sub-screen per ticked family: **[V]**

| Sub-screen | Filters (label → column) |
|---|---|
| حسابات الموردين والعملاء | `عميل/مورد` (`ClientsSupplier.ClientSupplier`), `النوع` (`Type_ID`), `الاسم` (`CS_ID`), `السند` (`Invoice_Type`), `قيمة الحركة` (Amount range) |
| حسابات المصروفات | `بند الصرف` (`Expenses.Item_Id` → `lkExpensesItems`), `قيمة الحركة` (ExpenseValue range) |
| حسابات المرتبات | `بند المرتبات` (`EmployeeSalaries.Item_Id` → `lkSalaryItems`), `الموظف المستفيد` (`Employee_ID`), `قيمة الحركة` |
| الحركة بين الصناديق | `نوع الحركة` (`CashBoxTransfer.Type_ID`), `الخزينة المحول إليها` (`Box_IDTo`), `قيمة الحركة` |
| حركة الخزينة (صادر/وارد) | `صادر–وارد` (`CashBoxInOut.InOut`), `نوع الحركة` (`lkBoxInOutItems`), `آخر تعديل` (`User_ID`), `التاريخ`, `قيمة الحركة` |

- **Zone 4 — ملخص يومية الخزينة**, exact rows in screen order: **[V exe strings]**

| Group | Rows |
|---|---|
| مدفوعات | مدفوعات الشراء, مدفوعات أجل, صادر خزينة, **إجمالى المدفوعات** |
| مقبوضات | الخدمات, مقبوضات أجله, وارد الخزينة, **إجمالى المقبوضات** |
| | حركة بين الخزائن |
| | **صافى الخزينة** (opening + إجمالى المقبوضات − إجمالى المدفوعات) |
| | الرصيد (closing) |

- **Detail variant:** the same window has a detailed mode (`تقرير يومية الخزينة تفصيلى`) listing one row per movement with `Account_Type` = `حساب العملاء و الموردين` / `حساب المصروفات` / `حساب المرتبات` / `نقل بين الصناديق` / `حركة الخزينة (صادر - وارد)`, a `Target_Name` (e.g. `مصروفات`), and for CS movements the invoice number is composed as `N'رقم الفاتورة: ' + CAST(Master_ID …)`. **[V exe SQL fragments]**
- **Header/footer text:** `بإدخال الموظف :`, `من :`, ` حتى :`, `للخزينة :`, `للصيدلية :`, `للموظف :`. **[V]**
- **Totals:** three levels — per detail screen, `إجمالى المدفوعات` / `إجمالى المقبضات`, then `صافى الخزينة` and `الرصيد`. **[V]**
- Display: grid (summary and detail) + print. Permission `سماحية تقرير يومية الخزينة`. **[V]**

### R7 — تقرير جرد الخزينة (treasury physical count vs system)

- **Type:** small filter window → grid. **[V manual]**
- **Filters:** `الخزينة` (`Box_ID`, default = default box), `التاريخ` from/to. **[V]**
- **Columns:** التاريخ (`CashBoxValues.TrDate`), الخزينة (`lkCashBox.Name`), قيمة الجرد (counted value), قيمة البرنامج (`vwBoxValueComp.Box_Value`), الفرق (program − count), الجمالى. **[V manual]**
- **Totals:** the manual's `الجمالى` column carries a total per row and a grand total at the bottom. **[V]**
- Display: grid + print. Permission `سماحية تقرير جرد الخزينة`. **[V]**

### R8 — تقرير كشف حساب الخزينة (treasury statement)

- **Type:** large window, filter + grid. **[V]**
- **Filters:** `الخزينة` (`Box_ID`), `الفترة` (from/to, default = start of the fiscal month from program options), `نوع القرير`: **إجمالى** or **يوميا**, checkbox `إظهار الخزائن العاملة`. **[V manual]**
- **Columns:** **إجمالى mode** → previous-period value, current-period value, current balance, per treasury (or per box when "كل الخزائن"); **يوميا mode** → one row per day with treasury value and running balance. **[V manual]**
- **Totals:** a total line per treasury and a grand total when all boxes are shown. **[I]**
- Display: grid + print. Permission `سماحية تقرير كشف حساب الخزينة`. **[V]**
- Data: `vwMoneyTrans`-style unions plus `vwBoxValueComp`. **[V]**

### R9 — تقارير حسابات الموردين والعملاء (CS balances) — three sub-reports

This is the heaviest report in the program: it stages seven tables then joins them.

**Staging (verified SQL):**

```sql
-- 1. the CS list
usp_tblStateCSListInfoReport…InsertData:
  INSERT tblStateCSListInfoReport (ID, Name, Type_Name, CSType, trustLimit, Tel, Mobile, Fax)
  SELECT c.id, c.Name, lkDiscountType.Name, lkClientSupplierType.Name,
         c.trustLimit, c.Tel, c.Mobile, c.Fax
  FROM ClientsSupplier c JOIN lkClientSupplierType … JOIN lkDiscountType …

-- 2. the balance
usp_tblStateCSABalanceList…InsertData:
  INSERT tblStateCSABalanceList (ID, CSBalance)
  SELECT CS_ID, ROUND(SUM(Amount*(InOut-2)),3) FROM ClientsSupplierAccounts
  WHERE Store_Id=… GROUP BY CS_ID

-- 3..6. sales / returns, all-time and in-period
  tblStateSalesAll  ← SUM(StoresOutToCustomer.TotalInvoice), COUNT(*)
  tblStateRCAll     ← SUM(StoreIncomingMasterReturnCustomer.TotalInvoice), COUNT(*)
  tblStateSalesIn   ← same, filtered by period
  tblStateRCIn      ← same, filtered by period

-- 7. last activity
  tblStateLastInfo      ← last SalesDate/SalesValue, last RCDate/RCValue
  tblStateLastInfoCSA   ← last TrDatePay/AmountPay/TransNamePay, last TrDateRec/AmountRec/TransNameRec
                          (money paid = Invoice_Type IN (6,7,13), money received = IN (5,8,12))

-- final file
usp_CSStatMainReportFile…:
  SELECT ID AS CS_ID, Name, Type_Name, CSType, trustLimit, Tel, Mobile, Fax,
         CSBalance, ABS(CSBalance) AS CSBalanceAbs, BalanceType,
         CSBalanceAbs + ' ' + BalanceType AS BalanceLast,
         SalesAllSum, SalesAllCount, RCAllSum, RCAllCount,
         SalesINSum, SalesINCount, RCInSum, RCInCount,
         SalesDate, SalesValue, RCDate, RCValue,
         TrDatePay, AmountPay, TransNamePay, TrDateRec, AmountRec, TransNameRec
  … ORDER BY Name
```

- **Filters** (identical across the three sub-reports, per the manual): `مورد/عميل` (`ClientSupplier`), `النوع` (`Type_ID`), `المورد/العميل` (`CS_ID`), `المحافظة` / `المدينة` (address lookups), `نوع السند` (`Invoice_Type`), `المخزن` (`Store_ID`), `الموظف` (`Employee_ID`), `مدخل البيانات` (`User_ID`), `قيمة الحساب` (range), `دائن/مدين` (sign filter), `عناصر الترتيب`, `إظهار العامل فقط` (`Enabled`), `إخفاء رصيد = 0`, `تخطى حد الائتمان` (`ABS(balance) > trustLimit`), `التاريخ`, `تجاهل الرصيد صفر خلال الفترة`. **[V manual]**
- **R9.1 إجمالى** — one row per CS. Columns: اسم المورد/العميل, النوع, مورد/عميل, الحساب السابق, حساب الفترة, الحساب الحالى, **اجمالى الحساب السابق**, **اجمالى حساب الفترة**, **اجمالى الحساب الحالى**. **[V manual]**
- **R9.2 تفصيلى** — one page per CS: header (رقم العميل/المورد, الاسم, مورد/عميل, النوع, حساب أول الفترة) then movements (رقم الحركة, التاريخ, القيمة, نوع الحركة, رقم الفاتورة, الموظف, المندوب, مدخل البيانات, ملاحظات), **اجمالى الحسابات at the end of the report**. **[V manual]**
- **R9.3 تفصيلى بدون فواصل** — same movements without page breaks per CS, totals at the end. **[V manual]**
- Display: grid for إجمالى; print preview for the two تفصيلى modes (they are page-per-customer reports). CSV export strings exist: `تقرير حسابات العملاء و الموردين إجمالى.csv`, `… تفصيلى.csv`. **[V]**

### R10 — تقارير حسابات الموردين والعملاء (تحليلى) — analytical CS statement

- **Type:** large window + grid. Same filter block as R9. **[V manual]**
- **Two modes:** `بيان أرصدة تحليلى – إجمالى` and `تحليل الحسابات تفصيلى` (the latter sorted either بالتاريخ ثم الاسم or بالاسم ثم التاريخ). **[V manual]**
- **Columns (إجمالى mode, manual order):** اسم المورد/العميل, نوع العميل/المورد, الحساب السابق, فواتير البيع, فواتير الشراء, نقدية مسددة, ج. الخصم (either from a supplier or to a customer), مرتجعات (from a customer or to a supplier), نقدية محصلة, حساب الفترة, **اجمالى الحساب**, **الإجمالى العام**. **[V manual]**
- **Data (verified views):** `vwGetCSAnalysisIncoming` (3), `…Sales` (1), `…ReturnCust` (2), `…ReturnSupp` (4), `…MoneyPaid` (6,7,13), `…MoneyIncoming` (5,8,12), `…MoneyDiscForCS` (11, returned as both `TotalsABS` and `-1*Totals`), `…MoneyDiscFromCS` (10), plus `vwGetCSAnalysisDetailsBetween` (opening) — all grouped by `ClientsSupplier.ID` and filtered `Store_ID`. **[V]**
- **Totals:** `اجمالى الحساب` per row and `الإجمالى العام` at the bottom of the grid. **[V manual]**
- Display: grid + print + CSV. Permission `سماحية تقرير حسابات الموردين والعملاء (تحليلى)`. **[V]**

### R11 — تقرير حركة الموردين والعملاء (CS activity volume)

- **Type:** large window + grid. **[V]**
- **Filters:** `مورد/عميل`, `النوع`, `المحافظة`, `المدينة`, `نوع الحركة` (بيع/شراء/مرتجع…), `دائن/مدين`, `المخزن`, `مدخل البيانات`, `الموظف`, `التاريخ`, `قيمة التعامل` (range), `إظهار العامل فقط`, `عناصر الترتيب` (3 options: تصاعدى / تنازلى / أبجدى). **[V manual]**
- **Columns:** اسم المورد/العميل, حجم التعامل, نوع المورد/العميل, الحساب الحالى, **اجمالى حجم التعامل**, **اجمالى الحساب الحالى**. **[V manual]**
- **Volume measure (verified):** `vwTotalTransactions…` = `ROUND(SUM(ClientsSupplierAccounts.Amount),2)` where `Invoice_Type IN (1,14)` — i.e. sales invoices + service collections. **[V]**
- **Totals:** last two columns are totals, and the grid ends with a grand total row. **[V manual]**
- Display: grid + print + CSV (`تقرير حركة المبيعات…csv` family). Permission `سماحية تقرير حركة الموردين والعملاء`. **[V]**

### R12 — كشف حساب المورد / العميل (statement of account)

- **Type:** filter window → **print-preview** report (one customer per run). **[V]**
- **Filters:** `المورد/العميل` (`CS_ID`), `الفترة` (default = start of the customer's fiscal month to today), `نوع التقرير`: **إجمالى الفواتير** or **تفصيلى (إظهار الأصناف)**. **[V manual]**
- **Columns (إجمالى):** تاريخ الحركة, عليه, له, رقم الحركة, البيان, الحساب الجارى/الحساب الحالى; **اجمالى الحساب الحالى at the end of the report**. **[V manual]**
- **Columns (تفصيلى):** same plus the item lines of each invoice. **[V manual]**
- **Opening balance:** `sp_GetCSAccountBefore` (date + movement-id cut). **[V]**
- **Statement line labels** (exe strings — these are the "البيان" texts the report prints): `رصيد إفتتاحى`, `قيمة فاتورة بيع`, `قيمة فاتورة الوارد`, `قيمة فاتورة مرتجع من عملاء`, `قيمة فاتورة مرتجع إلي مورد`, `قيمة المحصل من فاتورة البيع`, `قيمة المسدد لفاتورة الوارد`, `قيمة المسدد لمرتجع العملاء`, `تحصيل فاتورة مرتجع إلي مورد`, `خصم مستحق لعميل`, `خصم مكتسب من مورد`, `متحصل نقدي`, `قيمة خدمة`, `مسدد نقدي`. **[V]**
- Display: print preview (`ReportPreview…`), with `له / عليه` and `من صيدلية` markers. Permission `سماحية تقرير كشف حساب الموردين والعملاء`. **[V]**

### R13 — تقارير المصروفات (expenses)

- **Type:** large window + grid. **[V]**
- **Filters:** `بند المصروفات` (`Expenses.Item_Id` → `lkExpensesItems`), `التاريخ` (default = fiscal month start → today), `المخزن` (`Store_Id`), `الموظف` (`Employee_ID`), `قيمة التعامل` (range), `نوع التقرير`: **إجمالى** or **تفصيلى**. **[V manual]**
- **Columns:** إجمالى → بند الصرف, قيمة الصرف; تفصيلى → تاريخ الصرف, بند الصرف, قيمة الصرف, موظف الصرف. **[V manual]**
- **Totals:** bottom total of قيمة الصرف. **[I]**
- Display: grid + print (`تقرير المصروفات تفصيلى` / `تقرير المصروفات الاجمالى`). Permission `سماحية تقرير المصروفات`. **[V]**

### R14 — تقارير المرتبات (salaries)

- **Type:** large window + grid. **[V]**
- **Filters:** `بند المرتبات` (`EmployeeSalaries.Item_Id` → `lkSalaryItems`), `المخزن`, `موظف الصرف` (`Who_ID`), `الخزينة` (`Box_ID`), `اسم الموظف` (`Employee_ID`), `مدخل البيانات` (`User_ID`), `قيمة الحركة`, `التاريخ`, plus two radio pairs: **إجمالى مرتبات الموظفين / تفصيلى**, and **إظهار حركات الخزينة فقط / خارج الخزينة فقط / كل الحركات** (i.e. filter on `CashBox`). **[V manual]**
- **Columns:** إجمالى → اسم الموظف, إجمالى المرتب, الإجمالى; تفصيلى → اسم الموظف, تاريخ الصرف, بند المرتب, قيمة الحركة, الموظف الذى قام بالصرف, المخزن, الخزينة, تفاصيل الحركة. **[V manual]**
- **Totals:** bottom line per report (إجمالى). **[V manual]**
- Display: grid + print (`تقرير المرتبات تفصيلى`, `تقرير إجمالى المرتبات حسب الموظفين`, `تقرير المرتبات حسب الموظف`, `تقرير إجمالى المرتبات حسب بنود المرتبات`, `تقرير المرتبات حسب بنود المرتبات`). Permission `سماحية تقرير المرتبات`. **[V]**

### R15 — تقارير التعاقدات (contract invoices)

- **Type:** large window + grid. **[V]**
- **Filters:** `الصيدلية`, `نوع العميل` (`Type_ID`), `العميل` (`CS_ID`), `الموظف`, `مدخل البيانات`, `الطبيب` (`RefDoctors`), `التاريخ` (default = month start), `نوع التقرير`: **حسب المستلم** or **حسب الفاتورة**. **[V manual]**
- **Columns (حسب المستلم):** المسلسل, المستلم, إجمالى سعر الأصناف قبل الخصم, إجمالى سعر الأصناف بعد الخصم, إجمالى قيمة المدفوع, إجمالى قيمة المتبقى, إجمالى قيمة الأصناف المستوردة, إجمالى قيمة الأصناف المحلية, إجمالى قيمة الأصناف. **[V manual]**
- **Columns (حسب الفاتورة):** same + التاريخ. **[V manual]**
- **Totals:** a grand total per column at the end. **[I]**
- Display: grid + print. Permission `سماحية تقرير التعاقدات`. **[V]**

### R16 — مقارنة حركة الشراء (purchase comparison by supplier)

- **Type:** large window + grid. **[V]**
- **Filters:** `مورد/عميل`, `النوع`, `دائن/مدين`, `المخزن`, `التاريخ`, `قيمة التعامل` (range), `النسبة` (discount % range), `عناصر الترتيب` (4: تصاعدى / تنازلى / أبجدى / حسب النسبة), `إظهار العامل فقط`. **[V manual]**
- **Columns:** اسم المورد/العميل, قيمة الجمهور, قيمة الفواتير, جملة الخصم, الحساب الحالى, **اجمالى قيمة الجمهور**, **اجمالى قيمة الفواتير**, **اجمالى الحساب الحالى**. **[V manual]**
- **Data (verified):** `vwSuppIncomingTotals` = `vwIncomingTotalsInvoice` (`SUM(StoreIncomingMaster.TotalInvoice)` per `Supplier_ID`) + `vwIncomingTotalsPublic` (`SUM((Qty+Bonus) * UnitPrice * UnitFactor / DefaultFactor)` = قيمة الجمهور) + `vwTotalDiscountFromSupp` (`SUM(Amount)` where `Invoice_Type = 10` = جملة الخصم). **[V]**
- **Totals:** last three columns are totals; grand total at the bottom. **[V manual]**
- Display: grid + print. Permission `سماحية تقرير مقارنة حركة الشراء`. **[V]**

---

### Reports in the same menu that belong to the item/sales chunk (rep1)

Listed here only so the catalogue is complete; **detail is in `rep1.md`**: تقرير الأصناف التى قلت عن حد الطلب، تقرير تاريخ حركة الأصناف، تحليل حركة الصنف، تقرير جرد الأصناف (+ باستخدام تاريخ الصلاحية)، تقرير الأصناف المنتهية الرصيد، تقرير الأصناف الراكدة، تقارير الفواتير، تقارير مبيعات الأصناف، تقارير مقارنة معدل البيع والرصدة الحالية، تقارير الوارد، تقارير مرتجعات العملاء، تقارير مرتجع الموردين، تقرير تعديل حركة الأصناف، تقارير الحركة بين المخازن، تقارير الهالك والتالف. **[V — menu text in Help.pdf p.15–16]**

---

## 4. The screens that feed these reports (cross-reference, not my chunk)

Kept short because the entry screens are documented in the screen chunks; the point here is which columns each report's numbers come from.

| Entry screen | Menu | Writes to | Key columns |
|---|---|---|---|
| حسابات الموردين / حسابات العملاء | بيانات الحركة (Ctrl+F6) | `ClientsSupplierAccounts` | `CS_ID`, `Amount`, `InOut`, `Invoice_Type`, `CashBox`, `Box_ID`, `Master_ID`, `Employee_ID`, `AgentName`, `Notes`, `User_ID` |
| سداد الفواتير اليومية | داخل الفواتير | `ClientsSupplierAccounts` (types 5/6/7/8/12/13) | same, `Master_ID` = invoice |
| حركة الخزينة (الصادر/الوارد) | بيانات الحركة | `CashBoxInOut` | `TrDate`, `Amount`, `InOut`, `Box_ID`, `Store_ID` |
| الحركة بين الصناديق | بيانات الحركة | `CashBoxTransfer` | `Box_IDFrom`, `Box_IDTo`, `Amount`, `Type_ID` |
| جرد الخزينة الفعلى | بيانات الحركة | `CashBoxValues` | `Box_Id`, count date, counted value, employee |
| حركة المصروفات | بيانات الحركة | `Expenses` | `TrDate`, `ExpenseValue`, `Item_Id`, `CashBox`, `Box_Id` |
| حركة المرتبات | بيانات الحركة (Ctrl+F1) | `EmployeeSalaries` | `TrDate`, `ExpenseValue`, `Employee_ID`, `Item_Id`, `CashBox`, `Box_ID`, `Who_ID` |
| حركة الخدمات اليومية | بيانات الحركة | `ClientsSupplierAccounts` (type 9 / 14) | `Amount`, `Invoice_Type` |

Voucher behaviour worth copying into the new system: **discount vouchers (10/11) and service values (9) must not touch the treasury**; the app enforces it by a confirmation ("لا يجب إختيار خزينة لهذا السند فى الحسابات … سند حسابات و ليس نقدى") rather than by constraint. **[V exe strings]**

---

## 5. Cross-cutting report mechanics

1. **Staging tables, not views.** Heavy reports write into `tblState…<MACHINE>` inside the production DB, then read them back. Concurrent users on the same machine share the staging tables; on different machines they don't. Nothing cleans them up between runs — the insert procs are expected to be preceded by a delete (`usp_tblStateCSABalanceList…DeleteByCredDeb` exists). **[V]**
2. **Three workstation copies of everything.** Every report proc/view exists three or four times with different suffixes (`EHAB`, `MASTERPC`, `MANAERPC`, `AITSERVER`, `ASD`, `PC1`, `DESKTOPPDL7VUK`, `SERVER`) and slightly different bodies. That is a real maintenance liability: the same report can give different numbers on two machines. **[V — 220 procs, 66 views, most duplicated 3–4×]**
3. **Server-side vs client-side totals.** SQL never produces a rollup row; totals are summed in the VB grid. Any "totals row" below is therefore a **client-side** row, usually the last row of the grid and repeated per page in the printed detail reports. **[V/I]**
4. **CSV export** exists on the CSV-labelled reports (CS balances, CS analysis, item reports, sales-by-doctor/employee, stale items, end-of-balance items). Filenames are the report title + `.csv`. **[V]**
5. **Printing:** VB print forms (`ReportPreview*`), `MSChrt20.ocx` for charts, `CODE128`/`C39` fonts for barcodes. No Crystal Reports. **[V]**
6. **Every report has a permission checkbox** in user accounts; the profit report also gates the "ربحية" button inside invoices. **[V]**

---

## 6. What this tells us for the new system (design notes)

1. **Balances are derived, never stored** — the good news. `SUM(Amount*(InOut-2))` over one ledger table means a delete or a backdated edit can never leave a stale balance. Keep that: one `cs_ledger` table, balance as a view.
2. **But the sign encoding is a trap.** `InOut ∈ {1,2,3}` with `Amount` always positive and `(InOut-2)` as the multiplier is undocumented, easy to get wrong, and it silently breaks if a 4th code is ever added. Replace with `direction smallint (-1/+1)` + `CHECK` constraint, or `debit/credit` columns.
3. **Cash-affecting vs on-account is a manual flag** (`CashBox`), set by the user on every ledger row. It is the single largest source of wrong treasury balances: a discount voucher saved with the treasury ticked corrupts the box. In the new design, derive it from the voucher type (`cash_effect` on the voucher-type table) instead of trusting the operator.
4. **Voucher types are hard-coded numbers** (1,2,3,4,5,6,7,8,9,10,11,12,13,14) referenced literally in ~20 views and procs. Move to a lookup with a semantic enum and a `cash_effect`/`sign` column.
5. **Money as `float`** with `ROUND(...,2)` at every level. Totals of totals will drift. Use `decimal(18,2)` (or minor units) in the new DB; that alone removes a class of disputes with customers over 0.01.
6. **Balance sheet mixes computed and manual values** (cash, fixed assets editable). If the new system keeps that, store the overrides with user + timestamp, otherwise two pharmacies will show two different "الموقف الحالي" with no audit trail.
7. **Reports are per-workstation SQL copies.** In the new system, one parameterised view/proc per report, with the branch (`Store_ID`) and machine as parameters.
8. **No assets table found** in this DB, though the UI has an assets screen — check the newer backup before assuming assets are manual.
9. **Statement of account needs the movement-id cut**, not just a date cut, or two movements on the same day can appear twice or vanish. `sp_GetCSAccountBefore` already does it right (`TrDate <= @TrDate AND ID < @TrID`) — keep that pattern.

---

## 7. Coverage, confidence and gaps

**Covered in depth here (all 16 financial/administrative reports):** daily invoices, financial daily movement (trade movement), invoice totals per day, the three profit reports, balance sheet, treasury daily (summary + detail), treasury count, treasury statement, CS balances (إجمالى / تفصيلى / بدون فواصل), CS analytical statement, CS activity, statement of account, expenses, salaries, contracts, purchase comparison. Plus the data model, the voucher map, the cash formula and the report plumbing.

**Verified vs inferred:** table and column names, formulas, filters and report columns come from the backup's SQL text and the vendor manual — **[V]**. Exact SQL data types, the visual shape of a few screens, and totals rows the manual doesn't describe are **[I]**.

**Gaps / open questions**

1. **Exact column data types** are not recoverable from a string scan of the backup (SQL Server stores column metadata in binary pages). Types above are inferred from usage (`float` for money, `smalldatetime` for `TrDate`, `tinyint` for flags). `schema.md` is the authoritative chunk if it manages to restore the `.bak`.
2. **The fixed-assets table** is referenced by the UI but absent from the extracted SQL — see §2.4.
3. **The Arabic names in `lkCSTransTypes`** could not be read (the backup contains no Arabic text at all, so the DB is essentially empty of data). The code→meaning mapping in §2.3 is verified from the SQL that filters each code, not from the lookup rows.
4. **Which chart each report draws** — `MSChrt20.ocx` is shipped and chart strings exist; only the invoice-totals report clearly uses one.
5. **Report screen geometry** (which are modal popups vs large windows) is inferred from the manual's phrasing ("تظهر الشاشة") and from the exe's form names; no form was executed.
6. The `.bak` is **schema-only** (no Arabic data, no rows of business content), so nothing here reflects real customer data — good for privacy, but it means no sample output could be compared.
