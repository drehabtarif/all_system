# PharmaCare Trial — Master data & administration

Chunk 02 of 4 for the PharmaCare program (folder `PharmaCare Trial/` in `drehabtarif/all_system`).
This file covers the master-data and admin surface: pharmacy profile, stores, drug groups, drugs, dosage forms, customers, suppliers/delegates, employees, users, permissions, settings, recycle bin, backup/restore, and the master-data reports.

Other chunks: `schema.md` (database), `main.md` (sales/purchase/stock screens), `rep1.md` / `rep2.md` (transaction reports).

## How this was verified

| Tag | Meaning |
|---|---|
| **[V]** | Read directly from the shipped files: `PharmaCareDB/DB/PharmaCareDB.sql` (schema + demo data + 140 procedures + 46 views), `Pharmacare.pdb` (source-file inventory), `Pharmacare.exe` (embedded SQL statements, control and resource keys), `forms` / `formbuttons` tables (screen and button registry). |
| **[I]** | Inferred from the above: screen layout, control type, label wording, grid column order, what a report footer contains. |

What I could **not** verify: on-screen field captions. Every visible label is stored in `Pharmacare/Languages/*.lang`, and those files are encrypted (the app carries `SSTCryptographer` and `XCrypt` classes; the three `.lang` files and `Ar/Pharmacare.resources.dll` contain no readable Arabic or English text). So the "field" column below gives the DB column plus its evident meaning, not the literal caption. Layout guesses are marked [I].

Nothing in the program folder was executed or modified; all work was on a scratch clone, read-only.

## 1. Program shape

- **Language / stack [V]**: VB.NET/C# Windows Forms on .NET Framework (`Pharmacare.exe`, 77 MB, plus `Pharmacare.pdb` with 691 source files under `...\pharmacare_2018-01-10_trial\windowsformsapplication1\`). UI built with DevComponents DotNetBar + SuperGrid + SuperTabControl, `MdiTabStrip`, Crystal Reports for .NET, `MySQLBackupRecovery.dll`, `Interop.Excel` for exports, `Newtonsoft.Json`, `DSBarCode` / `KeepDynamic.Barcode.CrystalReport` for barcode printing.
- **Database [V]**: MySQL (bundled `PharmaCareDB` MySQL install, `int(11)`, `utf8`, `ENGINE=InnoDB`). One dump, 117 tables, 46 views, 140 stored procedures, **7 foreign-key clauses in total**, 0 triggers.
- **Languages shipped [V]**: `English-LTR.lang`, `French-LTR.lang`, `العربية-RTL.lang` (encrypted), plus `ar-EG` satellite folder.
- **Session model [V]**: `users` → `user_group`/`usergroup2` permissions; `sessions` table holds an open POS session per user (`session_open`, `session_close`, `session_date`); `user_logs` records activity strings.
- **Navigation [V]**: the app is ribbon + tab based (`MainForm`, `superTabControl1`, `tabCtrlSettings`). The `forms` table is the screen registry: 117 rows with `Form_Name` (class name), `FormArabicName`, `FormEnglishName`, `FormType` (`Report` for Crystal reports, NULL otherwise), `TabName` (`Pharmacy`, `Drugs`, `Invoices`, `Exports and Revenues` — only report tabs are recorded), and `CrystalAr` / `CrystalEn` report class names. `formbuttons` holds 419 rows: per screen, the button name and the activity it grants (`Open`, `Save`, `Update`, `Delete`, `Print`, `Show`, `Barcode`, `Deliver`, `Transfer`, `ExportExcel`).
- **Permission model [V]**: two mechanisms coexist.
  1. Legacy: `user_group` = 118 `bit(1)` checkboxes per group (one column per menu item / button), plus `Group_Name`, `Notes`.
  2. Current: `usergroup2` (name, notes, visible, `ChkDrugsTableWarning`) + `group_permission` rows keyed by `FormButtons_ID` (`update group_permission set Check=? where groupid=? and Formbutton=(select FormButtons_ID from formbuttons where FormID=? and Button_Activity=?)`).
  Both tables are joined to `users.UG_ID`, so their IDs must stay in sync — in the shipped demo data they already disagree (`users.U_ID=1` has `UG_ID=4`, and `usergroup2` id 4 is called "Group 1" while `user_group` id 1 is "Administrator").

## 2. Screen inventory in this chunk

Type column: **grid** = list screen with toolbar, **grid+popup** = list plus a modal editor/quick-add, **form** = single-record form, **report** = filter panel that opens a Crystal viewer, **message** = dialog only.

| # | Form ID | Screen (AR) | Screen (EN) | Type | Buttons [V] |
|---|---|---|---|---|---|
| 1 | 1 | الصيدلية | Pharmacy (profile) | form | PharmacyData:Open, btnSave |
| 2 | 2 | الصيدليات المجاورة | Pharmacies nearby | grid+popup | buttonItemPharmaciests:Open, Save, Update, Delete |
| 3 | 4 | المخازن | Stores | grid+popup | AddStore:Open, Save, Update, Delete |
| 4 | 12 | الأقسام | Departments (drug groups) | grid+popup | AddDepartment:Open, Save, Update, Delete |
| 5 | 13 | الأدويه | Drugs | grid+popup | AddMedicine:Open, Save, Update, Delete |
| 6 | 14 | الإدوية البديلة | Alternative drugs | grid+popup | AlterMedicen:Open, btnSave |
| 7 | 16 | الشكل الدوائى | Dosage form | grid+popup | drugFormula:Open, Save, Update, Delete |
| 8 | 116 | الجرعات | Dosages | grid+popup | btnItmDosage:Open, Save, Update, Delete |
| 9 | 75 | الأرصدة الإفتتاحية للأدوية | Drugs beginning balances | grid+popup | BeginingBalances:Open, Add, Save, Update, Delete |
| 10 | 15 | كشكول النواقص | Notebook shortcomings | grid | Notebookshortcomings:Open, Save, Delete, Print, Show |
| 11 | 17 | طباعة باركود | Print barcode | popup | PrintBarcode:Open, btnPrint |
| 12 | 18 | البحث | Searching (drug search) | popup | Search:Open |
| 13 | 71 | دمج مخازن | Merge stores | form | MergeStores:Open, btnSave |
| 14 | 30 | العملاء | Customers | grid+popup | Customers:Open, bnSave, btnUpdate, btnDelete |
| 15 | 77 | مجموعات العملاء | Customers groups | grid+popup | CustomersGroups:Open, Save, Update, Delete |
| 16 | 31 | حساب العملاء | Customer accounts | grid | CustomersAccounts:Open, btnShow:Save |
| 17 | 35 | الشركات المنتجة | Producer companies | grid+popup | Companies:Open, Save, Update, Delete |
| 18 | 78 | شركات التوزيع | Distribution companies | grid+popup | DistributionCompanies:Open, Save, Update, Delete |
| 19 | 36 | المتعامل معهم | Delegates (supplier reps) | grid+popup | Delegates:Open, Save, Update, Delete |
| 20 | 37 | حسابات المتعامل معهم | Delegates accounts | grid | DelegatesAccounts:Open, BtnOK:Save |
| 21 | 3 | الموظفين | Employees | grid+popup | Employee:Open, Save, Update, Delete |
| 22 | 65 | المستخدمين | Users | grid+popup | Users:Open, Save, Update, Delete |
| 23 | 66 | مجموعات المستخدمين | User group / permissions | grid+popup | btnItmUserGroup:Open, Save, Update, Delete |
| 24 | 64 | سلة المحذوفات | Recycle bin | grid | btnRecycleBin:Open |
| 25 | 85 | إعدادات عامة | General settings | form | GeneralSettings:Open, btnSave, btnShowAllUsers |
| 26 | 62 | إعدادات الأجهزة | Devices settings | form | buttonItemSettings:Open, btnSave |
| 27 | 61 | إعداد قاعدة بيانات | Database setting | form | buttonItemDBSetting:Open, btnSave |
| 28 | 63 | إعدادات العملات | Currency settings | form | buttonItemCurrency:Open, btnSave |
| 29 | 67 | نقطة البيع | Point of sales (device) | grid+popup | btnPOS:Open, Save, Update, Delete |
| 30 | 114 | إرسال التقارير | Sending reports (e-mail) | form | btnItmSendingReports:Open |
| 31 | 69 | عمل نسخة إحتياطية | Backup | popup | Backup:Open |
| 32 | 70 | إسترجاع نسخة إحتياطية | Restore | popup | Restore:Open |
## 3. Screens, field by field

### 3.1 Pharmacy profile — الصيدلية (form 1, class `AddPharmacyData`)

**Type**: single-record form, one row only [V: every read query ends in `Limit 1` or has no WHERE]. Opened from the ribbon item `PharmacyData`; the only action is Save (no Update/Delete buttons — the app always updates row `P_ID`). **[I]** one tab, header block with logo pickers, footer/receipt block, and a checkbox strip.

| Field | DB column | Type | Notes |
|---|---|---|---|
| pharmacy name | `pharmacyName` | varchar(45) | appears on receipts |
| owner | `OwnerName` | varchar(45) | |
| phone | `Phone` | varchar(20) | |
| mobile | `Mobile` | varchar(20) | |
| mobile 2 | `Mobile2` | varchar(20) | |
| mobile 3 | `Mobile3` | varchar(20) | |
| address | `Address` | varchar(500) | |
| fax | `Fax` | varchar(60) | |
| e-mail | `EMail` | varchar(45) | |
| logo path | `Logo` | varchar(200) | file path, printed on invoices |
| logo image | `LogoBLOB` | longblob | the actual image; read with `select LogoBLOB from pharmacy` |
| notes | `Notes` | varchar(5000) | |
| receipt footer text | `Footer` | varchar(50) | printed at the bottom of the receipt |
| receipt logo path | `logoReciept` | varchar(200) | |
| receipt logo image | `logoRecieptBLOB` | longblob | |
| "show user on receipt" | `ChkUser` | bit(1) def 1 | when true the receipt prints `select Name from users where U_ID=?` |
| "print receipt" | `ChkRecetPrint` | bit(1) def 1 | |
| *(PK)* | `P_ID` | int(11) AI | hidden |

**Behaviour [V]**: written through `insert_pharmacy_data` / `update_pharmacy_data` (17 columns in fixed order). Read by `selectpharmacy_data` view and by the receipt code (`PharmacyName,Phone,Mobile,Address,Logo,Footer,logoReciept`).

### 3.2 Pharmacies nearby — الصيدليات المجاورة (form 2, class `Pharmacies`)

**Type**: grid (DevComponents SuperGrid) + modal editor [I]; toolbar Save / Update / Delete, plus `buttonItemPharmaciests:Open` which opens the editor.

| Field | DB column | Type |
|---|---|---|
| name | `Pharmacies_Name` | varchar(100) |
| mobile 1..3 | `Pharmacies_Mobile1` … `Pharmacies_Mobile3` | varchar(20) |
| phone | `Pharmacies_Phone` | varchar(20) |
| fax | `Pharmacies_Fax` | varchar(30) |
| address | `Pharmacies_Address` | varchar(500) |
| notes | `Pharmacies_Notes` | varchar(500) |
| active | `Pharmacies_Status` | bit(1) def 1 |
| deleted flag | `Pharmacies_Recycle` | int(11) def 0 |
| *(PK)* | `Pharmacies_id` | int(11) AI |

**Behaviour [V]**: list = `select Pharmacies_id,Pharmacies_Name from pharmacies where Pharmacies_Recycle=0 and Pharmacies_Status=?`. Uniqueness check on name among non-deleted rows; Delete = `update pharmacies set Pharmacies_Recycle=2`, and the recycle-bin restore sets it back to 0.

### 3.3 Stores — المخازن (form 4, class `Stores`)

**Type**: grid + modal editor (`AddStore` opens `StoresQuickAdd`, a small popup form) [V: `StoresQuickAdd.cs` exists in the pdb].

| Field | DB column | Type | Notes |
|---|---|---|---|
| store name | `StoreName` | varchar(50) | unique among non-deleted |
| responsible employee | `ResponsibleName` | int(11) | FK to `employee.E_ID` (no DB constraint) |
| type | `Type` | varchar(20) | free text; demo row = "عام" (general) |
| is the expired-goods store | `Expired` | varchar(5) | string 'True'/'False', not a bit |
| phone / mobile / mobile2 / mobile3 / fax | `Phone`,`Mobile`,`Mobile2`,`Mobile3`,`Fax` | varchar(20)/(45) | |
| notes | `Notes` | varchar(5000) | |
| sale point (POS outlet) | `SalePoint` | bit(1) | |
| default store | `SDefault` | bit(1) def 0 | only one row may be true |
| visible | `store_visible` | bit(1) def 1 | |
| deleted flag | `store_Recycle` | int(11) def 0 | |
| *(PK)* | `S_ID` | int(11) AI | |

**Behaviour [V]**: editor load = `select S_ID,StoreName,ResponsibleName,Expired,Type,Phone,Mobile,Notes,Mobile2,Mobile3,Fax,SalePoint,SDefault,store_visible from store where S_ID=?`. Save/Update via `insert_store` / `update_store`. Validations found in the exe: unique name, only one `SDefault=1`, only one `Expired='True'`. Deleting an employee forces `update store set store_visible=Emp_visible where ResponsibleName=E_ID` (a store disappears when its manager is hidden). Merge stores (3.13) moves stock between two stores.

### 3.4 Departments — الأقسام (form 12, class `Departments`)

**Type**: grid + popup (`DepartmentsQuickAdd`) [V].

| Field | DB column | Type |
|---|---|---|
| department name | `DepartmentsName` | varchar(50) |
| notes | `Notes` | varchar(5000) |
| visible | `department_visible` | bit(1) def 1 |
| deleted flag | `department_Recycle` | int(11) def 0 |
| *(PK)* | `MD_ID` | int(11) AI |

**Behaviour [V]**: `insert_department` / `update_department` / `recycle_Departments`. Saving a department propagates its visible flag to every drug in it (`update medicine set medicine_visible=department_visible where Medicine_MD_ID=MD_ID`). Demo data ships 8+ departments: أدوية محلي, أدوية مصنعه, أدوية أستثماري, أدوية مستورد فرع وشركات, أدوية مستورد من الخارج, تجميل مستورد…

### 3.5 Drugs — الأدويه (form 13, class `Medicine`)

**Type**: grid + large modal editor (`MedicineQuickAdd`) [V]; grid columns are the columns the list query returns; toolbar Save / Update / Delete; Delete is a recycle with side effects (below).

| Field | DB column | Type | Notes |
|---|---|---|---|
| drug name | `MedicineName` | varchar(100) | unique among non-deleted |
| Arabic name | `ArabicName` | varchar(45) | |
| barcode | `Parcode` | varchar(45) | unique among non-deleted |
| international barcode | `Internatinal_Barcode` | varchar(40) | unique when not empty |
| QR code | `qr_code` | varchar(250) | scanned lookup `select * from medicine where qr_code=?` |
| Latin name | `LatinName` | varchar(45) | |
| chemical name | `ChemicalName` | varchar(45) | |
| active material | `ActiveMaterial` | varchar(70) | |
| type (unit / pack) | `Type` | varchar(45) | code branches on `Type='Unit'` |
| department | `Medicine_MD_ID` | int(11) | → `medicinedepartments.MD_ID` |
| dosage form | `DrugFormula` | int(11) | → `drugformula.DrugFormula_ID` |
| company | `Company_ID` | int(11) | → `company.C_ID` |
| packets per pack | `PacketsNum` | int(11) | divisor for unit/pack conversion |
| reason for use | `ReasonForUsing` | varchar(150) | |
| side effects | `SideEffects` | varchar(200) | |
| contraindications | `Contraindications` | varchar(150) | |
| description | `Description` | varchar(150) | |
| notes | `Notes` | varchar(5000) | |
| photo | `MedicinePhoto` | varchar(200) | path |
| purchase price w/o discount | `PriceWZdiscount` | decimal(12,3) | default 0 |
| sale price w/o discount | `PriceWZOUTdiscount` | decimal(12,3) | default 0 |
| discount % | `M_Discount` | double | default 0 |
| tax % | `tax_per` | double | default 0 |
| category | `Category` | varchar(20) | |
| minimum demand (reorder point) | `LimitDemand` | int(11) def 1 | drives "minimum needs" report |
| minimum invoice qty | `LimitInv` | int(11) def 0 | blocks selling below this |
| on-hand qty (cached) | `QTY` | int(11) def 0 | **stored total, updated by bills and beginning balances** |
| on-hand packets (cached) | `AllPacketswzQTY` | int(11) def 0 | second cached total |
| average discount | `AvgDis` | decimal(12,3) | cached |
| average sale price | `Avg_Sales_Price` | decimal(12,3) | cached |
| average consumption price | `Avg_Elmonsrf_Price` | decimal(12,3) | cached |
| sold quantity (cached) | `Sales_QTY` | int(11) def 0 | cached |
| last update | `M_LastUpdate` | datetime | |
| visible | `medicine_visible` | bit(1) def 1 | forced by department visibility |
| drugs-table warning | `ChkDrugsTable` | bit(1) def 0 | per-group warning flag |
| deleted flag | `medicine_Recycle` | int(11) def 0 | |
| *(PK)* | `M_ID` | int(11) AI | |

**Behaviour [V]**
- Editor load: `select PriceWZOUTdiscount,QTY,M_ID,Parcode,LatinName,ChemicalName,Type,ActiveMaterial,DepartmentsName,ReasonForUsing,SideEffects,MedicinePhoto,Contraindications,PacketsNum,Description,m.Notes,m.DrugFormula,Company_ID,Internatinal_Barcode from medicine m,medicinedepartments d where MedicineName=? and MD_ID=Medicine_MD_ID`.
- Save/Update: `insert_medicine` / `update_medicine` (24 and 26 parameters — the full list above).
- Delete is destructive in a surprising way: `update medicine set medicine_Recycle=2,ChemicalName=Parcode,Parcode=null,MedicineName=concat(MedicineName,'_old') where M_ID=?`. The barcode and the original name are released so the same drug can be re-entered, and the old row keeps the name with `_old` appended. Restore sets `medicine_Recycle=0` but does **not** give the name or barcode back.
- Duplicate checks: name, barcode, international barcode, QR code — all "among `medicine_Recycle!=2`".
### 3.6 Alternative drugs — الإدوية البديلة (form 14, class `AddAlternativeDrugsNew`)

**Type**: grid of alternatives for one drug, opened with a selected drug; single action Save [V]. **[I]** left pane = the main drug, right pane = search field + list of substitutes.

| Field | DB column | Type |
|---|---|---|
| main drug | `Main_M_ID` | int(11) → `medicine.M_ID` |
| substitute drug | `AlternativeMedicine_M_ID` | int(11) → `medicine.M_ID` |
| *(PK)* | `AM_ID` | int(11) AI |

**Behaviour [V]**: `add_alternatives(MID, name)` inserts `(Main_M_ID, (select M_ID from medicine where MedicineName=name))` — the popup passes a drug *name*, so the lookup is by name. Delete = `delete_alternativemedicine`. The grid behind it is `select Medicine_MD_ID,MedicineName from alternativemedicine,medicine` (substitutes are listed with their department).

### 3.7 Dosage form — الشكل الدوائى (form 16, class `DrugFormula`)

**Type**: grid + popup (`DrugFormulaQuickAdd`) [V].

| Field | DB column | Type |
|---|---|---|
| dosage form | `DrugFormula` | varchar(100) |
| notes | `Notes` | varchar(500) |
| visible | `drugformula_visible` | bit(1) def 1 |
| deleted flag | `drugformula_Recycle` | int(11) def 0 |
| *(PK)* | `DrugFormula_ID` | int(11) AI |

**Behaviour [V]**: `insert_drugformula` / `update_drugformula` / `recycle_drugformula`; uniqueness on the name; drugs reference it by `medicine.DrugFormula`.

### 3.8 Dosages — الجرعات (form 116, class `Dosages`)

**Type**: grid + popup [V].

| Field | DB column | Type |
|---|---|---|
| dosage name | `DO_DosageName` | varchar(300) |
| notes | `DO_Notes` | varchar(500) |
| state | `DO_State` | bit(1) def 1 |
| deleted flag | `DO_Recycle` | int(11) def 0 |
| *(PK)* | `DO_ID` | int(11) AI |

**Behaviour [V]**: `dosages_insert` / `dosages_update` / `dosages_recycle`. This table is **orphan data**: no other table and no query references `DO_ID` — dosages are a standalone list, not linked to a drug. **[I]** it was meant as a drug attribute but the link was never built.

### 3.9 Drugs beginning balances — الأرصدة الإفتتاحية للأدوية (form 75, class `BeginingBalances`)

**Type**: grid + add row dialog; buttons Add / Save / Update / Delete [V].

| Field | DB column | Type | Notes |
|---|---|---|---|
| drug | `B_B_M_ID` | int(11) | → `medicine.M_ID` |
| quantity (packs) | `B_B_QtyPackage` | int(11) | |
| quantity (units) | `B_B_QtyUnit` | int(11) | stored, never read by the insert procedure |
| expiry | `B_B_Expiration` | date | |
| store | `B_B_StoreID` | int(11) | → `store.S_ID` |
| *(PK)* | `B_B_ID` | int(11) AI | |

**Behaviour [V]**: `insert_Begining_Balance` writes the row and then **also** writes stock: inserts/updates `medicinstoreqtyprice (M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY)` and does `update medicine set QTY=QTY+qty`. Deleting a beginning-balance row therefore does not reverse the stock it created — one of the stored-total traps described in section 6.

### 3.10 Notebook shortcomings — كشكول النواقص (form 15, class `Notebookshortcomings`)

**Type**: grid + print [V]; buttons Save / Delete / Print / Show.

| Field | DB column | Type |
|---|---|---|
| drug | `Drug_ID` | int(11) → `medicine.M_ID` |
| date | `Notebookshortcomings_Date` | datetime |
| quantity requested | `Quantity` | int(11) |
| *(PK)* | `Notebookshortcomings_ID` | int(11) AI |

**Behaviour [V]**: the shortage list is written both manually and automatically from the sales screen (`insert into notebookshortcomings (Drug_ID,Notebookshortcomings_Date,Quantity) values (?,Now(),?)`); one row per drug is kept — `delete from notebookshortcomings where Drug_ID=?` before re-inserting. Print opens the `CrystalReportNoteBook` report (section 4.14).

### 3.11 Print barcode — طباعة باركود (form 17, class `MinimumPrice`)

**Type**: popup print dialog: pick drugs and quantities, then print [I]. Buttons PrintBarcode:Open, btnPrint [V].

Inputs it uses [V]: `medicine.MedicineName`, `Parcode`, `PriceWZOUTdiscount`, `Internatinal_Barcode`, and the label geometry from `printersetting` (`Rows`, `Columns`, `Width`, `Height`) with the printer from `printersettings.BarcodePrinter` and barcode type from `generalsettings.GS_BarcodeType`. Barcodes are rendered with `DSBarCode` / `KeepDynamic.Barcode.CrystalReport`. No table of its own — nothing is stored; it only prints. **[I]** the dialog shows a drug search box, a quantity, a "print price / print name" toggle set and a preview.

### 3.12 Searching — البحث (form 18, class `DrugSearch` / `DrugSmartSearch`)

**Type**: popup lookup grid [V: two form classes]. Reads `medicine` joined to `medicinedepartments`:

`select MedicineName,M_ID,AvgDis,PriceWZOUTdiscount,PriceWZdiscount,PacketsNum,Type,DepartmentsName,case when Type='Unit' then (AllPacketswzQTY DIV PacketsNum) else QTY end as QTY …`

So the search grid shows: drug name, ID, average discount, sale price, purchase price, packets per pack, type, department, and a computed on-hand quantity (packs → units conversion done in SQL). `DrugSmartSearch` adds barcode/QR scanning (`where qr_code=?` or `Parcode=?`) and a `like` search on name.

### 3.13 Merge stores — دمج مخازن (form 71, class `MergeStores`)

**Type**: small form: source store, target store, expiry date, drug (or "all"), then Save [I]. Backed by `Merge_stores(S_ID_from, S_ID_to, expiry, M_ID)` [V], which moves `medicinstoreqtyprice` rows from one store to the other for the given expiry (and per drug when `M_ID` is passed).
### 3.14 Customers — العملاء (form 30, class `Customers`)

**Type**: grid + modal editor (`CustomersQuickAdd`) [V]. Toolbar: Save (`bnSave` — the button name really is misspelled in `formbuttons`), Update, Delete.

| Field | DB column | Type | Notes |
|---|---|---|---|
| customer name | `CustomerName` | varchar(45) | unique among non-deleted |
| code | `Parcode` | varchar(45) | also unique among non-deleted |
| phone | `Phone` | varchar(20) | |
| mobile | `Mobile` | varchar(20) | |
| mobile 2 / 3 | `Mobile2`,`Mobile3` | varchar(20) | |
| fax | `Fax` | varchar(45) | |
| e-mail | `Email` | varchar(45) | |
| address | `Address` | varchar(500) | |
| notes | `Notes` | varchar(5000) | |
| "home customer" (delivery) | `Home` | bit(1) | filter `and Home=?Home` when picking a delivery customer |
| stop credit (no defer) | `Stopdefer` | bit(1) def 0 | sales screen refuses deferred payment |
| credit limit | `LimitedCredit` | double def 0 | |
| discount % | `C_Discount` | double def 0 | |
| group | `CustomerGroup_ID` | int(11) | → `customersgroups.CG_ID` |
| visible | `customers_visible` | bit(1) def 1 | |
| deleted flag | `customers_Recycle` | int(11) def 0 | |
| *(PK)* | `Cust_ID` | int(11) AI | |

**Behaviour [V]**: editor load = `select Cust_ID,CustomerName,Parcode,Phone,Mobile,Email,Address,Notes,Mobile2,Mobile3,Fax,Home,Stopdefer,CustomerGroup_ID,LimitedCredit,customers_visible,C_Discount from customers where Cust_ID=?`; save/update through `insert_customer` / `update_customer` (16 parameters). The screen shows a linked-invoice count before deleting (`select count(*) as invoices_cnt from customers`). Delete = `update customers set customers_Recycle=2` — the customer disappears from pickers (`customers_visible=true and customers_Recycle=0`) but the account rows stay.

### 3.15 Customers groups — مجموعات العملاء (form 77, class `CustomersGroups`)

**Type**: grid + popup (`CustomersGroupsQuickAdd`) [V].

| Field | DB column | Type |
|---|---|---|
| group name | `CG_Name` | varchar(100) |
| notes | `CG_Notes` | varchar(500) |
| visible | `CG_visible` | bit(1) def 1 |
| deleted flag | `CG_Recycle` | int(11) def 0 |
| *(PK)* | `CG_ID` | int(11) AI |

**Behaviour [V]**: `insert_CustomerGroup` / `update_CustomerGroup` / `recycle_CustomersGroups`. A group is only a label: no price list, no discount rule is attached to it (`C_Discount` lives on the customer).

### 3.16 Customer accounts — حساب العملاء (form 31, class `FormCustomerAccount`)

**Type**: grid of account movements with a "show" action; buttons CustomersAccounts:Open, btnShow:Save [V]. **[I]** filter strip (customer, date range) above the grid, and a payment-entry popup.

| Field | DB column | Type | Notes |
|---|---|---|---|
| customer | `C_ID` | int(11) | → `customers.Cust_ID` |
| debit (عليه) | `Debit` | decimal(30,3) def 0 | what the customer owes |
| credit (له) | `Credit` | decimal(30,3) def 0 | what the customer paid |
| date | `Date` | datetime | set to `NOW()` by the insert procedure, not by the field |
| time | `C_Time` | datetime | second timestamp |
| user | `U_ID` | int(11) | → `users.U_ID` |
| details | `Details` | varchar(100) | free text, used as a key by the bill code (`where Details=…`) |
| bill link | `bill_ID` | int(11) | → `bill.B_ID` (no constraint) |
| *(PK)* | `Customer_Accounts_ID` | int(11) AI | |

**Behaviour [V]**: `insert_customeraccounts` writes the account row and then, in the same transaction, moves cash: `update treasury set Tr_Amount=Tr_Amount+Credit`, inserts a `treasury_transaction` row, and adds to `pointofsale.pointofsale_Account`. So a customer payment is both a ledger row and a treasury mutation — there is no single source of truth. Balance is always computed on the fly (`select (ifnull(sum(Credit),0)-ifnull(sum(Debit),0)) as sum from customeraccounts where C_ID=?`, and the `sum_customeraccounts` view).

### 3.17 Producer companies — الشركات المنتجة (form 35, class `AddCompany`)

**Type**: grid + popup (`AddCompanyQuickAdd`) [V].

| Field | DB column | Type | Notes |
|---|---|---|---|
| name | `Name` | varchar(50) | unique per type |
| type | `Type` | varchar(20) | free text; separates producer / distribution / other suppliers |
| case / class | `Case1` | varchar(20) | second classifier used in queries (`where Case1='…'`) |
| notes | `Notes` | varchar(5000) | |
| phone | `Phone` | varchar(45) | |
| mobile / mobile2 / mobile3 | `Mobile`,`Mobile2`,`Mobile3` | varchar(45) | |
| address | `Address` | varchar(100) | |
| visible | `company_visible` | bit(1) def 1 | |
| deleted flag | `company_Recycle` | **varchar(45)** def '0' | the only recycle flag stored as text |
| *(PK)* | `C_ID` | int(11) AI | |

**Behaviour [V]**: `insert_company` / `update_company` (10 parameters), `recycle_AddCompany`. Renaming/visibility cascades to delegates of that company (`update delegate set delegate_visible=company_visible where CID=C_ID`). A company cannot be deleted while drugs reference it (`select count(*) from company where Type=…` is shown first).

### 3.18 Distribution companies — شركات التوزيع (form 78, class `DistributionCompanies`)

**Type**: grid + popup, same table and same columns as 3.17 [V]; the screen is a filtered view (`company.Type`) of the same supplier list. Two screens, one table — worth merging in the new program.

### 3.19 Delegates — المتعامل معهم (form 36, class `Delegates`)

**Type**: grid + popup (`DelegatesQuickAdd`) [V]. A delegate is the supplier's salesman/driver you actually buy from; every purchase invoice is booked against one.

| Field | DB column | Type | Notes |
|---|---|---|---|
| name | `Name` | varchar(45) | |
| company | `CID` | int(11) | → `company.C_ID` |
| address | `Address` | varchar(500) | |
| company phone | `CompanyPhone` | varchar(20) | stored, not in the insert procedure |
| delegate phone | `DelegatePhone` | varchar(20) | |
| delegate mobile | `DelegateMobile` | varchar(20) | |
| mobile 2 / 3 | `Mobile2`,`Mobile3` | varchar(20) | |
| fax | `Fax` | varchar(45) | |
| notes | `Notes` | varchar(5000) | |
| discount % | `D_Discount` | double | default purchase discount for this delegate |
| visible | `delegate_visible` | bit(1) def 1 | |
| deleted flag | `delegate_Recycle` | int(11) def 0 | |
| *(PK)* | `D_ID` | int(11) AI | |

**Behaviour [V]**: editor load joins the company to show its type: `select d.D_ID,d.CID,d.Name,d.Address,d.DelegatePhone,d.DelegateMobile,d.Notes,c.Type,d.Mobile2,d.Mobile3,d.Fax,delegate_visible,D_Discount from delegate d,company c where d.D_ID=? and d.CID=c.C_ID`. `insert_delegate` / `update_delegate` / `recycle_delegate`. Picking a delegate is always filtered by company class (`from delegate d,company c where d.CID=c.C_ID and c.Case1=…`).

### 3.20 Delegates accounts — حسابات المتعامل معهم (form 37, class `CusAndDeleAccounts`)

**Type**: grid + OK/Save action [V]. Same shape as 3.16 against `delegateaccount`: `Delegate_Account_ID`, `D_ID`, `Debit`, `Credit`, `Date`, `Details`, `U_ID`, `bill_ID`. `insert_delegateaccount` mirrors the treasury side exactly like the customer version. The shipped code also carries a reversal trick — `update delegateaccount set Debit=Credit,Credit=0 where Details='…'` (and the mirror image) — used when a bill is edited, which shows the ledger is patched in place rather than derived.

### 3.21 Employees — الموظفين (form 3, class `Employees`)

**Type**: grid + popup (`EmployeeQuickAdd`) [V].

| Field | DB column | Type |
|---|---|---|
| name | `Name` | varchar(50) |
| phone | `Phone` | varchar(20) |
| mobile | `Mobile` | varchar(20) |
| e-mail | `Email` | varchar(30) |
| salary | `Salary` | decimal(12,3) |
| birth date | `BirthDate` | date |
| qualification | `Qualification` | varchar(50) |
| notes | `Notes` | varchar(5000) |
| visible | `Emp_visible` | bit(1) def 1 |
| deleted flag | `Emp_Recycle` | int(11) def 0 |
| *(PK)* | `E_ID` | int(11) AI |

**Behaviour [V]**: `insert_employee` / `update_employee` / `recycle_employee`; unique name. Employees are used as the "responsible" of a store and as the subject of employee-expense reports; they are **not** login accounts (that is `users`).
### 3.22 Users — المستخدمين (form 65, class `Users`)

**Type**: grid + popup editor [V].

| Field | DB column | Type | Notes |
|---|---|---|---|
| user name | `Name` | varchar(45) | unique among non-deleted; this is the login |
| password | `Password` | varchar(45) | **plain text** — demo row is `admin`/`admin` |
| group | `UG_ID` | int(11) | → `usergroup2.User_Group_ID` and `user_group.User_Group_ID` |
| active | `users_visible` | bit(1) def 1 | |
| POS device | `POS` | int(11) | → `pointofsale.pointofsale_id`; user is pinned to one till |
| remember me | `Remember_User` | bit(1) NOT NULL def 0 | written by the login form |
| last login | `LastLogin` | datetime | written by the login form |
| deleted flag | `users_Recycle` | int(11) def 0 | |
| *(PK)* | `U_ID` | int(11) AI | |

**Behaviour [V]**: `insert_users` creates the user **and** a treasury row `concat(Name,' Treasury')` with amount 0 — every user owns a cash drawer. `update_users` / `recycle_users`. Login: `select U_ID,POS from users where Name=? and Password=? and users_visible=true and users_Recycle=0`, then `update users set Remember_User=?,LastLogin=?`, then a `sessions` row and a `user_logs` row (`Insert_user_logs(U_ID, Activity)`, `UL_Activity` varchar(45)).

Note the recycle inconsistency: the group/user list query filters `users_Recycle=1` in one place and `=0` in another, so "deleted" is 2 in the delete statements but 1 is treated as live in that listing.

### 3.23 User groups / permissions — مجموعات المستخدمين (form 66, class `UserGroup2`)

**Type**: grid of groups + a large permissions popup of checkboxes [V: `insert_user_group` takes 118 bit parameters; `MainForm_MsgV_Permission` is the "no permission" message].

**Group fields** (`usergroup2`): `User_Group_ID` int AI, `Group_Name` varchar(100), `Notes` varchar(500), `user_group_visible` bit(1) def 1, `ChkDrugsTableWarning` bit(1) def 0, `user_group_Recycle` int(11) def 0.

**Permission storage**: `group_permission` (`Group_Permission_ID` int AI, `Formbutton` int → `formbuttons.FormButtons_ID`, `Check` bit(1), `groupid` int → group). The legacy `user_group` table holds the same rights as 118 columns.

**Permission list [V]** — every `checkBoxX…` column in `user_group`, i.e. one checkbox per right in the UI, grouped here by module:

- Pharmacy / setup: `PharmrcyData` (+Add, +Update), `Store` (+Add, +Update, +Delete), `Dept` (+Add, +Update, +Delete), `DosageForm` (+Add, +Update, +Delete), `DatabaseSetting`, `DevicesSetting`, `CurrencySettings`, `UserGroup` (+Save, +Update, +Delete), `Backup`, `Restore`, `Reopen`, `Exit`, `Notes`, `Files`, `Video`, `Support`, `ContactUs`.
- Drugs: `Medicine` (+Add, +Update), `MinimumPrice` (+Print), `Alternatives` (+Add), `Searching`, `ExportImport` (+Save, +Update, +Delete), `ConvertExpiredToStore`.
- People: `Customers` (+Add, +Update, +Delete), `Company` (+Add, +Update, +Delete), `Delegate` (+Add, +Update, +Delete), `Employee` (+Add, +Update, +Delete), `Users` (+Add, +Update, +Delete), `Accounts` (+Save), `DelegateAccount` (+Save).
- Buying: `BuyBill` (+Add, +Print, +Price, +Discount), `BuyReturnedBill` (+Add, +Print), `PurOrder` (+Save), `DeliverOrder` (+Save), `HalekBill` (+Save), `Ash3arat` (+Save).
- Selling: `SaleBill` (+Add, +Print), `SaleReturnedBill` (+Add, +Print), `DailySales`, `TotalSales`, `TotalPur`, `Treasury`.
- Reports: `ExpiredReport`, `ExportandEmportReport`, `AlternativesReport`, `ExportEmployeeReport`, `CurrentMedicineReport`, `ExpiredMedicineReport`, `ExpiredPeriodReport`, `CreditReport`, `DebitReport`, `BillReport`, `EmployeeReport`, `StoreResponsibleReport`, `DeptReport`, `CompanyReport`, `DelegateReport`, `CustomerReport`, `MedicineReport`, `MovementReport`, `MoneyReport`, `ParentReport`, `AllPurReport`, `AllSalesReport`, `Stagnant`, `Weak`.

That list is the real menu of the program — it is the best map of every function the software has, and it should be the starting checklist for the new program's permission matrix.

### 3.24 Recycle bin — سلة المحذوفات (form 64, class `RecycleBin`)

**Type**: grid with two actions per row — return (restore) and permanent delete; resource keys `RecycleBin_btnPharmacyReturn`, `RecycleBin_btnPharmacyDelete`, `RecycleBin_selectitemstoreturn`, `RecycleBin_selectitemstodelete` [V].

Covered entities and their flags [V]: `pharmacies`, `store`, `medicinedepartments`, `drugformula`, `medicine`, `customers`, `customersgroups`, `company`, `delegate`, `employee`, `users`, `usergroup2`, `pointofsale`, `export`. Restore = flag back to 0 (one dedicated procedure each: `recycle_medicine`, `recycle_store`, `recycle_customers`, …). The bin does **not** show related rows (a deleted drug's stock rows, prices and bills stay where they are).

### 3.25 General settings — إعدادات عامة (form 85, class `GeneralSettings`)

**Type**: tabbed form (`tabCtrlSettings`), one Save for the page plus a "show for all users" button (`btnShowAllUsers:Show`) [V]. Stored **per user** in `general_setting` (key `SG_UID`), so two users can have different defaults.

| Field | DB column | Type |
|---|---|---|
| UI font size | `SG_FontSize` | int(11) |
| invoice printer | `SG_Printer` | varchar(200) |
| receipt printer | `SG_PrinterReceipt` | varchar(200) |
| ministry-card receipt printer | `SG_PrinterMinistryCardReceipt` | varchar(200) |
| language | `SG_lang` | varchar(15) |
| default store | `SG_Store_ID` | int(11) → `store.S_ID` |
| default customer | `SG_Customer_ID` | int(11) → `customers.Cust_ID` |
| default supplier (delegate) | `SG_Vendor_ID` | int(11) → `delegate.D_ID` |
| default item group | `SG_itemgroup_ID` | int(11) |
| barcode mode | `SG_BarcodeWay` | varchar(45) |
| date format (system) | `SG_DateSystem` | varchar(45) |
| date format (reports) | `SG_DateReport` | varchar(45) |
| print purchase invoice after save | `SG_PrintInvAfterSavePur` | bit(1) |
| default purchase payment way | `SG_DefaultPayWayPur` | varchar(45) |
| default purchase quantity | `SG_PurQty` | int(11) |
| purchase discount | `SG_DisPur` | double |
| purchase tax | `SG_TaxPur` | double |
| print sales invoice after save | `SG_PrintInvAfterSave` | bit(1) |
| default sale payment way | `SG_DefaultPayWay` | varchar(45) |
| "SWB print invoice" | `SG_SWBPrintInv` | bit(1) |
| sales discount | `SG_DisSale` | double |
| dashboard on start | `SG_Dashboard` | bit(1) def 1 |
| purchase discount active | `SG_ActivePurchaseDiscount` | bit(1) def 1 |
| sales discount active | `SG_ActiveSaleDiscount` | bit(1) def 1 |
| show drug data panel | `SG_ShowMedicineData` | bit(1) def 1 |
| show sale-point data | `SG_ShowSalePointData` | bit(1) def 1 |
| open account screen | `SG_OpenAccountScreen` | bit(1) def 1 |
| sell unit drugs by pack | `SG_SaleUnitMedicinebyPack` | bit(1) def 1 |
| purchase international flag | `SG_pur_international` | bit(1) def 1 |
| purchase QR flag | `SG_pur_qr` | bit(1) def 1 |
| sales local / international / QR | `SG_sales_local`,`SG_sales_international`,`SG_sales_qr` | bit(1) def 1 |
| autosave purchase order | `SG_autosave_purOrder` | bit(1) def 1 |
| database path | `SG_DatabasePath` | varchar(350) |
| owner user | `SG_UID` | int(11) |
| *(PK)* | `SG_ID` | int(11) AI |

**Behaviour [V]**: `add_general_setting` (35 parameters) also seeds the main treasury: it inserts a `treasury_transaction` of type `BeginigBalance` and does `update treasury set Tr_BeginningBalance=?,Tr_Amount=Tr_Amount+? where Tr_BeginningBalance=0 and Tr_Name='Main Treasury'`. So the settings screen is where the opening cash balance is entered.

### 3.26 Devices settings — إعدادات الأجهزة (form 62, class `Settings`)

**Type**: form with printer/device pickers and Save [V]. Three tables:

- `printersettings` (one row): `BarcodePrinter`, `BarcodePrinterPaper`, `ReceiptPrinter`, `Printer` — all varchar(200), plain printer names.
- `printersetting` (one row): `Rows` int, `Columns` int, `Width` double, `Height` double — barcode label grid geometry in mm.
- `customer_display`: `port_number` varchar(45) def 'COM1', `baud_rate` varchar(45) def '9600', `Chkcustomerdisplay` bit(1), `Chkdreawer` bit(1) — pole display and cash drawer.

**Behaviour [V]**: `select BarcodePrinter,BarcodePrinterPaper,ReceiptPrinter,Printer from printersettings`; insert or update depending on whether a row exists; `update printersetting set Rows=?,Columns=?,Width=?,Height=?`.

### 3.27 Database setting — إعداد قاعدة بيانات (form 61, class `DataBase_Setting`)

**Type**: form: server, database name, user, password, port, test connection, Save [I]; it writes `general_setting.SG_DatabasePath` and the connection string used at start-up [V: `SG_DatabasePath`, `reset_database(DB_NAME)` procedure, `install.bat` / `installmysql.bat` in the DB folder]. **[I]** the screen also offers "create/reset database" which calls `reset_database`, i.e. it can wipe the schema from inside the app.

### 3.28 Currency settings — إعدادات العملات (form 63, class `Currency`)

**Type**: form: pick country → pick currency (or type a custom one) → Save [V].

| Field | DB column | Type |
|---|---|---|
| country | `Country_ID` | int(11) → `country.Country_ID` |
| currency text | `Currency` | varchar(45) |
| selected (the one in use) | `selected` | bit(1) |
| custom text | `custom` | varchar(50) |

**Behaviour [V]**: exactly **one** currency is active at a time — `add_currency` first runs `update currency set selected=false, custom=''`, then sets the chosen row. The display name comes from `select case when Currency='Customized' then custom else Currency end from currency where selected=true`. Shipped seed: Egypt, Libya, Saudi Arabia, UAE, Sudan, Iraq, Syria with 3 variants each (full name, short form, ISO code) plus a "Customized" row per country. There is **no rate table and no multi-currency posting** — this is a display setting, not a currency system.

### 3.29 Point of sales — نقطة البيع (form 67, class `PointOfSales`)

**Type**: grid + popup (`PointOfSalesQuickAdd`) [V]. This is the till registry, not the selling screen (that is `FormSales`).

| Field | DB column | Type | Notes |
|---|---|---|---|
| till name | `pointofsale_Name` | varchar(100) | unique among non-deleted |
| notes | `pointofsale_Notes` | varchar(500) | |
| active | `pointofsale_Status` | bit(1) def 1 | also drives `users.users_visible` for the user pinned to this till |
| store | `pointofsale_StoreID` | int(11) | → `store.S_ID`; one till per store |
| main till | `pointofsale_Main` | bit(1) def 0 | |
| cash account (cached) | `pointofsale_Account` | double def 0 | running cash total, mutated by every payment |
| opening cash | `pointofsale_Beginning_Balance` | double def 0 | |
| deleted flag | `pointofsale_Recycle` | int(11) def 0 | |
| *(PK)* | `pointofsale_id` | int(11) AI | |

**Behaviour [V]**: `insert_pointofsale` / `update_pointofsale` / `recycle_pointofsale`; a store can only have one till (`select * from pointofsale where pointofsale_StoreID=? and pointofsale_Recycle!=2`).

### 3.30 Sending reports — إرسال التقارير (form 114, class `SendingReports`)

**Type**: form + grid: an SMTP profile and a list of scheduled reports [I]; three tables [V]:

- `sending_reports_master`: `SRM_FromEmail`, `SRM_ToEmail`, `SRM_Password` (plain), `SRM_UserName`, `SRM_Subject`, `SRM_Body` varchar(1000), `SRM_ReportLanguage`.
- `sending_reports_details`: `SRD_FormID` → `forms.Forms_ID`, `SRD_ReportName` varchar(300), `SRD_SendCheck` bit(1) def 1, `SRD_DateToSend`, `SRD_Period` varchar(150), `SRD_FirstDateTimeSend`.
- `sending_reports_schedule`: `SRS_SRDetails` → details (FK, ON DELETE CASCADE), `SRS_LastSendingDate`, `SRS_SendingDate`, `SRS_IS_Sent` bit(1).

**Behaviour [V]**: `sending_reports_master_insert`, `sending_reports_details_insert`, `sending_reports_schedule_insert/Update`; the sender runs from the app (`SendingReportsByEmail_Class`, log in `SendingReports_LogFile.txt`). Report list = the report screens registered in `forms`, filtered by language (Ar/En class names in `forms.CrystalAr` / `CrystalEn`).

### 3.31 Backup — عمل نسخة إحتياطية (form 69, class `Backup`)

**Type**: small popup: choose target folder/file, Start, progress, result message [I]. **[V]** it is built on `MySqlBackup` (`MySQLBackupRecovery.dll`, class `MySqlBackup`, `SqlDumpFile.cs`), produces a full SQL dump ("-- MySqlBackup dump 1.2"), and reports through the localised keys `MainForm_MsgV_BackupSuccess` / `MainForm_MsgV_BackupFail`. No table is involved; nothing is recorded about when a backup ran. Permission bits: `checkBoxXBackup`.

### 3.32 Restore — إسترجاع نسخة إحتياطية (form 70, class `Restore`)

**Type**: popup: pick a dump file, confirm, run [I]. **[V]** keys `MainForm_MsgV_RestoreSuccess` / `MainForm_MsgV_RestoreFail`, permission bit `checkBoxXRestore`. **[I]** restore replays the dump over the live database — there is no staging database, no automatic pre-restore backup, and no version check.
## 4. Master-data and admin reports

All Crystal reports are compiled into the exe as embedded resources named `Pharmacy.Reports.<Class>.rpt` (144 `.rpt` references found), each with an Arabic and an English variant; the `forms` table names the pair in `CrystalAr` / `CrystalEn` and marks the screen `FormType='Report'`. They open in a full-screen Crystal viewer (`FullScreenReport.cs`) with print and export-to-Excel (`Interop.Excel`, `CreateExcelDoc.cs`). Display type is therefore **preview window + print** for every report below; none of them prints silently.

"Totals" is only marked **[V]** where the SQL that feeds the report computes the total; otherwise it is my inference from the report layout conventions of this program (grand total in the report footer, per-group subtotals in group footers).

| # | Report (AR) | Report (EN) | Form | Data source [V] | Display |
|---|---|---|---|---|---|
| 4.1 | تقرير العملاء | Customer report | 32 | `customers` + `view_customerinvoices` | preview + print |
| 4.2 | حسابات العملاء خلال فتره | Customers account within period | 34 | `customeraccounts` + `customers` | preview + print |
| 4.3 | تقرير معاملات العملاء | Customers deals report | 86 | `Customer_Order` procedure | preview + print |
| 4.4 | تقرير حركات العملاء خلال فتره | Customers movement within period | 95 | `Customer_Order` / `CR_CustomerOrder` | preview + print |
| 4.5 | تقرير أدوية العملاء | Customers drugs report | 87 | `bill`/`billmedical` joined to customers | preview + print |
| 4.6 | تقرير الشركات المنتجة | Producer companies report | 38 | `company` (+ `delegate`) | preview + print |
| 4.7 | تقرير أدوية الشركات | Company drugs report | 88 | `company` + `medicine` | preview + print |
| 4.8 | تقرير المتعامل معه | Delegate report | 39 | `delegate` + `company` | preview + print |
| 4.9 | تقرير حركات المتعامل معهم خلال فتره | Delegates movement within period | 97 | `Delegate_Order` procedure | preview + print |
| 4.10 | تقرير الموظفين | Employee report | 7 | `select_employee_en` view | preview + print |
| 4.11 | تقرير المسئول عن المخازن | Responsible-for-stores report | 9 | `store` + `employee` | preview + print |
| 4.12 | تقرير الأقسام | Department report | 19 | `medicinedepartments` + `medicine` | preview + print |
| 4.13 | تقرير سجل المستخدمين خلال فتره | Users logs within period | 109 | `Get_userLogs` procedure | preview + print |
| 4.14 | تقرير كشكول النواقص | Notebook shortcomings report | 76 | `select_notebookshortcomings` view | preview + print |
| 4.15 | تقرير الصيدليات المجاورة | Pharmacies report | 72 | `pharmacies` | preview + print |
| 4.16 | إحصائيات العملاء والموردين | Customers and delegates statistics | 96 | `statistics_customer_delegate()` | **grid on screen** (no Crystal) |
| 4.17 | مديونيه عن | Credit (customers owe) | 33 | `customeraccounts` + `customers` | preview + print |
| 4.18 | مديونيه إلى | Debit (we owe) | 40 | `delegateaccount` + `delegate` | preview + print |

### 4.1 Customer report (تقرير العملاء)

Filter panel [I]: customer (or all), date range, active-only toggle. Columns [I from the underlying view/table]: CustomerName, Parcode, Phone, Mobile, Address, CustomerGroup, C_Discount, credit balance. The view that feeds the invoice-count style figures is `view_customerinvoices` with exactly these columns [V]: `CustomerID, CustomerName, CustomerState, CustomerRecycle, Bill_Num, BaidType, BillType, BillFullDate, InvoicesCount, ReturnInvoiceCount, TotalBill`. Totals row [I]: at the bottom, sum of TotalBill.

### 4.2 Customers account within period (حسابات العملاء خلال فتره)

Columns [V from the query the screen runs]: `CustomerName, Debit, Credit, Date` (`select CustomerName as CustomerName1, Debit as Debit1, Credit as Credit1, Date as Date1 from customeraccounts,customers where Cust_ID=C_ID and customers_Recycle=0`), plus a running balance [I]. Totals [I]: sum of Debit and sum of Credit in the footer.

### 4.3 / 4.4 Customers deals / movement (تقرير معاملات العملاء، حركات العملاء)

Fed by `Customer_Order(Cond, Header, FromDate, ToDate)`. Columns are fixed by the procedure [V]:
`Header` (the report title text), `CustomerName`, `InvoicesCount`, `ReturnInvoiceCount`, `Total`, `Credit`.
Sort is selectable — `InvoiceCount_Asc`, `InvoiceCount_DESC`, and further branches in the same procedure (alphabetical and by total) [V: the IF chain in the body]. The `Total` column is `sum(TotalBill)` and `Credit` is `SUM(Debit)-SUM(Credit)` from `customeraccounts` inside the period — **both totals are computed in SQL**, so the footer total is a sum of already-aggregated rows [V]. `Delegate_Order` is the identical procedure for suppliers (4.9).

### 4.5 Customers drugs report (تقرير أدوية العملاء)

Per customer, the drugs they bought in a period [I]. Columns [I]: CustomerName, MedicineName, Parcode, Department, Quantity, Price, Total. Data comes from `bill` + `billmedical` + `medicine` filtered by `Bill_Cust_ID` [V that those columns exist].

### 4.6 Producer companies report (تقرير الشركات المنتجة)

Columns [V from the screen's own select]: `Name, Type, Case1, Notes, Phone, Mobile, Address, Mobile2, Mobile3` of `company` (the same select the editor uses, in list form), plus delegate count per company [I]. Totals [I]: count of companies in the footer.

### 4.7 Company drugs report (تقرير أدوية الشركات)

Per company, its drugs and stock [I]. Columns [I]: Company Name, MedicineName, Parcode, Department, QTY, purchase price, sale price.

### 4.8 Delegate report (تقرير المتعامل معه)

Columns [V from the report's select]: `DName` (delegate), `CName` (company), `Address`, `DelegatePhone`, `DelegateMobile`, plus balance from `delegateaccount` (`SUM(Credit)-SUM(Debit)`, the same expression used in the delegate picker). Totals [I]: count and balance sum.

### 4.10 Employee report (تقرير الموظفين)

Columns are the `select_employee_en` view, exactly [V]: `E_ID, Name, Phone, Mobile, Email, Salary, BirthDate, Qualification, Notes`. Totals [I]: sum of Salary in the footer (the Arabic variant `CrystalReportEmployeeArabic` is the one normally used).

### 4.11 Responsible-for-stores report (تقرير المسئول عن المخازن)

Columns [V from the query]: employee `Name`, `StoreName`, `Type`, `Phone`, `Mobile`, `Notes`, `Expired`, `SalePoint`, `SDefault` — i.e. one row per store with its manager. No money columns, so no totals [V].

### 4.12 Department report (تقرير الأقسام)

Columns [I]: DepartmentsName, drug count, total stock value per department. Data from `medicinedepartments` + `medicine` [V].

### 4.13 Users logs report (تقرير سجل المستخدمين خلال فتره)

Columns are fixed by `Get_userLogs(Header, FromDate, ToDate, User_ID, Status)` [V]: `UserName`, `GroupName`, `Activity`, `Date` (plus the `Header` text column). Filter: one user or all (`User_ID=-1`), and only active users (`users_visible=Status`). Sorted by date ascending [V]. No totals [V]. Data source is `user_logs` (`UL_Activity` is a free 45-char string, so activity names are not enumerable from the schema).

### 4.14 Notebook shortcomings report (تقرير كشكول النواقص)

Columns are the `select_notebookshortcomings` view [V]: `Notebookshortcomings_ID, Drug_ID, Notebookshortcomings_Date, Quantity` — in the printed version drug name and department replace the IDs [I]. Totals [I]: none (a picking list).

### 4.15 Pharmacies report (تقرير الصيدليات المجاورة)

Columns [V]: `Pharmacies_Name, Pharmacies_Mobile1..3, Pharmacies_Phone, Pharmacies_Fax, Pharmacies_Address, Pharmacies_Notes, Pharmacies_Status`.

### 4.16 Customers and delegates statistics (إحصائيات العملاء والموردين)

A screen, not a printout. Columns are fixed by `statistics_customer_delegate()` [V]: `Active_Customers`, `countCustomers`, `CustomerCredit`, `CustomerDebit`, `Active_Delegate`, `DelegateCredit`, `DelegateDebit` (plus the delegate count in the same row). One row, no totals row needed.

### 4.17 / 4.18 Credit / Debit (مديونيه عن / مديونيه إلى)

Two balance reports over `customeraccounts` and `delegateaccount`. Columns [I]: name, date, debit, credit, running balance. Totals [I]: grand total in the footer. The same sums are also computed live in code (`select (ifnull(sum(Credit),0)-ifnull(sum(Debit),0)) from customeraccounts where C_ID=?`).

**Boundary note**: drug/stock/movement/profit reports (current stock, expired, stagnant, weak movement, minimum needs, item movement, invoice reports, treasury, cheques, settlement, visa) belong to the stock and transaction-report chunks, not this one, even though the permission list and `forms` table list them together.
## 5. What this chunk says about the data model (for the new program)

Everything here is **[V]** from the DDL, procedures and the SQL the screens run.

1. **Stored totals everywhere, and they are the only stock truth.** `medicine.QTY` and `medicine.AllPacketswzQTY` are maintained by hand-written updates: beginning balances do `update medicine set QTY=QTY+?`; `update_medicine` recomputes `AllPacketswzQTY` with a CASE; `AvgDis`, `Avg_Sales_Price`, `Avg_Elmonsrf_Price`, `Sales_QTY` are cached averages/counters on the drug row. Nothing recalculates them from `billmedical`/`medicinstoreqtyprice`. Deleting or back-dating an invoice, or deleting a beginning-balance row, leaves stock wrong forever. This is exactly the failure mode the user asked to design out: the new schema should carry stock only in `medicinstoreqtyprice`-style movement rows (per drug, per store, per expiry) and derive `QTY` in a view.
2. **Cash is stored in three places at once.** `treasury.Tr_Amount`, `pointofsale.pointofsale_Account` and `treasury_transaction` are all mutated by the same action (`insert_customeraccounts`, `insert_delegateaccount`, `add_general_setting`). Bills and manual accounts both patch them, and bill edits patch ledger rows in place (`update customeraccounts set Debit=Credit,Credit=0 where Details='…'`). A derived-balance design (single ledger table, balances as views) removes this class of bug.
3. **Soft delete with three states and no rules.** `*_Recycle` int: 0 = active, 2 = deleted, and one listing query filters `users_Recycle=1` as if 1 were active. `company_Recycle` is varchar(45) instead of int. Deleting a drug rewrites its name to `name_old` and nulls the barcode, so restoring it does not restore the identity. Child rows (stock, prices, alternatives, bills) are never touched. The new program needs one deletion model (either a single `deleted_at` timestamp with cascade rules, or hard delete with a proper archive).
4. **Duplicate structures to collapse.**
   - Supplier list: `company` holds both producer and distribution companies, split only by free-text `Type`; two screens over one table.
   - Permissions: `user_group` (118 bit columns) + `usergroup2` + `group_permission` all keyed by the same group id, and the demo data already has them out of sync.
   - Settings: `general_setting` (35 columns, **one row per user**, key `SG_UID`) vs `generalsettings` (10 columns, global, barcode/printer/invoice size). A pharmacy-wide setting and a per-user preference are mixed with no rule about which wins.
   - Printers: `printersetting` (label geometry) vs `printersettings` (printer names) — two single-row tables with near-identical names.
   - Ledgers: `customeraccounts` and `delegateaccount` have the same 8 columns; one `ledger` table with a party type would halve the code.
5. **Almost no referential integrity.** 7 foreign keys in 117 tables, 6 of them inside the `settlement`/`sending_reports` tables; `medicine.Company_ID`, `medicine.DrugFormula`, `medicine.Medicine_MD_ID`, `store.ResponsibleName`, `users.UG_ID`, `delegates.CID`, all `U_ID` columns and every `bill_ID` are unconstrained. Nothing prevents orphans, and the program relies on "select … where *_Recycle!=2" everywhere to hide them.
6. **Type discipline is loose.** Money is `decimal(12,3)` for prices but `decimal(30,3)` in ledgers and `double` in treasury/POS/tax/discount; `Expired` is a varchar 'True'/'False'; `store.SalePoint` and `store.SDefault` are nullable bits; `minneed_count` and `minneed_month` are made entirely of `tinyint` columns (`M_ID tinyint` caps them at 127 drugs — they look abandoned).
7. **Security.** `users.Password` and `sending_reports_master.SRM_Password` are plain varchar, and the shipped admin password is `admin`. Permissions are checked per button in code; there is no server-side enforcement and no per-record scoping (any user with the screen open can edit any row).
8. **Audit.** Only `user_logs` (`UL_U_ID`, `UL_Activity` varchar(45), `UL_Date`) and `medicine.M_LastUpdate`. No before/after values, no table-level audit, no deletion log.
9. **Localisation.** Arabic-first, RTL, three encrypted `.lang` files, and every message key is a name like `MainForm_MsgV_BackupSuccess`. Field captions are not in the database at all — a new program should keep captions in the schema or in a normal resource file, not in encrypted blobs.
10. **Multi-user reality.** `general_setting` per user, `pointofsale` per store, `users.POS` pinning a user to a till, `sessions` per user, per-user treasury rows (`insert_users` creates one) — the program already assumes several cashiers on several tills against one database. That is the part worth keeping in the design.

## 6. Gaps and what I could not verify

- **Field captions and control types**: encrypted `.lang` resources; the app's own resources DLLs contain no readable strings. Every "label" in this document is the DB column plus its meaning, not the on-screen text.
- **Grid column order, widths, colours, tab order**: not recoverable without running the app (I did not execute it; the folder is a trial install).
- **Crystal report internals** (exact footer formulas, totals position, group breaks): the `.rpt` files are embedded as `Pharmacy.Reports.*.rpt` resources inside a 77 MB exe; the resources are not plain files in the repo, so I described columns from the SQL that feeds each report and marked layout as inferred. If the user wants the exact footer contents, the reports need to be opened in Crystal Reports or the app run once per report.
- **Validation messages and confirm dialogs**: encrypted keys only (`MainForm_MsgV_*`, `RecycleBin_*`).
- **Real data**: the dump ships a near-empty demo (`admin/admin`, one store "مخزن أفتراضى", one POS, 8 departments, seeded countries/currencies). If the user wants per-screen behaviour against real data, that lives in `PharmaCareDB/data` (live MySQL files) and was not read.
- **Screen boundaries**: the permission list and `forms` table mix master data with transactions. I kept the boundary at "records that define the pharmacy, its items, its people, its users and its settings" and left stock movement, invoices, treasury and the transaction reports to the other chunks.
