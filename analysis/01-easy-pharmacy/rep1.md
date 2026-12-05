# Easy Pharmacy (برنامج إدارة الصيدلية "الصدارة") — Reports: sales, purchases, stock & expiry

Chunk 1 of the Easy Pharmacy analysis. Owner: worker `rep1`.
Program folder in repo: `Easy Pharmacy/`. Product name on every report footer: **برنامج إدارة الصيدلية "الصدارة"** — vendor Advanced Information Technology (AIT), tel. 0102415679, DB `PharmaStores_Data`.

## Sources and method

| Source | What it gave | How read |
| --- | --- | --- |
| `Easy Pharmacy/Help.pdf` (347 pp.) | Every report screen: field labels, window type, output columns, totals row, screenshots | rendered page images (`pdftotext` loses the screenshots) |
| `Easy Pharmacy/EasyPharmacy.exe` (18.5 MB, VB6 PE32) | Form names (`frmReport*`), menu items (`mnuReport*`), report designer names (`Report*`), MS DataReport library refs | ASCII + UTF-16LE string extraction |
| `Easy Pharmacy/backup.Bak` (55 MB) and `Easy Pharmacy/Data/Pharmatrackerp_Backup.bak` (57 MB) | 323 SQL module bodies (views / procedures / functions) that generate the reports | both encodings decoded; module text mined |
| `Easy Pharmacy/Pharmatrackerp_Backup.bak` (root) | second installation copy | same |

Legend used throughout:

- **[V]** verified — read directly in the screenshot (Help.pdf page cited) or read verbatim in a SQL module body.
- **[I]** inferred — deduced from naming, joins, or neighbouring code; not seen directly. Column **data types** are inferred everywhere (no `syscolumns` dump is readable inside the `.bak`), except where a procedure parameter or a `CAST` states the type.

Nothing was modified. All work on scratch copies under `/tmp`; the two `.bak` files were only decoded, never restored into a server.

## 1. Key findings (read this first)

1. **There is no SQL in the executable.** [V] The exe contains no `SELECT` statement text; all report SQL lives in the database as views and procedures, and the application calls them by name.
2. **Each report run rewrites database objects.** [V] Report objects are named with a per-installation suffix — `EHAB`, `MASTERPC`, `DESKTOPPDL7VUK`, `SERVER`, `AITSERVER`, `MANAERPC` — and the user's filter values are **hard-coded into the object's text** before it runs. Example, verbatim from `vwIncomingTotalsPublicEHAB`:

   ```sql
   Where StoreIncomingMaster.Store_ID = 1 And StoreIncomingMaster.TrDate >= '2026/06/01'
     And StoreIncomingMaster.TrDate <= '2026/06/26'
     And StoreIncomingMaster.Supplier_ID IN (Select ID From ClientsSupplier Where Type_ID = 17 And Enabled = 1)
   ```

   Consequences for a rewrite: the same report cannot run twice concurrently (the second run overwrites the first), the database collects one object per report per installation, the client needs DDL rights, and every filter change costs a recompile.
3. **Report output is an MS DataReport designer, not a hand-drawn grid.** [V] The exe references `MSDataReportLib` / `MSDataReportRuntimeLib` and carries ~40 designer names (`ReportDemand`, `ReportHistory`, `ReportItemAnalysis`, `ReportStocking`, `ReportStockingExDate`, `ReportSales`, `ReportIncoming`, `ReportReturnCustomer`, `ReportReturnSuppliers`, `ReportItemBalanceChange`, `ReportDamagedItems`, `ReportInterChange`, `ReportProfits`, `ReportProfitsInv`, `ReportProfitsItems`, `ReportInvoices`, `ReportDaily`, `ReportDailyTransS`, `ReportSalesStatHours`, `ReportContract`, `ReportIncomingComparison`, …). This matches the print-preview windows in Help.pdf: a toolbar with page navigation and a zoom box (100%), vendor footer, page number at the bottom. Screens that show a plain table on screen are VB6 `MSFlexGrid`s filled from the same views.
4. **Stock is never a stored number.** [V] There is no on-hand column on `Items`. Every stock figure in every report is recomputed by summing movements into a temp table: incoming (`StoreIncomingMaster/Details`), sales (`StoresOutToCustomer(Details)`), customer returns (`StoreIncomingMasterReturnCustomer` / `StoreReturnCustomerDetails`), supplier returns (`StoresReturnToSuppliersMaster/Details`), damaged (`StoresDamagedItems(Details)`), balance adjustments (`StoreItemsBalanceChange`), inter-store transfers (`StoreInterchangeDetails` with `InOut`). Ten per-movement views are unioned by `vwItemsADUnionMasterEHAB` [V].
5. **The core stock view has no body in either backup.** [I] `vwItemsGetCountByStoreDate` (the view behind جرد الأصناف and every expiry report) is referenced by `vwItemsGetCountByStoreDateTotals` and `sp_ItemsFillExpireDate` but its text is missing from both `.bak` files. Its contract is known — `(Item_ID, Store_ID, ExpireDate, Item_Count)` — and `Item_Count` is a summed quantity in default units; the arithmetic itself is inferred.
6. **Invoice headers store denormalised totals that the reports then ignore.** [V] `StoresOutToCustomer` carries `TotalInvoice`, `TotalPayed`, `C_BalanceAfter`; `StoreIncomingMaster` carries `TotalInvoice`, `TotalPayed`, `S_Balance`. Report values are recomputed from the detail lines with `UnitPrice*(100-Discount)*0.01*Qty*UnitFactor/DefaultFactor`, so a report total can disagree with the header total when the two were written at different times. A rewrite should keep one source of truth.
7. **Fractional quantities are a separate column.** [V] `Qty` is whole units in the item's own unit, `FractionQty` holds the remainder of a broken pack, normalised by `UnitFactor / DefaultFactor` (pack size vs. default pack size). Every balance and every report value divides by `DefaultFactor`, so a wrong `DefaultFactor` silently rescales a whole report.
8. **"تحليل حركة الصنف" only shows items that end at zero.** [V] `usp_ItemAnalysisMainTempEHAB` ends with `HAVING (SUM(...) > 0 for any movement) And (SUM(TotalAfter) < 0.001)` — items with movement whose closing balance is zero or negative. That is the report's real meaning; the screen label does not say it.
9. **Every report is behind its own user permission.** [V] Help.pdf closes every report section with سماحيات المستخدمين / "سماحية تقرير X", and the exe carries `frmPermissionReports`, `FPermissionReports`, `ReportCanSeeFinancialItems`. Cost and profit figures are additionally hidden from users without the financial-items right.
10. **A fiscal-quarter view exists but is plain calendar quarters.** [V] `vwSalesReportYQM`: `TrQtr` = 1 for months 1-3, 2 for 4-6, 3 for 7-9, 4 for 10-12. No July-start or custom year.
11. **Sales-by-hour maps hour 0 to 24.** [V] `usp_InvoicesStatSalesHoursEHAB`: `CASE DATEPART(Hour, TrTime) WHEN 0 THEN 24 ELSE DATEPART(Hour, TrTime) END` — midnight sales are reported as hour 24, i.e. end of the business day.
12. **Amounts are `float`/`real`, rounded at display.** [V] Report procedures take `@Qty float`, `@Total_price float`, `@Price float`, and cast placeholders as `CAST('0' AS real)`; money is rounded with `ROUND(...,2)` in the select list, not stored rounded. Expect float drift on long sums — a rewrite should use `decimal`.

## 2. How the report subsystem is put together

```
قائمة التقارير (mnuReports)
   ├─ تقارير الأصناف        (mnuReportsItems)  → frmReportItemsDemand / ItemsHistory / ItemsAnalysis /
   │                                             ItemsStocking / ItemsStockingDate / ItemsFinished /
   │                                             SlackItems / ItemsBalanceChange / ItemsInterChange / …
   ├─ تقارير المبيعات       (mnuReportSales)   → frmReportSales, frmReportSalesStock
   ├─ تقارير الوارد         (mnuReportIncom)   → frmReportIncom
   ├─ تقارير الفواتير       (mnuReportsInvoiceS) → frmReportInvoices, frmReportInvoiceStat
   ├─ تقارير المرتجعات      → frmReportReturnCustomer, frmReportReturnSuppliers
   ├─ تقارير الهالك         → frmReportDamaged
   ├─ تقارير الأرباح        (mnuReportProfits…) → frmReportProfitsInv, frmReportItemsProfitsOnly, frmReportProfitsNet
   ├─ تقارير التعاقدات      → frmReportContracts
   ├─ تقارير الحسابات       → frmReportSuppClientsAccounts, frmReportCSAnalysis, frmReportCSSheet, …
   ├─ تقارير الخزينة        → frmReportDaily, frmReportDailyTransS, frmReportDailySummary, frmReportMoneyTrans, …
   └─ تقارير المصروفات/المرتبات → frmReportExpenses, frmReportSalary
```

Flow for every report in this chunk:

1. **Filter window** (`frmReport*`) — a modal form with the same anatomy: a `بيانات المخزن` frame (store + salesperson), optional `بيانات العملاء / الموردين` frame (governorate / city / customer type / name / item type), an `الأصناف` frame (company, price range, item type, item name, Arabic/English radio), a `التاريخ` frame (from / to), and the pair **موافق** / **إلغاء**. Some add a `ترتيب الأصناف` list box with `>>` / `<<` buttons to pick the sort order.
2. **SQL generation** — the app writes/rewrites the suffixed view or procedure with the filter literals baked in, and for the heavy reports fills `*TempEHAB` staging tables row by row (`usp_ItemAnalysis*TempEHAB`), then selects from the matching `vw*` on top of them.
3. **Output** — either an on-screen grid (small lists) or the DataReport designer in a print-preview window (page navigation, zoom, طباعة). The totals row belongs to the designer's footer band, so its position is fixed at the bottom of the last page, not under the last row of each page.
4. **Permission check** before the window opens, from `frmPermissionReports` / `FPermissionReports`.

## 3. Screens in this chunk

Form names below are the real VB6 form names found in the exe **[V]**; the link form → screen is **[I]** where the name alone does not prove it. Filter fields that share the same widget everywhere are mapped once here and abbreviated in the screen tables:

| Common widget | Maps to | Type |
| --- | --- | --- |
| المخزن / الصيدلية | `lkStores.ID` (display `lkStores.Name`) | int FK |
| موظف البيع | `Employees.ID` (display `Employees.Name`) | int FK |
| المحافظة / المدينة | `lkCity.State_ID` / `lkCity.ID` (via `ClientsSupplier.City_ID`) | int FK |
| نوع العميل / نوع المورد | `ClientsSupplier.Type_ID` (lookup of client/supplier types) | int FK |
| اسم العميل / اسم المورد | `ClientsSupplier.ID` (display `ClientsSupplier.Name`) | int FK |
| الشركة المنتجة | `lkCompany.ID` via `Items.Company_ID` | int FK |
| نوع الصنف | `lkItemsGroups.ID` via `Items.Group_ID` | int FK |
| مكان الصنف | `Items.Place_ID` | int FK |
| إسم الصنف | `Items.ID` (display `Items.Name` or `Items.NameE` per the عربي/إنجليزي radio) | int FK |
| سعر الجمهور من / إلى | `Items.Price` range | float |
| التاريخ من / إلى | `*.TrDate` range | datetime |

### 3.1 تقرير أصناف قلت عن حد الطلب — "items below the demand limit"
Help.pdf pp. 266-267 · form `frmReportItemsDemand` [I] · designer `ReportDemand` [V]

- **Type:** small popup filter window, then a grid result on screen.
- **Fields:** المخزن, موظف البيع, نوع الصنف, إسم الصنف, plus موافق / إلغاء.
- **Result:** on-screen grid, columns:

| Column (as printed) | Source | Type |
| --- | --- | --- |
| رقم الصنف | `Items.Code` [I] | nvarchar |
| إسم الصنف | `Items.Name` | nvarchar |
| حد الطلب | `Items.DemandLimit` | float [I] |
| سعر الجمهور | `Items.Price` | float [I] |
| نسبة الخصم | `Items.DiscountIN` | float [I] |
| الرصيد | `vwItemsGetCountByStoreDateTotals.Item_Count` (summed per item/store) | float [I] |
| الإجمالي | `Item_Count * Price * 0.01*(100-DiscountIN)` [I] | float |

- **Totals row:** one `الإجمالي` row at the bottom of the grid (sum of the الإجمالي column). **Display:** grid; printable.
- **Selection rule [I]:** rows where the summed balance is at or below `Items.DemandLimit`, `Items.Enabled = 1`; `MaxLimit` / `MaxSale` / `Rare` exist on `Items` and belong to related views, not proven for this screen.

### 3.2 تقرير تاريخ حركة الصنف — "item movement history"
Help.pdf pp. 268-270 · form `frmReportItemsHistory` [I] · designer `ReportHistory` [V]

- **Type:** large filter window (22 numbered fields in the help), output is a print preview.
- **Fields:** المخزن, موظف البيع; نوع الحركة (كل الحركات / وارد / مبيعات / مرتجع عملاء / مرتجع موردين / هالك / تعديل أرصدة / تحويل بين المخازن) [I on the option list]; الشركة المنتجة; نوع الصنف; إسم الصنف; عربي / إنجليزي radio; التاريخ من / إلى; أزرار موافق / إلغاء.
- **Result (print preview):** a dated movement statement per item — date, document number, movement name, in, out, running balance [I: running balance is computed by the designer, not by the view]. Same column vocabulary as the analysis report below.
- **Totals row:** per-document-type subtotal bands; grand total at the bottom of the report [I].
- **Display:** print preview (DataReport), zoom/page toolbar.

### 3.3 تحليل حركة الصنف — "item movement analysis"
Help.pdf pp. 272-273 · form `frmReportItemsAnalysis` [I] · designer `ReportItemAnalysis` [V]

- **Type:** large filter window (same filter set as 3.2), output print preview + grid.
- **Result columns (all [V] as labels, arithmetic [V] from the views):**

| Column | Source view/column | Note |
| --- | --- | --- |
| رصيد أول المدة | `vwItemAnalysisBeforeEHAB.TotalBefore` = `ROUND(SUM(Qty),3)` over `ItemAnalysisBeforeTempEHAB` | opening balance |
| وارد | `IncomingValue` = `(Qty+Bonus)*UnitPrice*UnitFactor/DefaultFactor` | value, not quantity |
| مبيعات | `SalesValue` = `SUM(Qty*UnitFactor/DefaultFactor)` | quantity |
| مرتجع عملاء | `RetCustValue` | quantity |
| مرتجع موردين | `RetSuppValue` | quantity |
| هالك وتالف | `DamagedValue` | quantity |
| تعديل أرصدة | `ModifyValue` | quantity |
| صادر (بين المخازن) | `InterChangeOutValue` | quantity |
| (وارد بين المخازن) | `InterChangeInValue` | quantity |
| رصيد آخر المدة | `TotalAfter` | quantity |

- **Mixed units in one row [V]:** the incoming column is a money value while the other movement columns are quantities, because `vwItemAnalysisIncomingEHAB` sums `(Qty+Bonus)*UnitPrice*UnitFactor/DefaultFactor`. Worth fixing in a rewrite; a user comparing "وارد" with "مبيعات" is comparing money to units.
- **Rows:** `usp_ItemAnalysisMainTempEHAB` groups `vwItemsADUnionMasterEHAB` by `Name, Item_ID` and keeps only items with any movement **and** `SUM(TotalAfter) < 0.001` [V].
- **Totals row:** bottom of report, sums of each column [I]. **Display:** print preview + grid.

### 3.4 تقرير جرد الأصناف — "item stock count"
Help.pdf pp. 275-277 · form `frmReportItemsStocking` [I] · designer `ReportStocking` [V]

- **Type:** large filter window; print preview output; includes a barcode-print dialog.
- **Fields:** المخزن, نوع الصنف, الشركة المنتجة, إسم الصنف, "إظهار الأصناف التي لها رصيد فقط" [I], التاريخ (as-of date), ترتيب الأصناف (اسم الصنف / نوع الصنف / الشركة / الكود), عربي / إنجليزي.
- **Result columns:** الرقم, إسم الصنف, نوع الصنف, الشركة المنتجة, الرصيد (quantity in default units), سعر الجمهور, إجمالي القيمة; totals row `الإجمالي` at the bottom (sum of value column) [V from the screenshot].
- **Barcode dialog (p. 280):** "طباعة الأصناف بداية من" — عدد الأصناف (count), الصف (row), العمود (column), buttons طباعة / إلغاء; the same labels exist as `frmPrintLabelsBarcode` / `frmPrintIncomingBarcode` in the exe [V].
- **Display:** print preview (DataReport); also on-screen grid.

### 3.5 تقرير جرد الأصناف باستخدام تاريخ الصلاحية — "stock count by expiry date"
Help.pdf pp. 278-280 · form `frmReportItemsStockingDate` [I] · designer `ReportStockingExDate` [V]

- **Type:** large filter window, same anatomy as 3.4 plus an expiry range and a "بدون تاريخ صلاحية فقط" (items with no expiry date only) checkbox [V].
- **Result columns [V]:** الرقم, إسم الصنف, الشركة المنتجة, **تاريخ الصلاحية**, الكمية, السعر, جملة جمهور, الخصم, جملة بعد الخصم; one row per item **per expiry batch**; totals row `الإجمالي` at the bottom (e.g. 1753.25 / 22.560 in the sample).
- **Data source:** `vwItemsGetCountByStoreDate` grouped by `Item_ID, Store_ID, ExpireDate` [V via `vwItemsGetCountByStoreDateTotals`]; `sp_ItemsFillExpireDate` fills the batch list for one item with `ROUND(Item_Count,3) <> 0` [V].
- **This is the expiry report the user will care about:** it is the only screen that shows stock split by batch expiry. There is no near-expiry warning threshold in the reports layer — expiry is a range filter the user types, not a computed "expires in N days" [V: no such column exists in any view read].

### 3.6 تقرير الأصناف المنتهية الرصيد — "items with zero balance"
Help.pdf p. 282 · form `frmReportItemsFinished` [I] · designer `ReportItemFinished` [V]

- **Type:** small popup; on-screen grid.
- **Fields:** المخزن, التاريخ من/إلى, نوع الصنف, الشركة المنتجة.
- **Result columns:** رقم الصنف, إسم الصنف, نوع الصنف, الشركة المنتجة, آخر حركة (date), الرصيد = 0 [I]; footer line `عدد الأصناف: N` [V].
- **Totals row:** none; a count footer instead. **Display:** grid.

### 3.7 تقرير الأصناف الراكدة — "slow / non-moving items"
Help.pdf pp. 284-285 · form `frmReportSlackItems` [I] · designer `ReportItemNoSales` [V]

- **Type:** large filter window; print preview.
- **Fields:** المخزن, نوع الصنف, الشركة المنتجة, إسم الصنف, **الفترة (من / إلى)** — the window with no sales in it —, عربي / إنجليزي.
- **Result columns:** رقم الصنف, إسم الصنف, نوع الصنف, الشركة المنتجة, الرصيد الحالي, سعر الجمهور, القيمة, آخر حركة [I from labels]; a totals block at the bottom of the report showing عدد الأصناف, إجمالي القيمة قبل الخصم and بعد الخصم [V].
- **Display:** print preview + grid.

### 3.8 تقارير مبيعات الأصناف — "item sales"
Help.pdf pp. 296-298 · form `frmReportSales` [I] · designer `ReportSales` [V]

- **Type:** large filter window with a 3-way `نوع التقرير` radio, output print preview.
- **Fields:** المخزن, موظف البيع, نوع الصنف, الشركة المنتجة, إسم الصنف, سعر الجمهور من/إلى, الكمية من/إلى, الطبيب, التاريخ من/إلى, عربي/إنجليزي radio, ترتيب التقرير (حسب الاسم / حسب النوع / حسب السعر / الكمية تصاعدي / الكمية تنازلي / حسب الإجمالي) [V].
- **نوع التقرير:** تقرير إجمالي مبيعات الأصناف · تقرير إجمالي مبيعات الأصناف حسب العملاء · تقرير إجمالي مبيعات الأصناف حسب الأطباء [V].
- **Result columns [V]:**

| Variant | Columns | Totals row |
| --- | --- | --- |
| إجمالي مبيعات الأصناف | رقم الصنف · إسم الصنف · نوع الصنف · الكمية · الإجمالي | `إجمالي البيع` bottom (1591.18 in the sample) |
| حسب العملاء | العميل · رقم الصنف · إسم الصنف · نوع الصنف · الكمية · الإجمالي | `إجمالي البيع` bottom; sorted customer A→Z then item code |
| حسب الأطباء | الطبيب · رقم الصنف · إسم الصنف · نوع الصنف · الكمية · الإجمالي | `إجمالي البيع` bottom; sorted doctor A→Z then item code |

- **Source [V]:** `vwItemsSalesView` — `TotalSales = UnitPrice*(100-Discount)*0.01*Qty*UnitFactor/DefaultFactor`, quantity normalised the same way; joins `ClientsSupplier` (customer, city, type), `StoresOutToCustomer`, `User_Accounts`, `Items`.
- **Display:** print preview; the same rows can be shown in a grid.

### 3.9 تقرير مقارنة معدل البيع والأرصدة الحالية — "sales rate vs. current stock"
Help.pdf pp. 299-301 · form `frmReportSalesStock` [I] · designer `ReportSalesStock` [V]

- **Type:** large filter window; grid output written into a staging table.
- **Fields:** المخزن, نوع الصنف, الشركة المنتجة, إسم الصنف, التاريخ من/إلى, and the comparison operators on معدل البيع (`<` / `>` / `=`) against الرصيد الحالي [V from the help text].
- **Staging table [V]** — `SalesStockReportEHAB`, one row per item, filled by `usp_SalesStockReportEHABInsert`:

| Column | Type | Meaning |
| --- | --- | --- |
| `ID` | `int` | item id |
| `Code` | `nvarchar(25)` | item code |
| `Item_Name` | `nvarchar(80)` | Arabic name |
| `Type_Name` | `nvarchar(50)` | item group |
| `Comp_Name` | `nvarchar(50)` | company |
| `Qty` | `float` | quantity sold in the period |
| `Total_price` | `float` | value of those sales |
| `price` | `float` | public price |

- **Result columns:** رقم الصنف · إسم الصنف · نوع الصنف · الشركة · معدل البيع · الرصيد الحالي · نسبة التغطية [I on the last column] · totals row at the bottom [V].
- **Display:** grid + print preview.

### 3.10 تقارير الوارد — "purchases / goods received"
Help.pdf pp. 302-304 · form `frmReportIncom` [I] · designer `ReportIncoming` [V]

- **Type:** large filter window; print preview.
- **Fields:** المخزن, المورد, نوع المورد, الشركة المنتجة, نوع الصنف, إسم الصنف, سعر الجمهور من/إلى, الكمية من/إلى, عربي/إنجليزي, ترتيب التقرير, التاريخ من/إلى [V].
- **The three inclusion modes [V]** (documented on p. 303 as هام): إظهار مع الأصناف الباقية · إظهار مع الأصناف الباقية وحركة منفردة · استثناء الأصناف من الحركة. In practice: show items received in the period together with items that did not move, or exclude them, or list them separately.
- **Result columns [V]:** رقم الصنف · إسم الصنف · الشركة المنتجة · نوع الصنف · الكمية · الإجمالي; totals row `إجمالي الوارد` at the bottom (6247.73 in the sample).
- **Value basis [V]:** `vwIncomingTotalsPublicEHAB` values receipts at `(Qty + Bonus) * UnitPrice * UnitFactor / DefaultFactor` — i.e. **bonus (free) units are included in the value at the purchase price**, and `vwIncomingTotalsInvoiceEHAB` gives the same supplier's `TotalInvoice` for comparison. Both are the source of the supplier-purchase comparison report (3.21).
- **Display:** print preview + grid.

### 3.11 تقارير الفواتير — "invoice reports"
Help.pdf pp. 286-291 · form `frmReportInvoices` [I] · designers `ReportInvoices`, `ReportSalesStatHours` [V]

- **Type:** large window with 4 tabs; each tab has its own filters and output.
- **Tab 1 — فواتير البيع:** المخزن, التاريخ من/إلى, نوع الفاتورة, العميل; result: a sales-invoice list (رقم الفاتورة · التاريخ · العميل · الإجمالي · المدفوع · المتبقي) [I on column order]; totals row at the bottom.
- **Tab 2 — فواتير الشراء:** the purchase-invoice equivalent over `StoreIncomingMaster` (`TotalInvoice`, `TotalPayed`, `S_Balance`) [V on the columns].
- **Tab 3 — إحصائية المبيعات بالساعات:** filters = store + date range; result columns **الساعة · عدد الفواتير · إجمالي المبيعات** [V from `usp_InvoicesStatSalesHoursEHAB`: `TrHours, TotalCount, TotalSum`], with midnight counted as hour 24 [V]; totals row at the bottom.
- **Tab 4 — إحصائية الفواتير (سنوي / ربع سنوي / شهري):** grouped by `vwSalesReportYQM` (`TrYear`, `TrQtr`, `TrMonth`) — the only year/quarter/month rollup in the report layer [V]; calendar quarters, not a fiscal year [V].
- **Display:** grid per tab, printable.

### 3.12 تقرير يومية الفواتير — "daily invoice register"
Help.pdf pp. 292-293 · form `frmReportInvoiceStat` [I] · designer `ReportDaily` [V]

- **Type:** large filter window; print preview.
- **Fields:** المخزن, التاريخ من/إلى, نوع الحركة [I].
- **Result [V]:** one block per day with its invoice count and totals; per-day subtotal rows plus a grand total at the end of the report. Backing SQL: `usp_InvDaPubEHAB`, which unions four aggregates per `TrDate` [V]:

  ```sql
  SELECT TrDate, ROUND(SUM(TotalIncoming),2) AS TotalIncoming, ROUND(SUM(TotalSales),2) AS TotalSales,
         ROUND(SUM(TotalReturnCust),2) AS TotalReturnCust, ROUND(SUM(TotalReturnSupp),2) AS TotalReturnSupp
  FROM ( incoming UNION sales UNION return-customer UNION return-supplier ) …
  ```

  Incoming = `(Qty+Bonus)*UnitPrice*UnitFactor/DefaultFactor`; sales = `Qty*UnitPrice*UnitFactor/DefaultFactor` (note: **no discount applied** in this one, unlike `vwItemsSalesView` — the daily register and the item-sales report therefore disagree when a line has a discount [V]).
- **Display:** print preview.

### 3.13 حركة اليومية المالية — "financial daily movement"
Help.pdf pp. 294-295 · form `frmReportDailyTransS` [I] · designer `ReportDailyTransS` [V]

- **Type:** small popup; a 4-quadrant summary on screen (not a grid of rows).
- **Result [V]:** four blocks — المقبوضات / المدفوعات / الرصيد / الحركة بين الخزائن — each a set of money figures, with the formulas printed next to them in the help. No row list, no totals row; the figures are already totals.
- **Display:** on-screen summary + print (`طباعة`).

### 3.14 تقارير مرتجع العملاء — "customer returns"
Help.pdf p. 305 (permission note p. 306) · form `frmReportReturnCustomer` [I] · designer `ReportReturnCustomer` [V]

- **Type:** large filter window titled `تقارير مرتجع العملاء`; print preview.
- **Fields [V], three frames:** `بيانات المخزن` (المخزن, موظف البيع) · `بيانات العملاء / الموردين` (المحافظة, المدينة, نوع العميل, اسم العميل, نوع الأصناف) · `الأصناف` (الشركة المنتجه, سعر الجمهور من/إلى, نوع الصنف, إسم الصنف, عربي/إنجليزي) plus `التاريخ` من/إلى and موافق / إلغاء.
- **Result columns [V]:** رقم الصنف · إسم الصنف · نوع الصنف · الكمية · الإجمالي; totals row `إجمالي المرتجع` at the bottom (154.70 in the sample).
- **Source [V]:** `StoreIncomingMasterReturnCustomer` + `StoreReturnCustomerDetails` (`BuyPrice`, `Discount`).
- **Display:** print preview + grid.

### 3.15 تقارير مرتجع الموردين — "returns to suppliers"
Help.pdf p. 307 · form `frmReportReturnSuppliers` [I] · designer `ReportReturnSuppliers` [V]

- **Type:** large filter window, identical layout to 3.14 with `نوع المورد` / `اسم المورد`.
- **Result columns [V]:** رقم الصنف · إسم الصنف · نوع الصنف · الكمية · الإجمالي; totals row `إجمالي المرتجع` at the bottom (439.43 in the sample).
- **Source [V]:** `StoresReturnToSuppliersMaster` / `StoresReturnToSuppliersDetails` (`Qty`, `Bonus`, `FractionQty`, `UnitPrice`, `Discount`, `DiscountPro`, `Tax`, `ExpireDate`).
- **Display:** print preview + grid.

### 3.16 تقرير تعديل أرصدة الأصناف — "stock balance adjustments"
Help.pdf pp. 308-309 · form `frmReportItemsBalanceChange` [I] · designer `ReportItemBalanceChange` [V]

- **Type:** large filter window titled `تقرير حركة تعديل أرصدة الأصناف`, with a company pick-list box on the right side (أبكس, أبو زعبل, أبوت, الأسواق, …), and a `ترتيب الأصناف` list box with `>>` / `<<`.
- **Fields [V]:** المخزن · إسم الموظف · نوع الصنف · `إظهار الأصناف العاملة فقط` checkbox · إسم الصنف · الكمية من/إلى · التاريخ من/إلى · نوع التعديل (إضافة / خصم / الكل radio) · الشركة المنتجه (list) · `إختيار فردي` checkbox · ترتيب الأصناف (إسم الصنف / نوع الصنف / الشركة المنتجه / التاريخ).
- **Result columns [V]:** رقم الحركة · الصنف · التاريخ · الكمية قبل التعديل · الكمية بعد التعديل · الكمية · قيمة الحركة · المخزن.
- **Totals block [V], bottom of the report, centred under the table:** `عدد الأصناف = N صنف` and `إجمالي قيمة التعديل = X`.
- **Arithmetic [V]:** `قيمة الحركة = إجمالي الكمية × سعر تكلفة الصنف`; with `نوع التعديل = خصم` the values appear **negative** and the total is the sum of those negatives (sample: 4 صنف / 251.20 for خصم only, 10 صنف / 626.40 for الكل). The help states the report shows a loss when the total is negative.
- **Source [V]:** `vwItemsBalanceSheetEHAB` over `StoreItemsBalanceChange`: `OldCount = ROUND(OldCount,3)`, `NewCount = ROUND(NewCount + FractionQty*UnitFactor/DefaultFactor,3)`, plus `Price`, `0.01*(100-Discount)` as the discount factor, `Notes`, store name, and the employee from `User_Accounts → Employees` (`Last_User`, `Emp_Name`).
- **Display:** print preview + grid.

### 3.17 تقارير الحركة بين المخازن — "inter-store transfers"
Help.pdf p. 310 · form `frmReportItemsInterChange` [I] · designer `ReportInterChange` [V]

- **Type:** large filter window titled `تقارير الحركة بين المخازن`.
- **Fields [V]:** المخزن المصدر · المخزن المحول إليه · موظف البيع · الشركة المنتجه · سعر الجمهور من/إلى · نوع الصنف · إسم الصنف · عربي/إنجليزي · التاريخ من/إلى.
- **Result:** Help.pdf shows the filter window only, with **no result screenshot in the manual** (gap). Columns [I]: تاريخ التحويل · المخزن المصدر · المخزن المحول إليه · رقم الصنف · إسم الصنف · الكمية · السعر · الإجمالي; totals row at the bottom [I].
- **Source [V]:** `StoreInterchangeDetails.InOut` (1 = out of the source store, 2 = into the destination), exposed to the analysis reports as `InterChangeOutValue` / `InterChangeInValue`.

### 3.18 تقارير الهالك و التالف — "damaged / written-off stock"
Help.pdf p. 311 · form `frmReportDamaged` [I] · designer `ReportDamagedItems` [V]

- **Type:** large filter window titled `تقارير الهالك و التالف`.
- **Fields [V]:** المخزن · موظف البيع · الشركة المنتجه · سعر الجمهور من/إلى · نوع الأصناف · إسم الصنف · عربي/إنجليزي · التاريخ من/إلى.
- **Result:** again only the filter window is in the manual (gap). Columns [I]: التاريخ · رقم الصنف · إسم الصنف · نوع الصنف · الكمية · سعر التكلفة · إجمالي الهالك; totals row at the bottom [I].
- **Source [V]:** `StoresDamagedItems` / `StoresDamagedItemsDetails`; the quantity feeds `DamagedValue` in the movement analysis.

### 3.19 تقارير الأرباح — "profits"
Help.pdf pp. 312-314 · forms `frmReportProfitsInv`, `frmReportItemsProfitsOnly`, `frmReportProfitsNet` [V] · designers `ReportProfitsInv`, `ReportProfitsItems`, `ReportProfits` [V]

One window titled `تقارير الأرباح` with a `نوعية الأرباح` radio: أرباح الفواتير · أرباح الأصناف · صافي الأرباح [V]. The three options are the three forms above.

**أ. أرباح الفواتير.** Fields: نوع الفاتورة · رقم الفاتورة من/إلى · نوع العميل · العميل · الموظف · مدخل البيانات · التاريخ من/إلى · `تجاهل الفواتير عدمية الربح أو الخسارة` checkbox. Result `تقرير الأرباح و الخسائر`, columns [V]:

| Column | Meaning |
| --- | --- |
| رقم الفاتورة | invoice number |
| تاريخ الفاتورة | invoice date |
| اسم العميل | customer |
| نوع الفاتورة | invoice type |
| المخزن | store |
| قيمة الفاتورة | invoice value |
| قيمة الجمهور | value at public price |
| عدد الأصناف | line count |
| ربحية الفاتورة | profit in money |
| النسبة | profit % |

Totals row `إجمالي الأرباح` at the bottom (501.18 in the sample).

**ب. أرباح الأصناف.** Fields: الشركة المنتجه · نوع الصنف · مكان الصنف · الطبيب · الموظف · مدخل البيانات · العميل · إسم الصنف · عربي/إنجليزي · التاريخ. Result `تقرير أرباح الأصناف`, columns [V]: رقم الصنف · كود الصنف · إسم الصنف · الشركة المنتجه · إجمالي الحركة · إجمالي الربح; totals row `الإجمالي` at the bottom (331.18 / 501.18 in the sample). An item whose profit is negative is printed as a loss [V].

**ج. صافي الأرباح.** A fixed four-quadrant screen; the values cannot be edited, only `طباعة` [V]:

| Block | Field | Definition given in the help [V] |
| --- | --- | --- |
| 1 | إجمالي المصروفات | total expenses entered in the program |
| 1 | إجمالي المرتبات | total salaries entered |
| 1 | إجمالي الهالك | total damaged-goods invoices |
| 1 | خصم الشراء الإضافي | extra purchase discount deducted on customer accounts |
| 1 | إجمالي أرباح البيع | total sales profit |
| 2 | خصم مستحق للعملاء | discount due to customers |
| 2 | إجمالي مرتجع العملاء | value of customer-return invoices |
| 2 | خصم مكتسب الموردين | discounts gained from suppliers |
| 2 | إجمالي الخدمات | value of services |
| 3 | صافي الأرباح | the net figure |
| 4 | التاريخ من/إلى · طباعة | period and print |

This is the only report that mixes stock losses, salaries, services and discounts into one number, and it is the one with no `تجاهل الفواتير عدمية الربح` option.

### 3.20 تقرير جملة الفواتير — "invoice totals per day"
Help.pdf p. 325 · form not identified in the exe strings (gap) · designer `ReportInvoices` [I]

- **Type:** small popup titled `تقرير جملة الفواتير`.
- **Fields [V]:** الصيدلية / المخزن (default from ملف – خيارات البرنامج – القيم الابتدائية) · التاريخ من/إلى · `إظهار قيم الفواتير حسب سعر الجمهور` checkbox.
- **Result [V]:** title `تقرير إجمالى الفواتير فى الفترة من … إلى …`; one row per day; columns التاريخ · جملة الشراء · جملة المبيعات · جملة مرتجع العملاء · جملة مرتجع الموردين; totals row `الإجمالي` at the bottom (3654.52 · 1381.68 · 7.20 · 0.00 in the sample).
- **Source [V]:** the four aggregates of `usp_InvDaPubEHAB` (see 3.12), one row per `TrDate`.
- **Display:** printed table (DataReport).

### 3.21 تقارير التعاقدات — "contract invoices"
Help.pdf pp. 326-327 · form `frmReportContracts` [I] · designer `ReportContract` [V]

- **Type:** large filter window titled `تقرير التعاقدات`; print preview.
- **Fields [V]:** الصيدلية (كل الصيدليات) · نوع العميل · العميل · الموظف · مدخل البيانات · الطبيب · التاريخ من/إلى · `نوع التقرير` radio: **حسب المستلم** / **حسب الفاتورة**.
- **Result columns [V]:** المسلسل (or التاريخ in the by-invoice variant) · المستلم · قبل الخصم · بعد الخصم · المدفوع · المتبقى · مستورد · محلي; totals row `الإجمالي` at the bottom (e.g. 542.24 · 527.20 · 22.24 · 512.08 · 0.00 · 527.20).
- **Note [V]:** `مستورد` / `محلي` split the invoice value by `Items.IsLocal`. This is the only report in the chunk where the imported/local mix is visible.
- **Source [V]:** `StoresOutToCustomer.Contract_ID` (contract customer), `TotalInvoice`, `TotalPayed`, `C_BalanceAfter`, `Items.IsLocal`.

### 3.22 مقارنة حركة الشراء — "supplier purchase comparison"
Help.pdf pp. 336-337 · form `frmReportIncomingComparisons` [I] · designer `ReportIncomingComparison` [V]

- **Type:** large filter window titled `تقرير مقارنة حركة الشراء`, with a sort-elements list and `>>` / `<<`.
- **Fields [V]:** مورد / عميل · النوع · دائن / مدين · المخزن · قيمة التعامل من/إلى · التاريخ من/إلى · النسبة من/إلى · عناصر الترتيب (حسب قيمة التعامل تصاعدى · حسب قيمة التعامل تنازلى · حسب الإسم · حسب النسبة) · `إظهار العامل فقط` checkbox.
- **Result columns [V]:** اسم المورد / العميل · قيمة الجمهور · قيمة الفواتير · جملة الخصم · الحساب الحالي.
- **Totals block [V], bottom of the report in a bordered strip:** إجمالي قيمة الجمهور · إجمالي قيمة الفواتير · إجمالي الحساب الحالي (80748.00 · 63473.73 · 59442.90 in the sample).
- **Source [V]:** `vwSuppIncomingTotalsEHAB` = `vwIncomingTotalsPublicEHAB` (value at purchase price, bonus included) + `vwIncomingTotalsInvoiceEHAB` (invoice total) + `vwTotalDiscountFromSuppEHAB` (`SUM(Amount)` from `ClientsSupplierAccounts` where `Invoice_Type = 10`), joined on `CS_ID`; the current balance comes from `sp_GetCSAccountBefore` = `SUM(Amount * (InOut - 2))`.
- **Display:** print preview + grid.

## 4. Data dictionary — what these reports read

Types are **[I]** everywhere except the columns whose type is stated by a procedure parameter or a `CAST` (marked `[V-type]`). IDs are `int`; money and quantities are `float` unless noted; dates are `datetime`.

### 4.1 `StoresOutToCustomer` — sales invoice header [V for column names]

| Column | Type | Used by |
| --- | --- | --- |
| `ID` | int | all sales reports |
| `TrDate` | datetime | date filter of every sales report |
| `TrTime` | datetime | sales-by-hour statistic (`DATEPART(Hour, TrTime)`) |
| `Customer_ID` | int → `ClientsSupplier.ID` | by-customer sales, customer returns |
| `Employee_ID` | int → `Employees.ID` | موظف البيع filter |
| `User_ID` | int → `User_Accounts.ID` | مدخل البيانات filter |
| `Store_ID` | int → `lkStores.ID` | المخزن filter |
| `Doctor_ID` | int → `RefDoctors.ID` | by-doctor sales |
| `Contract_ID` | int | contract report |
| `TotalInvoice` | float | invoice lists, contract report |
| `TotalPayed` | float | paid column |
| `C_BalanceAfter` | float | المتبقي column |
| `Notes` | nvarchar | invoice list |
| `IsDelivery` / `DeliveryCost` | bit / float | delivery invoices |
| `RC_ID` | int | link to return-customer invoice |
| `FirstDate`/`FirstTime`, `LastDate`/`LastTime`, `LastUser_Id` | datetime/int | audit trail of the invoice |

### 4.2 `StoresOutToCustomerDetails` — sales lines [V]

| Column | Type | Note |
| --- | --- | --- |
| `Master_ID` | int | → `StoresOutToCustomer.ID` |
| `Item_ID` | int | → `Items.ID` |
| `Qty` | float | whole units |
| `UnitFactor` / `DefaultFactor` | float | pack conversion (see 5.1) |
| `UnitPrice` | float | selling price per unit |
| `Discount` | float | percent, 0-100 |
| `ExpireDate` | datetime | batch expiry, drives the expiry stock report |
| `Store_Id` | int | duplicated store for the line |
| `Unit_ID` | int → `ItemsUnits.ID` | selling unit |

### 4.3 `StoreIncomingMaster` / `StoreIncomingDetails` — purchase invoice [V]

| Column | Table | Type | Note |
| --- | --- | --- | --- |
| `ID` | master | int | |
| `Supplier_ID` | master | int → `ClientsSupplier.ID` | supplier filter |
| `TrDate`, `TrTime` | master | datetime | purchase reports |
| `Store_ID`, `Employee_ID`, `User_ID` | master | int | filters |
| `TotalInvoice` | master | float | invoice value |
| `TotalPayed` | master | float | paid |
| `S_Balance` | master | float | remaining balance |
| `AgentName` | master | nvarchar | distributor's agent |
| `Master_ID` | details | int | → master |
| `Item_ID` | details | int | |
| `Qty` | details | float | received quantity |
| `Bonus` | details | float | free units; **counted in stock and in value** |
| `UnitPrice` | details | float | purchase price |
| `UnitFactor` / `DefaultFactor` | details | float | pack conversion |
| `ExpireDate` | details | datetime | batch expiry |

### 4.4 Returns and write-offs [V]

| Table | Columns seen | Report |
| --- | --- | --- |
| `StoreIncomingMasterReturnCustomer` | header, mirrors `StoreIncomingMaster` | customer returns (3.14) |
| `StoreReturnCustomerDetails` | `Master_ID`, `Item_ID`, `Qty`, `BuyPrice`, `Discount`, `ExpireDate`, `UnitFactor`, `DefaultFactor` | customer returns |
| `StoresReturnToSuppliersMaster` | header | supplier returns (3.15) |
| `StoresReturnToSuppliersDetails` | `Qty`, `Bonus`, `FractionQty`, `UnitPrice`, `Discount`, `DiscountPro`, `Tax`, `ExpireDate` | supplier returns |
| `StoresDamagedItems` / `…Details` | `Item_ID`, `Qty`, `Price`, `ExpireDate`, `Store_ID`, `TrDate` | damaged report (3.18), `DamagedValue` |
| `StoreInterchangeDetails` | `InOut`, `Item_ID`, `Qty`, `UnitFactor`, `DefaultFactor`, `Price`, `ExpireDate` | inter-store report (3.17) |
| `StoreItemsBalanceChange` | `ID`, `Item_Id`, `TrDate`, `ExpireDate`, `Store_ID`, `User_ID`, `OldCount`, `NewCount`, `FractionQty`, `UnitFactor`, `DefaultFactor`, `Price`, `Discount`, `Notes` | balance adjustment (3.16) |

### 4.5 `Items` — the item card [V for column names]

`ID` int · `Code` nvarchar(25) [V-type, from `@Code nvarchar(25)`] · `Name` nvarchar(80) [V-type] · `NameE` nvarchar(80) [I] · `Price` float · `PriceInAvg` float (average purchase cost — the basis of جرد المخزن in the balance report) · `DiscountIN` float · `DemandLimit` float · `MaxLimit` float · `MaxSale` float · `ISTabled` bit · `Rare` bit · `ImportantItem` bit · `HasExpired` bit · `IsAccessory` bit · `IsLocal` bit · `Company_ID` int · `Group_ID` int · `Place_ID` int · `BuyPercentUpdateMethod` · `UpdatePrice` · `Enabled` bit.

There is **no quantity column** on `Items` [V] — stock is always derived.

### 4.6 Lookups and accounts [V]

| Table | Columns seen | Used by |
| --- | --- | --- |
| `ClientsSupplier` | `ID`, `Name`, `Type_ID`, `ClientSupplier` (1 = client, 2 = supplier), `City_ID`, `Enabled` | every customer/supplier filter; supplier type `Type_ID = 17` appears hard-coded in the purchase views |
| `ClientsSupplierAccounts` | `ID` bigint, `CS_ID`, `Amount` float, `InOut`, `Invoice_Type`, `Store_ID`, `TrDate` | balances, discounts (`Invoice_Type = 10` = supplier discount) |
| `lkStores` | `ID`, `Name` | store filter, store column in results |
| `lkCompany` | `ID`, `Name` | company filter |
| `lkItemsGroups` | `ID`, `Name` | item type filter |
| `lkCity` | `ID`, `Name`, `State_ID` | governorate / city filters |
| `Employees` | `ID`, `Name` | salesperson / data-entry filters |
| `User_Accounts` | `ID`, `Employee_ID` | data-entry filter, `Last_User` |
| `WantedItems` | `ID`, `TrDate`, `TrTime`, `Qty`, `Price`, `Tel`, `Store_Id`, `CS_Id`, `User_Id`, `Employee_Id`, `Item_Id`, `IsPurchased`, `Unit_Id`, `UnitFactor`, `DefaultFactor` | wanted list (outside this chunk, listed for the schema worker) |
| `SalesStockReportEHAB` | see 3.9 | staging table of the sales-rate report |

### 4.7 Staging and generated objects [V]

| Object | Kind | What it holds |
| --- | --- | --- |
| `ItemAnalysisBeforeTempEHAB` | table | opening balance per item (`Qty`) |
| `ItemAnalysisIncomingTempEHAB` | table | purchases in period |
| `ItemAnalysisSalesTempEHAB` | table | sales in period (`Qty` = quantity in default units) |
| `ItemAnalysisRetCustTempEHAB` / `…RetSuppTempEHAB` | table | returns |
| `ItemAnalysisModifyTempEHAB` | table | balance adjustments |
| `ItemAnalysisDamagedTempEHAB` | table | damaged |
| `ItemAnalysisInterchangeTempEHAB` | table | inter-store in/out |
| `vwItemAnalysis*EHAB` (10 views) | view | one per movement, each with the full column list `TotalBefore, IncomingValue, SalesValue, RetCustValue, RetSuppValue, ModifyValue, DamagedValue, InterChangeOutValue, InterChangeInValue, TotalAfter` |
| `vwItemsADUnionMasterEHAB` | view | `UNION` of the ten, joined to `Items.Name` |
| `usp_ItemAnalysisMainTempEHAB` | proc | final grouping + `HAVING` filter |
| `vwItemsGetCountByStoreDateTotals` | view | `Item_ID, Store_ID, ExpireDate, ROUND(SUM(Item_Count),6)` |
| `vwItemsCountsByStoreEHAB` | view | same, filtered to `Store_ID = 1` |

## 5. Formulas, verbatim

**5.1 Sales value** (`vwItemsSalesView`) — the canonical one:

```sql
StoresOutToCustomerDetails.UnitPrice * (100 - StoresOutToCustomerDetails.Discount)
  * 0.01 * StoresOutToCustomerDetails.Qty
  * StoresOutToCustomerDetails.UnitFactor / StoresOutToCustomerDetails.DefaultFactor AS TotalSales
```

**5.2 Sales quantity in default units:**

```sql
StoresOutToCustomerDetails.Qty * UnitFactor / DefaultFactor
```

**5.3 Purchase value including bonus** (`vwIncomingTotalsPublicEHAB`):

```sql
SUM((StoreIncomingDetails.Qty + StoreIncomingDetails.Bonus) * UnitPrice * UnitFactor / DefaultFactor) AS TotalPublic
```

**5.4 Daily register** (`usp_InvDaPubEHAB`) — sales **without** discount:

```sql
ROUND(SUM(StoresOutToCustomerDetails.Qty * UnitPrice * UnitFactor / DefaultFactor), 2) AS TotalSales
```

**5.5 Closing balance** (`vwItemsBalanceSheetEHAB`):

```sql
ROUND(StoreItemsBalanceChange.OldCount, 3) AS OldCount,
ROUND(StoreItemsBalanceChange.NewCount + (FractionQty * UnitFactor / DefaultFactor), 3) AS NewCount
```

**5.6 Customer/supplier balance before a date** (`sp_GetCSAccountBefore`):

```sql
SELECT @CS_ACCOUNT = ROUND(ISNULL(SUM(Amount * (InOut - 2)), 0), 2)
FROM ClientsSupplierAccounts
WHERE CS_ID = @CS_ID AND TrDate <= @TrDate AND ID < @TrID
```

The `(InOut - 2)` multiplier means the sign of a movement is encoded in the `InOut` value, not in the amount [I: `InOut = 1` counts negative, `2` counts zero, `3` positive — worth confirming against the data before relying on it].

**5.7 Item-analysis row filter** (`usp_ItemAnalysisMainTempEHAB`):

```sql
GROUP BY Name, Item_ID
HAVING ( SUM(IncomingValue) > 0 OR SUM(SalesValue) > 0 OR … ) AND ( SUM(TotalAfter) < 0.001 )
```

## 6. Gaps, risks, and what a rewrite has to change

**Gaps in this chunk**

1. `vwItemsGetCountByStoreDate` body missing from both `.bak` files — the stock-on-hand formula is inferred, not read. Every stock and expiry report depends on it.
2. No result screenshots in the manual for الحركة بين المخازن (3.17) and الهالك والتالف (3.18); their columns are inferred from the detail tables.
3. The form behind تقرير جملة الفواتير (3.20) could not be matched to a name in the exe strings.
4. No readable column-type metadata (`syscolumns`) in either backup: all types marked [I] except the ones a procedure parameter states.
5. Report designer names map to screens by name only; the `.dsr` files themselves are compiled into the exe and were not extracted.
6. The barcode/print dialogs (`frmPrintLabelsBarcode`, `frmPrintIncomingBarcode`) belong to the printing area, not the report list; only their labels are covered here.

**Risks found**

| # | Risk | Evidence |
| --- | --- | --- |
| 1 | Report totals can disagree with stored invoice totals (recomputed vs. `TotalInvoice`) | 4.1, 5.1 |
| 2 | Item-sales report applies the discount, the daily register does not → two "sales" numbers | 5.1 vs 5.4 |
| 3 | Purchase value counts bonus units at full price, so "قيمة الجمهور" and "قيمة الفواتير" are different quantities compared side by side | 5.3, 3.22 |
| 4 | Opening balance + movements can end negative; the analysis report hides everything that does not end at ~0 | 5.7 |
| 5 | Money as `float` with `ROUND` at display time only | `@Qty float`, `CAST('0' AS real)` |
| 6 | Filters baked into DDL: two users, two stores, or a second run of the same report can see each other's data | finding 2 |
| 7 | `DefaultFactor` division everywhere: a bad pack factor rescales a whole report silently | 5.1-5.3 |
| 8 | Expiry is a user-typed date range; there is no "expires soon" alert anywhere in the reports layer | 3.5 |

**What the new program needs that this one lacks:** a stored (or materialised) stock-on-hand per item/store/batch, one sales-value function used by every report, `decimal` money, filter values passed as parameters instead of DDL, a near-expiry report with a configurable warning window, and a documented definition for `InOut` and `Invoice_Type`.

## 7. Coverage

| Area | Screens | State |
| --- | --- | --- |
| Item stock & expiry | 3.1-3.7, 3.16, 3.17, 3.18 | 10 screens documented; 2 without result screenshots (3.17, 3.18) |
| Sales | 3.8, 3.11, 3.12, 3.20 | documented; sales-by-hour and year/quarter rollups included |
| Purchases | 3.10, 3.15, 3.20, 3.22 | documented |
| Profits | 3.19 (3 variants) | documented |
| Contracts | 3.21 | documented |
| Customer/supplier accounts, cashier, expenses, salaries, budget | — | **out of this chunk** (Help.pdf pp. 315-324, 328-335, 338-343); left to the sibling workers |
