# TITAN.W1 — Master data & admin screens (items, customers, suppliers, users, permissions, settings, backup)

Analysis of `TITAN.W1/` in repo `drehabtarif/all_system`. Read-only work on a scratch clone. Everything below is marked **[V]** (verified in the shipped files: bytes, strings, or record layouts) or **[I]** (inferred from naming, call sites, or the data model, not directly readable).

## 1. What this program is [V]

| Fact | Evidence |
|---|---|
| Native Windows desktop application, compiled Delphi/Pascal binary | `TITAN.W1/Phye.exe` (8,093,696 bytes), `TITAN.W1/emerg.w.exe` (245,760 bytes), PE `MZ` headers, Delphi-style published component names in the image (`Project1.PhyeButton`, `FormUpdateDrugParcode`, `mnuReportsVat`, `LLLTitanVersion`) |
| Vendor | "التجمع الصيدلي" / PHARORG. `news.txt` carries the vendor's news feed and support numbers; `M-TITAN-` and `PHARORG PHY TITAN` appear in the binary; help files link to `pharorg.com` and `drugeye.pharorg.com` |
| Version shipped here | `Files/DBI/titanver.phy` = `351`; `Files/DBI/db-date.txt` = `2026-09-02` |
| Data engine | Not SQL Server/BDE/ADO for the operational tables. Own flat-file engine reading `*.phy` datasets in `Files/DBI` (and reference/help `.phy` in `Files/DB`). `zlibwapi.dll` and `XI.dll` sit next to the data, so records are partly zlib-packed **[V]**; the third-party ElevateDB dictionaries `*.ebw` and the SQL-Server `.bak` are shipped alongside **[V]** |
| Reports | FastReport `.flx` compiled report (`Files/Flex/FormAmilShow.flx`) plus built-in report engine (menu names `MnuReports*`, `PPPReports`) **[V]** |
| E-invoicing | ZATCA (Saudi tax authority) integration strings: `MnuUpdate50apiZatca`, `MnuInvoicesZatcaDonePeriod`, `update 50 api zatca` **[V]** |
| Cloud | `ModTitanCloud`, `MnuTitanCloud`, `MnuCopyDataBaseToTitanCloud`, `Remote Titan`, `FormRempteTitan` — a "Titan Cloud" copy/sync path **[V]** |

### File inventory (all 38 files, `TITAN.W1`)

```
Phye.exe                8,093,696   main application
emerg.w.exe               245,760   secondary executable (small tool; no master-data UI strings found)
Files/DBI/tar.phy      27,392,000   ITEM master (fixed records, 856 bytes) [V]
Files/DBI/customers.w.phy 4,710,000 customer master (preallocated; starts zero-filled)
Files/DBI/salesfull.phy 49,850,000  sales history
Files/DBI/pruchworld.phy 26,170,000 purchases
Files/DBI/MRDINFO.phy   1,279,928   master-data lists (suppliers, item groups, stock-count types)
Files/DBI/ShogUser.phy     54,586   USERS (fixed records, 557 bytes) [V]
Files/DBI/PI3.phy           2,767   printer / program settings [V]
Files/DBI/titanver.phy          4   version "351"
Files/DBI/db-date.txt          10   "2026-09-02"
Files/DB/*.phar.phy     17–27 MB ea  country drug dictionaries (egypt, saudia, iraq, oman, bahrein, sudan, yaman, drugsiraq, drugsyamen, egypt.cosmo)
Files/DB/AvoidPreg.ebw     127,914   ElevateDB: pregnancy/contraindication list
Files/DB/DisList.ebw       127,874   ElevateDB: disease list
Files/DB/GN.ebw            255,874   ElevateDB: generic/ingredient names
Files/DB/LocalHelp.phy      41,642   Arabic help text (CP1256)
Files/DB/ihelp.phy               0   empty
Files/DB/main-foot.phy           2   footer text
Files/DB/Install.rf         394,677   installer payload (MZ)
Files/DB/Restore.bak        86,016   SQL-Server backup image (MZ header, vendor restore image)
Files/DB/Titan.reg             286   registry tweak: disables Windows Defender real-time (DisableAntiSpyware=1) [V]
Files/DB/NOUAC.BAT             157   registry tweak: EnableLUA=0 (turns UAC off) [V]
Files/DB/AnyDesk.exe     3,766,512   bundled remote-support client
Files/DB/XI.dll            230,912   helper DLL
Files/DB/msflxgrd.ocx      258,880   Microsoft FlexGrid ActiveX (grids)
Files/DB/zlibwapi.dll       72,192   zlib
Files/Flex/FormAmilShow.flx  1,865  FastReport report (agent/Amil statement)
Files/DB/news.txt            2,379   vendor news feed, `^`-delimited, Arabic CP1256
```

Note for the security-minded reader: the shipped `Titan.reg` and `NOUAC.BAT` disable Defender anti-spyware and UAC on the pharmacy PC. That is what the files do; it is not a recommendation. **[V]**

## 2. The `.phy` record format (reverse-engineered) [V]

There is no schema file. Every `.phy` dataset is a flat array of **fixed-length records** with **no field table in the file**; field positions are compiled into `Phye.exe`. What can be proven from the bytes:

* Records are fixed width and contiguous after a small header. `tar.phy` header = 246 bytes, then 856-byte records back to back (record *n* at `246 + 856n`), which yields 32,000 item slots for the 27,392,000-byte file. `ShogUser.phy` starts at offset 0 with 557-byte records (98 slots for 54,586 bytes).
* Text is **CP1256** (Windows Arabic), space-padded to the field width, not NUL-terminated.
* `0xFF` bytes mark a deleted/unused slot; a run of 400 `0xFF` bytes inside a user record is the empty-permissions block.
* Numbers are little-endian IEEE doubles (`f0 3f` = 1.0, `00 00 80 41` = 16.0 in `tar.phy` offset 246+0) and 1-byte small integers.

### Item record map — `tar.phy`, stride 856, base 246 [V for offsets/widths, I for meaning]

| Offset | Width | Content (verified by reading records) | Screen field |
|---|---|---|---|
| +0 | 8 | double (1.0) — item id / sequence seed | hidden |
| +550 | 20 | classification text, e.g. `TOPICAL-ANTIBIOTIC` | "التصنيف" (class) |
| +610 | 40 | trade name, e.g. `DERMOTRACIN AEROSOL POWDER 150 ML` | "الاسم الإنجليزي" |
| +650 | 30 | Arabic name, e.g. `ديرموتراسين 150 مل بخاخ` | "الاسم العربي" |
| +680 | 30 | company / supplier code, e.g. `MUP`, `ARAB CENTER FOR PHAR` | "الشركة" |
| +700 | 40 | active ingredient, e.g. `BACITRACIN+NEOMYCIN` | "المادة الفعالة" |
| +741 | 7 | binary/encoded key (not text) | internal |
| +806 | 1 | flag (0x01 in every live record) — active | "مفعل" |
| +820 | 8 | double — price 1 (e.g. 16.0, 21.0) | "السعر" |
| +836 | 8 | double — price 2 (mirrors +820 in samples) | "سعر البيع" |
| +844 | 4 | double/float tail (1.0 pattern) | ratio |

Records are read in blocks of 32,000 slots; empty slots are all-zero, deleted ones carry `0xFF` runs. The drug dictionary files (`*.phar.phy`, 17–27 MB each) use the same layout with the same `FILLINGITEM…` header text, i.e. the item master is a merge of a country dictionary plus local edits. **[V for layout, I for the dictionary/local split]**

### User record map — `ShogUser.phy`, stride 557 [V]

| Offset | Width | Content |
|---|---|---|
| +0 | 120 | display name, CP1256 (`مندوب الدعم الفني`, `مدير الصيدلية`) |
| +123 | 4 | short code / PIN (`4`, `5678`) |
| +153 | 1 | access level byte (`\n` = 10 for support, `\t` = 9 for manager) |
| +157 | 400 | permission flags block, `0xFF` = unset |

### Settings — `PI3.phy` [V]

Single fixed record: `الاسم` label field, two printer names (`No Printers` when unset), program title `TITAN W1`. This is the file behind the printer/program settings screen (`FormPrinterSettings`, `MnuPrinterSettings`, `FormBarcodeSettings`).

## 3. Screen inventory that could be recovered

The executable contains **no DFM form resources** (no `TPF0` signature anywhere in the image, and no zlib stream in the image decompresses to a form), so the exact pixel layout of each window is **not** recoverable from this repo. What is recoverable, and is used below, is the Delphi published-name table: every form, menu item, button, label, grid and edit on a form leaves its component name in the image. Those names are quoted verbatim and are **[V]**; the window type, field list and column mapping derived from them are **[I]** unless the data file proves them.
## 4. Master-data screens

Naming convention in the binary: `Form…` = a window, `mnu…/Mnu…` = menu item, `Btn…` = button, `LLL…` = label, `FFF…` = frame/panel, `Cmd…` = command button, `PPP…` = print/preview panel, `QQ…` = SQL statement, `Zu…/Mod…` = unit/module. All names quoted below are verbatim strings from `Phye.exe` **[V]**.

### 4.1 Items / drugs — main item browser

* **Type [I]**: large window with a data grid (`msflxgrd.ocx` is shipped, so the grid is MSFlexGrid) plus a filter bar and a right-click popup menu; item editing happens in a modal popup.
* **Verified components**: `MnuItems`, `LLLItems`, `LLLItemsCount`, `BtnItemsAll`, `BtnItemsWithStock`, `BtnItemsWithMove`, `BtnItemsEditor`, `BtnItemsPrint`, `BtnItemsSaveToExcell`, `BtnItemsCancel`, `BtnAddItem`, `BTnShowAddedItems`, `BtnShowItemsNeedToAdd`, `BtnPurItems`, `BtnHideDrugSearch`, `CmdDrugs`, `CmdDrugName`, `DrugNum`, `DrugPos`, `DrugRout`, `ItemsCountStarred`, `ColorizeDrugsAtTable`, `MnuRClickItemOptions`, `MnuitemsSortSales`, `MnuItemsWithPriceChanged`, `MnuArabizmAllItems`, `Mnu_Items_STOCKINBRANCHES`, `MnuPopup_item_stock_at_old_dates`, `MnucopyVattoallitemhere`, `MNExportAsItems`, `MNUitemstokatmonthstart`, `MNuDrugsselectItem`, `MNuShowByItems`, `MNuGoToItemWhenError`, `mnutitanscan`, `MnuSendToHungerstation_LastItems`.

**Fields → `tar.phy` columns [V offsets, I screen labels]**

| Screen field | Column (offset/width in the 856-byte record) | Type |
|---|---|---|
| كود الصنف (item code) | record index + `+0` double | numeric id |
| الاسم الإنجليزي (trade name) | `+610`, 40 chars | text CP1256 |
| الاسم العربي (Arabic name) | `+650`, 30 chars | text CP1256 |
| الشركة (company / supplier code) | `+680`, 30 chars | text |
| المادة الفعالة (active ingredient) | `+700`, 40 chars | text |
| التصنيف (class) | `+550`, 20 chars | text |
| السعر (price) | `+820` double, `+836` double | money |
| مفعل (active flag) | `+806` byte | bool |

**Item editor popup** — `FormUpdateDrugParcode`, `BtnAddDrug`, `BtnDrugEdit`, `BtnDrugName`, `BtnDrugMove`, `ComboCompanyInAddDrug`, `CheckRepeatDrug`, `Add_parser_as_new_drug`, `Add_parser_as_new_drug_byId`, `DrugIDNowWriting`, `DrugRasidCorrectAgzZyada`, `FE_DRUG_Rasid_Correct`, `EditLastEditedDrugAll`, `ImportNewItemsFromMerge`, `Add_all_New_Items`, `DeleteLast_Item`, `GetLastItem`, `GoToItem`, `DrugName`, `DrugId`. **[V names]**
Type **[I]**: popup (modal) with name EN/AR, company combo, ingredient, class, unit, prices, barcode, and a stock-correction block (`Rasid Correct`). Barcode entry is a separate small form (`FormUpdateDrugParcode`) that writes the barcode and re-reads the item.

**Barcode scanning screen** — `mnutitanscan`, `mnutitanscanabout`, `BtnDrugEye`, `BTnDrugEye`, `DrugeyeFileTable`, `FFFDRUGRUN` — item lookup by scan, with the "Drug Eye" drug guide as reference source. **[V names]**

### 4.2 Customers (Amil / عميل)

* **Type [I]**: grid window (`MnuCustomers`, `MnuCustomersShow`, `BtnActiveCustomers`) plus a modal customer card (`FormAmilShow`) and a history window (`FormAmilHistory`).
* **Verified components**: `AmilId`, `Amil2Id`, `AmilDetails`, `AmilOrMrd`, `TypeAmil`, `LLLAmil`, `LLLAmil1`, `LLLAmil2`, `LLLAmilrasid`, `TextAmil2`, `BtnAmilInfo`, `QQ_Save_Amil`, `QQGetAmilNo`, `QQ_Max_AmilCount`, `Amil_itiman_Value`, `MnuClaculateAmilFaryAffording`, `MnuFilterKeepAmilFary`, `Mnu_Amilmadion`, `Mnu_AmilmadionNot`, `FormAmilTamin`, `FormAmilTamin2`, `FormAmilTakarir`, `FormAmilReportsArchiv`, `MnuCustomerHistory`, `MnuCustomersPoints`, `MnuCustomersOlaTamin2`, `mnucustomeraddbnew`, `mnucustomeritimanedit`, `mnucustomer_correct`, `mnucustomers_alldada`, `ZuCustomerName`, `ZuCustomerCurrentRasid`, `ooCustomerMobile`, `ooCustomerPoints`, `ooCustomerRasidNow`, `CustomerId`.
* **Fields [I]**, mapped to the customer dataset `customers.w.phy` (**[V]** that the file exists and is preallocated, **[I]** the field names): `AmilId` → customer key; `ZuCustomerName`/`Customer` → name; `ooCustomerMobile` → mobile; `Amil_itiman_Value` → credit limit (إتمان); `ZuCustomerCurrentRasid` / `LLLAmilrasid` → running balance; `ooCustomerPoints` / `MCMDAMILPOINTS` → loyalty points; `TypeAmil` → customer class; `Amil2Id` → second/branch account (the app carries two parallel customer accounts, `Amil` and `Amil2`, per `G GGAmil1/LLLAmil2Amil1`).
* **Customer card actions [V names]**: add (`mnucustomeraddbnew`), edit credit (`mnucustomeritimanedit`), balance correction (`mnucustomer_correct`), statement/history (`MnuCustomerHistory`, `LLLCustomerThisAllHistory`), points (`CMDAMILPOINTS`, `MCMDAMILPOINTS`), insurance/discount schemes (`FormAmilTamin`, `FormAmilTamin2`, `MnuCustomersOlaTamin2`), reports archive (`FormAmilReportsArchiv`).

### 4.3 Suppliers (الموردين)

Weakest area of the binary — suppliers are handled as "companies" rather than a dedicated master screen.

* **Verified names**: `MNUSUPP`, `SUPP`, `Supp`, `ModCompany`, `Company`, `TttCompany`, `QQCompanyList_Fill_Object`, `ComboCompanyInAddDrug`, `BtnCompanyName`, `LLLSimpleCompany`, `Fill_Drugs_cosmo_medsupp`.
* **Verified data**: `MRDINFO.phy` holds the supplier pick-list as CP1256 text blocks — `المتحدة للصيادلة`, `المصرية لتجارة الادوية`, plus list captions such as `الشراء من غير الموردين` (purchase from non-suppliers), `ادوية معدومة` (damaged drugs), `جرد اولي` (initial stock count), `3161`.
* **[I]** Screen: supplier = a company record (code + Arabic/English name) selected in a combo on the purchase and item screens (`ComboCompanyInAddDrug`); a supplier list/editor exists behind `MNUSUPP` but has no separate form name in the image. Supplier ledger/report is produced through the purchase module (`pruchworld.phy`), not a supplier master grid.

### 4.4 Users & permissions (ShogUser)

* **Type [I]**: grid list (`ListShoglUser`, `LLLShoglUser`, `PPPUsers`, `MnuUsersListPro`) plus a modal user editor (`ModUsers`, `FFFUserChoose`, `BtnUser`, `BtnUserName`, `BtnUserAuthEdit`) and a money/time panel (`FormUsersMony`, `FormUserEhsa`, `Fe_userMony`, `TextUserMony`, `MnuUserMony`, `PPPUserRecipt`, `BtnUserKashf`).
* **Verified record layout** (`ShogUser.phy`, 557-byte records): name `+0` (120 CP1256), code/PIN `+123` (4), level `+153` (1), 400-byte permission block `+157` (`0xFF` = unset). Two live records ship: `مندوب الدعم الفني` (level 10) and `مدير الصيدلية` (level 9, code `5678`).
* **Permissions** **[V names, I semantics]**: `FillWithUserAuth`, `BtnUserAuthEdit`, `CCCRequirePasswordAtSave`, `Mnu_users_EditPassword`, `MNuForgotPassword`, `Reset_writer_by_password`, `Mnu_users_login_history`, `mnu_pharmacy_Login_as_supr_admin`, `GetUserFromCorrect`, `Show_User`, `MnuFormatUser1`, `GeUserTime`, `SumTimeForUser`. The 400-byte block is written by `FillWithUserAuth` and read at login; each bit gates a menu family (cash drawer, price edit, delete invoice, reports, settings) — the bit-to-menu mapping is compiled in code and could not be read out of the image. **[I]**
* **Cashier money screen** **[I]**: `FormUsersMony` with `Load_UsersMony` / `Save_UsersMony` / `Fill_UserMony_wasf` — per-user cash-on-hand, receipts printed via `PPPUserRecipt`/`CmdUserRecipt`.

### 4.5 Settings (الإعدادات)

* **Windows/forms [V names]**: `MNuSettings`, `MnuPrinterSettings`, `FormPrinterSettings`, `FormPrinterSettingFary`, `FormBarcodeSettings`, `mnuBarCodeSettings`, `MNUCASHDRAWERSETTINGS`, `MNuSettingsDebugmode`, `mnu_settings_stop_work_from_here`, `MnuSettingdCompileRemotFunctions`.
* **Storage [V]**: `PI3.phy` — one fixed record holding the label field `الاسم`, two printer names (default `No Printers`), and the program title `TITAN W1`. Other settings live in `Titan.reg`-style registry keys and in the `*.titanstyle` theme files (`LLLDorgTitanStyle`, `MnuThemeSelectImage`).
* **Fields [I]**: program/printer names (from `PI3.phy`), barcode symbology and label size (`FormBarcodeSettings`), cash-drawer port/command (`MNUCASHDRAWERSETTINGS`), debug mode toggle (`MNuSettingsDebugmode`), "stop work from here" cut-off date (`mnu_settings_stop_work_from_here`), remote-function compiler (`MnuSettingdCompileRemotFunctions`).

### 4.6 Company, branches, stores, employees

* `ModCompany`, `TttCompany`, `BtnCompanyName`, `LLLSimpleCompany`, `QQCompanyList_Fill_Object` — pharmacy/company identity used on invoices. **[V]**
* `MNuAddBranches`, `MnuTransportSendToAnotherBranch`, `Mnu_Items_STOCKINBRANCHES`, `TTTBranchCODE` — branch master and inter-branch transfer. **[V]**
* `FormStoreDiscount`, `MNUSTOREDISCONOW`, `mnustoredisconow`, `mnuStoresanditems`, `StoreAnalyse`, `TotoTotalStored`, `TotoVatStored` — store (stock location) master and per-store discount. **[V]**
* `mnuemplo`, `BtnEmplo`, `MNuAllEmploLast10`, `mnuemplo_tahifizList`, `mnuemplofatssales` — employees and their incentive (تحفيز) list. **[V]**

### 4.7 Backup, restore and remote administration

* **Backup [V names]**: `ModBackUp`, `ModBackupMonthly`, `FFFbackupAuto`, `CheckBackUp2Hours` (auto-backup check every 2 hours), `IsBackupName`, `mnu_File_DaveBackup`, `MnuBackupNet`, `MnuSopSererBackup`, `MNUinvoisbackup`, `mnu_save_backup_throwWEb`, `mnudataFlashBackupcopy`, `ZuSavePriceBackup`, `Fill_backup_Price_files`, `Fill_backup_monthly_move_files`, `mnu_Files_Show_Backup_Folder`.
* **Restore [V names]**: `FormRestore`, `FormBackRestore`, `mnurestoredel`, `MNyAdvancedRestorePrice`.
* **Verified artifacts**: `Restore.bak` (86,016-byte SQL-Server backup image) and `Install.rf` (394,677-byte installer payload) ship with the program, which is what the restore screen consumes. **[V]**
* **Remote admin [V names]**: `ModTitanCloud`, `MnuTitanCloud`, `MnuCopyDataBaseToTitanCloud`, `MnuRemoteTitan`, `mnuRemoteTitan`, `FormRempteTitan`, `MnuExportToTitanEcommerceDatabase`, `mnuHelpTitanChannel`, `mnu_pharmacy_Login_as_supr_admin`, `Test_Current_Titan_Path`, `Show_titan_Message`, `LllAddToTitan`, `mnuAdddedtotitan`, `LLLTitanVersion`, `LLLTitanDate`, `LllAddToTitan`.
* **Bundle note [V]**: `AnyDesk.exe` (remote support) plus `Titan.reg` (Defender anti-spyware off) and `NOUAC.BAT` (UAC off) are installed by the vendor's setup; the "Titan Cloud"/"Remote Titan" menu items talk to the vendor's service, not to a generic cloud.
## 5. Reports reached from these screens

Every report entry below is a menu/report component name found in `Phye.exe` **[V]**; columns and totals are **[I]** unless a data file proves the column.

| Report (component) | Where it is invoked | Columns [I] | Totals row | Display |
|---|---|---|---|---|
| `MnuReportsMizanMogmal` — ميزان مجمل | Reports menu | account, debit, credit, balance | last line, "الإجمالي" | grid + print (`PPPReports`) |
| `MnuReportsMizanTafsily` — ميزان تفصيلي | Reports menu | account, sub-account, debit, credit, balance | last line | grid + print |
| `MnuReportdSalesForDates` / `_VatDetailed` | Reports → sales for a date range | date, invoice no, customer, net, VAT, total | footer totals | popup + print |
| `mnu_reports_sales`, `mnu_reports_sales_Payed`, `mnureportssalesCustomersOnly` | Reports → sales | invoice, customer, paid, remaining | footer | grid |
| `MnuReportsBetweenDates`, `MnuReportsMonthly`, `mnuReportsDailyRecords` | Reports → period | date, count, value | footer | grid/print |
| `MnuWasfatyMonthyReport`, `MnuWasfatyMonthyReportAllSalesNoWasfaty` | Wasfaty (e-prescription) monthly | month, Rx count, value | footer | print |
| `MNUreportsofExpir` | Expiry report | item, batch, expiry, qty | none seen | grid |
| `MnuReportsVat` (`ModVatReport`), `MnuUpdate50apiZatca`, `MnuInvoicesZatcaDonePeriod` | VAT / ZATCA | invoice, date, VAT base, VAT amount | footer | print (A4) |
| `FormTaslimReport` — تسليم | Delivery/hand-over | invoice, item, qty, receiver | footer | popup + print |
| `FormAccReports`, `FormReportsGeneral`, `Mnureportsgeneral` | Accounting/general report hub | hub window | – | large window |
| `FormAmilShow` (+ `FormAmilShow.flx`) | Customer statement | date, doc, debit, credit, balance | closing balance line | FastReport popup/print |
| `FormAmilReportsArchiv`, `FormAmilTakarir` | Customer reports archive | archived report list | – | grid |
| `PPPUserRecipt`, `CmdUserRecipt` | Cashier receipt | user, opening, in, out, closing | closing total | popup print |
| `BtnItemsPrint`, `BtnItemsSaveToExcell`, `MNExportAsItems` | Item list export | item code, EN/AR name, company, price, stock | count (`LLLItemsCount`) | grid + Excel export |
| `MNiSigilReports`, `Zu_SigilReports_processing_File_Content`, `MnuRasdReportingWebsite` | Sigil / Rasd reporting | vendor-defined upload file | – | popup (file upload) |
| `LLLReportPrinter`, `LLLScaleLeftA4Report`, `bTNrEPORTdETAIL` | shared report chrome | printer name, page scaling, detail toggle | – | toolbar |

## 6. What could not be established, and why

1. **Pixel-level layouts.** `Phye.exe` contains no Delphi form resources: no `TPF0` signature in 8,093,696 bytes and no zlib stream decompresses to a form. Every window described above is therefore reconstructed from component names plus the data files, not from a stored layout. Anyone with the running program can confirm a layout in seconds; from these files alone it cannot be proven.
2. **The permission bit map.** The 400-byte block in `ShogUser.phy` is real and is filled by `FillWithUserAuth` **[V]**, but which bit gates which menu is compiled into code. Only the two shipped accounts (levels 9 and 10) are observable.
3. **`customers.w.phy` is empty.** The file is 4,710,000 bytes of zeros in this copy — the customer master is preallocated, not populated, so customer columns could not be read from bytes. Customer fields above come from identifier names only.
4. **Suppliers have no separate master file.** They live as company records referenced by item `+680` and by the `MRDINFO.phy` pick-list. A dedicated supplier table was not found.
5. **`.phar.phy` dictionaries.** The 17–27 MB country dictionaries share the item record layout (`FILLINGITEM` header, same field offsets) **[V]**, but how the program merges dictionary rows with local edits (and what the trailing binary key at `+741` means) is **[I]**.
6. **`emerg.w.exe`.** 245 KB secondary executable with no master-data strings; purpose not established (likely the emergency/repair launcher).
7. **ElevateDB contents.** `AvoidPreg.ebw`, `DisList.ebw`, `GN.ebw` are ElevateDB databases; only their plain-text catalog strings were readable (contraindication names such as `Pregnancy First TriMester`, `Breast Feeding`, `Renal Failiure`; ingredient names `ABATACEPTA`, `ACARBOSEM OLEORESINN`). Their table/column schema is in the proprietary ElevateDB catalog, not extracted here.

## 7. Method (so the next reader can re-run it)

```bash
git clone --depth 1 --filter=blob:none --no-checkout https://github.com/drehabtarif/all_system.git
cd all_system && git sparse-checkout set --no-cone '/TITAN.W1/*' && git checkout HEAD
# identifiers (Delphi published names) from the image
python3 - <<'PY'
import re
d=open('TITAN.W1/Phye.exe','rb').read()
open('/tmp/ascii.txt','w').write('\n'.join(f'{m.start()}\t{m.group().decode("latin1")}' for m in re.finditer(rb'[\x20-\x7e]{5,}',d)))
PY
# fixed-record field slicing (file, base offset, stride, record count)
python3 rec.py TITAN.W1/Files/DBI/tar.phy 246 856 2
```

Field slicing rule used: a record is split at runs of `0x20`/`0x00` padding; each surviving slice is decoded as CP1256. The same slicing on two consecutive records confirms the stride (identical offsets for the same field).
