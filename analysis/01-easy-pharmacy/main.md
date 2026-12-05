# Easy Pharmacy (برنامج إدارة الصيدلية "الصدارة 1") - Menu tree and main transaction screens

Chunk: menu tree + sales, purchases, returns, stock movements, cash/accounts screens.
Program folder: `Easy Pharmacy/`. Author of this file: chunk worker 01-easy-pharmacy/main.

## 0. How to read this file

Marks used on every claim:

- **[V-manual]** read in `Help.pdf` (347 pages, Arabic, written in 2018 with OpenOffice). Screens 2008-2018 era.
- **[V-exe]** the Arabic caption exists as text inside `EasyPharmacy.exe`.
- **[V-db]** column/table exists in the SQL Server backup `Easy Pharmacy/backup.Bak` (database name `AITPharma`, "Full backup for AIT Pharmacy"). I parsed the backup pages read-only on a scratch copy. Table and column names, types and row counts are verified. Row *values* were only sampled, no personal data is copied here.
- **[V-img]** I looked at the page image in Help.pdf.
- **[INF]** inferred (a field to column match made by name and meaning, or an enum code that no source states).

Not verified: I never ran the program (no Windows/VB6 runtime here). Screen layout comes from the manual figures, not from live screens.

### Program facts
- Language/UI: Arabic, right-to-left, Visual Basic 6 style (OCX files `MSChrt20.ocx`, `MSDatLst.Ocx`, `posi.ocx`, `OPOSCashDrawer.ocx`, `VBAME.DLL`) [V-exe: file list]. Item names can show in Arabic or English; a small **E** button toggles it on many screens [V-manual].
- Database: SQL Server (setup installs it) [V-manual]. DB name AITPharma [V-db]. 1129 stored procedures named `sp_*` / `usp_*` [V-db: names]. Business logic lives in the VB code plus stored procedures.
- Needs screen 1280x768 [V-manual].
- First login: user `S`, password `1` [V-manual p.6]. User table has 6 rows [V-db].
- Start: opens the sales invoice screen inside the main window for every user who may use it. Status bar shows user name, employee name, date, time [V-manual].
- Keys on every invoice-like screen [V-manual]: F2 new, F3 edit, F4 save, F5 delete, F6 cancel, F7 preview report, F8 print, F9 go to invoice by movement number. Enter/Tab move between fields. Page Up/Down/Home/End move between invoices. Shortcuts: Ctrl+I purchase, Ctrl+W sales, Ctrl+R customer return, Ctrl+E supplier return (manual says Ctrl+E), Shift+F5 clearing, Shift+F2 a report.

## 1. Menu tree (main window)

Top menu bar, then a toolbar, then the sales screen, then a status bar [V-manual p.7].

### 1.1 Menu "ملف" (File) [V-manual p.10]
| Item | What it opens |
|---|---|
| بيانات صيدلتي | pharmacy name, address, phone, logo (printed on invoices) |
| خيارات البرنامج | program options: reports, invoices, database, barcode, defaults (table `Options` [INF]) |
| صيانة قاعدة البيانات | DB maintenance (permission `DBMaintenance`) |
| عمل نسخة احتياطية | backup (permission `FBackup`) |
| إستعادة نسخة بيانات | restore (permission `RestoreDB`) |
| تحرير الفواتير | unlock invoices that were locked (`IsLocked`, permission `UnLockInvoice`) |
| حسابات المستخدمين | users and permissions (`User_Accounts`, 190 columns) |
| خصائص طباعة ملصقات الباركود | label sizes (`Labels` table) |
| طباعة باركود الأصناف | barcode print screen |
| إغلاق | exit |

### 1.2 Menu "البيانات الأساسية" (Master data) [V-manual p.11-12]
المحافظات, المدن, الموردين, العملاء, بيانات أنواع العملاء والتعاقدات, تخصصات الأطباء, بيانات الأطباء, الصيدليات والمخازن, بيانات أسباب مرتجع العملاء, بيانات أسباب مرتجع الموردين, قائمة المواد الفعالة, بيانات الشركات المنتجة, أنواع الأصناف, التصنيفات الدوائية, كارت الصنف, إدارة الأصناف, الوحدات الرئيسية, أماكن الأصناف, الأصناف المجمعة, بيانات الأصناف المجمعة, أنواع الأصول, بيانات الأصول, الوظائف, بيانات الموظفين, بنود المرتبات, بيانات الخدمات الإضافية, بنود المصروفات, بيانات البنوك, الصناديق والخزائن, أنواع حركات الصناديق, أنواع حركة الخزينة (صادر/وارد).
(These screens belong to another worker's chunk.)

### 1.3 Menu "بيانات الحركة" (Transactions) [V-manual p.13-14] - this is my chunk
| # | Menu item | Shortcut | Section here |
|---|---|---|---|
| 1 | حركة المرتبات | | 8.3 |
| 2 | حركة المصروفات | | 8.4 |
| 3 | الخدمات الأخرى | | 8.5 |
| 4 | فاتورة الوارد | Ctrl+I | 3 |
| 5 | فاتورة وارد الكسسوار | | 3.7 |
| 6 | مرتجع الأصناف من العملاء | Ctrl+R | 5 |
| 7 | مرتجع الأصناف إلى مورد | Ctrl+E | 6 |
| 8 | فاتورة البيع | Ctrl+W | 4 |
| 9 | مقاصة مرتجع العملاء والبيع | Shift+F5 | 5.5 |
| 10 | هالك وتالف | | 7.1 |
| 11 | حركة الأصناف بين المخازن | | 7.2 |
| 12 | تعديل أرصدة الأصناف | | 7.3 |
| 13 | الأرصدة الافتتاحية | | 7.4 |
| 14 | تعديل أرصدة مباشر | | 7.5 |
| 15 | طلبية شراء | | 9.1 |
| 16 | طلبية بيع | | 9.2 |
| 17 | حسابات الموردين | | 8.1 |
| 18 | حسابات العملاء | | 8.1 |
| 19 | حركة الشيكات | | 8.6 |
| 20 | حركة الصناديق المالية والخزينة (تحويل بين الخزائن) | | 8.7 |
| 21 | حركة الخزينة (الصادر/الوارد) | | 8.8 |
| 22 | جرد الخزينة الفعلي | | 8.9 |
| 23 | سداد الفواتير | | 8.2 |

Extra screens that exist only in the user-permission list and are not in the 2018 manual menu text [V-db: `User_Accounts` columns; menu placement INF]: `FAssets/FAssetsItems` (أصول), `FAddWantedItem` + `FWantedItemsManag` (نواقص: table `WantedItems`), `FCofferCloseDay` (إقفال/إغلاق الخزينة), `FCSAPaymentTo` + `FCSAReceivedFrom` (دفع إلى / استلام من), `FDropData` + `FDropCSAAcc` (حذف بيانات / حذف حركات الحسابات), `FUnitsErrors`, `FItemsDoseText`, `FSalesNewOnly`, `FRCSalesInter`, `FInvoicesPayment`.

### 1.4 Menu "التقارير" (Reports) [V-manual p.15-16, one-line each]
تقرير الأصناف التي قلت عن حد الطلب, تاريخ حركة الأصناف, تحليل حركة الصنف, جرد الأصناف, جرد بتاريخ الصلاحية, الأصناف المنتهية الرصيد, الأصناف الراكدة, تقرير الفواتير, يومية الفواتير, حركة المتاجرة, مبيعات الأصناف (3 أنواع), مقارنة معدل البيع والأرصدة, الوارد, مرتجع العملاء, مرتجع الموردين, تعديل حركة الأصناف, الحركة بين المخازن, الهالك والتالف, الأرباح (3 أنواع), الميزانية, يومية الخزينة, جرد الخزينة, حركة الخزينة, جملة الفواتير, التعاقدات, حسابات الموردين والعملاء (إجمالي/تحليلي), حركة الموردين والعملاء, مقارنة الشراء, كشف حساب مورد/عميل, المصروفات, المرتبات. Full column specs belong to the reports chunk. The exe has more captions than the manual (for example sales by employee, by customer, by doctor, customer follow up, cash box sheet) [V-exe].

### 1.5 Menu "تعليمات" (Help) [V-manual p.17]
تعليمات البرنامج (opens Help), حول البرنامج (company, registration, button for PC hardware info), تسجيل البرنامج (registration screen).

### 1.6 Toolbar (left to right) [V-manual p.18]
كارت الصنف, بيانات الموردين (drop arrow: suppliers data / supplier accounts), بيانات العملاء (drop arrow: customers data / customer accounts), فواتير الشراء, فواتير البيع, مرتجع العملاء, مرتجع الموردين, الحركة بين المخازن, المقاصة, الهالك والتالف, طلبية البيع, طلبية الشراء, سداد الفواتير.

### 1.7 Permission model on each transaction screen [V-manual + V-db]
Per screen: لا دخول / قراءة فقط / جديد فقط / تعديل فقط / جديد وتعديل / جديد وتعديل وحذف. Extra per-user flags (columns in `User_Accounts` [V-db]): `AllIncom`, `AllSales`, `AllReturnCustomer`, `AllReturnSupplier` (see all invoices or today only), `EditPastInvoise` (edit past-dated), `InvoiceOpen_Days` (how many days back are loaded, 0 = all), `RetCust_Days`, `ChangeDate`, `CanChangeEmployee`, `CanChangeStore`, `CanChangeBox`, `CanChangeDoctor`, `CanSalesExpire` (sell expired), `ChangeSalePrice`, `ChangeSalesDiscount`, `CanMakeAddDiscount`, `MaxAddDiscount`, `UnLockInvoice`, `WritePaidInvocie`, `EnableSalesLimits`, `ExcedSalesLimit`, `ExcedIncomRatio`, `OrderToInvoiceIncom`, `OrderToInvoiceSales`, `PaymentButtonIncom/Sales/RC/RS`, `CanSaleDrugItems`, `CanSaleRareItems`, `DefaultBox_ID`.

## 2. Common layout of every invoice screen [V-manual, V-img p.125]

One large window (MDI child, fills the main window). Top band = invoice header fields. Middle = item entry strip (fields + 7 small buttons) and a grid showing 8 lines at a time. Bottom-left = totals. Bottom row = invoice buttons. Bottom-right = 4 navigation buttons and "n of m". Small buttons with "..." sit next to each list and open the master screen as a popup (supplier, store, employee, item) and refresh the list on close. A **تحديث** button reloads lists (needed for multi-user networks).

Color rule for "الحساب السابق" and "الحساب الحالي": yellow = settled (zero), red = the party owes the pharmacy (مدين), orange = the pharmacy owes the party (دائن) [V-manual].

Item entry strip buttons: جديد (F2), تعديل (F3), حفظ (F4), حذف (F5), إلغاء (F6), بحث (search inside invoice, active only when not editing), تاريخ الصنف للمورد/للعميل (popup history of that item with that party).

Invoice buttons (right to left): فاتورة سابقة (popup input: party invoice number), فلترة (popup, see 2.1), تحديث, معاينة قبل الحفظ, فاتورة سابقة [F9] (popup input: movement number), طباعة [F8], طباعة الباركود (purchase only), عرض فواتير اليوم (check), عدم تحديث كارت الصنف (check, purchase only), جديد F2, تعديل F3, حفظ F4, حذف F5, إلغاء F6, تقرير F7.

Save checks on an item line [V-manual]: expired item refused (purchase always; sale only if user may sell expired, then warns); warning if expiry within N months (option "عدد شهور التحذير لتاريخ الصلاحية"); price 0 refused; purchase: balance below 0 refused; sale: balance 0 refused; item without units refused; item flag "استخدام تاريخ الصلاحية" forces an expiry date; sale limit (`حد البيع`) blocks qty above limit; same item with the same expiry cannot be repeated in one invoice (different expiry may repeat as a new line).

### 2.1 Filter popup ("فلترة") [V-img p.108]
Small modal dialog, RTL, grey. Combos (default "كل ..."): المورد, الصيدلية (store), الموظف المستلم, المندوب. Four checkboxes: فاتورة ضريبية, خصم إضافي, لم تسدد تماما, تسديد جزئي. Three "from / to" boxes: قيمة الخصم, قيمة الفاتورة, التاريخ (defaults to today). Buttons: موافق, إلغاء. After OK the invoice screen holds only matching invoices (empty if none). Sales filter has: العميل, الصيدلية, الموظف, الطبيب, المستلم + same checks (delivery, extra discount, unpaid, partial) + ranges. Orders filter has: party, store, execution state (all / executed / not executed), order date range, execution date range.

## 3. فاتورة الوارد (Purchase invoice) - Ctrl+I
Large window. [V-manual p.107+, V-db]
Tables: header `StoreIncomingMaster` (910 rows), lines `StoreIncomingDetails` (8,265 rows) [V-db row counts from rowset metadata].

On save the program also (a) updates the item card: public price, purchase discount (weighted average of old and new when stock exists), cost price, tax; unless "عدم تحديث كارت الصنف" is ticked; (b) adds qty+bonus to stock; (c) writes the supplier account rows. [V-manual]

### 3.1 Header fields
| Field (Arabic) | Control | DB column | Type | Note |
|---|---|---|---|---|
| رقم الحركة | read-only number, auto serial, never reused after delete | `StoreIncomingMaster.ID` | int | [V-manual][V-db] |
| رقم الفاتورة | text, supplier's own invoice number | `InvoiceID` | nvarchar(35) | [V-db] |
| تاريخ اليوم | date picker, editable only with permission | `TrDate` | datetime | |
| الوقت | time | `TrTime` | datetime | time kept as a second datetime column |
| الصيدلية | combo + "..." | `Store_ID` | smallint | FK to `lkStores` |
| المستلم | combo + "..." employee who received | `Employee_ID` | int | |
| تضمين ضريبة المبيعات | checkbox, shows two extra grid columns | derived from line `Tax` > 0 | | [INF] no flag column; `TaxPercent real` also exists |
| المورد | combo + "..." (suppliers and "customer/supplier" parties) | `Supplier_ID` | int | points to `ClientsSupplier` |
| المندوب | text | `AgentName` | nvarchar(50) | |
| الحساب السابق | read-only, colored | `S_Balance` | real | frozen at first save |
| الحساب الحالي | read-only, colored | `S_BalanceAfter` | real | |
| مسلسل الفاتورة | read-only, supplier invoice order in the month | `CS_Serial` | smallint | |
| ملاحظات | text | `Notes` | nvarchar(500) | |
| (user) | hidden | `User_ID`, `LastUser_Id` | int | |
| (audit) | hidden | `FirstDate/FirstTime/LastDate/LastTime` | datetime | |
| (locked) | hidden | `IsLocked` | bit | |

### 3.2 Item entry strip
| Field | DB column (`StoreIncomingDetails`) | Type | Rule |
|---|---|---|---|
| الصنف (combo, type first letters then Down) | `Item_ID` | int | active items only |
| الكود (custom code or international barcode, scanner works) | lookup in item card | | Enter jumps to qty |
| الرصيد (current stock, with unit) | not stored | | computed |
| الكمية | `Qty` | real | in chosen unit |
| الوحدة | `Unit_ID` (+ `UnitFactor`, `DefaultFactor` real) | int | defaults to main unit |
| سعر الجمهور | `UnitPrice` | real | editable |
| الإجمالي (qty x public price) | not stored | | derived |
| ض.مبيعات (only if tax invoice) | `Tax` | real | per unit, default from item card |
| أساسي (price after removing sales tax) | not stored | | derived |
| خصم (purchase discount %) | `Discount` | real | typing `-1.5` means "pharmacist price 1.5" or cash discount and converts to % |
| تعجيل دفع (second discount, e.g. 20% + 3%) | `DiscountPro` | real | |
| ج بعد الخصم | not stored | | derived |
| بونص (free qty) | `Bonus` | real | changes net price, net % and tax total |
| تاريخ الصلاحية | `ExpireDate` | datetime | default next year same month |
| (batch number) | `BNO` | nvarchar(25) | [INF] not documented in manual |
| (stock before) | `PrevStock` | float | [INF] |
| (store of the line) | `Store_ID` | smallint | |
Derived, shown only: صافي السعر = (paid + tax) / (qty + bonus); صافي نسبة = (public - net price) / (qty + bonus) x 100; ج ضريبة = (qty + bonus) x tax. Red line under the strip: last purchase of the same item from the same supplier (invoice no., date, qty, price, discount).

### 3.3 Grid (8 rows visible)
Columns: الصنف, الكمية, الوحدة, سعر الجمهور, ض.مبيعات, خصم الشراء, تعجيل الدفع, إجمالي بعد الخصم, تاريخ الصلاحية, بونص, إجمالي الضريبة. No totals row inside the grid.

### 3.4 Totals block (bottom-left)
| Field | DB | Note |
|---|---|---|
| صافي الأصناف | not stored (sum of lines after discount, before early-payment) | derived |
| ج.ضرائب | not stored | derived |
| ضريبة 1% (old withholding tax) | `TaxPercent` / `Tax` [INF] | |
| خصم إضافي (a button turns a % into a value) | `AddDiscount` | real |
| جملة تعجيل الدفع | not stored | derived |
| صافي الفاتورة | `TotalInvoice` | real, STORED |
| المسدد | `TotalPayed` | real, STORED |
| المتبقي | not stored | derived |
| الحساب الحالي | `S_BalanceAfter` | STORED |
| الخزينة (cash box that paid) | no column on the master; the box is kept on the account row `ClientsSupplierAccounts.Box_ID` | [INF] |
| جملة الجمهور | not stored | derived |
| نسبة الخصم (net / public) | not stored | used by purchase comparison report |

### 3.5 Actions
- Delete invoice: blocked if any item in it was already sold (would give negative stock) [V-manual]. Deleting an invoice changes stock and the supplier account. A log table `ItemsDeletedFromInvoices` (486 rows) records lines deleted from invoices (user, machine name `MacName`, real date/time) [V-db].
- Edit: saving updates item card only for the lines added, not the old ones.
- Barcode print: popup asks "print expiry with the code?", then a grid of items with label count = qty; start row/column; printer chooser.
- Uses of the purchase screen besides buying: opening stock under a fake supplier, customer returns before the program started, courtesy returns [V-manual].

### 3.6 Filter, navigation, permissions
As in section 2. Filter specifics in 2.1.

### 3.7 فاتورة وارد الكسسوار (Accessories purchase)
Same large window and same tables as 3.1 to 3.6. Difference: discounts come as cash value, the screen converts them to percent and stores the percent in the purchase tables [V-manual]. No separate table [INF, nothing named accessory among tables].

## 4. فاتورة البيع (Sales invoice) - Ctrl+W
Main screen, loaded at start. Large window, [V-img p.125]. Tables: `StoresOutToCustomer` (8,340 rows), `StoresOutToCustomerDetails` (16,407 rows).
Default values at "new": customer (the public/"الجمهور"), doctor, store, box, sales employee, taken from options "القيم الابتدائية"; cursor goes straight to the item. The item list shows only active items that have stock (option) [V-manual].

### 4.1 Header
| Field | DB column | Type |
|---|---|---|
| رقم الحركة | `ID` | int |
| تاريخ اليوم | `TrDate` | datetime |
| الساعة | `TrTime` | datetime |
| موظف البيع | `Employee_ID` | int |
| الصيدلية | `Store_ID` | smallint |
| اسم العميل (Ctrl+M opens list; search by code Alt+C, by phone Alt+T, by customer number Alt+I) | `Customer_ID` | int |
| نوع التعاقد (contract/customer type, sets the discount rule) | `Contract_ID` | smallint [INF] |
| الحساب السابق | `C_Balance` | real |
| مسلسل الفاتورة | `CS_Serial` | smallint |
| المستلم (customer's receiver name) | `AgentName` | nvarchar(60) |
| الطبيب | `Doctor_ID` | int |
| الحساب الحالي | `C_BalanceAfter` | real |

### 4.2 Item strip
| Field | DB column (`StoresOutToCustomerDetails`) | Type |
|---|---|---|
| الصنف / الكود | `Item_ID` | int |
| الرصيد الإجمالي, رصيد الصلاحية | not stored | |
| الكمية, الوحدة | `Qty`, `Unit_ID`, `UnitFactor`, `DefaultFactor` | real/int |
| سعر الجمهور | `UnitPrice` | real |
| خصم (default from customer type) | `Discount` | real |
| إجمالي, إجمالي بعد الخصم | not stored | |
| تاريخ الصلاحية (nearest expiry chosen automatically) | `ExpireDate` | datetime |
| (cost at sale time, for profit) | `BuyPrice` | real |
| (stock before) | `PrevStock` | float [INF] |
Extra: button "إدراج صنف مجمع" (F7): popup list of bundle items (like a doctor's prescription set), picks each component at current stock and nearest expiry [V-manual]; uses `AssemblyItems` / `lkAssembly` [V-db].

### 4.3 Grid
الصنف, الكمية, الوحدة, سعر الجمهور, إجمالي الجمهور, خصم البيع, إجمالي بعد الخصم, تاريخ الصلاحية. No totals row in the grid.

### 4.4 Totals block
| Field | DB | Note |
|---|---|---|
| صافي الأصناف | not stored | derived |
| خصم إضافي (with % helper) | `AddDiscount` | real |
| خدمة توصيل (tick; value comes from option "قيمة خدمة التوصيل"; customer address printed) | `IsDelivery` bit, `DeliveryCost` real, `Delivery_Id` int [INF delivery person] | |
| الخزينة | box on account row (`ClientsSupplierAccounts.Box_ID`) [INF] | |
| صافي الفاتورة | `TotalInvoice` | STORED |
| المتحصل | `TotalPayed` | STORED |
| المتبقي | not stored | derived |
| الحساب الحالي | `C_BalanceAfter` | STORED |
| ملاحظات | `Notes` nvarchar(300) | |
Link to clearing return: `RC_ID` int [INF]. Print: "فاتورة صغيرة" option prints two copies on a small receipt printer [V-manual].

## 5. Customer returns
### 5.1 مرتجع الأصناف من العملاء - Ctrl+R
Large window. Tables `StoreIncomingMasterReturnCustomer` (130 rows), `StoreReturnCustomerDetails` (164 rows) [V-db]. A return is only accepted against a sales invoice: each line needs the sales invoice number and qty may not exceed what was sold [V-manual]. Item list = items that were sold (within user's `RetCust_Days` if set).

Header: رقم الحركة `ID`; رقم الفاتورة (manual paper return number, default = movement number) `InvoiceID` nvarchar(35); تاريخ `TrDate`; الوقت `TrTime`; المستلم `Employee_ID`; المخزن `Store_ID`; مسلسل `CS_Serial`; العميل `Customer_ID`; الحساب السابق `C_Balance`; الحساب الحالي `C_BalanceAfter`; المستلم (customer side) `AgentName`; سبب الارتجاع `Reason_Id` smallint (list `lkReasonsRC`); الطبيب `Doctor_Id`; `Sales_Id` int [INF link to a sales invoice]; ملاحظات `Notes`.
Lines: الصنف `Item_ID`; رقم فاتورة البيع `Invoice_ID` (detail table); الكمية/الوحدة `Qty`, `Unit_ID`, `UnitFactor`, `DefaultFactor`; سعر الجمهور `UnitPrice`; خصم `Discount`; تاريخ الصلاحية `ExpireDate`; `BuyPrice`.
Totals: القيمة `TotalInvoice`, المسدد للعميل `TotalPayed`, المتبقي derived.

### 5.5 مقاصة مرتجع العملاء والبيع - Shift+F5
One large window with two panes: top pane is the return (items + sales invoice no.), bottom pane is a new sale. One save writes both documents and one net cash movement: the cash box receives or pays the difference. Fields: header (date, time, employee, store, customer with search by code/phone/number, contract type, previous balance, receiver, cash box), return pane (serial, return reason, lines like 5.1), sale pane (lines like 4.2). Buttons: تحديث (Alt+R), E toggle. [V-manual]. Storage: two normal documents, a return in 5.1 tables and a sale in section 4 tables, the sale holding the return's id in `RC_ID` [INF]. There is no clearing table [V-db].

## 6. مرتجع الأصناف إلى مورد - Ctrl+E
Large window. Tables `StoresReturnToSuppliersMaster` (240 rows), `StoresReturnToSuppliersDetails` (386 rows) [V-db]. Needs purchased items; for returns without a purchase invoice the manual says to use a sales invoice [V-manual].
Header: رقم الحركة `ID`; رقم الفاتورة `Invoice_ID` nvarchar(35); تاريخ/وقت `TrDate`, `TrTime`; الموظف `Employee_ID`; الصيدلية `Store_ID`; مسلسل `CS_Serial`; المورد `Supplier_ID`; الحساب السابق `S_Balance`; الحساب الحالي `S_BalanceAfter`; مندوب المورد `AgentName`; سبب الارتجاع `Reason_Id` (list `lkReasonsRS`); ملاحظات `Notes`; `TotalInvoice`, `TotalPayed` (what the supplier paid back).
Lines: الصنف `Item_ID`; `Invoice_ID` int (source purchase invoice [INF]); الكمية `Qty` + كسر `FractionQty` real; الوحدة `Unit_ID`, `UnitFactor`, `DefaultFactor`; السعر `UnitPrice`; خصم `Discount`; تعجيل `DiscountPro`; ض `Tax`; بونص `Bonus`; الصلاحية `ExpireDate`.

## 7. Stock movement screens
### 7.1 هالك وتالف (Damaged/expired write-off)
Large window. Tables `StoresDamagedItems` (11 rows), `StoresDamagedItemsDetails` (12 rows) [V-db]. Fields [V-manual]: رقم الحركة `ID`; تاريخ `TrDate`; الساعة `TrTime`; الموظف المسئول `Employee_ID`; الصيدلية `Store_ID`; ملاحظات `Notes`; grid lines الصنف `Item_ID`, الكمية `Qty`, الوحدة `Unit_ID/UnitFactor/DefaultFactor`, سعر الجمهور `UnitPrice`, خصم `Discount`, تاريخ الصلاحية `ExpireDate`. Totals: إجمالي الهالك `TotalInvoice` (STORED), عدد الأصناف (derived). Special button "اهلك حسب تاريخ الصلاحية": popup, pick a date range and write off every item expiring in it. Cost of the write-off is subtracted from profit.

### 7.2 حركة الأصناف بين المخازن (Store to store transfer)
Large window. Tables `StoreIncomingMasterInterchange`, `StoreInterchangeDetails` (both 0 rows in this DB, so unused by this pharmacy) [V-db]. Header: رقم الحركة `ID`; التاريخ `TrDate`; الوقت `TrTime`; الموظف `Employee_ID`; `EmployeeTo_ID` (receiving employee); من مخزن `StoreFrom_ID`; إلى مخزن `StoreTo_ID`; ملاحظات; `TotalInvoice`. Lines: الصنف `Item_ID`; الكمية الحالية (stock in the source store, derived); الكمية `Qty`; الوحدة; السعر `UnitPrice`; الخصم `Discount`; الصلاحية `ExpireDate`; كمية الصلاحية derived; `InOut` tinyint and `Store_ID` per line (one out line and one in line, [INF]). Extra display: last editor, "عرض الفواتير".

### 7.3 تعديل أرصدة الأصناف (Stock count correction, per item)
Large window. Table `StoreItemsBalanceChange` (406 rows): one row per correction, not per document [V-db]. Fields [V-manual]: رقم الحركة `ID`; التاريخ `TrDate`; الموظف `Employee_ID`; الصيدلية `Store_ID`; الصنف `Item_ID`; تاريخ الصلاحية القديم/الجديد `ExpireDate`; الكمية القديمة `OldCount`; الكمية الجديدة `NewCount`; الكسر `FractionQty` + الوحدة `Unit_ID`; `UnitFactor`, `DefaultFactor`; سعر الجمهور `Price`; الخصم `Discount`; آخر تعديل (name of last editor); ملاحظات `Notes`. Filters: نوع الصنف, الشركة المنتجة, مكان الصنف, كود, "المعدلة فقط", "العاملة فقط".

### 7.4 الأرصدة الافتتاحية (Opening balances / bulk stock take)
Large window with one big grid of all items, editable cells, not a per-document form. Top bar: المخزن, الموظف, ترتيب الأصناف (Arabic or English name), filters نوع الصنف, اسم الصنف, الشركة, المكان, الكمية (all / balance >0 / =0 / <0). Buttons: حفظ, إلغاء, طباعة باركود. Stores through the same logic as 7.3 [INF]. Warning in manual: if power fails before save, unsaved edits are lost.

### 7.5 تعديل أرصدة مباشر (Direct edit of balance, price, discount, cost)
Large window, item by item. Fields [V-manual]: الصنف, الكود, الرصيد الحالي, سعر الجمهور, الخصم, سعر التكلفة (editable) and old cost, تاريخ الصلاحية القديم + تاريخ جديد, رصيد الصلاحية الحالي, الرصيد الجديد, الكسر + الوحدة. Check "تعديل سعر التكلفة" recomputes cost from the discount. Bottom: المخزن, الموظف, حفظ, إغلق (asks to confirm). Storage: `StoreItemsBalanceChange` plus item card [INF].

## 8. Accounts and cash
### 8.1 حسابات الموردين / حسابات العملاء (party ledger vouchers)
Two screens with the same layout, one for suppliers, one for customers. Large window. Left list of parties with a search box on top. Right: voucher details. Below: movement grid with period totals. Table is shared: `ClientsSupplierAccounts` (18,024 rows) [V-db].
| Field | DB column | Type |
|---|---|---|
| رقم الحركة | `ID` | int |
| التاريخ | `TrDate` | datetime |
| (time) | `TrTime` | datetime |
| مندوب المورد / العميل (who handed or received) | `AgentName` | nvarchar(60) |
| اسم الموظف | `Employee_ID` | int |
| القيمة | `Amount` | float (always positive; direction elsewhere) |
| (direction) | `InOut` | smallint |
| رقم الفاتورة (0 = no invoice) | `Master_ID` | int |
| نوع السند | `Invoice_Type` | tinyint |
| الصيدلية | `Store_ID` | smallint |
| الخزينة (tick + box) | `CashBox` bit + `Box_ID` smallint | |
| ملاحظات (system writes text such as "قيمة فاتورة بيع رقم: n بتاريخ ...") | `Notes` | nvarchar(150) |
| الحساب السابق | `BalanceBefore` | float STORED |
| party | `CS_ID` | int |
| from outside the ledger screen | `OutSideCSA` | bit [INF] |
Totals shown: إجمالي الفترة, الحساب الحالي (previous + period), الحساب الإجمالي, حد الائتمان (credit limit on the party record). Filters: type of party, voucher type, receiver, from-to dates, button فلترة [V-manual]. Colors as in section 2.

Voucher types (the 15 listed in the manual, with the screen that makes each) [V-manual list; numeric codes INF]:
No numeric code is verified (my row parser was unreliable, so no data values were trusted).
تحصيل من فاتورة البيع (cash paid at sale), قيمة فاتورة الوارد, المسدد لفاتورة الوارد, قيمة فاتورة مرتجع إلى مورد, تحصيل فاتورة مرتجع إلى مورد, قيمة فاتورة مرتجع من عميل, المسدد لمرتجع العميل, قيمة خدمة, قيمة محصل من خدمة, خصم مستحق لعميل, خصم مكتسب من مورد, رصيد افتتاحي, متحصل نقدي (manual collection), مسدد نقدي (manual payment). Only the last 5 are typed on this screen; the others are written by the invoice screens. The lookup `lkCSTransTypes` has 0 rows, so the codes live in the VB code [V-db].
Delete options seen in exe: "إعادة الحسابات لما كان قبل الحذف / تصفير الحسابات بعد الحذف / ترك الحسابات كما هي بعد الحذف" [V-exe].

### 8.2 سداد الفواتير (Pay invoices)
Large window, lists unpaid/part-paid invoices (filters: paid / not paid / part paid, by party) and pays them instead of editing the invoice. Buttons: طباعة الفاتورة المختارة, سداد الفاتورة المختارة [V-exe captions]. Writes cash vouchers of the types in 8.1 [V-manual]. Field-level layout not in the manual: [INF].
Stored procs: `sp_StoreIncomingMasterGetPayment*`, `sp_StoresOutToCustomerGetPayment*` (payed only / part / not) [V-db names].

### 8.3 حركة المرتبات (Salary movements)
Large window: left list of employees, right details, grid, totals, filters. Table `EmployeeSalaries` (25 rows). Fields [V-manual][V-db]: رقم الحركة `ID`; تاريخ الصرف `TrDate` (+ `TrTime`); القيمة `ExpenseValue` real; خزينة (tick + box list) `CashBox` bit + `Box_ID`; اسم الصراف `Who_ID` (cashier employee); بند المرتب `Item_ID` (list `lkSalaryItems`, with `AddSub` add/subtract); اسم الموظف `Employee_ID`; المخزن `Store_ID`; ملاحظات `Description` nvarchar(255). Totals: إجمالي الحركات in the financial month.

### 8.4 حركة المصروفات (Expenses)
Same layout as 8.3, left list = expense items (tree, `lkExpensesItems` has `Parent_ID`, `Level_ID`). Table `Expenses` (48 rows). Fields: رقم الحركة `ID`; تاريخ الحركة `TrDate`; القيمة `ExpenseValue`; خزينة `CashBox` + `Box_ID`; بند الصرف `Item_ID`; موظف الصرف `Employee_ID`; المخزن `Store_ID`; وصف الحركة `Description`; إجمالي (derived) [V-manual][V-db].

### 8.5 الخدمات الأخرى (Services sales)
Same layout; left list of services (from `lkServices`: name, price, enabled) plus "كل الخدمات". Table `ServiceTrans` (11 rows). Fields: رقم الحركة `ID`; التاريخ `TrDate`; العميل `CS_ID` (default the walk-in customer); الموظف `Employee_ID`; الكمية `Qty`; السعر `Price`; الإجمالي (derived); المدفوع `Paid`; المتبقي (derived); الصيدلية `Store_ID`; خزينة `Box_ID`; ملاحظات `Notes`; `BalanceBefore` float [V-manual][V-db]. The whole service price counts as profit; the cost (strips) goes to expenses [V-manual].

### 8.6 حركة الشيكات (Cheques)
Large window. Table `CheckTrans` (0 rows, unused here). Fields: رقم الحركة `ID`; التاريخ `TrDate`; تاريخ الاستحقاق `DueDate`; رقم الشيك `CheckNum`; القيمة `Amount`; المورد `CS_ID`; المندوب `AgentName`; البنك `Bank_ID` (`lkBanks`); الموظف `Employee_ID`; ملاحظات `Notes`; تاريخ التسديد الفعلي `ExeDate`; status paid/due `Status` bit. Counts shown: all / due / paid. Button سداد. Filter: status, bank, supplier, employee, value, dates. On open the program warns about due cheques [V-manual].

### 8.7 حركة الصناديق المالية (Transfer between cash boxes)
Large window. Table `CashBoxTransfer` (279 rows). Fields: رقم الحركة `ID`; تاريخ `TrDate`/`TrTime`; من خزينة `Box_IDFrom`; إلى خزينة `Box_IDTo`; من موظف `Employee_IDFrom`; إلى موظف `Employee_IDTo`; قيمة الحركة `Amount`; نوع الحركة `Type_ID` (list `lkBoxTransferType`: name, `Add_Dis`, notes; 3 rows here); تفاصيل `Notes`; stores `Store_IDFrom/Store_IDTo`; last editor. Filter: from/to box, dates, type [V-manual][V-db].

### 8.8 حركة الخزينة الصادر/الوارد (Cash in/out)
Large window. Table `CashBoxInOut` (15 rows). Fields: رقم الحركة `ID`; التاريخ/الوقت `TrDate`/`TrTime`; صادر/وارد `InOut` tinyint; الخزينة `Box_ID`; الصيدلية `Store_Id`; الموظف `Employee_ID`; قيمة الحركة `Amount`; نوع الحركة `Item_Id` (list `lkBoxInOutItems`, 0 rows); تفاصيل `Notes`; first entry user `User_ID`; last editor `LastUser_ID`; last date `LastDate`. Button تقرير (opens a report popup). Filter: box, dates, store, type, employee, in/out.

### 8.9 جرد الخزينة الفعلي (Physical cash count)
Large window, left list of boxes. Table `CashBoxValues` (107 rows). Fields: رقم الحركة `ID`; تاريخ `TrDate`; الخزينة `Box_ID`; الموظف `Employee_ID`; القيمة `Box_Value`; ملاحظات `Notes`; `Store_Id`. Total of period shown. The report "جرد الخزينة" compares program balance and this count [V-manual][V-db].

### 8.10 Cash boxes
`lkCashBox`: `ID`, `Name`, `Description`, `Employee_ID` (owner), `Enabled`, `IsCross` (a box used across stores, [INF]). 9 rows [V-db]. The box balance is not stored. It is a sum over: account vouchers with `CashBox`=1 and that `Box_ID`, expenses, salaries, service payments, cash in/out, transfers [INF from the table list and `vwBoxValue*` views, [V-db names]].

## 9. Orders
### 9.1 طلبية شراء / 9.2 طلبية بيع
Large window, same look as the invoice. Tables `OrderMaster` (0 rows), `OrderDetails` (0 rows): this pharmacy does not use them [V-db]. A button "تحويل إلى الفواتير" turns an order into a real invoice (permissions `OrderToInvoiceIncom/Sales`) [V-manual].
Header: رقم الطلبية `ID`; النوع `Type_ID` tinyint (purchase or sales, `lkOrderType` has 0 rows [INF]); تاريخ عمل الطلبية `TrDate`; تاريخ التنفيذ `ExecDate`; الصيدلية `Store_ID`; المورد/العميل `CS_ID`; الحساب السابق `CS_AccountBefore`; الحساب الحالي `CS_AccountAfter`; ملاحظات `Notes`; منفذة `SavedAsInvoice` bit; الفاتورة الناتجة `Invoice_Id`; `OrderTotal`; `TotalPayed` float; `Doctor_Id`; `Employee_Id`; `IsLocked`.
Lines (`OrderDetails`): `ID` bigint, `Order_ID`, `Item_ID`, `Qty`, `Price`, `Discount`, `DiscountPro`, `Tax`, `Bonus`, `ExpireDate`, `Unit_ID`, `UnitFactor`, `DefaultFactor`, `Store_ID`, `AvgPrice`, `BNO`. Filter: party, store, executed / not executed / all, order date and execution date ranges.
Related: shortage list `WantedItems` (6 rows): `Item_Id`, `TrDate`, `TrTime`, `User_Id`, `Employee_Id`, `Qty`, `Unit_Id`, `UnitFactor`, `DefaultFactor`, `Price`, `CS_Id` (customer asking), `IsPurchased` bit, `Tel`, `Store_Id` [V-db; screen not in manual].

## 10. What the database stores versus derives (useful for the blueprint)

STORED copies that can drift after a delete or a back-dated edit [V-db columns]:
- Invoice totals: `TotalInvoice`, `TotalPayed` on every master.
- Running balances: `S_Balance`, `S_BalanceAfter`, `C_Balance`, `C_BalanceAfter`, `ClientsSupplierAccounts.BalanceBefore`, `OrderMaster.CS_AccountBefore/After`, `ServiceTrans.BalanceBefore`.
- Line copies: `BuyPrice` (sales cost), `PrevStock`, `UnitFactor`, `DefaultFactor` on every line, `Store_ID` repeated on every line.
- Counters: `CS_Serial` (invoice order in the month).
- Audit/lock: `IsLocked`, `FirstDate/FirstTime/LastDate/LastTime/LastUser_Id` (datetime split in two columns).
- Cash box per invoice lives only on the account row, not on the invoice.
- Money is `real` (4-byte float) in most places, `float` in the account table, never `decimal`/`money`: rounding drift risk.
The manual itself warns that deleting purchases or editing old lines breaks stock and balances, so deletes are blocked by checks in code (`sp_*CanDelete*`, 9 `ReturnLock/UpdateLock` procs) [V-manual, V-db names].

Row counts for scale [V-db, rowset metadata; parsed by my own tool, treat as approximate]: sales 8,340 invoices / 16,407 lines; purchases 910 / 8,265; customer returns 130 / 164; supplier returns 240 / 386; account ledger 18,024; balance changes 406; cash transfers 279; opening counts of the box 107; items 3,751; parties 140.

## 11. Gaps and not verified
1. Live screen look: only 3 manual page images were opened (menu page, filter popup, sales screen). All other screen layouts are from the manual text.
2. Numeric codes for `Invoice_Type`, `InOut`, `Type_ID` in orders, `InOut` in transfers: not documented, `lk` tables empty. Needs a decode of VB code or a query on a live copy.
3. Which table a field truly maps to in a few cases is [INF]: tax flag, `Contract_ID`, `Delivery_Id`, `RC_ID`, `Sales_Id`, cash box per invoice, `BNO` and `PrevStock` in forms.
4. "سداد الفواتير" has no screen description in the 2018 manual; layout inferred from exe captions and procedures.
5. Report columns and totals rows for invoice print layouts (Crystal/Data Report forms) were not extracted here; see the reports chunk.
6. `Pharmatrackerp_Backup.bak` (second backup in Data) was not opened by me.
7. The manual and exe differ in age: the exe has newer reports and permissions than the 2018 manual.
