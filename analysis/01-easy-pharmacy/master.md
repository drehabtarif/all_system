# Easy Pharmacy (AITPharma / "الصدارة") - Master data and admin screens

Worker: `01-easy-pharmacy main` (chunk 1 of the Easy Pharmacy analysis).
Program folder in repo: `Easy Pharmacy/`.
Scope of this file: the master-data and administration part of the program only, meaning
pharmacy profile, suppliers, customers, customer types and contracts, services, banks, return
reasons, the item card and everything hung off it, item groups / medical classes / manufacturers /
units / places / assembled items, employees, jobs, salary items, expense items, assets, cash boxes
and cash-box movement types, stores, doctors, governorates, cities, user accounts, screen and
report permissions, program options, barcode label settings, login / registration / about, and the
database backup / restore / maintenance items in the File menu.

Invoices, orders, stock movements, accounts and the whole reports chapter are other workers'
chunks. They are mentioned here only where a master-data screen links to them.

---

## 0. How this was produced, and how to read the evidence marks

Sources used, all read-only:

| Source | What it gave |
| --- | --- |
| `Easy Pharmacy/Help.pdf` (347 pages, OpenOffice export dated 2018-10-20, Arabic) | Screen-by-screen manual: menu paths, the sections each screen is split into, every field with its Arabic caption and stated maximum length, the buttons and their shortcut keys, and the meaning of each permission. |
| `Easy Pharmacy/EasyPharmacy.exe` (18.5 MB, VB6) | The authoritative form inventory (163 forms), per-form control and event-handler names, the Arabic captions and validation messages the program actually shows, the SQL fragments each form builds, and table/column names inside those statements. |
| `Easy Pharmacy/backup.Bak` (55 MB) and `Easy Pharmacy/Data/Pharmatrackerp_Backup.bak` (57 MB) | SQL Server full backups (MTF format, uncompressed). Database name `PharmaStores`, files `Pharmacy.MDF` / `AITPharma_log.LDF`, server `MASTER-PC\SERVER`. Foreign-key names gave the verified table list and relationships; plain-text view definitions in the backup gave table/column pairs. |
| `Easy Pharmacy/Server.7z` | The same program files plus `BkPeriod.exe` (scheduled backup helper). |

Evidence marks used in every field table:

- **V** verified: the form name, control name, column name, table name or message text was found in
  the executable or the database backup.
- **M** from the manual: the field exists on that screen and the manual states its caption and, in
  most cases, its maximum length. Column names in a row marked M are a mapping, not a byte-level match.
- **I** inferred: my reading of the manual's wording or of neighbouring evidence. Treat as a
  hypothesis to confirm against the schema file.

Two honest limits up front:

1. **Exact SQL Server data types are not proven here.** The schema worker owns that. Where a row
   says `nvarchar(60)` the 60 comes from the manual's own limit ("لا يزيد عن 60 حرف") and the
   `nvarchar` is the program's habit for every Arabic text column. Where a row says `real` or `bit`
   that is either seen in the program's own DDL fragments (V) or a convention I inferred (I).
2. **Window size and type** (popup / large window / grid) is inferred from the manual's description
   of each screen's layout and from the form's role. I did not render the screens. Where the manual
   shows the screen split into numbered sections I say so, because that is the layout the user sees.

---

## 1. The application shell

### 1.1 What kind of program this is (V)

- Visual Basic 6 desktop program, single main form `frmMain`, 163 forms, a large Arabic UI.
- Database: Microsoft SQL Server, database `PharmaStores`, primary file `Pharmacy.MDF`, log
  `AITPharma_log.LDF`. The backup header also names the vendor: *Advanced Information Technology*
  (`D:\Program Files (x86)\Advanced Information Technology\Easy Pharmacy\Data\Pharmacy.MDF`).
- Two editions: a **server (main) edition** that owns the database, and client editions that connect
  over LAN or internet. The manual repeatedly marks options as "خاص بالنسخة الرئيسية فقط"
  (server edition only). `ChangeServer.exe` sets the server name.
- Data access is mostly through stored procedures named `sp_*` / `usp_*` (hundreds of them, e.g.
  `sp_ItemsFillListAr`, `sp_CashBoxTransferGetTotal`, `usp_TempIFLMan`), plus hand-built SQL
  strings per form. Many views are created at runtime **WITH ENCRYPTION**, which is why the backup
  contains almost no readable view text.
- The screens are not hand-laid-out per field: the code drives control arrays
  (`txtFields`, `lblCaptions`, `chkFields`, `cboFields`, `txtFieldsMaster`, `lblCaptionsMaster`)
  and fills them from the recordset. That is why a single code path serves item card, customer,
  supplier and employee screens, and why the field captions repeat across screens.
- Grids are ComponentOne / VSFlexGrid style (`flex.dll`, `flex.ocx`, `coltype`, `_extentx` strings),
  charts via `MSChrt20.ocx`, cash drawer via `OPOSCashDrawer.ocx`, card reader via `usbcr.dll`.

### 1.2 Main window and menu bar (M, V for the form names)

The main window (`frmMain`) carries a menu bar, a toolbar, and the MDI child screens. Menus:

| Menu | Items (as they appear) |
| --- | --- |
| **ملف** (File) | بيانات صيدليتى · خيارات البرنامج · صيانة قاعدة البيانات · عمل نسخة إحتياطية · إستعادة نسخة بيانات · تحرير الفواتير · حسابات المستخدمين · خصائص طباعة ملصقات الباركود · طباعة باركود الأصناف · إغلاق |
| **البيانات الأساسية** (Master data) | المحافظات · المدن · الموردين · العملاء · بيانات أنواع العملاء و التعاقدات · تخصصات الأطباء · بيانات الأطباء · الصيدليات و المخازن · بيانات أسباب مرتجع العملاء · بيانات أسباب مرتجع الموردين · قائمة المواد الفعالة · بيانات الشركات المنتجة · أنواع الأصناف · التصنيفات الدوائية · كارت الصنف · إدارة الأصناف · الوحدات الرئيسية · أماكن الأصناف · الأصناف المجمعة · بيانات الأصناف المجمعة · أنواع الأصول · بيانات الأصول · الوظائف · بيانات الموظفين · بنود المرتبات · بيانات الخدمات الإضافية · بنود المصروفات · بيانات البنوك · الصناديق و الخزائن · أنواع حركات الصناديق · أنواع حركة الخزينة (صادر / وارد) |
| **بيانات الحركة** (Transactions) | حركة المرتبات · حركة المصروفات · الخدمات الأخرى · فاتورة الوارد · فاتورة وارد الإكسسوار · مرتجع الأصناف من العملاء · مرتجع الأصناف إلى مورد · فاتورة البيع · مقاصة مرتجع العملاء و البيع · هالك و تالف · حركة الأصناف بين المخازن · تعديل أرصدة الأصناف · الرصدة الإفتتاحية · تعديل أرصدة مباشر · طلبية شراء · طلبية بيع · حسابات الموردين · حسابات العملاء · حركة الشيكات · حركة الصناديق المالية و الخزينة · حركة الخزينة (الصادر / الوارد) · جرد الخزينة الفعلى · سداد الفواتير |
| **التقارير** (Reports) | about 40 report entries, from "تقرير الأصناف التى قلت عن حد الطلب" to "تقارير المرتبات". Other worker's chunk. |
| **تعليمات** (Help) | تعليمات البرنامج · حول البرنامج · تسجيل البرنامج |

Toolbar shortcuts (M): كارت الصنف, بيانات الموردين (with a dropdown to accounts), بيانات العملاء
(with a dropdown to accounts), فواتير الشراء, فواتير البيع, مرتجع العملاء, مرتجع الموردين,
الحركة بين المخازن, المقاصة, الهالك و التالف, طلبية البيع, طلبية الشراء, سداد الفواتير, and a set of
report shortcuts.

### 1.3 The standard data buttons, identical on every master-data screen (M, V)

The program has one shared button bar, and every master-data screen uses it. This is worth knowing
before reading the individual screens, because "the usual six buttons" below refers to it.

| Button | Key | What it does |
| --- | --- | --- |
| جديد | F2 | New record. The program pre-fills the next number and the defaults from Program Options. |
| تعديل | F3 | Edit the record selected in the list. |
| حفظ | F4 | Save the current record. |
| حذف | F5 | Delete. Refused when the record is referenced (invoices, accounts, movements). |
| إلغاء | F6 | Undo the current new/edit. |
| تقرير | F7 (data screens: F8 in some) | Print the report belonging to this screen. |
| جدول | F7 | Show the current data as a grid instead of the card layout. |

Invoice-style screens add a second button group for the line items (new/edit/save/delete/cancel for
a line, plus a search-in-invoice button) and a four-button navigation group (first / previous /
position "n of m" / next / last).

Field-level conventions that hold on all master screens (M):

- The record number (`رقم ...`) is generated by the program, never edited, and never reused after a
  delete.
- `كود ...` is a short user code, editable, and checked for duplicates by a dedicated
  "duplicate codes" screen (`زر الأكواد المكررة`).
- `عامل` is an active/inactive flag. An inactive record still exists in the data but disappears from
  the selection lists and the reports.
- Deleting a record that is used anywhere is refused with a message; the manual states this
  repeatedly ("لن يتم الحذف للحفاظ على البيانات").

### 1.4 Verified inventory relevant to this chunk

**Tables** (V, the program's own table list plus the FK names in the backup). Master-data tables are
marked with `*`:

```
*Items            *ItemsUnits        *ItemsMaterials   *ItemsSuppliers   *ItemsTax
*ItemsDoseText    *ClientsSupplier   ClientsSupplierAccounts
*Employees        *User_Accounts     *Options          *Labels
*RefDoctors       *lkDoctorsSpecial  *lkState          *lkCity
*Company (lkCompany)                 *lkClientSupplierType  *lkDiscountType
*lkItemsGroups    *lkItemsGroupsUnits *lkItemsMedGroups *lkPlaces  *lkUnits  *lkEffMaterials
*lkAssembly       *AssemblyItems     *lkStores         *lkCashBox
*lkBoxInOutItems  *lkBoxTransferType *lkCSTransTypes   *lkServices *lkBanks
*lkJobs           *lkSalaryItems     *lkExpensesItems  *lkStatics  *lkStaticItems
*lkMyCompany      *lkOrderType
StoreInComingMaster/Details, StoresReturnToSuppliersMaster/Details, StoreIncomingMasterReturnCustomer,
StoreReturnCustomerDetails, StoresOutToCustomer/Details, StoresDamagedItems/Details,
StoreItemsBalanceChange, StoreIncomingMasterInterchange, StoreInterchangeDetails,
OrderMaster, OrderDetails, Expenses, EmployeeSalaries, ServiceTrans,
CashBoxTransfer, CashBoxValues, CashBoxInOut, CheckTrans, ItemsDeletedFromInvoices
```

**Foreign keys that document the master-data model** (V, read from the backup's index names):

```
FK_Items_lkCompany / _lkItemsGroups / _lkItemsMedGroups / _lkPlaces
FK_ItemsUnits_Items / _lkUnits          FK_ItemsMaterials_Items / _lkEffMaterials
FK_ItemsSuppliers_Items / _ClientsSupplier     FK_ItemsTax_Items
FK_ClientsSupplier_lkCity / _lkClientSupplierType / _lkDiscountType
FK_Employees_lkCity                     FK_User_Accounts → Employees
FK_lkCity_lkState                       FK_RefDoctors (→ lkDoctorsSpecial)
FK_lkCashBox, FK_lkStores, FK_lkBoxInOutItems, FK_lkBoxTransferType
FK_CashBoxInOut_Employees / _User_Accounts / _lkCashBox / _lkStores / _lkBoxInOutItems
FK_CashBoxValues_Employees / _lkCashBox
FK_Expenses_lkExpensesItems / _Employees / _User_Accounts / _lkCashBox / _lkStores
FK_EmployeeSalaries_lkSalaryItems / _Employees / _User_Accounts / _lkCashBox / _lkStores
FK_CheckTrans_lkBanks / _ClientsSupplier / _Employees / _User_Accounts
FK_ServiceTrans_lkServices / _ClientsSupplier / _Employees / _User_Accounts
FK_OrderMaster_lkOrderType / _ClientsSupplier / _User_Accounts / _lkStores
FK_AssemblyItems_Items / _lkAssembly
FK_Items_lkPlaces, FK_Items_lkCompany, FK_Items_lkItemsGroups, FK_Items_lkItemsMedGroups
```

**Item-card flags seen in the program's SQL** (V): `Items.Enabled`, `IsAccessory`, `IsLocal`,
`ImportantItem`, `Rare`, `ISTabled`, `UpdatePrice`, `IsBarcode`, `IsDose`, `NoDiscount`,
`HasExpired`, `BuyPercentUpdateMethod`, `IsPurchased`, `MaxSale`, `MaxLimit`, `DemandLimit`,
`PriceInAvg`, `DiscountIN`, `Place_ID`, `Company_ID`, `Group_ID`, `MedGroup_Id`, `Unit_Id`,
`DefaultFactor`, `UnitFactor`, `Store_ID`, `CS_Id`, `TrDate`, `TrTime`, `FirstDate`, `LastDate`,
`User_Id`, `LastUser_ID`, `Code`, `Name`, `NameE`, `Price`, `Notes`.

**Permission vocabulary** (V, Arabic strings in the executable): the account screen is organised in
groups labelled `بيانات الحساب`, `سماحيات كارت الصنف`, `سماحيات الفواتير`, `قواعد البيانات`,
`صلاحيات عامة`, and two sub-screens `صلاحيات الدخول على شاشات البرنامج` and
`صلاحيات الدخول على التقارير`.

---

## 2. Screen catalogue (this chunk)

Each entry below has the same shape: where it opens from, what kind of window it is, the layout
sections, the field table, the buttons, and the validation the program actually enforces. Arabic
captions are reproduced as they appear, because the user will recognise the screens by them.

Order follows the master-data menu.

---

### 2.1 بيانات صيدليتى - pharmacy profile
**Form:** `frmMyCompany` (V). **Table:** `lkMyCompany` (V). **Opens from:** ملف → بيانات صيدليتى, or
Ctrl+M. **Type:** single-record large window (no list on the left, no grid); the record is edited in
place after pressing تعديل. **Role:** the header of every printed invoice, statement and barcode
label, and the source of the default governorate/city when a new customer, supplier, employee or
doctor is created.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | إسم الصيدلية التجارى | Trade name | `Name` | nvarchar(80) | V (table), I (column/type) |
| 2 | العنوان - الشارع و المنطقة | Street / district | `Address` | nvarchar(120) | I |
| 3 | الرقم البريدى | Postal code | `ZipCode` | nvarchar(10) | I |
| 4 | المحافظة | Governorate (FK) | `State_ID` | int → `lkState.ID` | V (pattern), I (name) |
| 5 | المدينة | City (FK) | `City_ID` | int → `lkCity.ID` | V (pattern), I (name) |
| 6 | تليفون | Phone | `Tel` | nvarchar(20) | V (ClientsSupplier uses `Tel`) |
| 7 | فاكس | Fax | `Fax` | nvarchar(20) | V |
| 8 | بريد إلكترونى | Email | `Email` | nvarchar(50) | I |
| 9 | سجل تجارى | Commercial register no. (printed on tax invoices) | `CR` | nvarchar(30) | I |
| 10 | بطاقة ضريبية | Tax card no. | `TaxCard` | nvarchar(30) | I |
| 11 | الشعار | Logo image (file browse button) | `Logo` | image / path | I |

Buttons: the usual six. The logo has its own استعراض (browse) button.

Behaviour worth keeping for the new design (M): the governorate and city chosen here become the
defaults for every new customer, supplier, employee and doctor record. The manual tells the user to
edit this screen first, before any other master data.

**Gap:** the exact column names of `lkMyCompany` are not in the executable's SQL fragments I could
read. The table name is verified; the columns above are mapped from the manual's field list.

---

### 2.2 بيانات الموردين - suppliers
**Form:** `frmSuppliers` (V, form tag `FS`). **Table:** `ClientsSupplier` (V) with
`ClientSupplier = 1` (supplier only) or `3` (supplier and customer).
**Opens from:** البيانات الأساسية → الموردين, or the toolbar supplier icon.
**Type:** large master-detail window. The manual says the screen is divided into **four sections**:
(1) قائمة الموردين, the supplier list on one side with a search box on top; (2) تفاصيل البيانات, the
field panel for the selected supplier; (3) the filter/search panel; (4) the data buttons.

The list panel (M):

| Control | Meaning |
| --- | --- |
| قائمة أسماء الموردين | Scrolling list of suppliers; typing inside it jumps to a name |
| نوع المورد (combo under the list) | Filter by supplier type, or كل الأنواع |
| رقم المورد + Enter | Jump to that number |
| كود المورد + Enter | Jump to the first supplier with that code |
| تليفون المورد + Enter | Jump to the first supplier with that phone |
| الموردين العاملين فقط / الموردين الغير عاملين | Active-state filter |
| زر الأكواد المكررة | Opens a list of suppliers/customers sharing a code, to fix duplicates |
| طلب تليفون المورد | Dials the supplier's phone through the fax-modem COM port set in Program Options |

Field panel (M for captions and limits, V for the column names that appear in the program's SQL):

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم المورد | Generated record number, never reused | `ID` | int IDENTITY | V |
| 2 | كود المورد | Short user code, ≤ 10 chars, duplicate-checked | `Code` | nvarchar(10) | V (column), M (limit) |
| 3 | إسم المورد | Name, ≤ 60 chars | `Name` | nvarchar(60) | V |
| 4 | عنوان المورد | Address, ≤ 80 chars | `Address` | nvarchar(80) | M, I (column) |
| 5 | الرقم البريدى | Postal code, ≤ 10 chars | `ZipCode` | nvarchar(10) | M, I |
| 6 | المحافظة | Governorate, picked from `lkState`; defaulted from the pharmacy profile | *(not stored here)* | - | V: filters use `ClientsSupplier.City_ID IN (Select ID From lkCity Where State_ID = ...)`, so the governorate is reached through the city |
| 7 | المدينة | City, FK | `City_ID` | int → `lkCity.ID` | V |
| 8 | تليفون | Phone, ≤ 20 chars | `Tel` | nvarchar(20) | V |
| 9 | فاكس | Fax, ≤ 20 chars | `Fax` | nvarchar(20) | V |
| 10 | موبيل | Mobile, ≤ 20 chars | `Mobile` | nvarchar(20) | V |
| 11 | عامل | Active flag; inactive suppliers vanish from invoices and accounts | `Enabled` | bit | V |
| 12 | بريد إلكترونى | Email, ≤ 50 chars | `Email` | nvarchar(50) | M, I |
| 13 | ملاحظات | Notes, ≤ 255 chars | `Notes` | nvarchar(255) | M, I |
| 14 | نوع المورد | Supplier type / contract, FK to the contracts screen | `Type_ID` | int → `lkDiscountType.ID` | V (`ClientsSupplier.Type_ID = lkDiscountType.ID`) |
| 15 | مورد / عميل | Whether this record acts as supplier, customer, or both | `ClientSupplier` | int → `lkClientSupplierType.ID` (values 1/2/3 seen in SQL) | V |
| 16 | بداية الشهر المالي | Financial-month start day, used by the supplier accounts screen | `StartDate` (name not proven) | int or datetime | M, I |
| 17 | حد الإئتمان | Credit limit for the deferred account | `TrustLimit` | real | V (seen as `TrustLimit` and `trustLimit`) |
| 18 | حساب المورد الحالي | Read-only: current balance and whether the supplier is creditor / debtor / settled | *(computed)* | - | M |
| 19 | خدمة التوصيل | Delivery-service flag (used by the accounts reports as a filter) | `IsDelivery` | bit | V |

Buttons: the usual six, plus تقرير (F8), جدول (F7), الأكواد المكررة, and the phone-dial button.

Validation and messages actually enforced (M): the name is mandatory; a supplier used in any invoice
or account cannot be deleted; the manual warns that a leading space in a name sorts before every
other name and that naming must follow one convention (e.g. prefix "مخزن" for warehouses).

**Design notes for the rebuild:**
- The supplier and the customer are the **same table**. `ClientSupplier` is the role flag (1 = supplier,
  2 = customer, 3 = both, per the SQL conditions `= 1 or = 3`). This is the single most important
  structural fact in the master data: one party table, one account table (`ClientsSupplierAccounts`),
  one statement report, and the role decides which invoice screens accept it.
- The balance is **not stored** on the party. It is summed from `ClientsSupplierAccounts` with
  `SUM(Amount * (InOut - 2))`, where `InOut` is a 1/2/3 flag that turns into -1/0/+1. That matches the
  user's requirement that no stored total can drift: the balance is derived on every read.
- The governorate is not stored on the party; it is reached through the city. That is a normalisation
  the new database should keep (or replace with a direct `City_ID` plus a `State_ID` only if the city
  list is unreliable).

### 2.3 بيانات العملاء - customers
**Form:** `frmClients` (V, tag `FCS`). **Table:** `ClientsSupplier` with `ClientSupplier = 2` (customer)
or `3` (both). **Opens from:** البيانات الأساسية → العملاء. **Type:** same four-section master-detail
window as suppliers, with قائمة العملاء in place of the supplier list.

Fields: identical list to 2.2, with these differences in wording only (M):

| Field (Arabic) | Meaning | DB column | Ev |
| --- | --- | --- | --- |
| رقم العميل | Generated, unique across customers **and** suppliers | `ID` | V |
| كود العميل | ≤ 10 chars; usable in the sales screen to pull the customer | `Code` | V |
| إسم العميل | ≤ 60 chars | `Name` | V |
| نوع العميل | Contract/type, drives the discount given in the sales invoice | `Type_ID` → `lkDiscountType` | V |
| حساب العميل الحالي | Read-only balance | computed | M |
| حد الإئتمان | Credit limit for deferred sales | `TrustLimit` | V |

Customer-specific behaviour (M): the customer code can be typed in the sales invoice instead of the
name; the customer's type decides the discount percentages applied at sale; the credit limit blocks
further deferred sales past the limit.

### 2.4 بيانات أنواع العملاء و التعاقدات - customer types and contracts
**Form:** `frmClientsTypes` (V). **Table:** `lkDiscountType` (V, joined as the customer type and
aliased `Type_Name`). **Opens from:** البيانات الأساسية → بيانات أنواع العملاء و التعاقدات.
**Type:** popup master-detail window: type list on one side, detail panel on the other.

This one screen does two jobs at once, which the manual makes explicit: it defines the customer
**type** and, in the same record, the **contract** (discount deal) that goes with that type. It is
also used to classify suppliers.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم النظام | Generated number | `ID` | int IDENTITY | V |
| 2 | الإسم | Type / contract name, ≤ 80 chars | `Name` | nvarchar(80) | V |
| 3 | نسب الخصم على الأدوية - محلي | Discount % on locally made medicines | `DiscountLocal` (name not proven) | real | M, I |
| 4 | نسب الخصم على الأدوية - مستورد | Discount % on imported medicines | `DiscountImport` | real | M, I |
| 5 | نسب الخصم على الإكسسوار - محلي | Discount % on local accessories | `DiscountAccLocal` | real | M, I |
| 6 | نسب الخصم على الإكسسوار - مستورد | Discount % on imported accessories | `DiscountAccImport` | real | M, I |
| 7 | نسبة التحمل | Share of the invoice the customer must pay; the basis is set by field 8 | `ChargePercent` | real | M, I |
| 8 | إجمالي الفاتورة قبل الخصم | Whether the charge percentage is computed on the invoice total before or after item discounts | `ChargeBasis` | bit | M, I |
| 9 | طريقة الخصم | How the discount is applied (on total public price or on the item total) | `DiscountMethod` | int | M, I |
| 10 | أقصى حد للفاتورة | Maximum invoice value for this contract. The manual states plainly that this is **informational only and not enforced anywhere in the program** | `MaxInvoice` | real | M, I |
| 11 | عامل | Active flag | `Enabled` | bit | M, I |

Buttons: the usual six.

**Gap:** the column names in rows 3 to 10 are my mapping. The table is verified, the join is verified,
and the fields are verified from the manual; the exact column names are not in any string I could read.
The schema file should settle them. Note also the manual's own admission that `أقصى حد للفاتورة` does
nothing, which is worth flagging in the gap comparison: the new program should either enforce it or drop it.

### 2.5 بيانات الخدمات الإضافية - extra services
**Form:** `frmServices` (V). **Table:** `lkServices` (V). **Opens from:** البيانات الأساسية →
بيانات الخدمات الإضافية. **Type:** popup master-detail list window.

Services are the things the pharmacy sells that have no stock: blood pressure measurement, blood
sugar test, injections, delivery.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الخدمة | Generated number | `ID` | int IDENTITY | V (pattern) |
| 2 | إسم الخدمة | Name, ≤ 60 chars | `Name` | nvarchar(60) | V (pattern) |
| 3 | ثمن الخدمة | Current price to the public | `Price` | real | M, I |
| 4 | ملاحظات | Notes, ≤ 200 chars | `Notes` | nvarchar(200) | M, I |
| 5 | عامل | Active flag | `Enabled` | bit | M, I |

Deleting a service is refused when it appears in a service movement (`ServiceTrans`), per the manual.

### 2.6 بيانات البنوك - banks
**Form:** `frmBanks` (V). **Table:** `lkBanks` (V, `FK_CheckTrans_lkBanks`). **Opens from:**
البيانات الأساسية → بيانات البنوك. **Type:** popup master-detail list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم البنك | Generated number | `ID` | int IDENTITY | V (pattern) |
| 2 | اسم البنك | Bank name (Arabic) | `Name` | nvarchar(60) | V (pattern) |
| 3 | العنوان | Full address | `Address` | nvarchar(120) | M, I |
| 4 | ت1 / ت2 | Two phone numbers | `Tel1`, `Tel2` | nvarchar(20) | M, I |
| 5 | فاكس | Fax | `Fax` | nvarchar(20) | M, I |
| 6 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |
| 7 | حالة البنك | Active flag; inactive banks disappear from cheque movement | `Enabled` | bit | M, I |

Used by: حركة الشيكات (cheque movement, `CheckTrans`).

### 2.7 بيانات أسباب مرتجع العملاء / أسباب مرتجع الموردين - return reasons
**Form:** `frmReturnReasons` (V, one form, two modes: tags `FReturnReasonRC` and `FReturnReasonRS`).
**Table:** a reasons table that the program's procedures reach as `sp_lkReasonsRCFillList` and
`sp_lkReasonsRSFillList`, with columns `Reason_Id` and `Reason_Name` (V). The two screens are separate
menu items but the field set is identical, so it is either one table with a customer/supplier flag or
two sibling tables. **Opens from:** البيانات الأساسية → بيانات أسباب مرتجع العملاء, and the matching
supplier item. **Type:** popup list window with the usual six buttons.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم النوع | Generated number | `ID` / `Reason_Id` | int IDENTITY | V (`Reason_Id` seen) |
| 2 | الإسم | Reason text (Arabic) | `Reason_Name` | nvarchar(80) | V |
| 3 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |
| 4 | عدد الفواتير | Read-only count of invoices that used this reason | computed | - | M |

The reason is stored on the invoice header: `StoreIncomingMasterReturnCustomer.Reason_Id` and
`StoresReturnToSuppliersMaster.Reason_Id` (V). A reason in use cannot be deleted.

Both screens also have a statistics report button (`ReportReasonsRCStat` / `ReportReasonsRSStat`),
which belongs to the reports worker.

---

### 2.8 كارت الصنف - item card
**Form:** `frmItems` (V, tag `FI`). **Table:** `Items` (V) plus five child tables:
`ItemsSuppliers`, `ItemsMaterials`, `ItemsUnits`, `ItemsTax`, `ItemsDoseText` (all V).
**Opens from:** البيانات الأساسية → كارت الصنف, the toolbar item icon, or F11-style shortcuts from
other screens. **Type:** the largest window in the program. It is a master-detail screen with the
item list on one side and, on the other, a stack of six data areas plus a filter panel plus two
button bars. The manual describes it section by section, and every one of those sections is a
separate block below.

This is the heart of the program: the manual says so ("بيانات الأصناف هى صلب عمل البرنامج"), and
almost every other screen picks from it.

#### 2.8.1 Section A, بيانات الصنف (the item header)

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الصنف | Generated item number, never reused | `ID` | int IDENTITY | V |
| 2 | الكود | Item code. The program starts it equal to the new item number; editable; checked for duplicates. Two adjacent buttons: `<` recalls the code of the previous item, `C` (Alt+C) checks the current code against the database | `Code` | nvarchar(30) | V |
| 3 | اسم الصنف | Arabic name, ≤ 60 chars | `Name` | nvarchar(60) | V |
| 4 | الإسم الإنجليزى | English name, ≤ 60 chars (accessories often have no Arabic name) | `NameE` | nvarchar(60) | V |
| 5 | النوع | Item type/group (كبسول, أقراص ...), FK | `Group_ID` | int → `lkItemsGroups.ID` | V |
| 6 | حد البيع | Maximum quantity of this item allowed in one invoice | `MaxSale` | real | V |
| 7 | الرصيد الحالي | Read-only current total stock across all expiry dates and all stores | computed | - | M |
| 8 | سعر التكلفة | Read-only average purchase cost, computed from purchases | `PriceInAvg` | real | V (column), M (meaning) |
| 9 | سعر الجمهور | Public selling price | `Price` | real | V |
| 10 | ضريبة المبيعات | Sales tax percentage for this item, used by the purchase invoice | `ItemsTax` child table | real | V (table + `Insert Into ItemsTax` / `Delete From ItemsTax`) |
| 11 | الحد الأقصى | Maximum quantity worth stocking; drives the "items above the maximum" report | `MaxLimit` | real | V |
| 12 | نسبة الشراء | The item's purchase margin percentage | `BuyPercent` (name not proven) | real | M, I |
| 13 | حد الطلب | Reorder level; the item appears in the "below reorder level" report when the balance reaches it | `DemandLimit` | real | V |
| 14 | تحديث نسبة الشراء | How the purchase invoice updates the margin: `لا تحديث` / `آخر نسبة شراء مباشرة` / `متوسط نسبة الشراء` | `BuyPercentUpdateMethod` | tinyint | V |
| 15 | مكان الصنف | Shelf/place, FK | `Place_ID` | int → `lkPlaces.ID` | V |
| 16 | الشركة المنتجة | Manufacturer, FK; defaults to "متنوعات" (miscellaneous) | `Company_ID` | int → `lkCompany.ID` | V |
| 17 | المجموعة الدوائية | Pharmacological class (مضاد حيوى, قلب, ضغط, كبد ...), FK | `MedGroup_Id` | int → `lkItemsMedGroups.ID` | V |
| 18 | ملاحظات | Notes, ≤ 255 chars; the manual suggests writing the medical indication here (cough, pain ...) | `Notes` | nvarchar(255) | V |
| 19 | عامل | Active flag. Inactive items stay in the data but disappear from the sale/purchase lists | `Enabled` | bit | V |
| 20 | تعديل سعر الجمهور | Lets the purchase invoice update the public price automatically instead of going back to the item card | `UpdatePrice` | bit | V |
| 21 | إستخدام تاريخ الصلحية | Whether the program tracks expiry for this item | `HasExpired` | bit | V |
| 22 | نواقص | Manually set "shortage" flag, used by the shortage report | `Rare` | bit | V |
| 23 | جدول | Manually set "scheduled drug" flag (دواء جدول) | `ISTabled` (also appears as `IsTabled`) | bit | V |
| 24 | أصناف مهمة | Manually set "important item" flag | `ImportantItem` | bit | V |
| 25 | مستورد | Imported (not locally made) | `IsLocal` (inverted) | bit | V |
| 26 | إكسسوار | Accessory rather than medicine; splits the whole program into two item universes | `IsAccessory` | bit | V |
| 27 | خصم الشراء | Purchase discount percentage for the item | `DiscountIN` | real | V |
| 28 | أصناف لا خصم / طباعة باركود / طباعة الإستخدام | Additional per-item switches | `NoDiscount`, `IsBarcode`, `IsDose` | bit | V |

Read-only audit columns the program maintains on the row (V): `TrDate`, `TrTime` (creation),
`FirstDate`, `LastDate` (first and last movement), `User_Id`, `LastUser_ID` (who created and who last
changed it, resolved through `User_Accounts.Employee_ID` to `Employees.Name`), `Store_ID`, `CS_Id`,
`Unit_Id`, `DefaultFactor`, `UnitFactor`, `IsPurchased`.

Buttons on this section: نسخ جديد (copy the current item into a new one, the fastest way to add a
variant), الكودات المكررة (duplicate-code fixer, `frmItemsSearch`-style popup), plus the usual six.

#### 2.8.2 Section B, قائمة أسماء الموردين (suppliers of this item)
**Form:** `frmItemsSuppliers` (V). **Table:** `ItemsSuppliers` (V).

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم السجل | Generated line number | `ID` | int IDENTITY | V (pattern) |
| 2 | المورد | Supplier, FK | `Supplier_ID` (also seen as `CS_ID`) | int → `ClientsSupplier.ID` | V (`ItemsSuppliers.Supplier_ID`, `Item_Id From ItemsSuppliers`) |
| 3 | ترتيب المورد | Order of preference among the item's suppliers | `Order` (name not proven) | smallint | M, I |
| 4 | صنف مميز | "Special item at this supplier" flag | `IsSpecial` | bit | V |
| 5 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |
| 6 | الحساب الحالي | Read-only supplier balance | computed | - | M |

This list is also fed automatically by the purchase invoice: buying an item from a new supplier adds
the supplier here (manual, and the handler `CheckForNewItemSupplier` in the executable, V).

#### 2.8.3 Section C, المواد الفعالة (active ingredients of this item)
**Form:** `frmItemsMaterial` (V). **Table:** `ItemsMaterials` (V, `FK_ItemsMaterials_lkEffMaterials`).

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم السجل | Generated line number | `ID` | int IDENTITY | V (pattern) |
| 2 | المادة | Ingredient, FK; the adjacent button opens the ingredients screen | `Material_ID` | int → `lkEffMaterials.ID` | V (FK) |
| 3 | التركيز | Concentration, numeric; empty when the ingredient has no strength | `Concentration` | real | V (name), M |
| 4 | الوحدة | Unit of the concentration (mg, ml ...), text | `Unit_Name` (name not proven) | nvarchar(20) | M, I |

#### 2.8.4 Section D, الأصناف البديلة (alternatives)
No table of its own. The program derives the list by searching every other item that shares an active
ingredient with the current item (M). It is a computed grid, so there is nothing to store, which is a
point in this program's favour for the new design.

#### 2.8.5 Section E, وحدات الصنف (the item's units)
**Form:** `frmItemsUnits` (V). **Table:** `ItemsUnits` (V).

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم السجل | Generated line number | `ID` | int IDENTITY | V |
| 2 | الوحدة | Unit (قرص, شريط, علبة ...), FK | `Unit_ID` | int → `lkUnits.ID` | V |
| 3 | عدد الوحدات الصغرى | How many smallest units this unit contains (1 for the smallest) | `UnitFactor` | real | V |
| 4 | الوحدة الصغرى | Marks the smallest unit | `DefaultUnit` | bit | V |
| 5 | وحدة التعامل الأساسية | Marks the basic trading unit; its price is the item's public price | `BasicUnit` | bit | V |
| 6 | إسم الوحدة الصغرى | Text name of the smallest unit for this item | (derived from `lkUnits`) | - | M |

The manual's own worked example (M) is the clearest statement of the model: قرص = smallest, factor 1;
شريط = 10 قرص; علبة = 20 قرص and is the basic unit. The invoice then stores quantity plus the unit
factor, and the program converts everything to smallest units (`Qty * UnitFactor / DefaultFactor`,
which appears verbatim in the executable's report SQL, V).

Units for a new item are pre-filled from the item's **group**: `lkItemsGroupsUnits` holds the default
unit ladder per group (`Group_ID`, `Unit_ID`, `BasicUnit`, V).

#### 2.8.6 Section F, الإستخدام (dose text)
**Form:** `frmItemsDose` / `frmDoseComposer` (V). **Table:** `ItemsDoseText` (V, in the program's table
list). Stores the printed patient instructions for the item, used when `IsDose` is set. Field set not
described in the manual beyond the printed output, so treat the columns as unknown for now.

#### 2.8.7 The filter and search panel (فلترة وبحث)
One panel with roughly thirty filters (M). This is the most complete search in the program and it is
worth copying into the new design almost as-is. Filters:

حالة الصنف (all / active only / inactive only) · الرصيد (<0, =0, >0, all) · الشركة المنتجة (one, none,
all) · الموردين (one, none, all) · مكان الصنف · خاصية تاريخ الصلحية (uses / does not use / ignore) ·
يبدأ بحرف عربي · يبدأ بحرف إنجليزي · الكمية الموجودة (balance range) · إظهار الأدوية / الإكسسوار ·
الصناف التى بها إختلاف فى متوسط سعر الشراء من/إلى · جزء من الإسم العربى · جزء من الإسم الإنجليزى ·
التصنيف الدوائى · المادة الفعالة (any strength) · الملاحظات · حركة الأصناف (has movement / no movement /
all) · نوع الصنف · سعر الجمهور · مستورد · المكان الحالي · الشركة الحالية · أصناف هامة · الجدول ·
نواقص · أصناف تستخدم تاريخ الصلاحية · plus the `إظهار كل الأصناف` reset button.

Two actions hide in this panel (M, V): `زر تعديل` recomputes the cost price of every item in the
result set from the public price and the margin (SQL `Update Items Set ...`), and the balance filters
run against the view `vwItemsReportCount` (V).

#### 2.8.8 Item card buttons and reports (M)
- تقرير (F7): item list report, ordered either by type then name, or alphabetically. Columns it prints:
  رقم الصنف, كود الصنف, اسم الصنف (in the language chosen in Program Options), نوع الصنف, الشركة المنتجة,
  السعر, حد الطلب, الرصيد الحالي.
- جدول (F8): the same data as a grid, searchable.
- تاريخ حركة الصنف: opens the item-history report.
- جرد أسعار: price-stocktaking report (public price in Arabic or English).
- أصناف قلت عن حد الطلب: below-reorder-level report for the current selection.
- طباعة تقرير جرد خالى: prints an empty stocktaking sheet with names and prices, for a manual count.

These reports belong to the reports worker; they are listed here only because the buttons live on this
screen.

#### 2.8.9 Item card permissions (M)
The account screen has a whole group for this card: الاطلاع على بيانات الصنف المالية (see and edit
price, purchase discount, sale limit, reorder level), تعديل سعر الصنف, تعديل خصم الشراء,
تعديل حد بيع الأصناف, تعديل حد الطلب, تعديل متوسط سعر الشراء, الاطلاع على متوسط سعر الشراء.

---

### 2.9 قائمة المواد الفعالة - active ingredients
**Form:** `frmEffMaterials` (V). **Table:** `lkEffMaterials` (V). **Opens from:** البيانات الأساسية →
قائمة المواد الفعالة. **Type:** popup master-detail list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم المادة | Generated number | `ID` | int IDENTITY | V (pattern) |
| 2 | الإسم العربي | Arabic name; if none exists the English name may be typed here | `Name` | nvarchar(80) | V (pattern) |
| 3 | الإسم الإنجليزي | English name, ≤ 50 chars | `NameE` | nvarchar(50) | M, I |
| 4 | ملاحظات | Notes, ≤ 300 chars | `Notes` | nvarchar(300) | M, I |
| 5 | عدد الأصناف | Read-only count of items that contain this ingredient | computed | - | M |

### 2.10 أنواع الأصناف / مجموعات الأصناف - item groups
**Form:** `frmItemsGroups` (V, plus `frmItemsGroupsUnits`). **Table:** `lkItemsGroups` (V) and
`lkItemsGroupsUnits` (V). **Opens from:** البيانات الأساسية → أنواع الأصناف. **Type:** popup
master-detail window with a second popup for the group's unit ladder.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم المجموعة | Generated number | `ID` | int IDENTITY | V |
| 2 | الإسم العربي | Group name (أقراص, كبسول, شراب, إكسسوار ...) | `Name` | nvarchar(60) | V |
| 3 | الإسم الإنجليزي | English name | `NameE` | nvarchar(60) | V |
| 4 | ملاحظات | Notes, ≤ 255 chars | `Notes` | nvarchar(255) | M, I |
| 5 | عدد الأصناف | Read-only count of items in the group | computed | - | M |

زر الوحدات opens `frmItemsGroupsUnits`, the default unit ladder for the group (same shape as 2.8.5:
الوحدة, عدد الوحدات الصغرى, الوحدة الصغرى, وحدة التعامل الأساسية, إسم الوحدة الصغرى). A new item in
this group inherits that ladder, which is the program's answer to "every new item arrives with units
already set up".

### 2.11 التصنيفات الدوائية - pharmacological classes
**Form:** `frmItemsMedGroups` (V). **Table:** `lkItemsMedGroups` (V). Same shape as 2.10: `ID`,
`Name`, `NameE`, `Notes`, item count. Used by the item card field المجموعة الدوائية.

### 2.12 الشركات المنتجة - manufacturers
**Form:** `frmCompany` (V). **Table:** `lkCompany` (V). **Opens from:** البيانات الأساسية →
بيانات الشركات المنتجة. **Type:** popup master-detail list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الشركة | Generated number | `ID` | int IDENTITY | V |
| 2 | ترتيب الشركة | Display order of the company, used to sort the stocktaking report | `CompPosition` | smallint | V |
| 3 | اسم الشركة | Arabic name | `Name` | nvarchar(80) | V |
| 4 | الإسم الإنجليزي | English name | `NameE` | nvarchar(80) | V |
| 5 | العنوان | Full address | `Address` | nvarchar(120) | M, I |
| 6 | تليفون | Phone | `Tel` | nvarchar(20) | M, I |
| 7 | فاكس | Fax | `Fax` | nvarchar(20) | M, I |
| 8 | بريد إلكترونى | Email | `Email` | nvarchar(50) | M, I |
| 9 | موقع الشركة | Website | `Website` | nvarchar(100) | M, I |
| 10 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |
| 11 | عدد الأصناف | Read-only count of items from this manufacturer | computed | - | M |

### 2.13 الوحدات الرئيسية - units
**Form:** `frmUnits` (V, tag `FU`). **Table:** `lkUnits` (V). **Opens from:** البيانات الأساسية →
الوحدات الرئيسية. **Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الوحدة | Generated number | `ID` | int IDENTITY | V |
| 2 | الإسم العربي | ≤ 25 chars | `NameA` | nvarchar(25) | V |
| 3 | الإسم الإنجليزي | ≤ 25 chars | `NameE` | nvarchar(25) | V |

The program's own query for this screen is visible in the executable (V):
`SELECT ID, NameA, NameE FROM lkUnits ORDER BY NameA`, and a message "يجب كتابة إسم الوحدة الأجنبي"
(you must type the foreign unit name) confirms the English name is mandatory. A companion utility
`UnitsErrors.exe` (`frmUnitsErrors`) repairs unit data that breaks the factor logic.

### 2.14 أماكن الأصناف - item places (shelves)
**Form:** `frmPlaces` (V). **Table:** `lkPlaces` (V). **Type:** popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم المكان | Generated number | `ID` | int IDENTITY | V (pattern) |
| 2 | الإسم | Place name, ≤ 60 chars | `Name` | nvarchar(60) | V (pattern) |
| 3 | الوصف | Description, ≤ 300 chars, shown on the item card when the place is picked | `Description` | nvarchar(300) | M, I |
| 4 | عدد الأصناف | Read-only count of items currently in the place | computed | - | M |

A place with items cannot be deleted.

### 2.15 الأصناف المجمعة - assembled items (kits)
**Form:** `frmItemsAssembly` (V) and `frmItemsAssemblyDetails` (V). **Tables:** `lkAssembly` (V) and
`AssemblyItems` (V, `FK_AssemblyItems_Items`, `FK_AssemblyItems_lkAssembly`).
**Opens from:** البيانات الأساسية → الأصناف المجمعة, and بيانات الأصناف المجمعة.
**Type:** popup list window, plus a second window with a detail grid.

Two levels, exactly like a bill of materials:

Header (`lkAssembly`): رقم الصنف المجمع (`ID`), الإسم العربي (`Name`, ≤ 50), الإسم الإنجليزي
(`NameE`, ≤ 50), الوصف (`Description`, ≤ 250), plus the usual buttons.
Detail (`AssemblyItems`): the items that make up the kit, one row per component with `Assembly_ID`
and `Item_ID` (V from the FK names), quantity and unit. The manual describes the detail grid as the
same item-detail layout used in invoices, and the row also prints a group note line.

Use case the manual gives: a "cold group" (مجموعة البرد) sold as one kit, or a prescription assembled
for a neighbouring doctor.

### 2.16 إدارة الأصناف - item management (bulk maintenance)
**Form:** `frmItemManagment` (V, tag `FIM`). No table of its own; it writes to `Items`.
**Opens from:** البيانات الأساسية → إدارة الأصناف. **Type:** large grid window with a filter bar and a
column of action buttons.

This screen exists because the item list grows to thousands of rows and the pharmacy needs bulk
actions. It is a grid of items with:

- a filter row (نوع الصنف, الشركة المنتجة, المكان, حالة الصنف, has-movement) and a search box;
- check-box columns per row (enable / disable, print barcode, print dose);
- `cmdUpdateDisMethod_Click`: set `BuyPercentUpdateMethod` for the selected items at once
  (SQL `Update Items Set BuyPercentUpdateMethod = ...`, V);
- `cmdDisable_Click`: "stop every item with no movement" (message: هل تريد بالتأكيد إيقاف كل الأصناف
  التي ليس لها حركة فى البرنامج و تحويلها إلي غير عامل ؟, then
  `Update Items Set Enabled = 0 Where ID Not IN (Select Item_Id From vwWorkedItemsList)`, V);
- `cmdDisableNoPlace_Click`: stop every item with no place and no balance
  (`... Where IsNull(Place_ID,0) = 0 And ID Not IN (Select ID From vwItemsReportCount Where Item_Count <> 0)`, V);
- `cmdDisableWithoutTrans_Click`: stop every item with zero balance (V);
- `cmdEnabled_Click`: re-enable the selected items;
- `cmdItemsGroups_Click` / `cmdPlaces_Click` / `cmdItemsCompanies_Click`: assign a group, a place or a
  manufacturer to all selected items at once (`Update Items Set Group_Id = ...`,
  `Update Items Set Place_ID = ...`, `Update Items Set Company_ID = ...`, all V);
- `cmdSelectAllEn_Click` / `cmdSelectAllDis_Click`: select all / none.

Four sibling screens share this pattern, one per attribute (M): إدارة أنواع الأصناف, إدارة أماكن
الأصناف, إدارة شركات الأصناف, إدارة التصنيفات الدوائية. Each is `frmItemsGroupsManagment`,
`frmItemsPlaces`-style screen with a list of items on one side, the attribute list on the other, and
move buttons between them (forms: `frmItemsGroupsManagment`, `frmItemsMedGroupsManagment`, V).

**Why it matters for the rebuild:** this is the program's answer to bulk data hygiene, and it is
implemented as ad-hoc `UPDATE` statements from the client. It works, but every one of these is a
potential mass write with no transaction log entry the user can see.

---

### 2.17 بيانات الموظفين - employees
**Form:** `frmEmployees` (V, tag `FE`). **Table:** `Employees` (V, `FK_Employees_lkCity`).
**Opens from:** البيانات الأساسية → بيانات الموظفين. **Type:** large master-detail window: employee
list on one side, تفاصيل البيانات panel on the other, usual six buttons.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الموظف | Generated number | `ID` | int IDENTITY | V |
| 2 | كود الموظف | ≤ 20 chars | `Code` | nvarchar(20) | M, I |
| 3 | النوع | Gender (ذكر / أنثى) | `Gender` | tinyint | M, I |
| 4 | إسم الموظف | Full name, ≤ 60 chars | `Name` | nvarchar(60) | V |
| 5 | العنوان | ≤ 80 chars | `Address` | nvarchar(80) | M, I |
| 6 | الرقم البريدى | ≤ 10 chars | `ZipCode` | nvarchar(10) | M, I |
| 7 | المحافظة | Governorate, defaulted from the pharmacy profile | `State_ID` (via `City_ID`) | int | V (FK to lkCity) |
| 8 | المدينة | City, FK | `City_ID` | int → `lkCity.ID` | V |
| 9 | تليفون | Phone | `Tel` | nvarchar(20) | M, I |
| 10 | موبيل | Mobile | `Mobile` | nvarchar(20) | M, I |
| 11 | بريد إلكترونى | Email | `Email` | nvarchar(50) | M, I |
| 12 | الموقف التجنيدى | Military service status (males) or public service (females) | `MilitaryStatus` | nvarchar(40) | M, I |
| 13 | الحالة الإجتماعية | Marital status | `MaritalStatus` | nvarchar(20) | M, I |
| 14 | الوظيفة | Job, FK | `Job_ID` | int → `lkJobs.ID` | M, I |
| 15 | المرتب | Monthly salary | `Salary` | real | M, I |
| 16 | الرقم التأمينى | Social insurance number | `InsuranceNo` | nvarchar(30) | M, I |
| 17 | ملاحظات | ≤ 255 chars | `Notes` | nvarchar(255) | M, I |
| 18 | عامل | Active flag | `Enabled` | bit | M, I |

The manual adds two permission rules that matter (M): the salary field is hidden from a user who has
no right to see salary movements, and an employee who has a user account, or whose name appears on an
invoice, cannot be deleted.

Every transaction table carries `Employee_ID` next to `User_ID` (`StoreIncomingMaster.Employee_ID`,
`StoresOutToCustomer.Employee_ID`, `Expenses.Employee_ID`, `EmployeeSalaries.Employee_ID`,
`CheckTrans.Employee_ID`, `ServiceTrans.Employee_ID`, `StoreItemsBalanceChange.Employee_ID`,
`CashBoxInOut.Employee_ID`, `CashBoxValues.Employee_ID`, all V). So the model separates **who was
operating the program** (`User_Accounts`) from **which employee the movement belongs to**. That is a
good decision and the new program should keep it.

### 2.18 الوظائف - jobs
**Form:** `frmJobs` (V). **Table:** `lkJobs` (V). **Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الوظيفة | Generated number | `ID` | int IDENTITY | V (pattern) |
| 2 | إسم الوظيفة | ≤ 60 chars | `Name` | nvarchar(60) | V (pattern) |
| 3 | بيانات الوظيفة | Description of the job, ≤ 200 chars | `Description` | nvarchar(200) | M, I |

### 2.19 بنود المرتبات - salary items
**Form:** `frmSalaryItems` (V). **Table:** `lkSalaryItems` (V, `FK_EmployeeSalaries_lkSalaryItems`).
**Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم البند | Generated number | `ID` | int IDENTITY | V |
| 2 | إسم البند | Item name (حافز, سلفة, تأمينات, جزاء ...), ≤ 60 chars | `Name` | nvarchar(60) | V |
| 3 | نوع البند | Add to the salary or deduct from it | `AddSub` | tinyint | V |

`AddSub` is the sign switch used by the salary movement to add or subtract the amount. Cleaner than
the `InOut - 2` trick used elsewhere, but it is a different convention in the same database, which is
worth normalising in the rebuild.

### 2.20 بنود المصروفات - expense items
**Form:** `frmExpensesItems` (V). **Table:** `lkExpensesItems` (V, `FK_Expenses_lkExpensesItems`).
**Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم البند | Generated number | `ID` | int IDENTITY | V |
| 2 | إسم البند | Rent, telephone, taxes ... , ≤ 60 chars | `Name` | nvarchar(60) | V |
| 3 | وصف البند | Description or notes | `Description` | nvarchar(200) | M, I |

### 2.21 أنواع الأصول and بيانات الأصول - asset types and assets
**Forms:** `frmAssetsItems` (types, V) and `frmAssets` (assets, V). **Tables:** `lkStaticItems` (types,
V) and `lkStatics` (assets, V, `FK_lkStatics_lkStaticItems`, `FK_lkStatics_lkStores`).
**Opens from:** البيانات الأساسية → أنواع الأصول, and بيانات الأصول. **Type:** two popup list windows.

Asset types (`lkStaticItems`): رقم النوع (`ID`), الإسم (`Name`), ملاحظات (`Notes`), عامل (`Enabled`).

Assets (`lkStatics`):

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الأصل | Generated number | `ID` | int IDENTITY | V |
| 2 | الإسم | Asset name | `Name` | nvarchar(80) | V (pattern) |
| 3 | القيمة | Value at the start date | `Value` | real | M, I |
| 4 | تاريخ البدء | Start date of the asset in the books | `StartDate` | datetime | M, I |
| 5 | نوع الأصل | Asset type, FK | `StaticItem_ID` | int → `lkStaticItems.ID` | V (FK) |
| 6 | المخزن | Store the asset belongs to, FK | `Store_ID` | int → `lkStores.ID` | V (FK) |
| 7 | معدل الهلك | Depreciation rate | `DepreciationRate` | real | M, I |
| 8 | عامل | Active flag | `Enabled` | bit | M, I |
| 9 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |

The manual's caption for field 2 is wrong on screen (it says "إسم الخزينة الحالي", cash box, a copy-paste
from the cash-box screen). Worth noting as a real defect the user will recognise.

### 2.22 الصناديق و الخزائن - cash boxes
**Form:** `frmCashBox` (V). **Table:** `lkCashBox` (V). **Type:** popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الصندوق | Generated number | `ID` | int IDENTITY | V |
| 2 | اسم الصندوق | Cash box name | `Name` | nvarchar(60) | V |
| 3 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |
| 4 | المسئول | Employee responsible for the box | `Employee_ID` | int → `Employees.ID` | M, I |
| 5 | عامل | Active flag; inactive boxes disappear from the movement screens | `Enabled` | bit | V (`lkCashBox.Enabled`) |

One box is chosen as the default in Program Options and is then pre-selected on every movement that
needs a box.

### 2.23 أنواع حركات الصناديق - cash-box transfer types
**Form:** `frmBoxTransferType` (V, tag `FBTT`). **Table:** `lkBoxTransferType` (V).
**Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم البند | Generated number | `ID` | int IDENTITY | V |
| 2 | اسم البند | Movement type name | `Name` | nvarchar(60) | V |
| 3 | نوع البند | Add or remove. The manual says explicitly that this field changes nothing in the program, it is for information only | `InOut` | tinyint | M, I |
| 4 | ملاحظات | Notes | `Notes` | nvarchar(255) | M, I |

Verified messages from this screen (V): "يجب كتابة رقم نوع الحركة أولاً", "يجب كتابة إسم نوع الحركة أولاً",
"هل تريد حذف نوع التحويل الحالى ؟", and the stored procedures `sp_lkBoxTransferTypeInsert` /
`sp_lkBoxTransferTypeUpdate` / `sp_CashBoxTransferCanDeleteItem` / `sp_CashBoxTransferGetCount` /
`sp_CashBoxTransferGetTotal`.

### 2.24 أنواع حركة الخزينة (صادر / وارد) - cash-box in/out types
**Form:** `frmBoxInOut` (V, tag `FBIO`). **Table:** `lkBoxInOutItems` (V). **Type:** small popup list
window, same shape as 2.23: `ID`, `Name`, `InOut` (صادر/وارد), `Notes`. Used by حركة الخزينة.

### 2.25 الصيدليات و المخازن - stores and pharmacies
**Form:** `frmStores` (V). **Table:** `lkStores` (V). **Opens from:** البيانات الأساسية →
الصيدليات و المخازن. **Type:** master-detail window with a store list and a detail panel.

This is the multi-branch table: a pharmacy plus any number of stores, all posting into one database.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الفرع | Generated branch number | `ID` | int IDENTITY | V |
| 2 | كود المخزن | ≤ 10 chars | `Code` | nvarchar(10) | M, I |
| 3 | إسم المخزن | ≤ 50 chars | `Name` | nvarchar(50) | V |
| 4 | المدير المسئول | Storekeeper name, ≤ 60 chars | `Manager` | nvarchar(60) | M, I |
| 5 | العنوان | ≤ 80 chars | `Address` | nvarchar(80) | M, I |
| 6 | المحافظة | Governorate | `State_ID` (via `City_ID`) | int | M, I |
| 7 | المدينة | City, FK | `City_ID` | int → `lkCity.ID` | M, I |
| 8 | تليفون | ≤ 20 chars | `Tel` | nvarchar(20) | M, I |
| 9 | فاكس | ≤ 20 chars | `Fax` | nvarchar(20) | M, I |
| 10 | بريد إلكترونى | ≤ 50 chars | `Email` | nvarchar(50) | M, I |
| 11 | سجل تجارى | Commercial register of that branch | `CR` | nvarchar(30) | M, I |
| 12 | بطاقة ضريبية | Tax card of that branch | `TaxCard` | nvarchar(30) | M, I |
| 13 | ملاحظات | ≤ 255 chars | `Notes` | nvarchar(255) | M, I |
| 14 | عامل | Active flag; an inactive store is hidden from movements and reports | `Enabled` | bit | M, I |

`Store_ID` is carried on almost every transaction table, on `Items` and on `lkCashBox` usage, so the
store dimension is present everywhere. That is a real strength of this schema for a multi-branch
pharmacy.

### 2.26 بيانات الأطباء and تخصصات الأطباء - doctors and specialties
**Forms:** `frmRefDoctors` (V) and `frmDoctorsSpecial` (V). **Tables:** `RefDoctors` (V) and
`lkDoctorsSpecial` (V). **Opens from:** البيانات الأساسية → بيانات الأطباء, and تخصصات الأطباء.
**Type:** popup master-detail window for doctors, small list window for specialties.

Doctors (`RefDoctors`):

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الطبيب | Generated number | `ID` | int IDENTITY | V |
| 2 | التخصص | Specialty, FK | `Special_ID` | int → `lkDoctorsSpecial.ID` | M, I |
| 3 | إسم الطبيب | ≤ 60 chars | `Name` | nvarchar(60) | V |
| 4 | عنوان الطبيب | ≤ 80 chars | `Address` | nvarchar(80) | M, I |
| 5 | الرقم البريدى | ≤ 10 chars | `ZipCode` | nvarchar(10) | M, I |
| 6 | المحافظة | Governorate | `State_ID` | int | M, I |
| 7 | المدينة | City, FK | `City_ID` | int → `lkCity.ID` | M, I |
| 8 | تليفون | ≤ 20 chars | `Tel` | nvarchar(20) | M, I |
| 9 | فاكس | ≤ 20 chars | `Fax` | nvarchar(20) | M, I |
| 10 | موبيل | ≤ 20 chars | `Mobile` | nvarchar(20) | M, I |
| 11 | بريد إلكترونى | ≤ 50 chars | `Email` | nvarchar(50) | M, I |
| 12 | عامل | Active flag; the doctor then appears in the sales invoice | `Enabled` | bit | M, I |
| 13 | ملاحظات | ≤ 255 chars | `Notes` | nvarchar(255) | M, I |

Buttons: the usual six plus تقرير (F7) and جدول (F8).

Specialties (`lkDoctorsSpecial`): `ID` and `Name`, plus notes. The manual does not give a field table
for it; the table is verified through the form name and the FK pattern.

### 2.27 بيانات المحافظات - governorates
**Form:** `frmState` (V). **Table:** `lkState` (V). **Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم المحافظة | Generated number | `ID` | int IDENTITY | V |
| 2 | إسم المحافظة | ≤ 50 chars | `Name` | nvarchar(50) | V |
| 3 | مفتاح النداء الآلى | Dialling code for the governorate, up to 5 digits, used by the phone-dial feature | `DialCode` | nvarchar(5) | M, I |

A governorate that has cities cannot be deleted.

### 2.28 بيانات المدن - cities
**Form:** `frmCity` (V). **Table:** `lkCity` (V, `FK_lkCity_lkState`). **Type:** small popup list window.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم المدينة | Generated number | `ID` | int IDENTITY | V |
| 2 | إسم المدينة | ≤ 50 chars | `Name` | nvarchar(50) | V |
| 3 | المحافظة | Parent governorate, FK | `State_ID` | int → `lkState.ID` | V |

The filter pattern `City_ID IN (Select ID From lkCity Where State_ID = ...)` appears throughout the
program (V), which confirms that governorate filtering on every screen runs through the city table.

---

### 2.29 حسابات المستخدمين - user accounts
**Form:** `frmUserAccounts` (V). **Table:** `User_Accounts` (V). **Opens from:** ملف → حسابات
المستخدمين. **Type:** large window with an account list on one side and a tabbed detail area on the
other. The tabs are the permission groups (V, from the Arabic tab captions in the executable):
`بيانات الحساب`, `سماحيات كارت الصنف`, `سماحيات الفواتير`, `قواعد البيانات`, `صلاحيات عامة`.

#### Tab 1, بيانات الحساب

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الحساب | Generated, never reused | `ID` | int IDENTITY | V |
| 2 | إسم الموظف | The employee this login belongs to; one employee may have several accounts | `Employee_ID` | int → `Employees.ID` | V |
| 3 | إسم الحساب | Login name, unique, ≤ 20 chars | `User_Name` | nvarchar(20) | V |
| 4 | كلمة المرور | Password, ≤ 20 chars, digits and special characters allowed | `Password` | nvarchar(20) | V (column), M (limit) |
| 5 | مشرف | Supervisor: may create other accounts and edit other users' permissions | `IsAdmin` (name not proven) | bit | M, I |
| 6 | عامل | Account active | `Enabled` | bit | M, I |

The login screen (`frmLogin`, V) asks for `اسم المستخدم` and `كلمة المرور` and shows
"تأكد من صحة إسم المستخدم و كلمة المرور" on failure and "يجب كتابة كلمة المرور" when the password is
empty (V).

**Security note for the rebuild, stated plainly:** the password is a plain `nvarchar(20)` column and
the program compares it directly. There is no hashing and no salting anywhere in the executable. This
is the single worst technical decision in the program and it must not be carried over.

#### Tabs 2 to 5, the permission groups

The permissions are stored per account as fixed named flags, not as rows in a permission table: the
manual lists each one by name and the program shows them as check boxes grouped in tabs. Roughly 60
named permissions exist. The groups and their members (M):

**سماحيات كارت الصنف** (item card): الاطلاع على بيانات الصنف المالية, تعديل سعر الصنف,
تعديل خصم الشراء, تعديل حد بيع الأصناف, تعديل حد الطلب, تعديل متوسط سعر الشراء,
الاطلاع على متوسط سعر الشراء.

**سماحيات الفواتير** (invoices): كل فواتير الوارد, كل فواتير البيع, كل فواتير مرتجع العملاء,
كل فواتير مرتجع الموردين, تخطي نسبة الشراء في البيع, إدخال المتحصل من الفواتير,
تعديل الفواتير السابقة للتاريخ الحالي, تخطي حد البيع, تعديل التاريخ في البرنامج,
تعديل نسبة خصم البيع, تعديل سعر البيع, متحصل أقل من نسبة التحمل, تغيير / تعديل المخزن,
إمكانية عمل خصم إضافي, بيع الأصناف المنتهية الصلاحية, فترة السماح لمرتجع العملاء,
فترة فتح الفواتير.

The last two are numeric, not flags: a number of days. Everything else is a bit.

**قواعد البيانات** (database): تحرير الفواتير, إسترجاع قاعدة البيانات, عمل نسخة احتياطية من قاعدة
البيانات, صيانة قاعدة البيانات.

**صلاحيات عامة** (general): the same four as the database group in the manual's second listing plus
the general on/off items; the manual repeats them, so treat the exact split between the two tabs as
unconfirmed.

Permission enforcement messages that the program really shows (V): "لا يجوز للمستخدم الحالى تعديل
الفاتورة ... تأكد من صلاحيات المستخدم", the same for delete, for supplier-return invoices, for damaged
movements and for inter-store transfers. So the checks are real, they are just spread through the code.

### 2.30 صلاحيات الدخول على شاشات البرنامج - screen access permissions
**Form:** `frmPermissionForms` (V, tag `FPermissionForms`). **Storage:** the same `User_Accounts` row
(V: the flags live on the account, there is no permission table in the program's table list).
**Opens from:** a button on the account screen. **Type:** large grid: one row per screen, one column
per access level, radio buttons inside the grid.

Access levels (M), in the order the manual lists them:

| Level | Meaning |
| --- | --- |
| لا دخول | The screen is refused entirely: its toolbar icon greys out and the menu item does not open it |
| قراءة فقط | Read only. No new, no edit, no delete |
| تعديل فقط | Edit existing records only, no new, no delete |
| جديد و تعديل | New and edit |
| جديد و تعديل و حذف | Full rights |
| جديد فقط | New only |

Not every screen gets all six. The manual singles out three-level screens (لا دخول / قراءة فقط /
تعديل فقط): بيانات صيدليتى, خيارات البرنامج, حسابات المستخدمين, سماحيات الشاشات, سماحيات التقارير.
The account screen itself is special-cased: the new/edit/delete permissions do not apply to it.

The grid covers every screen in the menu tree, grouped by menu: قائمة ملف, البيانات الأساسية,
بيانات الحركة, and the report entries are handled on the sibling screen below.

### 2.31 صلاحيات الدخول على التقارير - report access permissions
**Form:** `frmPermissionReports` (V). Same grid model, one row per report, same access levels, with
the extra rule that "لا دخول" greys out the report button on the screens that own it (M).

### 2.32 خيارات البرنامج - program options
**Form:** `frmOptions` (V). **Table:** `Options` (V). **Opens from:** ملف → خيارات البرنامج.
**Type:** large tabbed window, five tabs. `Options` is a single-row settings table.

**Tab 1, قاعدة البيانات** (database, server edition only for most of it):

| Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- |
| إسم الجهاز الرئيسى | Name of the machine holding the database | `ServerName` | nvarchar(60) | M, I |
| مسار النسخة الإحتياطية | Folder for backup files | `BackupPath` | nvarchar(260) | M, I |
| عمل نسخة إحتياطية عند الغلق | Take a backup automatically when the program closes | `BackupOnClose` | bit | M, I |
| أخذ نسخة إحتياطية كل ... دقيقة | Periodic backup interval in minutes | `BackupPeriod` | int | M, I |
| كلمة الصيدلية | Footer line printed on every sales invoice ("مع الشكر ..."), up to 300 chars | `InvoiceFooter` | nvarchar(300) | M, I |

The program refuses a backup period below 45 minutes with the message "يجب أن لا تقل فترة النسخة
الإحتياطية عن 45 دقيقة على الأقل لكى لا تؤثر على كفاءة البرنامج" (V).

**Tab 2, القيم الإبتدائية** (defaults used when a new record or invoice opens):

| Field (Arabic) | Meaning |
| --- | --- |
| نسبة الضرائب على فاتورة الوارد | Default tax percentage for purchase invoices (starts at 1) |
| Modem COM Port | COM port of the fax modem used by the phone-dial buttons |
| الخزينة | Default cash box |
| ربط الخزينة بكل الأجهزة | Whether the cash box is shared by all machines or per machine |
| المخزن | Default store/pharmacy |
| الموظف | Default employee on invoices (receiver or seller) |
| العميل | Default customer for a new sale ("زبائن" / cash customer) |
| الطبيب | Default doctor for a new sale ("متنوعات") |
| استخدام كود الصنف | Use the item code instead of the item name in invoices and orders |
| استخدام درج النقدية | Cash drawer connected (per machine) |
| بداية الشهر المالي | Financial month start day, used by salaries, expenses and as the default for new parties |

**Tab 3, التقارير** (reports):

| Field (Arabic) | Meaning |
| --- | --- |
| إظهار بيانات الصيدلية في التقارير | Print the pharmacy header on invoices |
| طباعة الفواتير بطريقة متوالية بدون فاصل | Continuous printing of several invoices with no page break |
| طريقة طباعة الفواتير | Invoice print layout (two methods) |
| ترتيب طباعة الأصناف في الفواتير | Item sort order in printed invoices (three methods) |
| طابعة الكاشير | Receipt printer for the "bon" style sale |
| طباعة السجل التجارى / البطاقة الضريبية / رقم الحركة و عدد الأصناف / عنوان الصيدلية / خدمة التوصيل | Individual print switches |

**Tab 4, الأصناف** (items):

| Field (Arabic) | Meaning |
| --- | --- |
| طريقة تحديث نسبة الشراء | Global default for `Items.BuyPercentUpdateMethod`: no update / last purchase / average |
| إسم الصنف | Show the Arabic or the English name |
| طريقة عرض إسم الصنف | Ten name layouts (name only, name + type, name + company, type + company + name ...) |
| تقريب الخصم لأقرب رقم صحيح | Round the discount percentage when the margin is recomputed |
| تعديل سعر الجمهور في كارت الصنف | Allow the purchase invoice to update the public price |
| إظهار الأصناف ذات الرصيد فقط في فاتورة ... | Hide zero-balance items in the invoice search |

**Tab 5, عامة** (general):

| Field (Arabic) | Meaning |
| --- | --- |
| عدد حروف إستدعاء الصنف | How many typed characters trigger the item auto-complete |
| عدد شهور التحذير لتاريخ الصلحية | Months of warning before expiry; the program refuses to sell, buy or return an expired item or one expiring this month |
| قيمة خدمة التوصيل | Delivery charge used on the sales invoice |
| جعل الموظف هو المستخدم | Use the logged-in user's employee as the invoice employee |
| نظام طباعة الملصقات | Which label layout (from the label settings screen) barcode printing uses |
| طباعة الباركود / إسم الصنف / تاريخ الصلحية / تليفون الصيدلية / إسم الصيدلية | Barcode label print switches |

The `Options` table is the program's global state. It is read at start-up and written from this
screen. In the new design this belongs in a settings table with typed rows, not 40 columns on one row,
but the field list above is the requirement list.

### 2.33 خصائص طباعة ملصقات الباركود - barcode label layouts
**Form:** `frmLabelsSettings` (V). **Table:** `Labels` (V). **Opens from:** ملف → خصائص طباعة ملصقات
الباركود. **Type:** master-detail window: layout list on one side, detail panel plus a to-scale sketch
of the label sheet on the other.

| # | Field (Arabic) | Meaning | DB column | Type | Ev |
| --- | --- | --- | --- | --- | --- |
| 1 | رقم الخيار | Generated | `ID` | int IDENTITY | V (pattern) |
| 2 | إسم الخيار | Layout name, ≤ 50 chars | `Name` | nvarchar(50) | M, I |
| 3 | عدد الصفوف | Rows of labels per sheet | `Rows` | smallint | M, I |
| 4 | عدد الأعمدة | Columns of labels per sheet | `Cols` | smallint | M, I |
| 5 | الهامش الأيسر | Left margin, mm | `MarginLeft` | smallint | M, I |
| 6 | الهامش العلوي | Top margin, mm | `MarginTop` | smallint | M, I |
| 7 | الفاصل الرأسي | Vertical gap between label rows, mm | `GapV` | smallint | M, I |
| 8 | الفاصل الأفقي | Horizontal gap between label columns, mm | `GapH` | smallint | M, I |
| 9 | عرض الملصق | Label width, mm | `LabelWidth` | smallint | M, I |
| 10 | إرتفاع الملصق | Label height, mm | `LabelHeight` | smallint | M, I |

All measurements are millimetres, and the screen draws a diagram of the sheet so the user can see
which measurement is which. The layout chosen in Program Options is what barcode printing uses.

### 2.34 تسجيل البرنامج / حول البرنامج - registration and about
**Forms:** `frmRegister`, `frmAbout` (V). **Opens from:** تعليمات → تسجيل البرنامج, and
تعليمات → حول البرنامج.

- تسجيل البرنامج (registration): serial-number entry that unlocks the program. There is a separate
  `FixExpire.exe` in the program folder and an expiry mechanism (`Serial`, `ExpireDate` strings appear
  in the program), so licensing is tied to a serial with an expiry date.
- حول البرنامج (about): vendor details (Advanced Information Technology), registration state, and a
  button that lists the components of the machine.
- The manual also documents a "تعليمات البرنامج" item that simply opens `Help.pdf`, which is the file
  analysed here.

---

### 2.35 Database maintenance, backup and restore (File menu, server edition only)
Four menu items, each backed by a small separate executable in the program folder. This part of the
admin surface is where a pharmacy actually loses data, so the behaviour is worth spelling out.

| Menu item | Executable (V) | What it does (V from the tool's own strings, M from the manual) |
| --- | --- | --- |
| صيانة قاعدة البيانات | `Repaire_DB.exe` | Runs a sequence: detach database, check database, quick repair, repair indexes, bring the database back online, shrink its size. The tool reports each step ("تم الإنتهاء من فصل قاعدة البيانات ...", "... فحص ...", "... الإصلاح السريع ...", "... إصلاح فهارس ...", "... إعادة قاعدة البيانات للعمل ...", "... ضغط حجم قاعدة البيانات ..."). The manual requires that nobody use the program on any machine while this runs |
| عمل نسخة إحتياطية | `Backup_DB.exe` | Backs up to the folder set in Program Options (Ctrl+B). Message on success: "تم الإنتهاء من عمل النسخة الإحتياطية" |
| إستعادة نسخة بيانات | `Restore_DB.exe` | Restores a chosen `.bak` over the live database. Asks "هل تريد عمل نسخة إحتياطية قبل إسترجاع البيانات ؟" first, then opens a file dialog. The manual insists the program be closed and reopened afterwards |
| ترتيب ملفات البيانات | `DefrageDB.exe` | Defragments the data files ("ترتيب ملفات البيانات", "أنتهى العمل ...") |

Other admin utilities present in the folder (V, purpose from their own strings where available):

| Executable | Purpose |
| --- | --- |
| `BkPeriod.exe` | Periodic/scheduled backup helper (only inside `Server.7z`; the repo copy of the folder does not contain it) |
| `UnLock.exe` | تحرير الفواتير: clears the edit lock on invoices. Prompt: "هل تريد تحرير الفواتير؟" |
| `ChangeServer.exe` | Sets the database server name on a client install |
| `DBExist.exe` | Checks whether the database exists (first-run / install check) |
| `RemSusp.exe` | Reports "تم الإنتهاء من الإصلاح ..." (repair finished). Exact target unconfirmed |
| `FixExpire.exe` | Licensing/expiry repair. Purpose inferred from the name and the program's expiry strings |
| `UnitsErrors.exe` | Duplicate-item-code repair grid: columns رقم الصنف, اسم الصنف, الرقم المكرر, مرات التكرار |
| `Prop.exe`, `AD.exe`, `TV.exe` | No Arabic or English UI strings found; purpose not established. `TV.exe` is 11 MB and may be a separate viewer. Report as unknown |

The backup files in the repo (`backup.Bak`, `Data/Pharmatrackerp_Backup.bak`) are plain SQL Server MTF
backups of database `PharmaStores`, which confirms the backup menu item writes a standard `.bak` and
nothing proprietary.

---

## 3. What the master-data layer says about this schema

Points that matter for designing the replacement, all grounded in the evidence above.

**Strengths worth keeping**

1. **Balances are derived, never stored.** Party balances come from `ClientsSupplierAccounts` with
   `SUM(Amount * (InOut - 2))`; item balances come from the movement detail tables through the views
   (`vwItemsReportCount`, `vwItemsStock*`). There is no `Balance` column on `Items` or on
   `ClientsSupplier`. That is exactly the property the user asked for, and this program already has it.
2. **One party table, one account table.** Customers and suppliers share `ClientsSupplier` plus a role
   flag, and share `ClientsSupplierAccounts` for movements. Cheap to maintain, no duplicate party lists.
3. **Store dimension everywhere.** `Store_ID` on items and on every transaction table, with
   `lkStores` holding pharmacies and warehouses in one list.
4. **Unit ladder with factors, not free text.** `ItemsUnits` (`UnitFactor`, `DefaultUnit`, `BasicUnit`)
   plus a per-group default ladder means quantity conversion is arithmetic, not guesswork.
5. **Employee and user are separate.** `User_Accounts.Employee_ID` links a login to a person, and every
   movement stores both `User_ID` and `Employee_ID`, so "who typed it" and "whose sale it was" are
   different facts.
6. **Item master is rich where a pharmacy needs it:** active ingredient list per item (which also
   generates the alternatives list), pharmacological class, manufacturer with a display order,
   shelf place, expiry tracking switch, reorder level, maximum level, sale limit, per-item flags for
   scheduled and shortage drugs.

**Weaknesses to fix, not copy**

1. **Passwords in clear text** (`User_Accounts.Password`). Must be hashed.
2. **Money and quantities in `real`/`float`.** `Price`, `DiscountIN`, `Amount`, `Qty`, `TotalInvoice`
   are all floating point. Rounding errors in a pharmacy account are not acceptable; use `decimal`.
3. **Three different sign conventions in one database:** `InOut` with the `- 2` offset
   (`ClientsSupplierAccounts`, `CashBoxInOut`), `AddSub` on salary items, and `IsLocal` used inverted
   for "imported". Pick one and document it.
4. **Flags as ad-hoc columns on `Items`** (`Rare`, `ImportantItem`, `IsTabled`, `UpdatePrice`,
   `IsBarcode`, `IsDose`, `NoDiscount`, `HasExpired`, `IsAccessory`, `IsLocal`). Each new flag needs a
   schema change. A small attribute table would scale better, or at least name them consistently
   (`ISTabled` and `IsTabled` both appear, V).
5. **Permissions as ~60 fixed columns** on `User_Accounts`. Adding a screen means altering the table
   and the client. The screen-access grid in 2.30 already proves the row model is the right one: it is
   a screen × level grid on the UI side, stored as flags on the data side.
6. **No concurrency control.** No `rowversion`/`timestamp` anywhere in the master tables, and edits are
   last-write-wins from a VB6 client over a network share. Two machines editing one item silently
   overwrite each other.
7. **Bulk maintenance by direct `UPDATE` from the client** (item management screen, section 2.16), with
   no audit trail.
8. **Dead fields shipped and documented as dead:** `أقصى حد للفاتورة` on the contract screen, `نوع البند`
   on both cash-box type screens. The manual states they do nothing.
9. **Views created at runtime WITH ENCRYPTION**, so the business logic in the reports cannot be
   audited or migrated without the vendor. A migration project must rewrite those reports from
   observed output, not from the definitions.
10. **Bilingual name pairs everywhere** (`Name` / `NameE`, `NameA` / `NameE`) with inconsistent naming
    (`lkUnits` uses `NameA`, everything else uses `Name`). Normalise to one pair naming rule.

---

## 4. Gaps and what needs confirming

Ranked by how much they would change the blueprint.

1. **Exact column names and types for the small lookup tables** (`lkServices`, `lkBanks`, `lkJobs`,
   `lkSalaryItems`, `lkExpensesItems`, `lkStatics`, `lkStaticItems`, `lkBoxInOutItems`,
   `lkBoxTransferType`, `lkDoctorsSpecial`, `RefDoctors`, `Labels`, `Options`, `lkMyCompany`,
   `User_Accounts` permissions, the reasons table). The tables are verified; the columns above are
   mapped from the manual. The schema worker's file is the authority here.
2. **Where permissions physically live.** The executable has no permission table and the account row
   is the natural home, but I did not see the column list. If the schema file shows a permission table
   instead, section 2.30's storage line needs correcting.
3. **The reasons table name** (`lkReasons` vs two tables `lkReasonsRC` / `lkReasonsRS`). Procedures for
   both directions exist; the table list shows neither explicitly.
4. **`ItemsTax` shape.** A child table of `Items`, written on save (`Insert Into ItemsTax`,
   `Delete From ItemsTax Where Item_ID = ...`). Whether it holds one row per item or one row per item
   per date is unresolved.
5. **`ItemsDoseText` columns.** The dose/usage text is stored, but the manual does not document the
   screen's fields.
6. **Window types.** My popup / large-window / grid classification is inferred from the manual's
   layout descriptions. If the user wants a rendered comparison, the screenshots in `Help.pdf` pages
   24 to 99 show each master-data screen; I read the text, not the images.
7. **`Prop.exe`, `AD.exe`, `TV.exe`** have no readable strings. Their role is unknown.

---

## 5. Coverage

Screens documented in this file: 34, covering the whole master-data menu plus the administration items
in the File menu:

pharmacy profile · suppliers · customers · customer types and contracts · services · banks ·
customer return reasons · supplier return reasons · item card (header, suppliers, ingredients,
alternatives, units, dose text, filters, buttons, permissions) · active ingredients · item groups and
their default unit ladders · pharmacological classes · manufacturers · units · places · assembled
items and their components · item management and the four bulk attribute screens · employees · jobs ·
salary items · expense items · asset types · assets · cash boxes · cash-box transfer types ·
cash-box in/out types · stores · doctors · doctor specialties · governorates · cities · user accounts ·
screen permissions · report permissions · program options · barcode label layouts · login ·
registration · about · database maintenance · backup · restore · the eight admin utilities.

Outside this chunk (other workers): invoices (purchase, accessory purchase, sales, customer return,
supplier return, offsetting), orders (purchase and sales), stock movements (damaged, inter-store),
stock adjustments and opening balances, barcode printing screen, accounts (suppliers, customers,
cheques), salaries and expenses movements, cash box movements and stocktaking, invoice editing, and
the entire reports chapter with its ~40 reports.
