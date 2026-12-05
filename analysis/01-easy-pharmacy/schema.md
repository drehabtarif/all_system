# Easy Pharmacy (الصدارة 1) — Database Schema Analysis

**Program folder:** `Easy Pharmacy/`
**Vendor (verified):** Advanced Information Technology (backup headers show install path `D:\Program Files (x86)\Advanced Information Technology\Easy Pharmacy\Data\`)
**App tech (verified):** VB6 (`MSVBVM60.DLL`, `EasyPharmacy.exe` PE32) + ADO with `MSDataShape`/`SQLOLEDB` against SQL Server. Connection string in exe: server `AITSERVER\SERVER` (also `EHAB\SQLEXPRESS`, `MASTER-PC\SERVER` seen in backups), database **`AITPharma`**, user `sa` (password hardcoded in exe — noted, not repeated here).
**Sources used:** `Data/Pharmatrackerp_Backup.bak` (SQL Server backup from `EHAB\SQLEXPRESS`, DB AITPharma, logical files PharmaStores / AITPharma_log.LDF), `backup.Bak` (same DB backed up from `MASTER-PC\SERVER` — identical object DDL), `EasyPharmacy.exe` string/SQL extraction, `Help.pdf` (Arabic user manual, 11k lines). All work read-only on repo copies; no database was restored or modified.

**Evidence legend:**
- **[V]** verified — read directly from backup catalog rows (PK/FK/DF/IX names, syscomments text) or exe-embedded SQL/DDL.
- **[I]** inferred — from naming conventions, manual text, or mirrored temp-table DDL.

---

## 1. Architecture (how this DB is actually used) [V]

This is **not** a stored-procedure-driven database. The VB6 app does the work:

1. **Runtime-created, machine-suffixed objects.** The app creates per-workstation tables/views/procs named `<Object><MACHINENAME>`: `SalesStockReportEHAB`, `SalesStockReportMASTERPC`, `SalesStockReportPHARMACY`, `StockReportTemp*`, `ItemAnalysisSalesTemp*`, `ItemAnalysisAfterTemp*`, `ItemAnalysisIncomTemp*`, `StoreTransactionstmp*`, `CSSheet*`, `TempIPT*` (incl. `TempIPTDESKTOPPDL7VUK`), `TBoxSheetBefore*`, `TBoxSheetPeriod`, `TBoxSheetExplain*`, `Toto*`, `tblCSWorkingList*`, `tblStateCSABalanceList*`, `tblStateCSListInfoReport*`, `tblStateLastInfo*`, `tblStateRCAll*`/`tblStateRCIn*`, `tblStateSalesAll*`/`tblStateSalesIn*`, `tmpOrderReportA`, views `vwGetCSAccountsBeforeDate1<PC>`, `vwGetCSAccountsBetweenDate1<PC>`, `vwGetCSAnalysisBefore<PC>`, `vwGetCSAnalysisBetween<PC>`, procs `usp_TempItemsDeletedFromInvoices<PC>`, `usp_IHSalesCSV<PC>`. Machine names seen in this DB: **EHAB, MASTERPC, PHARMACY, AITSERVER, DESKTOPPDL7VUK** → multi-PC network install, 5 workstations have run reports.
2. **Runtime-created procs with `WITH ENCRYPTION`.** The exe contains `Create Procedure usp_IDFISSelect ... WITH Encryption As Select * From StoresOutToCustomerDetails Where ID Not IN (...)` and similar. Permanent server-side code is encrypted; its text is not recoverable from the backup (only the 25 runtime, non-encrypted objects were readable).
3. **Reporting = materialize into temp tables, then SHAPE.** The exe holds `CREATE TABLE` DDL for the temp tables (exact types below), fills them via `Insert Into ... Select ...`, then binds VB6 DataEnvironment `SHAPE {SELECT ...} APPEND (...)` commands (MSDataShape) for the report grids/prints. Reports therefore show a snapshot; the temp tables linger in the DB after the run.
4. **Embedded admin credentials, `sa` login.** The app connects as `sa`; all permission logic lives in the `User_Accounts` table (~100 bit flags), not in SQL Server security.

**Consequence for a rewrite:** balances are *derived in SQL the app generates*, not maintained by triggers. Everything below about totals comes from those embedded queries.

---

## 2. Table inventory [V names; grouped by domain]

Legend for keys: PK name `PK_<table>` present in backup; FK names `FK_<child>_<parent>` present in backup. `lk*` = lookup/DDL table.

### 2.1 Item catalog
| Table | Purpose | Keys [V] |
|---|---|---|
| `Items` | Item card (صنف) | PK; FK→lkCompany, lkItemsGroups, lkItemsMedGroups, lkPlaces |
| `ItemsUnits` | Sellable units per item (علبة/شريط/قرص) with factors | PK; FK→Items, lkUnits |
| `ItemsMaterials` | Active-ingredient composition | PK; FK→Items, lkEffMaterials |
| `ItemsDose`, `ItemsDoseText` | Dosage text per item (`ItemsDoseText.IsDefault` flag) | PK; FK ItemsDoseText→Items |
| `ItemsSuppliers` | Item↔supplier mapping w/ `IsSpecial`, `RankID` | PK; FK→Items, ClientsSupplier |
| `ItemsTax` | Item tax rows | PK; FK→Items |
| `AssemblyItems` | Compound/kit composition (أصناف مجمعة) | PK; FK→Items, lkAssembly |
| `WantedItems` | Wish/order list (نواقص) | PK |
| `ItemsDeletedFromInvoices` | **Audit table**: lines deleted from invoices | PK |

### 2.2 Parties
| Table | Purpose | Keys [V] |
|---|---|---|
| `ClientsSupplier` | Customers AND suppliers in one table | PK; FK→lkCity, lkClientSupplierType, lkDiscountType |
| `Employees` | Staff | PK; FK→lkCity, lkJobs, lkMarital, lkMilitary |
| `RefDoctors` | Referring doctors | PK; FK→lkDoctorsSpecial |
| `User_Accounts` | App users + permission flags | PK |

### 2.3 Inventory movement (master + detail pairs)
| Master | Detail | Screen (manual) | Keys [V] |
|---|---|---|---|
| `StoreIncomingMaster` | `StoreIncomingDetails` | فاتورة الوارد (purchase invoice) | M: FK→ClientsSupplier, Employees, User_Accounts, lkStores. D: FK→StoreIncomingMaster, Items, ItemsUnits, lkStores |
| `StoresOutToCustomer` | `StoresOutToCustomerDetails` | فاتورة البيع (sales invoice) | M: FK→ClientsSupplier, Employees, RefDoctors, User_Accounts, lkDiscountType, lkStores. D: FK→StoresOutToCustomer, Items, ItemsUnits, lkStores |
| `StoreIncomingMasterReturnCustomer` | `StoreReturnCustomerDetails` | مرتجع العملاء (customer returns) | M: FK→ClientsSupplier, RefDoctors, lkReasonsRC. D: FK→master, Items, ItemsUnits, lkStores |
| `StoresReturnToSuppliersMaster` | `StoresReturnToSuppliersDetails` | مرتجع الموردين (supplier returns) | M: FK→ClientsSupplier, User_Accounts, lkReasonsRS. D: FK→StoreIncomingMaster(!), StoresReturnToSuppliersMaster, Items, ItemsUnits, lkStores |
| `StoreIncomingMasterInterchange` | `StoreInterchangeDetails` | حركة الأصناف بين المخازن (inter-store transfer) | M: (StoreFrom_ID/StoreTo_ID→lkStores). D: FK→master, Items, ItemsUnits, lkStores; has `InOut` direction column |
| `StoresDamagedItems` | `StoresDamagedItemsDetails` | هالك وتالف (damaged/expired write-off) | M: FK→Employees, User_Accounts, lkStores. D: FK→master, Items, ItemsUnits, lkStores |
| `StoreItemsBalanceChange` | — (flat) | تعديل أرصدة الأصناف / الأرصدة الافتتاحية (stock adjustment) | FK→Items, ItemsUnits, Employees, User_Accounts, lkStores |
| `StoreTransactions` | — (flat) | **Unified movement ledger** (see §5.3) | FK→Items |
| `OrderMaster` | `OrderDetails` | طلبية شراء / طلبية بيع (orders) | M: FK→ClientsSupplier, Employees, RefDoctors, User_Accounts, lkOrderType, lkStores. D: FK→OrderMaster, Items, ItemsUnits |

### 2.4 Money
| Table | Purpose | Keys [V] |
|---|---|---|
| `ClientsSupplierAccounts` | **Customer/supplier ledger (the accounting core)** | PK; FK→ClientsSupplier, Employees, User_Accounts, lkCSTransTypes, lkCashBox, lkStores, lkTransactionType |
| `CashBoxInOut` | Treasury in/out (حركة الخزينة صادر/وارد) | PK; FK→Employees, User_Accounts, lkBoxInOutItems, lkCashBox, lkStores |
| `CashBoxTransfer` | Transfers between treasuries | PK; FK→User_Accounts, lkBoxTransferType |
| `CashBoxValues` | Daily physical cash count (جرد الخزينة الفعلي) | PK; FK→Employees, lkCashBox |
| `Expenses` | Expenses (مصروفات) | PK; FK→Employees, User_Accounts, lkCashBox, lkExpensesItems, lkStores |
| `EmployeeSalaries` | Salary payments (مرتبات) | PK; FK→Employees, User_Accounts, lkCashBox, lkSalaryItems, lkStores |
| `ServiceTrans` | Extra services sold (خدمات: قياس ضغط، وزن…) | PK; FK→ClientsSupplier, Employees, User_Accounts, lkServices |
| `CheckTrans` | Cheques (حركة الشيكات) | PK; FK→ClientsSupplier, Employees, User_Accounts, lkBanks |

### 2.5 Lookups (`lk*`) [V from PK/FK names]
`lkStores`, `lkUnits`, `lkCompany`, `lkCity` (FK→lkState), `lkState`, `lkCountry`, `lkItemsGroups`, `lkItemsGroupsUnits` (FK→lkItemsGroups, lkUnits), `lkItemsMedGroups`, `lkEffMaterials`, `lkPlaces`, `lkJobs`, `lkMarital`, `lkMilitary`, `lkSalaryItems`, `lkExpensesItems`, `lkServices`, `lkCashBox`, `lkBoxInOutItems`, `lkBoxTransferType`, `lkCSTransTypes`, `lkTransactionType`, `lkClientSupplierType`, `lkDiscountType`, `lkDoctorsSpecial`, `lkDrugDose` (+`lkDrugDose2`…`lkDrugDose6`), `lkOrderType`, `lkPaymentType`, `lkPermissionTypes`, `lkReasonsRC` (customer-return reasons), `lkReasonsRS` (supplier-return reasons), `lkStaticItems`, `lkStatics` (FK→lkStaticItems, lkStores), `lkBanks`, `lkMyCompany` (pharmacy's own data), `lkAssembly`.

### 2.6 Config / other
`Options` (program settings, ~60 columns incl. print/barcode defaults), `Labels` (barcode label sizes `LabelWidth`/`LabelHeight`), `sysdiagrams` (SSMS diagram table).

### 2.7 Per-machine runtime tables (report materialization) [V]
See §1. These are created by the app with full DDL embedded in the exe, e.g.:
```sql
CREATE TABLE [SalesStockReport<PC>] (
  [Item_Name] [nvarchar](80) NULL, [Qty] [float] NULL,
  [Price] [float] NULL, [Total_price] [float] NULL )   -- + PK + IX on Item_Name
CREATE TABLE [StockReportTemp<PC>] ( [Item_ID] [int] NOT NULL, [Item_Count] [float] NULL )
CREATE TABLE [TBoxSheetBefore<PC>] ( [TotalBefore] [float] NULL )
CREATE TABLE [TBoxSheetPeriod]      ( [TotalPeriod] [float] NULL )
CREATE TABLE [TBoxSheetExplain<PC>] ( [TrDate] [nvarchar](60) NULL, [BoxValue] [float] NULL, [CurrentValue] [float] NULL )
CREATE TABLE [ItemAnalysisAfterTemp<PC>] ( [ID] [bigint] IDENTITY(1,1) NOT NULL,
  [Item_ID] [int] NULL, [Qty] [real] NULL, [InFlag] [nvarchar](15) NULL, ... )
CREATE TABLE ItemsTransByDay ( ID int PRIMARY KEY, ... )  -- + ItemsTransByDayQty
```

---

## 3. Column-level detail

### 3.1 Invoice masters — verified types from the app's own temp-table DDL [V]
The exe creates `StoreIncomingMasterTmp` / `StoreTransactionsTmpIncoming` as copies of the permanent tables, so these column types are verified for the tmp tables and near-certain for the permanent ones (marked [I] where only mirrored):

**StoreIncomingMaster** (purchase invoice header) — maps to فاتورة الوارد fields:
| Column | Type [V from tmp DDL] | Screen field (manual) |
|---|---|---|
| ID | int NOT NULL (PK) | رقم الفاتورة |
| TrDate | datetime NULL DEFAULT getdate() | تاريخ الفاتورة |
| TrTime | datetime NULL | وقت |
| InvoiceID | nvarchar(35) | رقم فاتورة المورد |
| Supplier_ID | int | المورد (combo → ClientsSupplier) |
| Employee_ID | int | الموظف/المندوب |
| AgentName | nvarchar(80) | اسم مندوب المورد |
| TotalInvoice | real | إجمالي الفاتورة |
| TotalPayed | real | المدفوع |
| Notes | nvarchar(500) | ملاحظات |
| User_ID | int | المستخدم |
| Tax | real DEFAULT 0 | الضريبة |
| TaxPercent | real DEFAULT 0 | نسبة الضريبة |
| AddDiscount | real DEFAULT 0 | خصم إضافي |
| Store_ID | int DEFAULT 1 | المخزن |
| S_Balance | real DEFAULT 0 | رصيد المورد قبل الفاتورة |
| S_BalanceAfter | real DEFAULT 0 | رصيد المورد بعد الفاتورة |
| CS_Serial | smallint DEFAULT 0 | مسلسل كشف الحساب |
| FirstDate/FirstTime, LastDate/LastTime, LastUser_ID | datetime/int [V from exe SQL] | audit: created / last-modified |
| IsLocked | bit [I from DF name] | قفل الفاتورة |

**Detail rows** (StoreIncomingDetails; mirrored by StoresOutToCustomerDetails, StoreReturnCustomerDetails, StoresDamagedItemsDetails, StoresReturnToSuppliersDetails with small deltas) [V from tmp DDL]:
| Column | Type | Notes |
|---|---|---|
| ID | bigint IDENTITY(1,1) PK | |
| Master_ID | int | FK to master |
| Item_ID | int | FK Items |
| Qty | real | كمية بالوحدة المباعة |
| UnitPrice | real | سعر الوحدة |
| Discount | real | خصم % |
| DiscountPro | real | خصم إضافي (promo) |
| Tax | real | ضريبة |
| Bonus | real | بونص (قطع مجانية) |
| ExpireDate | datetime | تاريخ الصلاحية |
| Unit_ID | int | FK lkUnits/ItemsUnits |
| Store_ID | smallint | |
| UnitFactor | real | معامل الوحدة المختارة |
| DefaultFactor | real | معامل الوحدة الأساسية |
| PrevStock | float | **snapshot** of stock before posting |
| BuyPrice | real | (sales details) سعر الشراء وقت البيع — for profit |
| FractionQty | real | (returns/adjustments) كسر وحدة |

### 3.2 Items [V column names from exe SELECT + DF constraints; types inferred]
`ID int PK` · `Code` (كود الصنف) · `Name nvarchar` (الاسم العربي) · `NameE nvarchar` (الاسم الإنجليزي) · `Price real` · `DiscountIN real` · `CompDiscount` · `Enabled bit` · `MaxSale` · `MaxLimit` · `DemandLimit` (حد الطلب) · `PriceInAvg` · `Group_ID→lkItemsGroups` · `Company_ID→lkCompany` · `Place_ID→lkPlaces` · MedGroup FK→lkItemsMedGroups · flags (bit): `ISTabled` (مدرج بجدول), `Rare`, `ImportantItem`, `HasExpired`, `IsLocal`, `IsAccessory`, `IsBarcode`, `IsDose`, `NoDiscount`, `MaxDiscountIN`.

### 3.3 ClientsSupplier (عملاء + موردون) [V names from DF/FK; types inferred]
`ID int PK` · `Name` · `ClientSupplier int→lkClientSupplierType` — exe uses values **1 = مورد, 2 = عميل, 3 = كلاهما** (filters `ClientSupplier = 1`, `IN (1,3)` etc.) · `Type_ID→lkDiscountType` · `City_ID→lkCity` · `Address, Tel, Mobile, Fax, Email, Zip, Notes` · `Enabled bit` · `IsDelivery bit` · `TrustLimit` (حد الأمان/الائتمان — exe: `vwClientSuppliersAccountsTotals.Total < -1 * ClientsSupplier.TrustLimit`) · `MonthFinancialStrat` · opening balance fields (inferred).

### 3.4 ClientsSupplierAccounts (ledger) [V names]
`ID` · `TrDate` · `CS_ID→ClientsSupplier` · `Amount` · **`InOut`** — direction flag; exe joins it to `lkTransactionType.ID` and balance math (§5.1) proves values include **1** (negative effect) and **3** (positive effect) · `Master_ID` (invoice ref) · `Invoice_Type` · `Store_ID→lkStores` · cashbox FK `lkCashBox` · `CSTransType→lkCSTransTypes` · `Employee_ID` · `User_ID` · `AgentName` · `Notes` · `BalanceBefore` (snapshot) · `OutSideCSA`.

### 3.5 Cash / expenses [V names]
- `CashBoxInOut`: ID, TrDate, Box_ID→lkCashBox, Item_ID→lkBoxInOutItems, Amount, InOut, Employee_ID, User_ID, Store_ID, Notes.
- `CashBoxTransfer`: ID, TrDate, Amount, Type→lkBoxTransferType, User_ID, Notes.
- `CashBoxValues`: ID, TrDate, Box_ID→lkCashBox, **Box_Value** (الرصيد الفعلي المعدود), Employee_ID.
- `Expenses`: ID, TrDate, Item_ID→lkExpensesItems, Amount, CashBox, Store_ID, Employee_ID, User_ID, Notes.
- `EmployeeSalaries`: ID, TrDate, Employee_ID, SalaryItem→lkSalaryItems, Amount, CashBox, Store_ID, User_ID.
- `ServiceTrans`: ID, TrDate, CS_ID, Service_ID→lkServices, Amount, Employee_ID, User_ID, **BalanceBefore** (snapshot).
- `CheckTrans`: ID, TrDate, CS_ID→ClientsSupplier, Bank_ID→lkBanks, Amount, Status, Employee_ID, User_ID.

### 3.6 StoreTransactions — unified movement ledger [V existence + columns; role inferred]
Columns seen in exe SQL: `Master_ID, Item_ID, Qty, UnitPrice, Discount, Tax, Bonus, Notes, InOut, InFlag, Store_ID, ExpireDate`. The exe filters `InOut = 3 AND InFlag = 1` for purchases, `InOut = 1 AND InFlag = 7` for sales, and `SUM(Qty)` grouped by item for sales reports. It is joined to the invoice masters on `Master_ID`. **It duplicates the detail tables as one flat journal so item-history and stock reports run one query.** An `FK_StoreTransactions_Items` constraint name exists in the backup → it is a base table, not a view. [I] It is maintained by the app (no triggers seen).

### 3.7 ItemsDeletedFromInvoices (deletion audit) [V from proc text]
`ID, Master_Id, TrDate, TrTime, RealDate, RealTime, Item_Id, Qty, UnitFactor, DefaultFactor, Price, Discount, DiscountPro, Bonus, InFlag, MacName, User_Id` (+ joined Items.Name/NameE, User_Accounts.User_Name, Employees.Name at report time). **MacName** = workstation that deleted. This is how the program answers "who deleted what from an invoice" — the report form is `frmItemsDeletedFromInv`.

### 3.8 User_Accounts [V names from ~100 DF constraints]
`ID, User_Name, Employee_ID→Employees, Admin, Enabled, DefaultBox_ID→lkCashBox, CSAPaymentPeriod, InvoiceOpen_Days, RetCust_Days, EditItemLimit, ExcedSalesLimit, ExcedIncomRatio` + three permission families, each a bit column:
- **`Can*`** (capabilities): CanChangeBox, CanChangeDoctor, CanChangeEmployee, CanChangeStore, CanChangeStoreInInterchange, CanExceedAddDiscount, CanLeaveMoney, CanMakeAddDiscount, CanSaleDrugItems, CanSaleRareItems, CanSalesExpire, CanSeeBoxValInCofferClose, CanSeeItemStock, CanSeePublicAcc, CanSeeSuppAcc, ChangeDate, ChangeDateInBoxReport, ChangeSalePrice, ChangeSalesDiscount, CofferCloseOption, DBMaintenance, EnableSalesLimits, RestoreDB, SeeClientStatistics, SeeFinancReport, SeeItemDiscInInter, SeePastCSInvoices, UnLockInvoice, WritePaidInvocie.
- **`F*`** (menu/form access): FAssets, FAssetsItems, FBanks, FBoxValue, FCSAPaymentTo, FCSAReceivedFrom, FCheckTrans, FCofferCloseDay, FContactTypes, FDoctorsSpecials, FDropCSAAcc, FDropData, FEffMaterial, FInvoiceIncom, FItemManagment, FItemSupplier, FItemsDoseText, FItemsMaterials, FItemsMedGroups, FItemsUnits, FLabelSettings, FPermissionForms, FPermissionReports, FPlaces, FPrintBarCode, FRefDoctor, FSalesNewOnly, FServiceTrans, FServices, FUnits, FUnitsErrors, FWantedItemsManag, FAssemblyItems, FAddWantedItem (+City/Clients/Company/Employees/Expenses/… ).
- **`Report*`** (report access): ReportBalance, ReportBoxValue, ReportCSASheet, ReportCSAccounts, ReportCSFollowUp, ReportCSScores, ReportCanSeeFinancialItems, ReportCashBox, ReportCashBoxExp, ReportContract, ReportDaily, ReportDailyTransS, ReportDeletedItems, ReportDemand, ReportExpenses, ReportHistory, ReportIncoming, ReportIncomingComparison, ReportInvoices, ReportItemFinished, ReportItemNoSales, ReportItemsConflicts, ReportMoneyTrans, ReportOrders, ReportOrdersSalesPrint, ReportProfits, ReportProfitsInv, ReportProfitsItems, ReportReasonsRCStat, ReportReasonsRSStat, ReportReturnCustomer, ReportReturnSuppliers, ReportSalary, ReportSales, ReportSalesStatHours, ReportSalesStock, ReportStocking, ReportStockingExDate, ReportSuppSheet, ReportHistory.
This table *is* the permission matrix for every screen and report below.

---

## 4. Relations (foreign keys) [V — all from FK constraint names in backup]

```
Items → lkCompany, lkItemsGroups, lkItemsMedGroups, lkPlaces
ItemsUnits → Items, lkUnits
ItemsMaterials → Items, lkEffMaterials
ItemsDoseText → Items ;  ItemsSuppliers → Items, ClientsSupplier ;  ItemsTax → Items
AssemblyItems → Items, lkAssembly
OrderDetails → OrderMaster, Items, ItemsUnits
OrderMaster → ClientsSupplier, Employees, RefDoctors, User_Accounts, lkOrderType, lkStores
StoreIncomingDetails → StoreIncomingMaster, Items, ItemsUnits, lkStores
StoreIncomingMaster → ClientsSupplier, Employees, User_Accounts, lkStores
StoresOutToCustomerDetails → StoresOutToCustomer, Items, ItemsUnits, lkStores
StoresOutToCustomer → ClientsSupplier, Employees, RefDoctors, User_Accounts, lkDiscountType, lkStores
StoreReturnCustomerDetails → StoreIncomingMasterReturnCustomer, Items, ItemsUnits, lkStores
StoreIncomingMasterReturnCustomer → ClientsSupplier, RefDoctors, lkReasonsRC
StoresReturnToSuppliersDetails → StoresReturnToSuppliersMaster, StoreIncomingMaster(!), Items, ItemsUnits, lkStores
StoresReturnToSuppliersMaster → ClientsSupplier, User_Accounts, lkReasonsRS
StoreInterchangeDetails → StoreIncomingMasterInterchange, Items, ItemsUnits, lkStores
StoresDamagedItemsDetails → StoresDamagedItems, Items, ItemsUnits, lkStores
StoresDamagedItems → Employees, User_Accounts, lkStores
StoreItemsBalanceChange → Items, ItemsUnits, Employees, User_Accounts, lkStores
StoreTransactions → Items
ClientsSupplierAccounts → ClientsSupplier, Employees, User_Accounts, lkCSTransTypes, lkCashBox, lkStores, lkTransactionType
ClientsSupplier → lkCity, lkClientSupplierType, lkDiscountType
CashBoxInOut → Employees, User_Accounts, lkBoxInOutItems, lkCashBox, lkStores
CashBoxTransfer → User_Accounts, lkBoxTransferType ; CashBoxValues → Employees, lkCashBox
Expenses → Employees, User_Accounts, lkCashBox, lkExpensesItems, lkStores
EmployeeSalaries → Employees, User_Accounts, lkCashBox, lkSalaryItems, lkStores
ServiceTrans → ClientsSupplier, Employees, User_Accounts, lkServices
CheckTrans → ClientsSupplier, Employees, User_Accounts, lkBanks
Employees → lkCity, lkJobs, lkMarital, lkMilitary
RefDoctors → lkDoctorsSpecial
lkCity → lkState ; lkItemsGroupsUnits → lkItemsGroups, lkUnits ; lkStatics → lkStaticItems, lkStores
```
Note: `StoresReturnToSuppliersDetails → StoreIncomingMaster` — a supplier return references the **original purchase invoice** it returns against. [V]

---

## 5. How balances and totals are computed

### 5.1 Customer/supplier balance — DERIVED [V]
From the runtime view text recovered verbatim from the backup:
```sql
SELECT ISNULL(ABS(ROUND(SUM(ClientsSupplierAccounts.Amount * (ClientsSupplierAccounts.InOut - 2)), 2)), 0) AS TotalABS,
       ISNULL(ROUND(SUM(ClientsSupplierAccounts.Amount * (ClientsSupplierAccounts.InOut - 2)), 2), 0) AS Total,
       CASE WHEN SUM(Amount*(InOut-2)) > 0 THEN N'دائن'   -- creditor
            WHEN SUM(Amount*(InOut-2)) = 0 THEN N'خالص'   -- settled
            WHEN SUM(Amount*(InOut-2)) < 0 THEN N'مدين'   -- debtor
       END AS Balance_Name, ClientsSupplier.ID
FROM ClientsSupplierAccounts LEFT JOIN ClientsSupplier ON CSA.CS_ID = ClientsSupplier.ID
WHERE TrDate < @d AND Store_ID = @s GROUP BY ClientsSupplier.ID
```
- Balance is a **running SUM over the whole ledger**, always recomputed. `InOut-2` maps 1→−1, 3→+1.
- Credit-limit check: `vwClientSuppliersAccountsTotals.Total < -1 * ClientsSupplier.TrustLimit`.
- The exe also references `vwClientSuppliersAccountsTotals` (CS_ID, Total) and per-period variants `vwGetCSAccountsBetweenDate*`, `vwGetCSAnalysisBefore/Between*`.

### 5.2 BUT invoice/ledger rows also STORE balance snapshots [V]
`StoreIncomingMaster.S_Balance / S_BalanceAfter`, `StoresOutToCustomer.C_Balance / C_BalanceAfter`, `StoresReturnToSuppliersMaster.S_Balance / S_BalanceAfter`, `StoreIncomingMasterReturnCustomer.C_Balance / C_Balance_After`, `ClientsSupplierAccounts.BalanceBefore`, `ServiceTrans.BalanceBefore`. These are written by the app at posting time for display on the invoice ("رصيد قبل/بعد") and are **not** recomputed later.

### 5.3 Stock quantity — DERIVED with stored snapshots [V]
Every report recomputes stock from movements with the unit-conversion formula **`Qty * UnitFactor / DefaultFactor`** (verified in exe SQL for every movement type):
```
Incoming (purchase)  : + SUM((Qty + Bonus) * UF/DF)
Sales                : − SUM(Qty * UF/DF)
Customer return      : + SUM(Qty * UF/DF)
Supplier return      : − SUM((Qty + Bonus + FractionQty*UF/DF …))
Damaged              : − SUM(Qty * UF/DF)
Interchange          : + SUM((InOut-2) * Qty * UF/DF)      -- InOut 1/3 = out/in per store
Balance change       : + SUM(NewCount − OldCount + FractionQty * UF/DF)
```
`StoreItemsBalanceChange` stores both `OldCount` and `NewCount` (تعديل أرصدة / جرد), so an adjustment is itself a movement row — opening balances (الأرصدة الافتتاحية) are entered through this same table. Details rows snapshot `PrevStock` (stock before the line posted) [V], display-only.
`StoreTransactions` (§3.6) is the flattened journal the reports actually scan: item-history report unions `WHERE InOut=3 AND InFlag=1` (purchases) with `WHERE InOut=1 AND InFlag=7` (sales), and stock-vs-sales report (`usp_TempISSFill`) compares `SalesStockReport.Qty > StockReportTemp.Item_Count`.

### 5.4 Cash box (treasury) — DERIVED [V]
`frmReportBoxSheet` flow verified in exe: per cashbox, `TotalBefore` (all `CashBoxInOut` ± `InOut` before date) + `TotalPeriod` (within period) are materialized into `TBoxSheetBefore/Period` temp tables, then `TotalNet = TotalPeriod`, `CurrentValue = TotalBefore + TotalPeriod`; compared against `CashBoxValues.Box_Value` (the physical count) in تقرير جرد الخزينة. Expenses/salaries/CSA rows carry a `CashBox` column so they hit the same box.

### 5.5 Invoice totals — STORED on the master, recomputed in reports [V]
`TotalInvoice`, `TotalPayed` stored on masters; detail math verified from exe: line total after discount `Qty * (UnitPrice - Tax) * (100 - Discount)/100`, tax per line `(Bonus + Qty) * Tax`. Remainder shown as `TotalInvoice - TotalPayed`. سداد الفواتير (invoice settlement) screen exists so payments after the fact update `TotalPayed` instead of editing the invoice.

### 5.6 What breaks on delete / backdated edits [V mechanisms + I impact]
1. **Snapshot columns go stale.** `*_Balance` / `*_BalanceAfter` / `BalanceBefore` / `PrevStock` on later rows are not recalculated when an earlier invoice is edited, deleted, or inserted backdated. Derived reports stay correct; printed invoices and account sheets show the old numbers. The exe has `sp_StoreIncomingMasterUpdate @LastDate @LastTime` etc. — only audit timestamps are bumped, not the chain.
2. **Three write paths must stay in sync.** Posting an invoice touches master+detail, `StoreTransactions` journal, and `ClientsSupplierAccounts` (+`CashBoxInOut` when paid). No triggers were observed [V]; if any path fails or a row is deleted directly, stock and balances silently disagree until a full derived recompute.
3. **Deletion is logical-ish, but of the audit kind:** deleted invoice lines are copied to `ItemsDeletedFromInvoices` (with MacName/User) then removed; the exe builds `usp_IDFISSelect ... WITH ENCRYPTION As Select * From StoresOutToCustomerDetails Where ID Not IN (...)` to diff what vanished. Deleting whole invoices is permission-gated (`FDropData`, `FDropCSAAcc`, `UnLockInvoice`, `IsLocked` flags).
4. **Backdated entry ordering:** views filter `TrDate < @date` with `Order By TrDate Asc, ID Asc` — a backdated row reorders history; since balances are derived, reports remain right, but stored `BalanceBefore` chains on later `ClientsSupplierAccounts` rows become wrong.
5. **Unit edits:** quantities are stored as `Qty * UnitFactor / DefaultFactor` per row; changing an item's unit factors in `ItemsUnits` does not rewrite history (history carries its own factor copy — good), but editing the **row's own** factors breaks every derived stock figure.
6. **Per-machine temp tables** accumulate as leftovers (this DB has 5 machines' worth) — report collision risk if two PCs share a machine name, and DB bloat.

---

## 6. Screens (forms) — inventory and mapping

163 VB6 forms found in the exe [V names]. Manual [V] describes: main window = MDI with menu bar, toolbar, status bar, and the **sales invoice screen permanently docked** (it opens by default for every user who has the right; screen resolution 1280×768). All invoice screens share one data-entry pattern (manual: "طريقة إدخال البيانات واحدة فى معظم الشاشات").

### 6.1 Core transaction screens (large windows, header + grid + footer)
| Screen (form) | Type | Writes to | Key fields → columns |
|---|---|---|---|
| فاتورة البيع `frmSalesStoreToCustomer` / `frmFullInvoice` | large window, docked | StoresOutToCustomer(+Details), StoreTransactions, ClientsSupplierAccounts | customer combo→Customer_ID; doctor→Doctor_ID; grid rows: item→Item_ID, qty→Qty, unit→Unit_ID, price→UnitPrice, disc%→Discount, bonus→Bonus, expire→ExpireDate; footer: إجمالي→TotalInvoice, مدفوع→TotalPayed, رصيد قبل/بعد→C_Balance/C_BalanceAfter |
| فاتورة الوارد `frmIncoming` (+`frmIncomingAcc` accessory variant) | large window | StoreIncomingMaster(+Details), StoreTransactions | supplier→Supplier_ID, رقم فاتورة المورد→InvoiceID, مندوب→AgentName, ضريبة→Tax/TaxPercent, خصم إضافي→AddDiscount, رصيد→S_Balance/S_BalanceAfter; grid as above + شراء→UnitPrice |
| مرتجع العملاء `frmStoresReturnCustomers` | large window | StoreIncomingMasterReturnCustomer + StoreReturnCustomerDetails | سبب المرتجع→lkReasonsRC, C_Balance/C_Balance_After |
| مرتجع الموردين `frmStoresReturnToSuppliers` | large window | StoresReturnToSuppliersMaster(+Details) | سبب→lkReasonsRS; details can reference original purchase (FK→StoreIncomingMaster) |
| مقاصة مرتجع مع بيع `frmRCSales` / `frmPaymentRCSales` | large window | both sales + return in one pass | — |
| هالك وتالف `frmDamagedItems` | large window | StoresDamagedItems(+Details) | — |
| تحويل بين المخازن `frmStoresInterChange` | large window | StoreIncomingMasterInterchange + StoreInterchangeDetails | من مخزن→StoreFrom_ID, إلى→StoreTo_ID, per-line InOut |
| تعديل أرصدة / افتتاحية / مباشر `frmItemsBalanceModifay`, `frmItemInitialValues`, `frmItemChanges` | grid windows | StoreItemsBalanceChange | رصيد قديم→OldCount, جديد→NewCount, كسر→FractionQty |
| طلبية شراء/بيع `frmOrdersIncoming`, `frmOrders`, `frmOrderSS` | large window | OrderMaster/OrderDetails | can convert to invoice (`SavedAsInvoice`, `Invoice_Id`) |
| سداد الفواتير (settlement) | popup/grid | updates TotalPayed + CSA | permission `WritePaidInvocie` |

### 6.2 Money screens
`frmCSAPayments`/`frmCSAReceived` (حسابات الموردين/العملاء → ClientsSupplierAccounts), `frmBoxInOut` (حركة الخزينة → CashBoxInOut), `frmBoxTransfer` (→ CashBoxTransfer), `frmBoxCashier`, `frmCashBoxValues` (جرد الخزينة → CashBoxValues), `frmCofferCloseDay` (تقفيل الخزينة), `frmExpenses` (→ Expenses), `frmSalary` (→ EmployeeSalaries), `frmServicesTrans` (→ ServiceTrans), `frmCheckTrans` + `frmCheckGetDue`/`frmCheckPaymentData` (→ CheckTrans), `frmAssets`/`frmAssetsItems` (أصول).

### 6.3 Master-data screens (all grid+edit dialogs over lk*/catalog tables)
`frmItems` (كارت الصنف → Items), `frmItemManagment`, `frmItemsUnits`, `frmItemsGroups(Managment)`, `frmItemsMedGroups(Managment)`, `frmItemsMaterial`, `frmEffMaterials`, `frmItemsPlaces`, `frmPlaces`, `frmItemsCompanies`/`frmCompany`, `frmItemsSuppliers`, `frmItemsDose`/`frmDoseComposer`/`frmItemsDoseText`, `frmItemsAssembly*`/`frmInsertAssembly` (أصناف مجمعة → AssemblyItems/lkAssembly), `frmWantedList`/`frmAddItemsToWishList` (نواقص), `frmSuppliers`, `frmClients`, `frmClientsTypes`, `frmRefDoctors`, `frmDoctorsSpecial`, `frmEmployees`, `frmJobs`, `frmCity`, `frmState`, `frmBanks`, `frmStores`, `frmUnits`, `frmExpensesItems`, `frmSalaryItems`, `frmServices`, `frmReturnReasons` (RC/RS reasons), `frmMyCompany` (بيانات صيدليتي), `frmLabelsSettings`/`frmPrintLabelsBarcode`/`frmPrintIncomingBarcode`, `frmUserAccounts` (+`frmPermissionForms`, `frmPermissionReports` — edits User_Accounts flags), `frmOptions` (خيارات البرنامج → Options), `frmUnLockInvoices`, `frmDropInvoices`, `frmDropCSA`, `frmItemsDeletedFromInv` (deleted-lines audit), `frmShowItemsConflicts` (تعارض الأصناف), `frmUnitsErrors`, `frmGetExpireItems`, `frmFindItem`/`frmItemsSearch`/`frmAlternativs` (بدائل الصنف), `frmLogin` (popup), `frmAbout`, `frmRegister`.

### 6.4 Filter dialogs (popups before reports/invoices)
`frmFilter`, `frmFilterIncoming`, `frmFilterSales`, `frmFilterInter`, `frmFilterBoxInter`, `frmFilterCSAPayments`, `frmFilterCheck`, `frmFilterOrders`, `frmFilterOrdersSales` — date/store/employee/user/supplier filters feeding the sp_*Select procs.

---

## 7. Reports

### 7.1 Report menu (manual, verified) — display type
All open a **filter popup → preview window (grid) with print**; totals row at bottom (footer). Manual list:
1. تقرير الأصناف التي قلت عن حد الطلب (`frmReportItemsDemand`) — grid
2. تقرير تاريخ حركة الأصناف (`frmReportItemsHistory`) — per-item movement, all types
3. تحليل حركة الصنف (`frmReportItemsAnalysis`) — period analysis + stock comparison (uses ItemAnalysis*Temp tables)
4. تقرير جرد الأصناف (`frmReportItemsStocking`) — stock now, no expiry
5. جرد الأصناف بتاريخ الصلاحية (`frmReportItemsStockingDate`) — with expiry / expiring-in-period
6. الأصناف المنتهية الرصيد (`frmReportItemsFinished`) — daily, "must run every day"
7. الأصناف الراكدة (`frmReportSlackItems`) — no sales in period
8. تقرير الفواتير (`frmReportInvoices`) — search across all invoices
9. يومية الفواتير (`frmReportDaily`/`frmReportDailySummary`) — day summary + totals
10. حركة المتاجرة (`frmReportDailyTransS`)
11. مبيعات الأصناف (`frmReportSales`) — 3 sub-types
12. مقارنة معدل البيع بالرصيد (`frmReportSalesStock`) — sales vs current stock (SalesStockReport + StockReportTemp)
13. الوارد (`frmReportIncom`), مرتجع العملاء (`frmReportReturnCustomer`), مرتجع الموردين (`frmReportReturnSuppliers`)
14. تعديل حركة الأصناف (`frmReportItemsBalanceChange`), الحركة بين المخازن (`frmReportItemsInterChange`), الهالك (`frmReportDamaged`)
15. الأرباح: أصناف / فواتير / صافي (`frmItemsProfits`/`frmReportItemsProfitsOnly`, `frmReportProfitsInv`, `frmReportProfitsNet`)
16. الميزانية (`frmReportMyBalance`) — stock + CS accounts + cashbox + assets
17. يومية الخزينة / جرد الخزينة / حركة الخزينة (`frmReportBoxValue`, `frmReportBoxSheet`) — إجمالي أو تفصيلي
18. جملة الفواتير (`frmReportInvoiceStat`) — daily invoice totals by type
19. التعاقدات (`frmReportContracts`) — مطالبات ومدفوع
20. حسابات الموردين والعملاء إجمالي/تفصيلي (`frmReportSuppClientsAccounts`), تحليلي (`frmReportCSAnalysis`), حركة الموردين والعملاء, مقارنة الشراء (`frmReportIncomingComparisons`), كشف حساب (`frmReportCSSheet`, `frmSheet`) — إجمالي (قيمة الحركة) أو تفصيلي (الفواتير)
21. المصروفات (`frmReportExpenses`), المرتبات (`frmReportSalary`)
22. Extras seen in exe: `frmReportMoneyTrans`, `frmReportClientsScores`, `frmReportCSSlack`, `frmReturnReasonsStat`, `frmCSStatistics`, `frmReturnsInfo`, `frmReportDeletedItems` (سجل المحذوفات → ItemsDeletedFromInvoices).

### 7.2 How each is produced [V]
Filter popup → app `CREATE`s/`INSERT`s machine-suffixed temp tables (§1) or calls `sp_<Table>Select[ByDate|FromPeriod|ByStore]` runtime procs → DataEnvironment SHAPE command binds master+detail → VB6 report grid/print. Totals computed in SQL (`SUM`, `ROUND(...,2/3)`), footer row in the grid; print order/format governed by `Options` (`InvoicePrintOrder`, `ReporPrintOrderPay/PubTotal`, `ShowReportHeader`, `Print*`). Several reports have a CSV export twin (`usp_IH*CSV*`).

---

## 8. Strengths / weaknesses (for the redesign)

**Strengths:** single ledger table for CS accounts with fully derived balances; every movement carries its own unit factors (history survives unit redefinition); unified StoreTransactions journal makes reporting simple; deletion audit table with user+machine; rich permission matrix; multi-store from day one (Store_ID everywhere).

**Weaknesses:** stored balance snapshots that go stale (§5.6); triple-write posting with no triggers/constraints to keep journal in sync; per-machine temp tables polluting the shared DB; `sa` hardcoded login; encrypted runtime procs = business logic split between exe and DB; no rowversion/timestamp columns (only TrDate/TrTime/FirstDate/LastDate) — matches what we told Ehab about his sync project; PK naming inconsistent (`PK__ItemsTra__3214EC27…` auto-names everywhere, duplicated constraint names with `0/00` suffixes suggest repeated restore/migration cycles).

## 9. Gaps / not verified
- Exact column types of permanent tables except where mirrored by tmp DDL (§3.1) — encrypted/DDL not stored; types marked [I] are inferred.
- Full column lists for `Options` (~60 settings), `User_Accounts` beyond DF names, lookup tables (assumed ID/Name/Enabled).
- Whether `StoreTransactions` is app-maintained on every posting or rebuilt — inferred app-maintained.
- `Help.pdf` screenshots not rendered (text only); screen types marked "popup/grid/large window" come from manual wording + form naming, not pixels.
- `backup.Bak` vs `Pharmatrackerp_Backup.bak`: same DB (AITPharma), identical object DDL; only backup machine/dates differ (MASTER-PC vs EHAB).
