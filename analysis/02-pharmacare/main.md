# PharmaCare (Pharmacare.exe) — menu tree and main transaction screens

Chunk: menu tree + main transaction screens (sales, purchases, returns, stock movements, cash) for program 2 of 4.
Program folder in repo: `PharmaCare Trial/`.

**Legend used throughout**

- **verified** — read directly from the shipped artifacts: the MySQL dump `PharmaCare Trial/PharmaCareDB/DB/PharmaCareDB.sql` (117 `forms` rows, 232 `formbuttons` rows, 117 tables, 46 views, 139 stored procedures), or from the .NET metadata/IL of `PharmaCare Trial/PharmaCare/Pharmacare.exe` (990 types, 18,177 methods, 1.37 MB string heap).
- **inferred** — deduced from control names, method names, SQL text or naming convention, but not read from a statement that proves it.
- **gap** — could not be read at all from the shipped files.

**One gap that affects every screen description:** the UI captions live in `PharmaCare/Languages/*.lang` (Arabic-RTL, English-LTR, French-LTR). Those files are encrypted (byte entropy 7.99/8, no zlib/gzip/bzip2/lzma header at any offset), and no key ships in readable form. So the exact on-screen wording could not be recovered. What is recovered instead: the localization *keys*, which are built as `<FormName>_<ControlName>` (e.g. `FormSales_lblInvoice`, `ReturnedHalek_lblInvoice`), the control names themselves, and every SQL statement each form runs. Field meaning below is derived from control name + the column it writes or reads, and is marked accordingly.

---

## 1. What the program is (verified)

| Item | Finding |
|---|---|
| Platform | VB.NET WinForms, .NET Framework 4.x, single 77 MB `Pharmacare.exe` + 60 support DLLs |
| Shell | MDI shell `MainForm` (331 fields) with a DevComponents **DotNetBar ribbon** (`rbonctrlHome`) and an MDI tab strip (`MdiTabStrip.dll`) — each opened screen becomes a tab, not a separate window |
| Grid | DevComponents **SuperGrid** (`DevComponents.DotNetBar.SuperGrid.dll`), plus plain `DataGridViewX` |
| Reports | **Crystal Reports** for .NET (`CrystalDecisions.*.dll`, `CrystalDecisions.Windows.Forms.CrystalReportViewer`); every report form embeds `crystalReportViewer1`. Report binaries are embedded resources (`ManifestResource` table holds 294 resources such as `Pharmacy.Cheques_Report.resources`; `.rpt` names visible: `CrystalReportDailySales.rpt`, `CR_InvoiceProfit_Ar.rpt`, …) |
| Database | bundled MySQL server (`PharmaCareDB/`, data dir `data/pharmacy/*.ibd`), schema `pharmacy`, InnoDB, `utf8` |
| Localisation | 3 `.lang` packs, encrypted (gap above) |
| Licensing | trial wrapper: `TrialVersion.dll`, `PSS.dll`, `554QFNET11.dll`, forms `TrailMessageBox`, `RegisterTrialUsingDLL`, `SecurityUsingDll` |
| Vendor | PetraSoft (`SplashScreenForm`, `http://www.t-petra.com/`, `Software\PetraSoft\Pharmacy\...` registry key) |
| Namespaces | `Pharmacy`, `Pharmacy.UserInterface` (most screens), `Pharmacy.<...>` for report/data helpers |

Two structural decisions of this program drive everything below:

1. **One `bill` table for all invoices, discriminated by a `TYPE` string.** Sales, purchases, sales returns, purchase returns and mortal (expiry write-off) invoices all land in `bill` / `returned`, distinguished by `TYPE` (`فاتوره بيع`, `فاتوره شراء`, `فاتوره مرتجع بيع`, `فاتوره مرتجع شراء`, `فاتوره هالك`) and by `BaidType` (`نقدى` cash, `آجل` credit, `فيزا` visa). Line items are in `billmedical` (both invoice kinds) and `returned_item`.
2. **Parked invoices ("sessions").** Each MDI tab is a session tab (`sessions`, `sessions_tabs`). A half-finished invoice is written to shadow tables `sessions_bill` / `sessions_billmedical` / `sessions_returned` / `sessions_returned_item`, so an operator can keep 5 invoices open, switch tabs, and commit later. `MainForm` carries `Current_Session_ID`, `session_tab_id`.

---

## 2. Menu tree (verified from `MainForm` IL — ribbon tab → bar → container → item)

The ribbon is `rbonctrlHome`. Its tab order and each tab's bars, and each bar's items, were read from the `AddRange` calls in `MainForm.InitializeComponent`. `itemContainer*` are sub-menu containers; a button that itself opens a submenu is shown with its children.

```
Home (rbonctrlHome)
├── tab: Pharmacy        (ribbonTabPharmacy)
│   ├── bar ribbonBarPharmacy  → PharmacyData (AddPharmacyData), buttonItemPharmaciests
│   ├── bar ribbonBarEmployees → Employee (Employees)
│   ├── bar ribbonBarStores    → AddStore (Stores), ConvertExpiredToStore, buttonItemConvert (ConvertToStore),
│   │                            MergeStores, btnSettelment (StoreSettlement)
│   └── bar ribbonBarPhReports → buttonItemPHReports ▾
│         buttonItemEmployeeReport, buttonItemResponsibleRpt, buttonItemEmpExpensesRpt,
│         buttonItemRaseedRpt, PharmaciesReport, ConvertBetweenReport, ConvertStoreExpiredReport,
│         btn_UserLogs, btnSettlementStore
├── tab: Drugs           (ribbonTabMedicine)
│   ├── bar ribbonBarMedicine       → AddDepartment, AddMedicine, AlterMedicen, Notebookshortcomings,
│   │                                 BeginingBalances, btnDrug_Company
│   ├── bar ribbonBarFormula        → drugFormula, PrintBarcode, btnItmDosage
│   ├── bar ribbonBarMedicineSearch → Search (DrugSearch)
│   └── bar ribbonBarMedicineReports→ buttonItemMedicineReports ▾
│         buttonItemDepRpt, buttonItemMedicineRpt, buttonItemAlterRpt, buttonItemCurrentRpt,
│         buttonItemFinishedRpt, buttonItemExpiredRpt, buttonItemExpiredPeriodRpt, buttonItemRakdaRpt,
│         buttonItemNotMoved, buttonItemMovedWeak, buttonItemMovement, FormNotebookReport, btn_drug_statistics
├── tab: Customers       (ribbonTabCustomers)
│   ├── bar ribbonBarCustomerData     → Customers, itemContainer12 → CustomersAccounts
│   ├── bar ribbonBarCustomerAccounts → CustomersAccounts, btnCustomerwithinPeriod, btnTransaction, FormReportCustomerDrugs…
│   └── bar ribbonBarCustomerReports  → buttonItemCustomerReports ▾
│         buttonItemCustomersReport, buttonItemCreditRpt, btnCustomerwithinPeriod,
│         FormReportCustomerOperations, FormReportCustomerDrugs, btn_CustomerOrder
├── tab: Companies       (ribbonTabCompanies)
│   ├── bar ribbonBarCompanies  → Companies, Delegates, DelegatesAccounts
│   └── bar ribbonBarComReports → buttonItemComReports ▾
│         buttonItemComRpt, buttonItemDelegateRpt, buttonItemDebitRpt, buttonItemDelegatePrices,
│         FormReporAllCompany, buttonItemStoreRpt, btn_statistics_customer_delegate, btn_Delegates_Order
├── tab: Invoices        (ribbonTabInvoices)
│   ├── bar ribbonBarSellInv     → sellBill (FormSales), ReturnedsellBill (ReturnedBuy2)
│   ├── bar ribbonBarPurInvOrders→ PurOrder (PurInvoiceOrder), DeliverOrder (PurInvoiceOrderDeliver)
│   ├── bar ribbonBarPurInv      → PurBill, ReturnedPurBill (Returnedsale)
│   ├── bar ribbonBarMortalInv   → HalekBill (ReturnedHalek)
│   ├── bar ribbonBarNotices     → Notices (Ash3ar)
│   └── bar ribbonBarInvReports  → buttonItem19 ▾
│         buttonItemInvRpt, buttonItemDailySalesRpt, buttonItemTotalSalesRpt, buttonItemTotalPurRpt,
│         buttonItemAllSales, buttonItemAllPurchases, btntotalProfitInPeriod, buttonItemTotalSalesTime,
│         SellReport, PurchaseReport, POrderReport, ReturnedReport, btnDailySales, btnAllInvoices,
│         btnReturnValue, btnTransaction, btnInvoiceProfit, btn_Totals, btn_ScreenValues, btn_VisaTransactions
├── tab: Exports/Imports (ribbonTabExImports)
│   ├── bar ribbonBarImpExp      → AddExport (Export), btnPOS (PointOfSales), btnTreasuryConversions, btnCloseAccounts
│   └── bar ribbonBarImPExReports→ buttonItem18 ▾
│         buttonItemImpExRpt, btnPOSReport, btnCheques_Rpt, btn_ConvertTransition,
│         btn_TreasuryTransition, buttonItemTreasuryAccount
├── tab: Admin           (ribbonTabAdmin)
│   ├── bar ribbonBarDB        → Backup, Restore
│   ├── bar ribbonBarDbSetting → buttonItemDBSetting, buttonItemSettings, buttonItemCurrency,
│   │                            GeneralSettings, btnRecycleBin, btnItmSendingReports
│   ├── bar ribbonBarPerm      → Users, btnItmUserGroup
│   ├── bar ribbonBarPrint     → PrinterSettings
│   ├── bar ribbonBarIssuingCheques → btnIssuingCheques, btnChequesLimits, btnChequesScheduling, btnItm_warning
│   └── bar ribbonBar_HealthMinistry → btnItmCard (MinistryOfHealthCard)
├── tab: Support         (ribbonTabSupport)
│   ├── bar ribbonBarHelp    → Files, Video
│   └── bar ribbonBarContact → Contactus, Support, buttonItemAboutUs
└── ribbon items: buttonItem2, ReOpen, Close, labelItemUser (logged-in user), labelItem1..3 (status bar)
```

**Home dashboard** (tab 0, `metroTilePanel1` → 9 metro tiles, plus 4 chart+grid cards):

| Card | Control | Data source (verified in proc list) |
|---|---|---|
| Sales last 10 days | `dgvSales10days` + `chart_Sales10days` | `SalesIn10Days()` |
| Sales vs returns 30 days | `dgv_returns_30days` + `chart_returns_30days` | `Sales_returns_30days()` |
| Purchases by delegate 30 days | `dgvdelegatepurchases_30day` + chart | `delegatepurchases_30days()` |
| Sales by user 30 days | `dgv_usersales30day` + chart | `usersales_30days()` |
| Tiles | `metroTileItem1..9` | shortcuts to the same screens as the ribbon |

Which ribbon button opens which form class is **inferred** from the control name (e.g. `sellBill` → `FormSales`, `btnSettelment` → `StoreSettlement`, `btnItm_warning` → `ChequeConfirmation`). The exe opens screens by class name string, not by a literal `newobj` per handler, so the last link in the chain is not proven by IL.

---

## 3. Screen inventory — all 117 rows of the `forms` table (verified)

`forms` is the app's own registry: `Forms_ID`, `Form_Name` (= the WinForms class), `FormArabicName`, `FormEnglishName`, `FormType` (`Report` for Crystal reports), `TabName` (report-menu grouping: `Pharmacy`, `Drugs`, `Invoices`, `Exports and Revenues`), `CrystalAr`, `CrystalEn`.

| ID | Class (Form_Name) | Arabic | English | Kind | Report tab | Crystal |
|---|---|---|---|---|---|---|
| 1 | AddPharmacyData | الصيدلية | Pharmacy | screen | | |
| 2 | Pharmacies | الصيدليات المجاورة | Pharmacies nearby | screen | | |
| 3 | Employees | الموظفين | Employees | screen | | |
| 4 | Stores | المخازن | Stores | screen | | |
| 5 | ConvertToStore | التحويل بين المخازن | Convert between stores | screen | | |
| 6 | ConvertExpiredToStore | تحويل الأدوية المنتهية الصلاحية | Transfer Expired Drugs | screen | | |
| 7 | FormReportEmployee | تقرير الموظفين | Employee Report | report | | |
| 8 | FormReportCompany | تقرير الشركات | Companies Report | report | | |
| 9 | FormReportEmployeeStore | تقرير المسئول عن المخازن | Responsible for Stores report | report | | |
| 10 | ExportEmployee | مصروفات موظف خلال فتره | Employee Expenses in Period | screen | | |
| 11 | FormReportAllcostInStores | رصيد الصيدلية فى المخازن | Balance of the pharmacy in Stores | report | Pharmacy | CrystalReportAllCostInStores_New |
| 12 | Departments | الأقسام | Departments | screen | | |
| 13 | Medicine | الأدويه | Drugs | screen | | |
| 14 | AddAlternativeDrugsNew | الإدوية البديلة | Alternative Drugs | screen | | |
| 15 | Notebookshortcomings | كشكول النواقص | Notebook shortcomings | screen | | |
| 16 | DrugFormula | الشكل الدوائى | Dosage Form | screen | | |
| 17 | MinimumPrice | طباعة باركود | Print Barcode | screen | | |
| 18 | DrugSearch | البحث | Searching | screen | | |
| 19 | FormReportDept | تقرير الأقسام | Department Report | report | | |
| 20 | FormReportMedicine | تقرير الأدويه | Drug Report | report | | |
| 21 | AlterMedecinReport | الأدوية البديلة | Alternative Drugs | report | | |
| 22 | CurrentMedicen | مخزون الأدويه الحاليه | Current Drugs in stores | report | Drugs | CrystalReportStoreMedicineForeAll |
| 23 | MinimumNeeds | كميات الأدويه المنتهيه | Finished Drugs | report | Drugs | MinimumNeedReport |
| 24 | Expiredate | الأدوية منتهية الصلاحيه | Expired Drugs | screen | | |
| 25 | FormReportExpiredInPeriod | الأدويه منتهية الصلاحية خلال فتره | Expired Drugs in Period | report | Drugs | CrystalReportExpiredInPeriod |
| 26 | FormReportStagnant | الأصناف الراكدة والمتحركة | Items Movement | report | Drugs | CrystalReportStagnant |
| 27 | ProductNotMoved | الأدوية الراكدة | Stagnant drugs | screen | | |
| 28 | ProductMovedWeak | الأدويـه ذات حركة ضعيفة | Drugs with weak movement | screen | | |
| 29 | ItemMovement | حركة الأصناف | Item movement | screen | | |
| 30 | Customers | العملاء | Customers | screen | | |
| 31 | FormCustomerAccount | حساب العملاء | Customer Accounts | screen | | |
| 32 | FormReportCustomer | تقرير العملاء | Customer Report | report | | |
| 33 | credit | مديونيه عن | Credit | screen | | |
| 34 | FormReportCustomerWithinPeriodcs | حسابات العملاء خلال فتره | Customers account within period | report | | |
| 35 | AddCompany | الشركات المنتجة | Producer Companies | screen | | |
| 36 | Delegates | المتعامل معهم | Delegates | screen | | |
| 37 | CusAndDeleAccounts | حسابات المتعامل معهم | Delegates Account | screen | | |
| 38 | FormReportMotherCompany | تقرير الشركات المنتجة | Producer Companies Report | report | | |
| 39 | FormReportDelegate | تقرير المتعامل معه | Delegate Report | report | | |
| 40 | Debt | مديونيه إلى | Debit | screen | | |
| 41 | FormReportDelegatePrices | أسعار مورد خلال فتره | Delegate Prices within period | report | Invoices | CrystalReportDelegatePrices |
| 42 | **FormSales** | **فاتوره مبيعات** | **Sales Invoice** | screen | | |
| 43 | **ReturnedBuy2** | **فاتوره مرتجع بيع** | **Sales Returned Invoice** | screen | | |
| 44 | **PurInvoiceOrder** | **أمر فاتورة شراء** | **Purchase Order** | screen | | |
| 45 | **PurInvoiceOrderDeliver** | **تسليم أمر فاتوره شراء** | **Deliver Purchase order** | screen | | |
| 46 | **PurBill** | **فاتوره مشتريات** | **Purchase Invoice** | screen | | |
| 47 | **Returnedsale** | **فاتوره مرتجع شراء** | **Purchase Returned Invoice** | screen | | |
| 48 | **ReturnedHalek** | **فاتوره هالك** | **Mortal Invoice** | screen | | |
| 49 | **BillReport** | تقرير الفاتورة | Invoice Report | report | | (4 embedded variants) |
| 50 | FormReportDailySales | تقرير المبيعات اليومية | Daily sales report | report | Invoices | CrystalReportDailySales |
| 51 | FormReportTotalSales | تقرير أجمالى مبيعات | Total Sales Report | report | | |
| 52 | FormReportTotalPur | تقرير إجمالى المشتريات | Total Purchases Report | report | Invoices | CrystalReportTotal_Daily_Sales_Companys |
| 53 | FormReport_Profit | كل المبيعات خلال فترة | All Sales in period | report | Invoices | CrystalReportProfitSale |
| 54 | FormReport_ProfitPurchase | كل المشتريات خلال فترة | All Purchases in period | report | Invoices | CrystalReportProfitBuy |
| 55 | FormReportTreasury_Account | حساب الخزينة | Treasury Account | report | Invoices | CrystalReportTreasury_Account |
| 56 | buttonItemTotalSalesTime | تقرير مبيعات إجمالى فى الساعة | Total Sales in hour report | screen | | |
| 57 | FormReportProfit | تقرير الأرباح خلال فتره | Profits within period report | report | Invoices | CrystalReportProfit |
| 58 | **Ash3ar** | **أشعارات الخصم والإضافة** | **Discount and Added Notices** | screen | | |
| 59 | Export | الصادرات والواردات | Exports and Revenues | screen | | |
| 60 | ExportReport | الصادرات والواردات خلال فتره | Exports and Revenues in Period | screen | | |
| 61 | DataBase_Setting | إعداد قاعدة بيانات | Database Setting | screen | | |
| 62 | Settings | إعدادات الأجهزة | Devices Settings | screen | | |
| 63 | Currency | إعدادات العملات | Currency Settings | screen | | |
| 64 | RecycleBin | سلة المحذوفات | Recycle Bin | screen | | |
| 65 | Users | المستخدمين | Users | screen | | |
| 66 | UserGroup2 | مجموعات المستخدمين | User Group | screen | | |
| 67 | PointOfSales | نقطة البيع | Point of Sales | screen | | |
| 68 | FormReportPOS | تقرير نقاط البيع | POS Report | report | | |
| 69 | Backup | عمل نسخة إحتياطية | Backup | screen | | |
| 70 | Restore | إسترجاع نسخة إحتياطية | Restore | screen | | |
| 71 | MergeStores | دمج مخازن | Merge Stores | screen | | |
| 72 | PharmaciesReport | تقرير الصيدليات المجاورة | Pharmacies Report | report | | |
| 73 | ConvertBetweenReport | تقرير التحويل بين المخازن | Convert between Stores Report | report | Pharmacy | CrystalConvertBetweenReport |
| 74 | ConvertStoreExpiredReport | تقرير التحويل إلى مخزن منتهى الصلاحية | Convert to Expired Store Report | report | Pharmacy | CrystalConvertStoreExpiredReport |
| 75 | BeginingBalances | الأرصدة الإفتتاحية للأدوية | Drugs Begining Balances | screen | | |
| 76 | FormNotebookReport | تقرير كشكول النواقص | Notebook Shortcomings Report | report | Drugs | CrystalReportNoteBook |
| 77 | CustomersGroups | مجموعات العملاء | Customers Groups | screen | | |
| 78 | DistributionCompanies | شركات التوزيع | Distribution Companies | screen | | |
| 79 | **SellReport** | إجمالى المبيعات خلال فترة | Total Sales in Period | report | Invoices | CrystalSellReport |
| 80 | **PurchaseReport** | إجمالى المشتريات خلال فترة | Total Purchases in Period | report | Invoices | CrystalPurchaseReport |
| 81 | **POrderReport** | طباعة أمر الشراء | Print Purchase Order | report | | |
| 82 | **ReturnedReport** | تقرير مرتجعات البيع | Returned Sales Invoices Report | report | Invoices | CrystalReturnedReport |
| 83 | PointOfSales | نقطة البيع | Point of Sales | screen | | |
| 84 | FormReportPOS | تقرير نقاط البيع | POS Report | report | | |
| 85 | GeneralSettings | إعدادات عامة | General Settings | screen | | |
| 86 | FormReportCustomerOperations | تقرير معاملات العملاء | Customers Deals Report | report | | |
| 87 | FormReportCustomerDrugs | تقرير أدوية العملاء | Customers Drugs Reports | report | | |
| 88 | FormReporAllCompany | تقرير أدوية الشركات | Company Drugs Reports | report | | |
| 89 | **FormReportTransactions** | تقرير المعاملات | Transactions Report | report | Invoices | TransactionsCrystalReport |
| 90 | DistributionCompanies | شركات التوزيع | Distribution Companies | screen | | |
| 91 | **AllSalesInvoicesReport** | تقرير فواتير المبيعات | All Sales Invoices | report | | |
| 92 | **SellDetailsReport** | تقرير إجمالى المبيعات باليوم | Daily Sales Report | report | Invoices | CrystalSellDetailsReport |
| 93 | **Returns_Value** | تقرير قيمة المرتجعات | Value Of Returns Report | report | | CR_Returns_Value |
| 94 | FormReportdrugs_statistics | تقرير الأدوية الأكثر ربيحة خلال فتره | Most Profit Drugs Report Within Period | report | Drugs | CR_drugs_statistics |
| 95 | FormReportCustomerOrder | تقرير حركات العملاء خلال فتره | Customers Movement Report | report | | CR_CustomerOrder |
| 96 | Screen_statistics_customer_delegate | إحصائيات العملاء والموردين | Customers and Delegates Statistics | screen | | |
| 97 | FormReportDelegateOrder | تقرير حركات المتعامل معهم خلال فتره | Delegates Movement Report | report | | CR_Delegate_Returns |
| 98 | **FormReport_InvoiceProfit** | تقرير ربحية الفواتير خلال فترة | Invoices Profits Report Within Period | report | Invoices | CR_InvoiceProfit |
| 99 | **ScreenTotals** | شاشة الإجماليات | Totals Screen | screen | | |
| 100 | **ScreenValues** | شاشة إجمالى النقدية | Total Cash Screen | screen | | |
| 101 | **IssuingCheques** | إصدار الشيكات | Issuing Cheques | screen | | |
| 102 | **ChequesLimits** | الحد الأقصى للشيكات | Maximum Cheques | screen | | |
| 103 | **ChequesScheduling** | جدوله الشيكات | Cheques Scheduling | screen | | |
| 104 | **ChequeConfirmation** | إنذار الشيكات | Cheques Alert | screen | | |
| 105 | **TreasuryConversions** | التحويل بين الخزائن | Treasury Conversion | screen | | |
| 106 | **Cheques_Report** | تقرير الشيكات خلال شهر | Cheques in month report | report | | Cheques_Rpt |
| 107 | FormReportConvertTransition | تقرير التحويل بين الخزائن خلال فتره | Treasury Conversion Report Within Period | report | Exports and Revenues | CR_ConvertTransition |
| 108 | **FormReportTreasuryTransition** | تقرير تعاملات الخزينه خلال فتره | Treasury Transition Report Within Period | report | | CR_treasury_transaction |
| 109 | FormReportUserLogs | تقرير سجل المستخدمين خلال فتره | Users Logs Report Within Period | report | | CR_UserLogs |
| 111 | FormReportTotalSalesTime | تقرير مبيعات إجمالى فى الساعة | Total Sales in hour report | report | Invoices | CrystalReportTotal_Daily_Sales2 |
| 114 | SendingReports | إرسال التقارير | Sending Reports | screen | | |
| 115 | **StoreSettlement** | جرد المخازن | Store Settlement | screen | | |
| 116 | Dosages | الجرعات | Dosages | screen | | |
| 117 | FormReportdrugs_statistics | تقرير الأدوية الأكثر ربحية خلال فتره | Most Profit Drugs Report Within Period | report | | |
| 118 | MinistryOfHealthCard | كارت وزارة الصحة | Ministry of Health Card | screen | | |
| 119 | ReportFormSettlement | تقرير جرد المخازن | Report Store Settlement | report | | |
| 120 | **VisaTransactionsReport** | تقرير معاملات الفيزا | Visa Transactions Report | report | | |

Notes on the registry: IDs 110, 112, 113 are missing; 78/90 and 83/67 are duplicated class names (the second row is dead weight); 94/117 duplicate `FormReportdrugs_statistics` with and without a Crystal file. So the effective screen count is 117 rows but ~112 distinct classes.

---

## 4. Permission model (verified)

Every screen and every report is gated per user group, not per user:

- `forms` — the screen registry (above).
- `formbuttons` — `FormID`, `Button_Name` (`btnSave`, `btnUpdate`, `btnDelete`, `btnPrint`, `btnShow`, `buttonItemXxx`…), `Button_Activity` (`Open`, `Save`, `Update`, `Delete`, `Print`, `Show`, `Transfer`, `Deliver`, `Barcode`, `Add`, `ExportExcel`).
- `group_permission` — `Formbutton` → `GroupID` + `Check`.
- `users.UG_ID` joins a user to a group; `users.POS` pins a user to a till.
- Views `get_allbuttons` (one row per form with Open/Save/Update/Delete/Barcode/Deliver/ExportExcel/Print/Show/Transfer flags) and `get_buttons_permissions` (`Check`, `Button_Name`, `Form_Name`, `U_ID`).

Every form at load runs the same pair (verified, present in ~30 form classes):

```sql
select Button_Name, get_buttons_permissions.Check
  from get_buttons_permissions where U_ID=?id and Form_Name=?Form_Name
-- and, for screens that open other screens from inside:
select gp.Check, fb.Button_Name, fb.FormID
  from formbuttons fb, group_permission gp, users us
 where fb.Button_Activity='Open' and gp.Formbutton=fb.FormButtons_ID
   and (fb.FormID = 36 or fb.FormID = 4 or fb.FormID = 13)
   and gp.groupid=us.UG_ID and us.U_ID=?uid
```

Distribution across the 232 distinct button rows: `Open` 133, `Save` 38, `Delete` 20, `Update` 19, `Print` 10, `Show` 8, and one each of `Transfer`, `Deliver`, `Barcode`, `Add`. Practical reading: data-entry screens carry Save/Update/Delete, reports carry `Show` only, and the transfer/deliver actions are single-purpose.

---

## 5. Tables the transaction screens touch (verified DDL, abbreviated)

Full schema is the schema worker's chunk; these are the columns the screens below map onto, with MySQL types as shipped.

**`bill`** — every invoice header (sales, purchase, and both returns headers when created through the purchase path).
`B_ID` int PK, `Bill_Cust_ID` int (→customers), `BaidType` varchar(20) (`نقدى`/`آجل`/`فيزا`), `TYPE` varchar(30), `Cash_Chk`/`Defer_Chk`/`Visa_Chk` bit(1), `Cash_Amount`/`Visa_Amount`/`Defer_Amount` double, `AmountValue` decimal(30,3) net before discount, `PaidValue`/`RemainValue` decimal(12,3), `BillDate` datetime, `AllowedPeriod` varchar(45), `Notes` varchar(5000), `Bill_D_ID` int (→delegate), `Bill_Num` int, `Customer_Bill_Number` varchar(45), `Dis`/`Tax`/`Total` decimal(30,3), `User_ID` int, `Order_ID` int (→purchase_bill_order), `cus_paid`/`cus_remain` decimal(12,3), `BillfullDateTime` datetime, `POS` int, `Invoice_Profit` double.

**`billmedical`** — invoice lines (both directions).
`BM_ID` int PK, `BillMedical_M_ID` int (→medicine), `QTY` int (in the medicine's own unit: packages if `medicine.Type='Package'`, units if `'Unit'`), `BillMedical_B_ID` int (→bill), `S_ID` int (→store), `S_Place`/`S_Shelf` varchar(45), `Expiredate` date, `PurshasePriceWZDiscount`/`PurshasePriceWZOUTDiscount` decimal(30,3), `Returned_B_ID` int, `AllOrPart` varchar(45), `Returned_Count` int, `Discount_Cash`/`Tax_Cash` decimal(30,3), `TaxPer`/`DisPer` decimal(12,3), `PharWithouttax`/`PharmaciestPrice`/`Total` decimal(12,3), `medicine_Type` varchar(15), `medicine_Units` int, `Average_Pur` double (cost snapshot used for profit).

**`returned`** — returns header *and* mortal invoices: `ID` PK, `Bill_Cust_ID`, `Bill_D_ID`, `BaidType`, `TYPE`, `Return_Cash_Amount`/`Return_Visa_Amount` double, `AmountValue`/`PaidValue`/`RemainValue`, `BillDate` date, `Num` int, `BuyBillNum` int (original invoice), `QTY`/`Price` (mortal invoice single-line case), `Main_Bill`, `U_ID`, `cus_paid`/`cus_remain`, `POS`, `BillfullDateTime`.
**`returned_item`** — `Returned_ID`, `BM_ID` (the invoice line being returned), `QTY`, `medicine_Type`, `medicine_Units`.

**`medicine`** — item master; the stock-bearing columns are `QTY` int (derived: `CEIL(AllPacketswzQTY/PacketsNum)` for unit-type items), `AllPacketswzQTY` int (the real balance, in base units), `PacketsNum` int, `Type` varchar(45) (`Package`/`Unit`), `PriceWZdiscount` decimal(12,3) (moving average cost), `PriceWZOUTdiscount` decimal(12,3) (public price), `AvgDis` decimal(12,3), `Avg_Elmonsrf_Price` decimal(12,3) (moving average unit cost), `Avg_Sales_Price` decimal(12,3), `Sales_QTY` int, `LimitDemand` int, `LimitInv` int, `tax_per` double, `M_Discount` double, `medicine_visible` bit(1), `medicine_Recycle` int.

**`medicinstoreqtyprice`** — stock per (medicine, store, expiry month): `MSE` PK, `M_ID`, `S_ID`, `QTY` int, `Pricewzdiscount`/`Pricewzoutdiscount`, `Expirydate` date (matched by YEAR+MONTH everywhere), `AllPacketswzQTY`.

**`store`** — `S_ID`, `StoreName`, `Expired` varchar(5) (`'True'` marks the quarantine store), `SalePoint` bit(1) (sellable at POS), `SDefault` bit(1), `store_visible`, `store_Recycle`.
**`pointofsale`** — `pointofsale_id`, `pointofsale_Name`, `pointofsale_Status`, `pointofsale_Main`, `pointofsale_Account` double (running till cash), `pointofsale_Beginning_Balance`, `pointofsale_StoreID`.
**`treasury`** — `Tr_ID`, `Tr_Name`, `Tr_U_ID` (owner user), `Tr_Amount` double (running balance), `Tr_BeginningBalance`.
**`treasury_transaction`** — `tr_ID`, `tr_treasury`, `tr_userID`, `tr_Operation` varchar(200), `tr_Operation_ID`, `tr_Amount`, `tr_Amount_before`, `tr_Amount_After`, `tr_Date`.
**`customeraccounts`** / **`delegateaccount`** — `C_ID`/`D_ID`, `Debit`, `Credit`, `Date`, `U_ID`, `Details`, `bill_ID`.
**`cheques`** — `Ch_ID`, `Ch_Num`, `Ch_Delegate` varchar(200) (free text!), `Ch_Date`, `Ch_due_date`, `Ch_Amount`, `Ch_User`, `Ch_Confirmed` bit(1), `Ch_Visible`, `Ch_Recycle`, `Ch_AccountValue`, `Ch_Date_Confirm`, `Ch_User_Confirm`; **`cheques_month_amount`** `ChM_Month`, `ChM_Amount`.
**`settlement`** / **`settlement_details`** — stock-take header and counted quantities per MSE.
**`ash3ar`** — `Type` (خصم/إضافة), `Price`, `Date`, `Company_ID` (actually a delegate id), `U_ID`.
**`beginig_balance`** — opening stock per medicine/store/expiry.
**`purchase_bill_order`** / **`purchase_bill_order_items`** — purchase orders (header: num, total, date, delegate, user; lines: drug, qty, store, place, shelf, expiry, the four price columns, tax/discount).
**`sessions`, `sessions_tabs`, `sessions_bill`, `sessions_billmedical`, `sessions_returned`, `sessions_returned_item`** — parked invoices per MDI tab (shadow copies of the real tables with `sb_`/`sbm_`/`sr_`/`sri_` prefixes).
**Views used by screens**: `itemmovement` (union of sales/purchase/returns lines), `cashsum` (sales cash/visa), `cashsum_returns`, `cashsumpurchase`, `purchasebillorder` (Arabic-headed report staging view), `get_allbuttons`, `get_buttons_permissions`, `getbuyinvoices`, `GetPurchaseInvoice`, `profit_returnedprofit_frombills`, `view_returnedbillsprofits`.

Stock and money are **stored and mutated in place** everywhere (no derived balances): `medicine.AllPacketswzQTY`, `medicinstoreqtyprice.QTY`, `treasury.Tr_Amount`, `pointofsale.pointofsale_Account` are all incremented/decremented by the procedures, and `treasury_transaction` records before/after snapshots. This is the main thing to fix in the new program (see §8).

---

## 6. The transaction screens

Common shape of every data-entry screen below (verified from control inventory): MDI child tab, a top action bar (`bar1` with `ItmNew` / `ItmSave` / `ItmPrint` / `ItmExit`, sometimes `ItmUpdate` / `ItmDelete` / `ItmSearch`), a `panelEx` header block, an item-entry block, a DevComponents SuperGrid, and a footer of payment tabs on invoices. Buttons the user lacks permission for are hidden at load using `get_buttons_permissions` (§4).

### 6.1 Sales invoice — `FormSales` (forms 42, menu `sellBill`)

Type: large MDI window (the workhorse screen: 166 fields/controls, 47 distinct SQL statements).

Header block (`panelEx1`):

| On screen | Meaning | DB column / type | Evidence |
|---|---|---|---|
| `txtBillNum` (`lblInvoiceNo`) | invoice number, read-only | `bill.Bill_Num` int — seeded from `select ifnull(MAX(Bill_Num+1),1) as BID from bill where TYPE='فاتوره بيع'` | verified |
| `cmbCustomer` (`lblCustomer`) | customer, blank = walk-in cash sale | `bill.Bill_Cust_ID` int → `customers.Cust_ID`; list from `customers where customers_visible=true and customers_Recycle=0` | verified |
| `dateTimePicker1` (`lblDate`) | invoice date | `bill.BillDate` datetime; proc writes `NOW()` and `BillfullDateTime` separately | verified |
| `cmbStoreAndExpiry` (`lblStoreExpirt`) | which store (and expiry batch) the line comes from | `billmedical.S_ID` / `medicinstoreqtyprice.MSE` | verified |
| `txtBarcode` + `btnSearchM` | barcode scan; also accepts new barcode and international barcode | `medicine.Parcode`, `medicine.Internatinal_Barcode`, `newbarcode.New_Barcode` (joined to `expiration_date`) | verified |
| `cmbMedicine` (`lblMedicineName`) | drug picker | `medicine.M_ID` | verified |
| `IIUnit`, `IIPackage` (`lblUnit`, `lblPackage`, `lblAllUnit`, `lblAllPackage`, `lblAllQty`) | quantity in units and/or packages + availability display | `billmedical.QTY` int (+ `medicine_Units`, `medicine.Type`), availability from `medicinstoreqtyprice.QTY/AllPacketswzQTY` | verified |
| `txtPrice` (`lblSellingPrice`) | unit selling price (default from `medicine.PriceWZOUTdiscount`) | `billmedical.PurshasePriceWZDiscount` (the line price used for sales) | verified |
| `SWBDiscount`, `txtPer` (`lblPurshaseDiscount`) | discount amount / percent | `billmedical.DisPer` decimal(12,3) | verified |
| `DIProfits` (`lblInvProfit`) | running invoice profit | `bill.Invoice_Profit` double | verified |
| `txtnotes` (`lblNotes`) | free note | `bill.Notes` varchar(5000) | verified |
| `ChkAllMedicines` | search all drugs regardless of store | query flag only | inferred |

Line grid `GPInvoiceData` (SuperGrid) — columns: `M_Name` (medicine.MedicineName), `M_ID`, `S_Name` (store.StoreName), `S_ID`, `Expiry` (medicinstoreqtyprice.Expirydate as MM/YYYY), `Qty`, `QtyPackage`, `QtyUnit`, `Price`, `Total`, `DisPer`, `Type` (Package/Unit), `UnitPrice`, `Packets_Num`, `Dept` (medicinedepartments), `Average_Pur`, plus per-row button columns `Update`, `Delete`, `Notebook` (verified — these are the grid column objects).

Payment footer — three tabs (`STItmCash`, `STItmDebit`, `STItmVisa`):

| Tab | Fields | Writes |
|---|---|---|
| Cash (`superTabControlPanel1`) | `lblCashAmount`, `DICash` (paid), `SWBCashDiscount`, `lblCashNetInvoice`, `DINet`, `lbl_cus_paid_cash`, `DI_Paid_cash`, `lbl_cus_remain_cash`, `DI_Remain_cash` | `bill.Cash_Chk=1`, `bill.Cash_Amount`, `bill.PaidValue`, `bill.cus_paid`, `bill.cus_remain` |
| Credit / آجل (`superTabControlPanel2`) | `DIDebit` (amount), `DIPaid`, `DIRemain`, `DIDebitPerc`, `II DAYS` (`lblDay`), `lblAllowedPeriod`, `lblDebitAmount/PaidValue/Remain`, `lbl_cus_paid_debit`, `DI_Paid_debit`, `DI_Remain_debit` | `bill.Defer_Chk=1`, `bill.Defer_Amount`, `bill.AllowedPeriod`, `bill.cus_paid/cus_remain` |
| Visa (`superTabControlPanel3`) | `DIVisa`, `DIVisaNet` (`lblVisaNetInvoice`), `DIVisaPerc`, `SWBVisaDiscount`, `diVisaAmount` | `bill.Visa_Chk=1`, `bill.Visa_Amount` |

Totals: `lblCashNetInvoice`/`txtNetInvoice` (net), `SWBDrug` (line discount), `DIS`/`Tax` written from `bill.Dis` / `bill.Total`.

Actions: `ItmNew` (reset, new number), `ItmSave`, `ItmPrint` / `btnPrint` / `btnPrintReceipt` (A4 invoice vs thermal receipt — `A4_Printer`, `Receipt_Printer`), `btnAddCustomer` (opens Customers), `btnSearchM` + `ExpdPanelSearch` popup (search invoices by customer / drug / user / store / date / barcode; `GVSearch`, `cmbSearch`, `txtsearch`, `dateSearch`), `btnAdd` (add line), `btnDelete` (per line), `Notebook` (add the drug to `notebookshortcomings`), `ItmExit`.

Write path (verified, procedure `add_sales_bill` + `add_sales_bill_items`, called inside `SET AUTOCOMMIT=0; START TRANSACTION`):

```sql
insert into bill (Bill_Num,BaidType,TYPE,AmountValue,PaidValue,RemainValue,BillDate,AllowedPeriod,Notes,
                  Bill_Cust_ID,User_ID,Dis,Total,cus_paid,cus_remain,BillfullDateTime,POS,Invoice_Profit,
                  Cash_Amount,Visa_Amount,Defer_Amount,Cash_Chk,Defer_Chk,Visa_Chk) values (...);
insert into customeraccounts (C_ID,Debit,Date,U_ID,Details,bill_ID) values (Cust,'فاتوره بيع',...);  -- credit sale
update pointofsale set pointofsale_Account=pointofsale_Account+PaidValue  where pointofsale_id=POS;
insert into treasury_transaction (tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)
  values (...,'SalesInvoice',B_ID,PaidValue,(select Tr_Amount...),(select Tr_Amount+PaidValue...),NOW());
update treasury set Tr_Amount=Tr_Amount+PaidValue where Tr_U_ID=User;
```

and per line:

```sql
insert into billmedical (BillMedical_M_ID,BillMedical_B_ID,Expiredate,PurshasePriceWZDiscount,S_ID,QTY,
                         PurshasePriceWZOUTDiscount,medicine_Type,medicine_Units,Average_Pur,TaxPer) values (...);
update medicine set AllPacketswzQTY=AllPacketswzQTY-QTY;
update medicine set QTY=CEIL(AllPacketswzQTY/Packets_Num);
update medicine set Sales_QTY=Sales_QTY+QTY, Avg_Sales_Price=<weighted average>;
update medicinstoreqtyprice set AllPacketswzQTY=AllPacketswzQTY-QTY where MSE=...;
update medicinstoreqtyprice set QTY=CEIL(AllPacketswzQTY/Packets_Num) where MSE=...;
insert into notebookshortcomings (Drug_ID,Notebookshortcomings_Date,Quantity) values (...,Now(),QTY);
```

Peripheral hardware: `customer_display` table (`port_number`, `baud_rate`, `Chkcustomerdisplay`, `Chkdreawer`) drives the pole display and the cash drawer (`mCashDrawer` in the form); `general_setting` (`SG_UID`, `SG_DefaultPayWay`, `SG_PrinterReceipt`, …) holds the per-user defaults loaded at open.

Variants of the same screen also ship in the exe: `NewFormSales` (168 controls), `NewSales` (159), `FormSalesOrder` (103, writes `salesorder`/`salesorder_items` and inserts a `bill` row). None of them appear in the `forms` registry, so they are dead or unreachable code paths — **inferred**, worth confirming before copying any of their behaviour.

### 6.2 Sales return — `ReturnedBuy2` (forms 43, menu `ReturnedsellBill`)

Type: large MDI window, two-grid layout.

- Source grid `GVSource` — the original invoice lines, found by invoice number (`txtBillNum`), by barcode (`newbarcode` → `M_ID` + `expiration_date`), or by customer (`cmbCustomer`). The query returns `bill.Bill_Num`, `billmedical.BM_ID`, `medicine.MedicineName`, customer name, `Expiredate`, and the still-returnable quantity computed as `billmedical.QTY - CEIL(SUM(returned_item.QTY)/medicine_Units)`, guarded by current stock in `medicinstoreqtyprice`.
- Destination grid `GVDestination` — lines being returned; columns `BillNum`, `Num`, `MedicineName`, `Customer`, `ExpiryDate`, `BuyBill`, `Store`, `Date`, `ReturnedQty`, `Type`, `TotalAfterDis`.
- Payment tabs identical to sales (`STItmCash`/`STItmDebit`/`STItmVisa`, `diCashAmount`, `diVisaAmount`, `DIAgelPaid`, `txtAgelBill`, `txtAgelRemain`).
- Header: `txtBillNum` (invoice to return), `dateTimeInput1` (return date), `cmbCustomer`, search panel `GPSearch` (`cmbSearch`, `txtsearch`, `dateTimeInputSearch`).
- Buttons: `ItmNew`, `ItmSave`, `ItmPrint`, `btnAdd` (move line source→destination), `btnDelete`, `btn_Accept`, `ItmExit`.

Write path (verified, `add_return_sales_bill` + `add_return_sales_bill_items`): inserts `returned` (`TYPE='فاتوره مرتجع بيع'`, `BuyBillNum`=original, `Return_Cash_Amount`, `Return_Visa_Amount`), `returned_item` per line, then `update billmedical set Returned_B_ID=...` to mark the original line, `update medicine set QTY=QTY+QTY`, `update medicinstoreqtyprice set QTY=QTY+...` (matched on M_ID+S_ID+YEAR/MONTH(Expirydate)), `insert into customeraccounts (C_ID,Credit,...)`, `update pointofsale ... -PaidValue`, `insert into treasury_transaction (... 'R_SalesInvoice' ...)`, `update treasury ... -PaidValue`. Direction: a sales return **takes cash out** of the till and treasury and **credits** the customer.

### 6.3 Purchase invoice — `PurBill` (forms 46, menu `PurBill`)

Type: the largest screen after sales (188 controls). Same skeleton, supplier-oriented.

| On screen | Meaning | DB column |
|---|---|---|
| `txtBillNum` (`lblInvoiceNo`) | internal purchase invoice number | `bill.Bill_Num` (seeded from `MAX(Bill_Num+1)` where `TYPE='فاتوره شراء'`) |
| `txtCustomerBillNumber` (`lblSerialNo`) | the supplier's own invoice number | `bill.Customer_Bill_Number` varchar(45) |
| `comboBoxDelegate` (`lblDelegate`) | supplier/delegate | `bill.Bill_D_ID` → `delegate.D_ID` (list filtered by `company.Case1='متاح'`) |
| `dateTimePicker1` (`lblIvoiceDate`) | invoice date | `bill.BillDate` |
| `comboBoxStore` (`lblStore`) | receiving store | `billmedical.S_ID` |
| `comboBoxMedicineName` / `txtBarcode` | drug | `billmedical.BillMedical_M_ID` |
| `txtQty` (`lblQty`) | quantity | `billmedical.QTY` |
| `txtCustomerPrice` (`lblPublicPrice`) | public (shelf) price | `billmedical.PurshasePriceWZOUTDiscount` |
| `txtTotalPricecahe` (`lblAmount`) | purchase price | `billmedical.PurshasePriceWZDiscount` |
| `txtMnasa` (`lblPlace`), `txtRoof` (`lblShelf`) | store place / shelf | `billmedical.S_Place`, `S_Shelf` |
| `dateTimeInput1` (`lblExpiry`) | expiry date | `billmedical.Expiredate` |
| `SWBDiscount`/`DIDiscount`, `SWBDebitDis`/`DIDebitDisPer` | cash and credit discounts | `billmedical.Discount_Cash`, `DisPer` |
| `SWBTax`/`DITax`/`DITaxPer` | tax amount and percent | `billmedical.Tax_Cash`, `TaxPer` |
| `txtNetInvoice` (`lblCashNetInvoice`) | net | `bill.AmountValue` |
| `IIBonus` + `ChkBonus` | free-goods quantity on the line | `billmedical.QTY` (added units, inferred) |
| `ChkNotebook` | also add drug to the shortage notebook | `notebookshortcomings` |
| `RadiolabelPrinterRadioExpanded` / `RadioA4PrinterRadioExpanded` / `RadioDoubleLabelExpanded` | label/barcode printing choice | printer only |

Line grid columns: `StoreName`, `MedicineName`, `ExpiredDate`, `PriceWZOUTdiscount`, `Qty`, `TaxPer`, `TaxPerUnit`, `Discount`, `DisPer`, `PharWithouttax`, `PriceWZdiscount`, `PharmaciestPrice`, `TotalTax`, `TotalDis`, `Total`, `Shelf`, `Place`, `MID`, `SID`, `Barcode`, `TaxCash`, `NewCode` (generated barcode) — verified names.

Actions: `ItmNew`, `ItmSave`, `ItmPrint`, `btnImport` (pull an open purchase order — `purchase_bill_order`), `btnAddMedicine`, `btnAddStore`, `btnAddDelegate` (create master data inline), `btnSearchM`, `btnPrintbarcode`, `btnDelete`, `ItmExit`.

Write path (verified, `add_purchase_bills` + `add_purchase_bills_items`): `insert into bill` (purchase variant, with `Bill_D_ID`, `Order_ID`, `Customer_Bill_Number`), `insert into delegateaccount (D_ID,Credit,...)`, `update pointofsale ... -PaidValue`, `insert into treasury_transaction (... 'PurchaseInvoice' ...)`, `update treasury ... -PaidValue`; per line: `insert into billmedical` (with place/shelf/tax/discount columns), `update medicine` moving-average cost and `AllPacketswzQTY`, `insert into medicinstoreqtyprice` or `update` it (matched on M_ID+S_ID+expiry day), `insert into expiration_date`, `insert into newbarcode (M_ID,New_Barcode,E_Date)`, `delete from notebookshortcomings`.

### 6.4 Purchase order and its delivery — `PurInvoiceOrder` (44) / `PurInvoiceOrderDeliver` (45)

Same layout as the purchase invoice minus payments: header `txtBillNum` (`purchase_bill_order.Purchase_Bill_Order_Num`), `comboBoxDelegate`, `dateTimePicker1`, `txtCustomerBillNumber`, line grid with the same 22 columns.

`PurInvoiceOrder` writes `purchase_bill_order` + `purchase_bill_order_items` only (`add_purchase_bill_order`, `add_purchase_bill_order_items`) — no stock, no money.
`PurInvoiceOrderDeliver` is the second stage: it loads an existing order (`Searchds`, `Purchase_Bill_Order_Items_ID`, `Bill_AutoIncrement_ID`), lets the user correct quantities/prices (`btnUpdateGrid`), then `btnDeliver` creates the real purchase invoice from the order lines; `btnDeletePur` / `btnUpdate` maintain the order.

### 6.5 Purchase return — `Returnedsale` (forms 47, menu `ReturnedPurBill`)

Mirror image of the sales return: source grid = purchase invoice lines still returnable (`bill` `TYPE='فاتوره شراء'` joined to `billmedical` and `returned_item`), destination grid columns `Bill_Num`, `BM_ID`, `MedicineName`, `QTY`, `CuuQty` (currently in stock), `Expiredate`, `PurshasePriceWZDiscount`, `S_ID`, `TotalPrice`, `PacketsNum`, `TotalDis`. Header `txtBillNum`, `dateTimeInput1`, `comboBoxExdelegate`; payment tabs Cash/Credit/Visa.

Writes (`add_return_purchase_bill` + items): `insert into returned` (`TYPE='فاتوره مرتجع شراء'`), `insert into returned_item`, `insert into delegateaccount (Debit,...)`, `update pointofsale ... +PaidValue`, `insert into treasury_transaction (... 'R_PurchaseInvoice' ...)`, `update treasury ... +PaidValue`, and stock down: `update medicinstoreqtyprice set QTY=QTY-NewQty`, `update medicine set QTY=QTY-NewQty, AllPacketswzQTY=...`, moving-average cost recomputed.

### 6.6 Mortal (expiry write-off) invoice — `ReturnedHalek` (forms 48, menu `HalekBill`)

Smaller window (45 controls): `comboBoxDelegate` (supplier to charge back), `dateTimeInput1`, source grid of expired batches, `IIQty`, `btnSave`, `btnPrint`, `ItmExit`.

Writes (`add_Returned_Halek`): `insert into returned (TYPE='فاتوره هالك', BaidType='نقدى', QTY, Price, ...)`, `insert into returned_item`, `update billmedical set Returned_B_ID=..., AllOrPart='True'`, stock down in `medicine` and `medicinstoreqtyprice`, `insert into delegateaccount (Credit, ...'فاتوره هالك')` — the supplier is credited for destroyed goods — plus `insert into treasury_transaction (... 'MortalInvoice' ...)` and `update treasury ... +AmountValue`.

### 6.7 Till configuration — `PointOfSales` (forms 67/83, menu `btnPOS`)

Small window: `txtPOS` (`pointofsale_Name`), `Cmb_Name`, `CmbNotes` (`pointofsale_Notes`), `comboBoxStore` (`pointofsale_StoreID`, list = stores with `SalePoint=true`), `ChkStatus` (`pointofsale_Status`), grid `GVSearch` (columns `pointofsale_Name`, `StoreName`, `pointofsale_Notes`, status, `pointofsale_StoreID`), `chkAll`, `btnAddStore`, plus the standard bar `ItmNew/ItmSave/ItmUpdate/ItmDelete/ItmSearch/ItmExit`. Uniqueness checks on name and on store (`pointofsale_Recycle!=2`). The till's running cash is `pointofsale_Account`, its opening cash `pointofsale_Beginning_Balance`.

The POS *selling* screen is the same `FormSales` opened against the logged-in user's `users.POS`: every stock lookup in `FormSales` is filtered by `usr.POS=pos.pointofsale_id and pos.pointofsale_StoreID=s.S_ID and s.SalePoint=true`, so a cashier sees only his till's store.

### 6.8 Stock movement screens

**`ConvertToStore`** (forms 5) — small window: `cmbFromStore`, `CmbToStore` (only stores with `Expired='False'`), `CmbDrugName` (only drugs with stock in the source store), `CmbExpiry` (`MSE` + expiry as dd/MM/yyyy), `IIQty`, `btnSave`, `ItmExit`. Writes `convert_between_store` (`CBS_From_Store`, `CBS_To_Store`, `CBS_To_Medicine`, `CBS_Exp_Date`, `CBS_Date`, prices, `CBS_AllPacketswzQTY`) and moves the quantity in `medicinstoreqtyprice` (proc `convertToStore`), creating the destination row when the expiry bucket does not exist.

**`ConvertExpiredToStore`** (forms 6) — window with 4 tabs, one per expiry window: `GVExpired` (already expired), `GVAfter30`, `GVAfter60`, `GVAfter90`, each listing drug, expiry, packages, units, store; `checkBoxXSelectAll`, `btnTransfer`, `btnPrint` + embedded `crystalReportViewer1`. Writes `convert_store_expired` (`CSE_FromStore`, `CSE_ToStore`, `CSE_MedicienID`, `CSE_Qty`, `CSE_Date`, `CSE_ExDate`, prices) and calls `update_medicinstoreqtyprice_store` (moves stock to the quarantine store whose `store.Expired='True'`, deleting the emptied row).

**`MergeStores`** (forms 71) — tiny window: `cmbFromStore`, `CmbToStore`, `btnSave`; proc `Merge_stores` moves every `medicinstoreqtyprice` row of the source into the destination for the same medicine+expiry, recomputes `QTY=CEIL(AllPacketswzQTY/PacketsNum)` and hides the source (`store_visible=false`).

**`StoreSettlement`** (forms 115, menu `btnSettelment`) — stock take. Header `txtSttlementNum` (`settlement.Set_Num`), `dateTimePicker1` (`Set_Date`), `cmbStoreAndExpiry`, `cmbMedicine`, `txtBarcode`, `txtDescription` (`Set_Description`). Grid `dgvItems` columns: `MSE`, `M_Name`, `M_ID`, `S_Name`, `S_ID`, `Expiry`, `Qty`, `QtyPackage`, `QtyUnit`, `CurPackQty`, `CurUnitQty`, `Type`, `Packets_Num`, `Dept`, `ColumnFlag`, `Delete`. Writes `settlement` (`settlement_insert`) and `settlement_details` (`settlement_details_insert`: system qty, unit qty, total-with-unit, and the counted equivalents), then sets `medicinstoreqtyprice.QTY/AllPacketswzQTY` to the counted values and adjusts `medicine` by the difference. Also offers `Notebook` per line.

**`BeginingBalances`** (forms 75) — opening stock: `comboBoxMedicineName`, `comboBoxStore`, `DTExpiration`, `IIPackage`, `IIUnit`, `dbInputAmount`, grid `dgvBalances` (`M_ID`, `M_Name`, `M_Package`, `M_Unit`, `M_Expiry`, `M_StoreID`, `M_Store`, `M_Delete`). Writes `beginig_balance` and updates `medicine`/`medicinstoreqtyprice` (`insert_Begining_Balance`).

**`ItemMovement`** (forms 29) — read-only query screen: `CmbDrug`, `DTFrom`/`DTTo`, `btnShow`, `btnExportExcel`, `btnPrint`, grid `DGVData` over the view `itemmovement`. Columns (verified from the view): `M_ID`, `MedicineName`, `StoreName`, `Expiredate`, `D_DName` (customer or delegate), `Inv_Type` (translated from `bill.TYPE` at query time), `Qty`, `Unit`, `price`, `Date`, `BillDate`, `NUM`, `Name` (user), `mQty`, `mUnit` (current balance). The view is a `union all` of sales / purchases / purchase returns / sales returns joined to `bill`, `billmedical`, `medicine`, `store`, `users`, `customers`.

### 6.9 Cash screens

**`ScreenValues`** — "Total Cash Screen" (forms 100). Read-only panel of label/value pairs (`lblRevenuesAccount`, `lblExportsAccount`, `lblCashValue`, `lblCustVendReceipts`, `lblCustVendPayments`, `lblTotalCashSales`, `lblTotalCashPurchase`, `lblTotalReturnCashSales`, `lblTotalReturnCashPurchase`, `btnExit`). One call: `ScreenValues(UserID)` returning `Total_treasury` (sum `treasury.Tr_Amount` for the user), `Exports` (sum of `export` where type نثريات/مصروفات موظف), `Revenues` (type وارد), customer receipts (`sum(customeraccounts.Credit)`), delegate receipts, customer/delegate payments (Debit), `SalesInvoice` (`sum(Cash_Amount+Visa_Amount)` where `TYPE='فاتوره بيع'`), `PurchaseInvoice`, `ReturnSalesInvoice`, `ReturnPurchaseInvoice`.

**`ScreenTotals`** — "Totals Screen" (forms 99). Date range `DTIFrom`/`DTITo` + `BtnShow`; grid `GPScreenTotals` with labels and `DI` fields for sales cash/defer/visa, return sales cash/defer/visa, purchase cash/defer/visa, return purchase cash/defer/visa, totals and `DITotalProfits` (`lblTotalProfits`). One call: `TotalScreen(s,e)` summing `bill.Cash_Amount/Defer_Amount/Visa_Amount` per TYPE plus `profit_returnedprofit_frombills.Profit`.

**`TreasuryConversions`** (forms 105) — `Cmb_fromtreasury`, `Cmb_totreasury`, `DIAmount`, `txtNotes`, search grid `GVSearch`, bar `ItmNew/ItmSave/ItmExit`. Writes `insert_treasuryconversions`: one `treasuryconversions` row, **two** `treasury_transaction` rows (out of source, into target, both tagged `'treasuryconversions'`), then `update treasury` +/− on both sides.

**`IssuingCheques`** (forms 101) — `txtNo` (`cheques.Ch_Num`), `txtBenf` (`Ch_Delegate`, free text), `DIAmount` (`Ch_Amount`), `dtDueDate` (`Ch_due_date`), `ChkStatus`, grid `DGVCheques` (`Ch_ID`, `Ch_Num`, `Ch_Delegate`, `Ch_due_date`, `Ch_Amount`, user name, confirmed flag), search bar. Writes `Insert_Cheques` + `InsertMonthMax_Cheques` (keeps `cheques_month_amount` current).

**`ChequesScheduling`** (forms 103) — month picker `dtInputMonth`, grid `dgvScheduling` (`Ch_ID`, `Day`, `Benf`, `Amount`, `ChequeNo`), `DIAccountValue`, `btnSave` / `btnSaveWithName`. Writes `Insert_ChequeSchedule` and `cheques_month_amount`.

**`ChequeConfirmation`** (forms 104, menu `btnItm_warning`) — the "cheques alert": lists cheques with `Ch_Confirmed=false and Ch_Visible=true and Ch_Recycle=0` due within the next 2 days, grid `Confirm`/`ChequeNo`/`Benf`/`due_date`/`Amount`, `btnSave` → `Update_ChequeConfirmation` (sets `Ch_Confirmed`, `Ch_Date_Confirm`, `Ch_User_Confirm`). `MainForm` runs the same check on a timer at startup (`Check_Cheques`).

**`ChequesLimits`** (forms 102) — month + `DIAmount` ceiling, grid `DGVLimits`, writes `chequelimit` (`insert_chequelimit` / `Update_chequelimit`).

**`Ash3ar`** — discount / addition notices (forms 58, menu `Notices`): `cmbCompany` (actually a delegate: query joins `delegate` and `company where Case1='متاح'`), `cmbType` (`خصم` discount / `إضافة` addition), `DIAmount`, `date1`, search grid `GVSearch`. Writes `insert_ash3ar` → `ash3ar (Type,Price,Date,Company_ID,U_ID)` **and** a `delegateaccount` row: `Debit` with detail `'دفع'` for one type, `Credit` with `'قبض'` for the other.

**`RecycleBin`** (forms 64) — one screen for all soft deletes: 40 SQL statements, one pair per entity (`customers`, `delegate`, `medicine`, `store`, `company`, `employee`, `users`, `usergroup2`, `pointofsale`, `medicinedepartments`, `drugformula`, `customersgroups`, `pharmacies`), toggling the `*_Recycle` int flag through the `recycle_*` procedures. Deletion is never a physical `DELETE` anywhere in this program.

---

## 7. Reports in this chunk (invoices, returns, treasury, cheques)

All report screens share one shape (verified): a filter block, `btnShow` (`btnSave` on a few), an embedded **CrystalReportViewer** filling the window, and `btnExport` / `btnPDF` / `btnExportExcel` / `btnAnotherOpen` / `BtnExit`. Export uses `saveFileDialog1`/`folderBrowserDialog1`/`openFileDialog1`. Every report also loads `PharmacyName,Phone,Mobile,Address,Logo,LogoBLOB` from `pharmacy` to print the letterhead.

**Display type for every report below: large window containing a Crystal report viewer (print/PDF/Excel export).** Two exceptions are grid+label screens and are noted.

| ID | Report (Ar / En) | Crystal file | Columns (verified from the report's own SQL) | Filters | Totals |
|---|---|---|---|---|---|
| 49 | تقرير الفاتورة / Invoice Report (`BillReport`) | 4 embedded variants (`myReport_Ar/En` … `_1.._4`) | switches by `cmbBillType`: sales invoice, purchase invoice, sales return, purchase return. Sales variant returns: invoice no, date, customer, pay way, net amount, paid, remain, discount %, cash net, user; lines: medicine, expiry MM/YY, selling price, packages, units, store | invoice number `txtBillNum` + bill type | printed by Crystal (gap, see §9) |
| 50 | تقرير المبيعات اليومية / Daily sales (`FormReportDailySales`) | CrystalReportDailySales | `MedicineName`, `M_ID`, `medicine_Type`, `medicine_Units`, `All Quantity`, `Unit`, `Price`, `Name` (user) — per drug, sales minus returns | day or from/to dates, user combo | Crystal |
| 51 | تقرير أجمالى مبيعات / Total Sales (`FormReportTotalSales`) | (dataset only) | `Bill_Num`, `BillDate`, `AmountValue`, `Dis`, `Tax`, `BaidType`, `CustomerName`, `Name`, `Total`, `Header` | day or from/to, user | Crystal |
| 52 | تقرير إجمالى المشتريات / Total Purchases (`FormReportTotalPur`) | CrystalReportTotal_Daily_Sales_Companys | purchase rows (same columns) + company filter | day or from/to, user, company | Crystal |
| 53 | كل المبيعات خلال فترة / All Sales in period (`FormReport_Profit`) | CrystalReportProfitSale | `BillNum`, `BillDate`, `TYPE`, `BaidType`, `Total`, `Dis`, `AmountValue`, `CName`, `Cash_Amount`, `Visa_Amount`, `Defer_Amount`, `Cash_Chk`, `Defer_Chk`, `Visa_Chk` (source view `getbuyinvoices`) | from/to, user, all/cash/credit/visa checkboxes | Crystal |
| 54 | كل المشتريات خلال فترة / All Purchases in period (`FormReport_ProfitPurchase`) | CrystalReportProfitBuy | `GetPurchaseInvoice.*` (same column set) | from/to, user, payment-type checkboxes | Crystal |
| 55 | حساب الخزينة / Treasury Account (`FormReportTreasury_Account`) | CrystalReportTreasury_Account | treasury ledger rows (treasury_transaction) with user and till | from/to, user, till combo (`cmbSalePoint` + `chkSalePoint`) | Crystal |
| 56/111 | تقرير مبيعات إجمالى فى الساعة / Total Sales in hour (`FormReportTotalSalesTime`) | CrystalReportTotal_Daily_Sales2 | `Invoice No.`, `Invoice Date`, `Amount`, `Discount`, `Tax`, `Payment Method`, `Customer Name`, `User Name`, `Total` — with an Arabic caption variant of the same query | from/to, user, `ChkStatus` | Crystal |
| 57 | تقرير الأرباح خلال فتره / Profits within period (`FormReportProfit`) | CrystalReportProfit | `MedicineName`, `Packets`, `unit`, `profit` (sales minus returns per drug) | from/to | Crystal |
| 68/84 | تقرير نقاط البيع / POS Report (`FormReportPOS`) | none — **grid + label screen** | per till: sales `sum(case when BaidType='آجل' then PaidValue else AmountValue end)`, returns, net; labels `lblTotalSales`, `lblTotalReturn`, `lblNetAmount`, fields `DISales`, `DIReturnSales`, `DINet` | from/to, till combo, `ChkPOS` / `ChkWithoutPOs` | **on screen** (verified) |
| 79 | إجمالى المبيعات خلال فترة / Total Sales in Period (`SellReport`) | CrystalSellReport | per day: `qdate`, `TotalA`, `Disc`, `taxx`, `qamount`, `qreturn` | from/to | Crystal |
| 80 | إجمالى المشتريات خلال فترة / Total Purchases in Period (`PurchaseReport`) | CrystalPurchaseReport | per day: same six columns for `TYPE='فاتوره شراء'` | from/to | Crystal |
| 81 | طباعة أمر الشراء / Print Purchase Order (`POrderReport`) | — | purchase order header + lines (from `purchase_bill_order`) | order id | Crystal |
| 82 | تقرير مرتجعات البيع / Returned Sales Invoices (`ReturnedReport`) | CrystalReturnedReport | `ID`, `BaidType`, `AmountValue`, `CustomerName`, `BDate`, `Name` (user), `MedicineName`, `Parcode`, `Pakacge`, `Unit`, price columns | from/to, user | Crystal |
| 89 | تقرير المعاملات / Transactions (`FormReportTransactions`) | TransactionsCrystalReport | transaction ledger rows | from/to, user, till | Crystal |
| 91 | تقرير فواتير المبيعات / All Sales Invoices (`AllSalesInvoicesReport`) | (dataset only) | `CustomerName`, `UName`, `BillNum`, `AmountValue`, `BaidType`, `PaidValue`, `RemainValue`, `BillDate`, `AllowedPeriod`, `MedicineName`, `QTY`, `Price`, `PurshasePriceWZOUTDiscount`, `PType`, `Returned`, `Dis`, `Total` — one row per invoice line, with the returned qty per line | from/to, user, customer | Crystal |
| 92 | تقرير إجمالى المبيعات باليوم / Daily Sales (`SellDetailsReport`) | CrystalSellDetailsReport | per day: `Bdate`, `NetAmount`, `Paid`, `RemainValue` — sales minus returns | from/to | Crystal |
| 93 | تقرير قيمة المرتجعات / Value Of Returns (`Returns_Value`) | CR_Returns_Value | `type`, `Month`, `BillDate`, `Cash`, `Debit` — cash vs credit returns per day for the chosen bill type | month (`DTIMonth`) + `cmbBillType` | Crystal |
| 98 | تقرير ربحية الفواتير / Invoices Profits (`FormReport_InvoiceProfit`) | CR_InvoiceProfit | proc `get_InvoicesProfit`: `Bill_Num`, `BillfullDateTime`, `BaidType`, `Invoice_Profit`, `AmountValue`, `TotalReturn`, `Profit`, `UName` | from/to, user | Crystal |
| 106 | تقرير الشيكات خلال شهر / Cheques in month (`Cheques_Report`) | Cheques_Rpt | cheque rows for the month (`cheques` + `cheques_month_amount`) | month | Crystal |
| 107 | تقرير التحويل بين الخزائن / Treasury Conversion Report (`FormReportConvertTransition`) | CR_ConvertTransition | conversion rows (treasuryconversions) | from/to | Crystal |
| 108 | تقرير تعاملات الخزينه / Treasury Transition (`FormReportTreasuryTransition`) | CR_treasury_transaction | treasury_transaction rows, filtered by treasury | from/to + treasury combo (`CmbTreasury`, list from `treasury` with `'Main Treasury'` translated) | Crystal |
| 120 | تقرير معاملات الفيزا / Visa Transactions (`VisaTransactionsReport`) | proc `report_visatransactions` | visa transactions | from/to + `cmbTransactionType` | Crystal |

**On the totals row specifically.** For the grid screens the totals are verified and on screen (POS report labels; `ScreenTotals`; `ScreenValues`). For the Crystal reports, the aggregate values are computed either in the report SQL (daily/per-drug reports already `SUM(...)` by day) or inside the `.rpt` (a grand-total object in the report footer). I could not open the `.rpt` binaries: they are embedded inside per-form `.resources` streams in the assembly (294 `ManifestResource` rows such as `Pharmacy.Cheques_Report.resources`), and reading the Crystal binary format is outside this pass. **So: for each Crystal report, "totals row exists and sits in the report footer" is inferred from the report design pattern, not verified.** Where the totals must be exact for the rebuild, the query can be re-run with and without `GROUP BY` to reproduce them.

---

## 8. Mechanics worth carrying over, and mechanics to fix

**Carry over (verified behaviour that users will expect):**

1. **Payment split on one invoice.** Cash + credit + visa amounts coexist on one `bill` row with three flags; `PaidValue` is the cash part, `RemainValue` the deferred part, `cus_paid`/`cus_remain` track the customer's settlement of the deferred part. Any redesign that forces one payment method per invoice will break the daily workflow.
2. **Package/unit duality.** Every drug has `PacketsNum` and a `Type`; `AllPacketswzQTY` is the true balance in base units and `QTY` is the derived package count (`CEIL`). Sales can be entered in packages, units, or both. This is the single most pervasive rule in the program: it appears in every stock update, every report column pair (`Packets`, `unit`) and both return screens.
3. **Expiry as a stock dimension.** Stock is keyed by (drug, store, expiry month) in `medicinstoreqtyprice`, and all updates match on `YEAR()/MONTH()` of the expiry, never on the exact date. The store row also carries its own cost price, so the same drug can have different costs per batch.
4. **Parked invoices per tab.** Multiple open invoices, each saved into `sessions_*` shadow tables, restored on tab switch. Cashiers work this way.
5. **Soft delete everywhere** (`*_Recycle` int + `*_visible` bit), with a single Recycle Bin screen. Nothing is ever physically deleted.
6. **Per-group button permissions** (forms + formbuttons + group_permission), not per-user.
7. **Treasury per user, till per store.** `treasury.Tr_U_ID` gives each user a cash box; `pointofsale_Account` gives each till a running cash figure; every money movement writes both a ledger row (`treasury_transaction` with before/after) and the balance.
8. **The shortage notebook** (`notebookshortcomings`) — automatically filled when an item sells out and cleared when it is purchased again. Chemists use this as the reorder list.

**Fix in the new program (all verified defects):**

1. **Stored balances that drift.** `medicine.AllPacketswzQTY`, `medicine.QTY`, `medicinstoreqtyprice.QTY/AllPacketswzQTY`, `treasury.Tr_Amount`, `pointofsale_Account` are all mutated by arithmetic inside procedures, often with `CEIL` rounding and `-1` sentinels (`AllPacketswzQTY=-1` appears in `add_return_purchase_bill_items`), and several branches guard with `case when Type='Unit'`. A single missed branch desynchronises stock forever, and there is no reconciliation job. Derive balances from movements (`billmedical`/`returned_item` + opening balances + stock-take adjustments) instead of storing them.
2. **Two ways to record the same return.** A sales return writes to `returned`/`returned_item` **and** flips `billmedical.Returned_B_ID`; a purchase return decrements stock but also has a `Returned_Count`/`AllOrPart` path in `billmedical`. Reports read different combinations (`returned_item` join vs `Returned_B_ID`), which is why each report re-implements its own "still returnable" arithmetic.
3. **Type discrimination by Arabic string.** `bill.TYPE` / `returned.TYPE` hold Arabic literals (`فاتوره بيع`, `فاتوره شراء`, `فاتوره مرتجع بيع`, `فاتوره مرتجع شراء`, `فاتوره هالك`) and `BaidType` holds `نقدى`/`آجل`/`فيزا`. Any encoding or collation change breaks every query. Replace with enum codes.
4. **Report SQL duplicated per screen.** The same sales-minus-returns arithmetic is re-written in `FormReportDailySales`, `FormReportProfit`, `SellReport`, `SellDetailsReport`, `drugs_profits`, `get_InvoicesProfit` with slightly different rules (some use `BillDate`, some `BillfullDateTime`, some `DATE()` truncation). The rebuild should have one movement view and one set of report views on top of it.
5. **Free-text links.** `cheques.Ch_Delegate` is a varchar name, not a delegate id; `ash3ar.Company_ID` actually stores a delegate id; `store.ResponsibleName` is an int, not a name. These break joins and reporting.
6. **Money as `double`.** `treasury.Tr_Amount`, `pointofsale_Account`, `cheques.Ch_Amount`, `bill.Cash_Amount/Visa_Amount/Defer_Amount` are `double` while `bill.Total` is `decimal(30,3)`. Rounding mismatches are guaranteed. Use `decimal` everywhere in the new schema.
7. **Invoice numbering by `MAX()+1`.** `select ifnull(MAX(Bill_Num+1),1) from bill where TYPE=...` will duplicate numbers under concurrency and after deletions. Use a sequence per document type.
8. **No audit of who changed what.** `user_logs` exists but only logs session-level activity (`Get_userLogs` returns activity + date), and `treasury_transaction` has no reversal link. For a rebuild, add a proper journal with reversal entries.
9. **Mortal invoice semantics.** `add_Returned_Halek` both credits the delegate (`delegateaccount.Credit`) and **increases** `treasury.Tr_Amount` by the invoice value. Worth confirming with the user whether that is intentional compensation from the supplier or a bug.

---

## 9. Gaps and inferences (what a reader should not take as proven)

| # | Gap / inference | Impact |
|---|---|---|
| 1 | **UI captions unreadable** — `.lang` packs are encrypted; only keys (`FormSales_lblInvoice` etc.) and control names are visible | Field *labels* on screen are inferred from control names and SQL. The Arabic wording used by the vendor must be taken from a running installation, not from these files |
| 2 | **Menu button → form class binding is inferred** from control names, except where the class name equals the control name (`sellBill`→`FormSales`, `PurBill`→`PurBill`) | If exact mapping matters, run the app or decode `MainForm` handler delegates |
| 3 | **Crystal `.rpt` internals not parsed** (embedded in `.resources` streams) | Report column captions, totals row and grouping are inferred from the SQL datasets, not read from the report |
| 4 | **Window sizes / popup vs window** not measured for the transaction screens (client-size extraction succeeded only for 7 startup forms: `Login` 479×320, `SplashScreenForm` 705×387, `TrialMessageBox` 755×188, …) | "Large window" vs "popup" for the transaction screens is inferred from the control inventory (grid + 3 payment tabs + toolbar = large) |
| 5 | **Dead variants** `NewFormSales`, `NewSales`, `FormSalesOrder`, `ReturnedBuy` (0 members) exist in the assembly but not in `forms` | Do not treat them as shipped features without checking a live install |
| 6 | **Report staging tables** `purchasebillorder`, `halek`, `daily_sales`, `minneed_count`, `medicine_dep`, `debit_internalquery`, `credit_internalquery` are all-columns-`tinyint` tables — the artifact of `CREATE TABLE … SELECT` report scaffolding, not real data model | They should not be migrated; they are report staging |
| 7 | **The MySQL data files** (`PharmaCareDB/data/pharmacy/*.ibd`) were not opened; row counts in the dump's `AUTO_INCREMENT` values are the only volume evidence (e.g. `bill` next id 12,461, `billmedical` 49,623, `treasury_transaction` 741, `customers` 8, `medicine` 51) | The shipped DB looks like a demo/small dataset, not a production copy |
| 8 | **`.exe` string heap has no Arabic UI text** (0 matches) — all Arabic in the app comes from the `.lang` packs or from SQL literals | Confirms localisation is data-driven, and confirms the labels cannot be recovered from the binary |

**Suggested follow-ups for the rebuild team:** (a) ask the user to run PharmaCare once and screenshot the 8 transaction screens so captions can be captured; (b) treat `bill`/`billmedical` + `returned`/`returned_item` as the movement ledger and derive all balances; (c) keep the package/unit and expiry-batch model, but as explicit columns (`qty_base`, `units_per_pack`) rather than `CEIL()` arithmetic.
