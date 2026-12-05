# TITAN.W1 (`Phye.exe`) — menu tree and main transaction screens

Chunk: menu tree + main transaction screens (sales, purchases, returns, stock movements, cash) for program 4 of 4.
Program folder in repo: `TITAN.W1/`.

**Legend used throughout**

- **verified** — read directly out of the shipped binaries. Every "verified" statement below comes from one of: the PE headers and section table of `TITAN.W1/Phye.exe`; the VB6 project header and object table inside that exe (286 named objects: forms, modules, classes); the compiled form property streams, which carry each menu item's control name and its Arabic caption in declaration order; the raw bytes of the `Files/DB*/*.phy` data files; and `Files/DB/LocalHelp.phy`, which is plain cp1256 help text.
- **inferred** — deduced from control names, caption text, menu order or record byte patterns, but not proven by a statement that says so.
- **gap** — could not be read at all from the shipped files.

**Two gaps that shape this whole document, stated up front:**

1. **The screens' own control captions are only partly recoverable.** The exe keeps every menu item's name and Arabic caption in the form property stream (that is why the menu tree below is solid), but the label and text-box captions of the data-entry screens are stored in a different, compressed property block that I could not fully decode. What I could recover for those screens: the complete menu of each screen (verified), the printed-document column headers and totals rows (verified, from the print-template string block), and the help text for several screens (verified, from `LocalHelp.phy`). Where a field list below is assembled from those three sources rather than from the form's own caption list, the entry is marked **inferred**.
2. **There is no SQL and no column-name dictionary.** This program does not use a database server. It uses VB6 random-access files (`.phy`) with fixed-length records, so the "column" of a field is a byte offset inside a record, not a named column. Field names never appear in the binary. The mapping in section 10 is therefore offset-based, and only the drug/item record layout is verified field by field (because that file ships with 20,000–32,000 real records to check against). Sales, purchases and customers ship as empty pre-allocated files, so their layouts are inferred from record length arithmetic only.

---

## 1. What the program is (verified)

| Item | Finding |
|---|---|
| Binary | `Phye.exe`, 8,093,696 bytes, PE32 (i386) GUI, linker 6.0, image version 360.26, built 2026-09-02, relocations stripped, single `.text` + `.rsrc`, no `.data` |
| Language / runtime | **Visual Basic 6**, native code: imports only `MSVBVM60.DLL` (thunk table incl. `ThunRTMain`, `ProcCallEngine`, `MethCallEngine`), VB5 project header at file offset `0x31290`, project name `Project1` |
| Project object table | 286 named objects at file offset `0x1127d8`; object names sit in a string pool at `0x51aa90`. Modules: `ModAmil`, `ModAC`, `ModMony`, `ModDate`, `ModDate15`, `ModDateInternal`, `ModStorage`, `ModCompany`, `ModStock`, `ModPrint`, `ModDisc`, `ModAPI`, `ModZatca`, `ModManifest`, `ModIntegrations`, `ModRemoteControl`, `ModChanges`, `ModPharm`, `Maliat`, `FLXMod`, `Types` |
| Shell | One MDI-style main form with a **19-item top-level menu bar** (222 menu controls in the main form alone; 661 menu controls across the whole exe). Screens are separate top-level windows, not tabs |
| Grid control | `MSFlexGridLib.MSFlexGrid` — `Files/DB/msflxgrd.ocx` ships with the program and the compiled form stream references `MSFlexGridLib.MSFlexGrid` directly, so every grid screen is a FlexGrid |
| Custom controls | `XuButton`, `Labutton`, `ucDownload`, `CustomButton`, `PhyeButton`, `PhyeButtonBlue` (in-exe VB classes, not OCX) |
| Other executables | `emerg.w.exe` (240 KB, same VB6 pattern; the emergency/repair entry point), `Files/DB/AnyDesk.exe` (bundled remote-support tool, third-party), `Files/DB/XI.dll` (small native helper), `Files/DB/zlibwapi.dll` (zlib), `Files/DB/msflxgrd.ocx` |
| Text encoding | **Windows-1256 (cp1256)** everywhere: UI captions, help text, data records. Not Unicode |
| Vendor / support | `pharorg.com`, `drugeye.pharorg.com` (drug atlas + Android/Windows "Drug Eye"), support phone `01015441306` (Telegram), a Facebook group, a YouTube channel, a `Titan.reg` registry file, an in-app internal chat |
| Licensing | In-app activation (`MNU_Payment` → `تفعيل النسخة عبر التليفون`, `mnuactive2days` = 3-day temporary activation, `mnu_pharmacy_Login_as_supr_admin` = support login, `mnusdsd` = database filter/تصفية قواعد البيانات), plus a "main device only" guard (`يجب ان تتم هذه العملية من الجهاز الرئيسي فقط`) and a device-path guard |
| Deployment | Runs from a program folder; the app installs itself to the Windows system folder (`mnu_Run_Installer` = `تثبيت البرنامج علي نظام التشغيل`), creates desktop shortcuts, and supports sub-branch machines (`الاجهزة الفرعية`) that read the same data over a shared folder |

Two structural decisions of this program drive everything else:

1. **Everything is a file, and every file is a fixed-length-record table.** `Files/DB/*.phy` are the read-only country drug dictionaries, `Files/DBI/*.phy` are the live working tables (items, sales, purchases, customers, users, patients, version). There is no server, no index file, no header: record *n* starts at `n × recordLength`. This is why the program is fast on one PC and fragile over a network share, and why "repair" menu items exist (see `مراقبة سلامة المخزون`, `مطابقة الارصدة مع الفواتير`).
2. **One item master (`tar.phy`) is the spine.** Every transaction screen resolves a drug by scanning that file (name, barcode, short code), and every transaction record stores the drug number, batch and expiry alongside its own prices. That is why the item file is the only data file that ships populated.

---

## 2. The `.phy` file format

### 2.1 What is verified

- **No header.** `Files/DB/yaman.phar.phy` starts at byte 0 with the first record's text (`FILLING ITEM…`), `Files/DBI/ShogUser.phy` starts at byte 0 with a user name. There is no magic number, no record count, no schema block.
- **Fixed-length records.** File size divides exactly by the record length, and record *n* begins at `n × recordLength`.
- **Mixed text and binary in the same record.** Text fields are space-padded cp1256 fixed strings. Numeric fields are raw IEEE-754 little-endian `Double` (8 bytes) and `Single` (4 bytes), plus 4-byte integers. Dates are stored as VB6/OLE automation dates or as 4-byte day counters inside the numeric block (**inferred**: the values fall in the expected range but I did not decode one end-to-end against a known invoice date).
- **Records are pre-allocated.** `salesfull.phy` (49,850,000 bytes), `pruchworld.phy` (26,170,000) and `customers.w.phy` (4,710,000) are blank: every byte is `0x00` or `0x20` except five flag bytes in the first record. The program therefore ships with the sales/purchase/customer tables already sized and empty, and writes records in place.

### 2.2 Verified record lengths

| File | Bytes | Record length | Records | How it is known |
|---|---|---|---|---|
| `Files/DBI/tar.phy` | 27,392,000 | **856** | 32,000 | divides exactly; record 1 decodes as a drug; **byte-identical to `Files/DB/egypt.phar.phy`** (`cmp` reports no difference), so this copy ships the Egyptian master list, not a pharmacy's own item file |
| `Files/DB/yaman.phar.phy` | 17,120,000 | **856** | 20,000 | divides exactly; 856-byte periodicity confirmed over the whole file |
| `Files/DB/egypt.phar.phy`, `saudia.phar.phy` | 27,392,000 | **856** | 32,000 | same layout, same period |
| `Files/DB/sudan.phar.phy`, `oman.phar.phy`, `bahrein.phar.phy`, `empty.tar.phy` | 25,680,000 | **856** | 30,000 | same layout |
| `Files/DB/egypt.cosmo.phy`, `iraq.phar.phy`, `drugsiraq.phy`, `drugsyamen.phy` | 17,120,000 | **856** | 20,000 | same layout |
| `Files/DBI/ShogUser.phy` | 54,586 | **98** (inferred) | 557 | 54,586 = 98 × 557 exactly; record 1 opens with a cp1256 name and space padding consistent with a 98-byte user record |
| `Files/DBI/salesfull.phy` | 49,850,000 | **1,000** (inferred; 997 also divides) | 49,850 (or 50,000) | 49,850,000 = 1,000 × 49,850 = 997 × 50,000 |
| `Files/DBI/pruchworld.phy` | 26,170,000 | **1,000** (inferred) | 26,170 | 26,170,000 = 1,000 × 26,170 |
| `Files/DBI/customers.w.phy` | 4,710,000 | **1,000** (inferred) | 4,710 | 4,710,000 = 1,000 × 4,710 |
| `Files/DBI/MRDINFO.phy` | 1,279,928 | not determined | — | no candidate divisor produced a self-consistent record boundary (gap) |
| `Files/DBI/PI3.phy` | 2,767 | single record | 1 | one small settings block (holds an Arabic label `الاسط …` at offset 0x38) |
| `Files/DBI/titanver.phy` | 4 | — | — | ASCII `351\n` — build number 351 |
| `Files/DBI/db-date.txt` | 10 | — | — | ASCII `2026-09-02` — the data snapshot date |
| `Files/DB/LocalHelp.phy` | 41,642 | — | — | plain cp1256 help text, not a record table |
| `Files/DB/ihelp.phy` | 0 | — | — | empty |

The 856-byte item record is the one layout that can be proven end to end, because 20,000–32,000 real records ship in the file.

**Where the sales/purchase strides are contested.** 49,850,000 = 1,000 × 49,850 = 997 × 50,000; 26,170,000 = 1,000 × 26,170 = 2,617 × 10,000. The sibling schema analysis in `analysis/04-titan/schema.md` proposes 997 × 50,000 for sales and 2,617 × 10,000 for purchases; this document leans to 1,000 because it divides all three working files (`salesfull`, `pruchworld`, `customers.w`) by the same stride. Neither reading can be settled from this copy: the files are empty, so there is no record boundary to check a value against.

### 2.3 The item record, 856 bytes (verified by decoding real records)

Byte-class analysis across 20,000 records, then decoding the text fields of individual records:

| Offset | Length | Type | Content | Evidence |
|---|---|---|---|---|
| 0 | 40 | cp1256 text, space-padded | trade / English name | record 1 = `DERMOTRACIN AEROSOL POWDER 150 ML` |
| 40 | 30 | cp1256 text, space-padded | Arabic name | record 1 = `ديروموتراسين اسبراى` |
| 70 | 20 | cp1256 text, space-padded | company / manufacturer short name | record 1 = `MUP`, record 2 = `ARAB CENTER FOR PHAR` |
| 90 | 40 | cp1256 text, space-padded | active ingredient (generic) | record 1 = `BACITRACIN+NEOMYCIN`, record 5000 = `PARACETAMOL` |
| 130 | 8 | `Double` | **international barcode (EAN-13 as a number)** | record 1 = 6221508240116, record 2 = 6251152210029 — both valid Egyptian (622/625) EAN prefixes |
| 138 | 44 | binary | six `Double`/`Single` slots, zero in most records | byte-class profile |
| 182 | 4 | `Single`/2×`Int16` | unit / package factor (values 20.0, 16800…) | byte-class profile |
| 186 | ~90 | binary | price, cost, stock, min/max limits, VAT flag, discount — a run of `Double`/`Single`/`Long` slots | byte-class profile; individual offsets not proven (**inferred**) |
| 270 | 510 | binary, mostly zero | reserved / rarely used block | byte-class profile |
| 780 | 16 | binary | expiry / last-purchase slots | byte-class profile |
| 796 | 60 | cp1256 text, space-padded | pharmacological classification | `tar.phy` record 1 = `TOPICAL-ANTIBIOTIC` |

So: **the first 130 bytes are four text fields and a barcode, the last 60 bytes are a classification string, and the 666 bytes between them are the numeric block.** A screen field that shows a price, a stock figure, a limit or a VAT flag therefore reads a `Double`/`Single` somewhere in 186–795, not a named column.

### 2.4 What the file set means

- `Files/DB/*.phar.phy` and `*.cosmo.phy` = **country drug dictionaries** (Egypt, Saudi, Sudan, Oman, Bahrain, Iraq, Yemen) with 20,000–32,000 items each. These are read-only reference data: the drug name, Arabic name, company, ingredient, barcode and classification are shipped, the pharmacy's own prices and stock are not.
- `Files/DBI/tar.phy` = the item master the program reads at runtime (32,000 slots, addressed by slot index). In *this* copy it is byte-identical to `Files/DB/egypt.phar.phy`, i.e. the shipped Egyptian drug list — a fresh install starts from that list and the pharmacy's own prices and stock are written into the same 856-byte slots.
- `Files/DBI/salesfull.phy`, `pruchworld.phy`, `customers.w.phy` = the three big working tables (sales, purchases, customers), pre-sized and empty in this copy.
- `Files/DBI/ShogUser.phy` = users; `Files/DBI/MRDINFO.phy` = patients (`mnuMarids`); `Files/DBI/PI3.phy` = small settings block; `Files/DBI/titanver.phy` = build number.
- `Files/DB/Restore.bak` (86,016 bytes) = the template used when restoring a blank data set.

---

## 3. The menu tree

### 3.1 How it was recovered (and how far to trust it)

The main form's property stream sits at file offset `0x4e52d9` and holds **222 menu controls in declaration order**, each as a name/caption pair (`<name>` followed by the caption property). The list below is that order, verbatim, with the 19 top-level items in bold and everything else shown as their children. Because VB6 writes menu items in menu order, sibling order and grouping are **verified**; the exact depth of the few items that are themselves popups (`استيراد وتصدير`, `الربط`, `المظهر`, `الاشتراك`, `الادوية` sub-groups, `انترنت`, `الدعم`) is **inferred** from the captions. Separators (`-`) are the program's own separator items and are kept so the reader sees where the program draws lines.

Totals: **19 top-level menus, 222 items, 661 menu controls across the whole exe.**

### 3.2 Main menu (verified order)


- **mnuFile** — ملف
  - `mnu_Run_Installer` — تثبيت البرنامج علي نظام التشغيل
  - `mnucleanhard` — تنظيف  الهارد ديسك
  - `mnusep9566545` — -
  - `mnu_Save_rared` — تنظيف النسخ الاحتياطية
  - `mnuBR` — استرجاع النسخ الاحتياطية
  - `mnufile_copyme_to_another_place` — نسخ البرنامج الي مكان اخر
  - `mnu_save_backup_throwWEb` — حفظ نسخة احتياطية عبر الانترنت
  - `MnuBackupNet` — الربط السحابي
  - `MNuLimktomobile` — الربط مع الموبايل
  - `MNuLimktoMostawsaf` — الربط مع المستوصف
  - `mnu_File_ImportExport` — استيراد وتصدير
  - `mnuSendToOthers` — تصدير الي ملف موحد
  - `mnuSendToOthers_what` — ما هذا؟
  - `mnuSewp3453` — -
  - `mnu_File_showadress` — عرض عنوان او مسار البرنامج علي الهارد ديسك
  - `mnuGoogleDrive` — الربط مع جوجل درايف
  - `mnuGoogleDrive_Name` — تحديد مجلد جوجل درايف
  - `mnuGoogleDrive_send` — ارسال الي جوجل درايف
  - `mnusep456346` — -
  - `mnu_File_Search_about_Titan` — بحث عن نسخ اخري من تيتان  علي جهازك
  - `mnu_file_sep2` — -
  - `mnuCreateShortCut` — انشاء شورتكات للبرنامج علي سطح المكتب
  - `mnu_File_GotoAppFolder` — مجلد البرنامج
  - `mnu_Files_Show_Backup_Folder` — مجلد النسخ الاحتياطية
  - `mnu_Files_Show_Excell` — مجلد ملفات الاكسيل
  - `MNU_FILES_HELPERS` — مجلد التطبيقات الملحقة
  - `MNUSEP998` — -
  - `mnu_tell_upgrader` — نسخ عنوان تيتان الي ذاكرة الويندوز
  - `mnuManualUSB` — ادخل  بارتشن الفلاشة يدويا
  - `mnusdsd` — تصفية قواعد البيانات
  - `mnuFileCloseWithoutCopy` — اغلاق بدون نسخ احتياطي-غير مرغوب

- **mnuPharmacy** — الصيدلية
  - `mnuPharmavyInfo` — بيانات الصيدلية
  - `Mnu_users` — العاملين
  - `mnu_users_enter_Exit` — دخول وخروج العاملين
  - `mnuHI` — حضور وانصراف
  - `MnuUserMony` — حسابات الموظفين
  - `mnu_SinIn_Enter` — الدخول كمدير دون تسجيل خروج المستخدم الحالي
  - `mnu_Taslim_Taqarir` — تقاريرتسليم الدرج بين الموظفين
  - `Mnu_users_Edit` — تعديل اعدادات العاملين
  - `MnuSep89545` — -
  - `Mnu_users_EditPassword` — تغيير كلمة المرور الخاصة بي
  - `MNuForgotPassword` — نسيت كلمة المرور
  - `mnu_pharmacy_Login_as_supr_admin` — تسجيل الدخول كدعم فني
  - `MNU_Payment` — الاشتراك
  - `MNU_Payment_throw_Tel` — تفعيل النسخة عبر التليفون
  - `mnuactive2days` — تفعيل مؤقت لمدة ثلاثة ايام 
  - `MnuThemeS` — المظهر
  - `MNuThemesDownloadTheLatestThemes` — تحميل احدث الخلفيات
  - `MnuThemeSelectImage` — اختر خلفية للشاشة الرئيسية

- **mnu_Otuput** — مبيعات
  - `mnu_Otuput_Sel` — فاتورة مبيعات
  - `mnu73463` — مبيعات مفقودة
  - `mnu_Otuput_takarir` — تقارير مبيعات
  - `mnu_tawsil_taqarir` — تقارير التوصيل
  - `mnuTotalmabEhsa` — احصائيات مجملة
  - `mnuQueryShiftat` — استعلام مبيعات الشفتات
  - `mnuOld` — تخزين فواتير المبيعات القديمة
  - `mnu87767` — قراءة الفواتير المؤرشفة
  - `mnu_Best100` — افضل 200 دواء
  - `MnuSep6525125522` — -
  - `mnuMarids` — المرضي
  - `mnuMaridMonsarif` — سجل المريض في الادوية المنصرفة
  - `MnuLink` — الربط
  - `MnuSettingdCompileRemotFunctions` — تنفيذ العمليات الموجهة عن بعد
  - `Mnu_remotecontrol` — تسجيل الاوامر الموجهه عن بعد
  - `MnuLink_UnifyDrugs` — توحيد قاعدة  بيانات الاصناف بين صيدلياتي
  - `MnuDttsScreen` — نظام التتبع الدوائي رصد
  - `MnuSharewithTracer` — الربط مع برنامج المحاسبة تريسر
  - `mnuLinkWithGroub` — ارسال البيانات الي القاعدة المركزية
  - `mnuRemoteTitan` — الاصناف في الفروع
  - `MNusilsilaReports` — تقارير السلسة-الطريقة الحديثة

- **mnu_input** — مشتريات
  - `mnu_input_buy` — فاتورة مشتريات
  - `mnuinn` — المسحوبات  من الشركات
  - `mnu_input_Takarir` — تقارير مشتريات
  - `mnuInputEhsaMogmal` — احصائيات مجملة
  - `mnuDelOldInput` — تخزين فواتير المشتريات القديمة
  - `mnu36346747` — قراءة الفواتير المؤرشفة

- **mnu_Amils** — عملاء
  - `mnu_Amils_Edit` — تعديل اعدادات العملاء
  - `mnu_Amils_Takarir` — تقارير العملاء
  - `mnufast` — مشاهدة اجمالية
  - `mnu_amil_sharkat` — عملاء شركات التامين
  - `MnuCustomersOlaTamin2` — عملاء شركات التامين بالاصناف
  - `MnuCustomerHistory` — تتبع تاريخ عميل

- **mnu_MRD** — موردين
  - `mnu_MRD_Edit` — تعديل اعدادات الموردين
  - `mnu_Mostahakat_Sharikat` — تقارير مستحقات الشركات
  - `Mnu_MrdKshfHisab` — كشف حساب مورد

- **mnu_Need** — النواقص
  - `mnu834523453` — كشف النواقص   بنظام حد الطلب
  - `mnu_Need_add` —  كشف النواقص    بنظام التسجيل اليدوي
  - `MNuNeedsTotal` — شاشة النواقص المجمعة
  - `mnuMMControl` — مساعدة

- **mnu_Financial** — ماليات
  - `Mnudailyquiod` — تسجيل القيود اليومية
  - `mnu_Financial_WaredMonsarif` — مصروفات وواردات
  - `MNUmohasb` — شاشة المحاسب
  - `MnuMaliatMonyDetails` — حركة النقدية اليوم
  - `mnu_Financial_gard` — احصائيات  راس المال ونظرة عامة علي الصيدلية
  - `mnuYearlyRibh` — صافي الارياح السنوية
  - `mnuReportsVat` — تقرير الضريبة المضافة فات
  - `mnu_Financial_Motalabat` — مطالبات
  - `mnu_Financial_close` — اغلاق و تقفيل
  - `MnuFinanceMizan` — ميزان المراجعه
  - `MnuFinanceMizanManual` — ميزان المراجعة - ادخال يدوي

- **MNu_DRugs** — الادوية
  - `MNuDrugsUpdateprice` — تحديث الاسعار
  - `mnu_Drugs_drugEdit` — تعديل بيانات الادوية
  - `mnuDrugsLists` — قوائم الاصناف
  - `mnuExpiredDrugs` — الكشف عن  الاكسبير
  - `mnuRakid2` — الكشف عن الرواكد
  - `MnuMagazine` — مخزن الصيدلية
  - `mnutadil` — تعديل الارصدة
  - `mnutadilAsTask` — مراجعة الطلبات المعلقة لتعديل الارصدة
  - `mnudolapscreen` — شاشة رف التخزين
  - `mnu_Drugs_Flow` — حركة دواء
  - `mnuDrugDetails` — جرد الأدوية
  - `mnu_drugs_ExpireCorrect` — مطابقة الارصدة  مع الفواتير  ومراجعة الصلاحيات
  - `mnu_drugs_autoexpire` — الصلاحيات تبعا لمعدلات الصرف
  - `MnuDrugsExpireForced` — ادوية تغيرت صلاحياتها تلقائيا
  - `mnuExpireCorrect` — ضبط تواريخ الصلاحية
  - `mnu_drugs_drug_folow2` — حركة تجميعية لدواء
  - `mnuRakida` — تصنيف الادوية وفقا لاخر تعامل
  - `mnuSetkhasmshra` — مراجعة خصم الشراء
  - `mnuPriceSearch` — شاشة البحث التقريبي
  - `mnuDrugHistory` — مراقبة سلامة المخزون
  - `MnuSep` — -
  - `mnusenddrugsdatatofriend` — ارسل بيانات الاصناف الي صديق
  - `mnuFriendsimport` — استيراد تحديثات الاصناف من صديق
  - `mnu_Drugs_newPrices` — تحديث قاعدة بيانات الادوية
  - `MnuSep6521455` — -
  - `MNuDrugsSndMyChanges` — شارك معنا في تحديث قاعدة بيانات الادوية

- **mnu_takarir** — تقارير
  - `MnuCharts` — الرسومات البيانية
  - `mnuReportsDailyRecords` — سجل رقمي لاخر 1000يوم
  - `mnuTimeLinestockamdcustome` — التسلسل الزمني للارصدة والعملاء
  - `Mnureportsgeneral` — تقارير متعددة
  - `MnuReportsReadMonthlyData` — قراءة البيانات الشهرية
  - `mnu_takarir_output` — تقارير المبيعات
  - `mnu_takarir_input` — تقارير المشتريات
  - `mnu_takarir_Amils` — تقاريرالعملاء
  - `mnu_takarir_MRD_Mony` — تقارير مستحقات الشركات
  - `mnu_takarir_ehsaia` — تقارير  اجمالي المبيعات والارباح
  - `MnuReportsRasmalNow` — تقارير حساب راس المال
  - `mnuDrugFlow` — تقارير حجم مبيعات الادوية
  - `mnudayTimeSell` — تقارير مبيعات اثناء اليوم
  - `mnuHistory` — تقارير تاريخ الصيدلية
  - `mnulog` — سجل الانشطة

- **mnuPrint** — الطباعة
  - `MnuPrinterSettings` — اعدادات الطابعة في تيتان
  - `mnuWindowsPrinter` — اعدادات الطابعة في الويندوز
  - `mnuBarCodeSettings` — اعدادات ملصقة الباركود
  - `mnu_suitablePaper` — انواع  ورق الباركود المتوافق مع تيتان
  - `mnufaryPrintingEditor` — اعدادات الطباعة في الاجهزة الفرعية

- **mnu_adds** — اضافات
  - `mnu_adds_Darayeb` — برنامج حساب الضرائب
  - `Mnu_Adds_monyCounter` — عداد النقود
  - `Mnu_Adds_Tels` — دليل التلفونات
  - `mnuSoduku` — لعبة السودوكو
  - `mnuPiano` — البيانو

- **mnumasharie** — مشاريع
  - `mnuGN` — الدواء بالاسم العلمي
  - `MNUIPP` — امتحان شهادة الادوية الوصفية
  - `mnuScreenSound` — الاصوات

- **mnu_Tools** — اعدادات
  - `mnuadvanced` — اعدادت متقدمة
  - `mnusetscreenresolution` — تكبير شاشات البرنامج
  - `mnuAdjustdate` — ضبط تاريخ البرنامج 
  - `mnu84564` — ضبط تاريخ الويندوز
  - `mnu_currency` — عملة البرنامج حسب الدولة
  - `mnu_Tools_DB_Clear` — تصفية قواعد البيانات
  - `mnu_settings_stop_work_from_here` — ايقاف اضافة فواتير جديدة علي هذه النسخة
  - `MnuIncreaseExpiry` — تمديد تاريخ الصلاحية
  - `mnuOtherPC` — -
  - `mnuDosLike` — تنفيذ بالاكواد
  - `MnuSEP2343` — -
  - `mnuadvancedorders` — اوامر متقدمة
  - `MNuASMakhzan` — نظام مخزن المستحضرات
  - `MnuSetappTarget` — تغيير نوع البرنامج
  - `mnuadvancedordersconverttomostalzat` — تحويل قاعدة البيانات من صيدلية الي مخزن مستحضرات
  - `MNuAzMakzanDEleeDrugs` — حذف الادوية البشرية بعد الجرد
  - `MNuCorrectExpireAfterDateTamdid` — تصحيح التواريخ بعد تمديد الصلاحية

- **mnulamguages** — Languages
  - `mnuToEnglish` — To English 

- **mnu8345345** — انترنت
  - `mnudrugeye` — صفحة اطلس الادوية
  - `mnu_internet__upgrade_Direct` — تحميل-تحديث البرنامج
  - `mnu_Internt_Download` — تحميل ادوات مساعدة
  - `MnuAvast` — تحميل  افاست مضاد الفيروسات 
  - `mnu7345634` — معالج الترقية لتحديث البرنامج .. بواسطة المتصفح
  - `mnu83745634` — احدث اصدار من برنامج التيتان للمستخدمين الجدد
  - `mnu89735` — برنامج عين الدواء للويندوز
  - `mnu84535` — برنامج عين الدواء للاندرويد
  - `mnu_net_down_newshowme` — احدث اضدار من برنامج الاتصال عن بعد
  - `mnudownloadfilerecovery` — تحميل برنامج استعادة الملفات المحذوفة
  - `MnuRasdDownload` — ادوات التكامل مع التتبع الدوائي رصد
  - `mnu84534` — -
  - `mnupharorg` — الموقع الرسمي للتجمع الصيدلي
  - `mnufacebook` — الجروب الرسمي للتجمع الصيدلي علي الفيسبوك
  - `mnu888445` — ارشادات يومية متجددة عن البرنامج
  - `MNuInternetUrgentUpdate` — تحديث الطوارئ
  - `Mnu_internet_menu_more` — المزيد

- **mnu8378453** — الدعم
  - `mnuonremote` — الاتصال عن بعد
  - `mnu_Help_Managers` — ادارة الدعم الفني
  - `mnusep856435443` — -
  - `MNuInternalChat` — شات داخلي

- **mnu_Devices** — السلسلة
  - `mnuRawakedExchange` —  ادارة  الرواكد

- **mnu_help** — مساعدة
  - `mnu_help_phone` — مساعدة عبر التلفون
  - `mnuHelpTitanChannel` — قناة تيتان علي اليوتيوب
  - `mnuHelpLimited` — تعليمات مختصرة
  - `mnuproplems` — معوقات تشغيل البرنامج وكيفية اصلاحها
  - `mnustartwhere` — من اي شاشة ابدأ
  - `mnuSeoarator60334` — -
  - `mnuImageExplain` — شرح  بالفيديو علي يوتيوب
  - `mnusep6956` — -
  - `MnuHelpTarakomy` — التحديثات التراكمية

---

## 4. Screen 1 — sales invoice (`mnu_Otuput_Sel` = فاتورة مبيعات)

**What you see (type):** a large, full-screen window, not a dialog. A header strip at the top, a scrolling `MSFlexGrid` line grid filling the middle, a totals block at the bottom right, and a one-line key-hint bar at the very bottom. The whole screen is driven from the keyboard: the operator types or scans, the cursor stays in the "add item" box, and function keys do the rest. The screen has its own menu bar (124 menu controls, verified), so almost everything on it is also reachable from menus. Layout details below are **inferred** from the grid control, the recovered caption set and the printed template; the menu is **verified**.

### 4.1 Screen menu (verified, 124 items, in order)

| Group | Items (control name → caption) |
|---|---|
| File / export | `mnuExportToreadable` تصدير الي نسخة مميزة · `mnufile_send_thoiwWeb` تحويل الفاتورة الي صيدلية اخري · `mnuExportToreadableBuy` تصدير الي ملف مشتريات · `MnuSaveToExcell` حفظ الي ملف اكسيل · `mnuExportexcell` تصدير معلومات المبيعات في ملف للفحص · `mnuexportlargenumer` تصدير الي ملف جماعي · `mnuimportRnaFile` استيراد من ملف تخزين جماعي · `mnu_File_DaveBackup` حفظ نسخة احتياطية · `MnuImportFromEcommerceApp` استيراد من موقع تجارة الكترونية · `mnu_Get_From_Linked` جلب فاتورة من الاجهزة المربوطة · `mnuTest` اختبار البرنامج مع جهازك · `mnufile_export_all_fato_to_excell` تصدير كل المبيعات الي ملف اكسيل · `mnuNilsen` التكامل مع نلسن · `MNuNiesen6months` حفظ سداسي |
| Edit | `Mnu_edit` تحرير · `mnu_Edit_Quant_For_last_DRUG` تعديل الكمية لاخر دواء في الفاتورة · `mnuFatType` تغيير نوع الفاتورة · `mnuToSellBack` الي مرتجع مبيعات · `Mnu_F22_SELL` الي مبيعات · `mnuUnsave` حفظ/الغاء الحفظ · `MNuSaveAll` حفظ كافة الفواتير المفتوحة · `MNU_CHANGEdATE` تعديل تاريخ الفاتورة (→ `MNU_CHANGEdATE_TOCURDATE` الي التاريخ الحالي للبرنامج، `mnu83453` الي تاريخ محدد) · `Mnu_Edit_CopyFatoora` نسخ الفاتورة (→ `Mnu_Edit_Copy_To_sel` نسخ الفاتورة الي فاتورة بيع، `Mnu_Edit_Copy_To_sel_Ertigaa` نسخ الفاتورة الي فاتورة ارتجاع بيع) · `mnu73453` حذف الفاتورة · `MNudeleteContentsonly` حذف محتويات الفاتورة · `mnuAddDrug` اصف دواء الي هذه الفاتورة · `mnupay` دفع نقدية |
| E-invoice | `MnuElectromnia` الكترونية (→ `MnuElctroniaSaudiSaturn` ربط مع منصة الفاتورة الالكترونية، `MnuElctroniaSaudiSaturnShowFolder` عرض مجلد الفاتورة الاكترونية، `MNuElectroniaCheck` عرض الفواتير غير المربوطة، `MnuElectroniaAuto` تفعيل الرفع التلقائي مع الحفظ، `MnuElectroniaTest` ارسال الي رابط الاختبار) |
| Transfer | `MnuTransport` التحويل (→ `MnuTransportSendToAnotherBranch` تحويل الفاتورة الحالية الي فرع اخر، `MNuSetcutsomertotransport` تحويل العميل الحالي من عميل عادي الي فرع تابع) |
| Discount | `MNudiscout` الخصم (→ `mnudiscout_total_mony` خصم بالعملة، `mnudiscout_total_percentage` خصم بالنسبة من القيمة الكلية، `mnusellasgomla` خصم الجملة، `mnudiscout_ribh_percentage` خصم بالنسبة من الربح، `mnudisckoutremove` الغاء الخصم، `MNudiscoutHelp` معلومات عن انظمة الخصم، `mnudiscShowBuydisc` عرض خصم الشراء لهذه الفاتورة، `mnuOrood` قوائم العروض، `MnuDiscountApplaySharihaMohadda` تطبيق خصم شريحة محددة) |
| Control | `mnuContorol` تحكم (→ `mnuQuantExpire` اظهار نافذة تحديد الكمية والصلاحية دائما، `mnustopF8` وقف مفتاح اف 8 لتناسب قارئ الباركود المربع، `mnuTawsil` توصيل) |
| Customer | `mnucustomer` عميل (→ `mnucustomer_correct` تصحيح مديونية العميل الحالي، `mnucustomeraddbnew` اضافة عميل جديد، `mnucustomeritimanedit` تعديل الحد الاتماني لعميل، `mnucsutomercashf` عرض كشف حساب العميل) |
| View | `mnu_view` عرض (→ `mnu_view_abnotmality` مدخلات غير طبيعية في الفاتورة الحالية، `mnuThisDateAmil` عرض عملاء هذا اليوم، `mnu_show_sheraInfo` معلومات شراء صنف، `mnudeletedDrugs` ادوية محذوفة، `mnuTRackbukliding` عرض مراحل انشاء الفاتورة، `MnuShowThisdateFats` فواتير اليوم الحالي، `mnuCompareagle` مراجعة قيم الاجل في الفواتير، `MnuBatchSerialShow` عرض التشغيلة والسيريال) |
| Colours / designs | `mnucolors` الوان · `mnugreen` شاشة التصاميم |
| Go-to | `MnuGo` انتقال (→ `MnuGoB` الي شاشة المشتريات، `mnu_Go_Needs` الي النواقص، `Mnuu_Go_Drugs` الي تعديل بيانات الادوية، `mnu_End_OF_Day` الي شاشة تقفيل اليوم) |
| Print | `MnuPrintMenu` طباعة (→ `MnuPrintAsStoreA4` طباعة كمستودع، `mnuPrintGroupOfInvoices` طباعة مجموعة من الفواتير A4، `mnuPrintQutation` عرض سعر، `MnuPrintRecitEditHamish` اختيار نموذج الطباعة، `MnuPrintRecitEditWidth` تعديل بيانات الطابعة في تيتان، `mnuautoprintwithsave` طباعة الفاتورة تلقائيا مع الحفظ) |
| Cash drawer | `MNUCASHDRAWER` الدرج (→ `MNUCASHDRAWEROPEN` فتح الدرج المتصل بالطابعة، `MnuOpenPortCashdrawer` فتح الدرج المتصل بالكمبيوتر، `MNUCASHDRAWERSave` فتح الدرج اثناء حفظ الفواتير، `MNUCASHDRAWERSavePrinter` الدرج المتصل بالطابعة، `MNUCASHDRAWERSavePC` الدرج المتصل مباشرة بالكمبيوتر، `MNUCASHDRAWERSETTINGS` ضبط اعدادات الدرج) |
| Companies | `MnuCos` الشركات (→ `MnuClaculateAmilFaryAffording` حساب نسبة التحمل و الخصم للعميل الفرعي، `mnusetimport` ضبط خصم المستورد للعميل الحالي) |
| Notepad | `MnuMofakira` المفكرة (→ `MnuAddMiat` اضافة ميعاد، `MnuDeletealltaes` حذف كل المواعيد) |
| Advanced | `MnuAdvanced` متقدم (→ `MnuAdvancedClearAfter` تنظيف الفواتير بدءا من رقم، `MnuRemoveBadData` حذف فواتير مصابة، `mnu_Aler_saving_Status` تغير حالة الحفظ، `mnuVatreapplay` اعادة تطبيق الفات علي الفواتير، `MNuChangeCusomerForSavedFat` تغيير العميل لفاتورة محفوظة، `MNuForceChangedate` تغيير اجباري لتاريخ الفواتير) |
| Data | `mnudata` البيانات (→ `mnudataFlash` فلاشة التخزين، `mnudataFlashBackupcopy` حفظ نسخة علي الفلاشة) |
| Help | `mnuHowToStart` كيف تبدأ · `mnuHelp3` عمل فاتورة مرتجع مبيعات · `mnuKeybord` اختصارات لوحة المفاتيح |
| Item popup | `mnu_Popup_DelNedEd` PopUp · `mnu_PU_CurrentDrug` Choose Drug · `mnu_PU_Fasil` · `mnupopup_togglepart` تغير من عبوة الي جزء (مفتاح الاتجاه العلوي) · `mnu_pu_Edit` تعديل بيانات الدواء · `mnupu_stockEdit` تعديل رصيد هذا الدواء مباشرة · `mnu_pu_drugRun` تتبع حركة هذا الدواء · `MnuPopupStockatdifdates` رصيد الصنف عند تواريخ مختلفة · `MnuChangeexpire` تعديل تاريخ الصلاحية · `mnu_unsaved_AllDays` الوصول السريع لفواتير هذا الصنف |

### 4.2 Header fields (inferred from the printed tax invoice + menus; captions verified as strings)

| Field (as printed) | What it holds | Stored where |
|---|---|---|
| `رقم الفاتورة` | invoice number, from a counter per invoice type | `salesfull.phy`, numeric block of the record (**inferred**, offset not proven) |
| `تاريخ الفاتورة` / `وقت الفاتورة` | invoice date and time (the app can force or lock the date: `MNuForceChangedate`, `mnuAdjustdate`) | numeric block (OLE date) |
| `اسم العميل` / `رقم العميل` / `رقم التليفون` / `العنوان` | customer, either picked from `customers.w.phy` or typed as a walk-in | customer number → numeric block; the text fields are copied onto the printed document from the customer record |
| `طريقة الدفع` | cash / network (card) / credit — the three totals lines `مدفوع نقدي`, `مدفوع شبكة`, `اجل` | three numeric slots (**inferred**) |
| `تاريخ الاستحقاق` | due date for credit invoices | numeric block (OLE date) |
| `المندوب` | sales rep / delegate | text slot |
| `رقم التسجيل الضريبي` / `سجل تجاري` | buyer tax registration, printed on the tax invoice | text slot |
| `اسم الفرع : فرع` | branch the invoice belongs to | text slot |
| `الخصم` | invoice-level discount (currency, % of total, % of profit, wholesale) | numeric block |

### 4.3 Line grid (verified columns; the grid itself is an `MSFlexGrid`)

| Column (as printed) | Meaning | Type |
|---|---|---|
| `الصنف` | item name (from the 856-byte item record, offset 0/40) | text |
| `الباتش` | batch / lot number | text |
| `الصلاحية` | expiry date (printed and editable from the item popup `MnuChangeexpire`) | date |
| `الكمية` | quantity in the chosen unit | `Double` |
| `سعر الوحدة ق.ض` | unit price before discount | `Double` |
| `قيمة الخصم` / `الخصم` | line discount | `Double` |
| `قيمة الضريبة` / `ضريبة ق مضافة` | line VAT | `Double` |
| `الاجمالي` / `قبل الضريبة` | line total before VAT | `Double` |
| `صافي القيمة` / `الصافي` | line net | `Double` |
| `الوحدة` / `العبوة` | pack vs single unit; the arrow-key strip switches between them | `Int16` factor |

The record behind that grid is the `VVV` line array whose field names are verified (section 10.1): `MaNo` (item slot in `tar.phy`), `Pak`, `Unit`, `SUnit`, `Price`, `Disc`, `Sum`, `Others` — plus the batch and expiry the grid shows.

### 4.4 Totals block (verified captions, position: bottom of the printed document and bottom right of the screen)

| Row | Caption |
|---|---|
| 1 | `المجموع Total` — sum of lines before discount and VAT |
| 2 | `الخصم Total Disc` — total discount |
| 3 | `ضريبة ق مضافة Total VAT` — total VAT |
| 4 | `الصافي بالضريبة Net with VAT` — net payable |
| 5 | `مدفوع نقدي` / `مدفوع شبكة` / `اجل` — paid cash / paid card / credit |
| 6 | `الباقي` — change due |

### 4.5 The quantity/expiry strip (verified text, small popup)

A small popup that appears when an item is added, holding quantity and expiry. The program's own help text for it (from the exe string block) says the operator can switch it off permanently and work from the keyboard instead: pass the cursor over the item, press the **up arrow** to change from pack to part, **left/right arrows** change the number of packs, **Ctrl** for other quantities, and 95% of cases are a single box or a single part of a box.

### 4.6 Messages that stop the operator (verified strings)

- `هذه الفاتورة محفوظة ولا تقبل التعديل ...لكي تتمكن من التعديل فيها يجب الغاء الحفظ اولا...شريطة ان تكون انت الذي قمت بحفظها وتكون في هذا اليوم.` — a saved invoice cannot be edited unless you saved it yourself and it is still today.
- `ادخل الرقم 99 لتاكيد رغبتك في الحذف` — delete needs the number 99 typed.
- `سيتم الان حفظ كافة الفواتير المفتوحة هل تود الاستمرار` — save-all confirmation.
- `لم يستطع المعالج حفظ بعض الفواتير .. برجاء الرجوع اليها وحفظها يدويا لمعرفة الاسباب` — partial save failure.
- `لا تملك صلاحية تنفيذ هذا الامر ...من فضلك اطلب من مدير الصيدلية منحك هذه الصلاحية من شاشة تعديل اعدادات العاملين` — permission refusal.

---

## 5. Screen 2 — purchase invoice (`mnu_input_buy` = فاتورة مشتريات)

**Type:** same shape as the sales screen — large window, header, `MSFlexGrid`, totals block, key-hint bar — with its own menu of **113 menu controls (verified)**. It differs in what the header asks for (supplier/company, supplier invoice number, purchase discount) and in the extra actions that only make sense on a purchase: convert the invoice to a purchase return, to an expiry return, to a sales invoice, re-price the items, change VAT for the whole invoice.

### 5.1 Screen menu (verified, 113 items, in declaration order)

| Group | Items (control name → caption) |
|---|---|
| File / export | `mnutoexcell` حفظ الفاتورة في صورة ملف اكسيل · `Mnutabadol` استيراد وتصدير · `mnuFromFile` استيراد من ملف · `mnuForFile` تصدير الي ملف · `mnusep_5615` - · `mnufilesExporttoanotherpharmacy` تصدير الفاتورة الي صيدلية اخري · `mnusep565` - · `mnurestoredel` استعادة فاتورة محذوفة · `mnuSaver` تشغيل برنامج تيتان سكان · `mnutitanscan` تحديد مسار برنامج تيتان سكان · `mnutitanscanabout` عن برنامج تيتان سكان |
| View and sort | `mnu823453453` عرض · `mnu_view_abnotmality` مدخلات غير طبيعية في الفاتورة · `mnu8345234` ادوية ليس لها باركود دولي · `MNushowshortcode` الكود المختصر لاصناف الفاتورة الحالية · `mnucurrentstock` الرصيد  لاصناف الفاتورة الحالية · `mnucurrentVatValue` قيمة الضريبة لاصناف الفاتورة الحالية · `mnusort` ترتيب الاصناف · `mnusortName` حسب الاسم · `mnusortQuant` حسب الكمية · `mnusortDisc` حسب الخصم · `mnusortPrice` حسب السعر · `mnusorttono` الغاء الترتيب · `mnushowassales` كفاتورة مبيعات |
| Control | `MnuControl0` تحكم · `mnuQuantExpire` اخفاء شريط الكمية والصلاحية دائما |
| Edit | `mnu_edit` تحرير · `mnu_edit_Manual_Value` ادخال قيمة الشراء يدويا · `mnu_Edit_change_F22` تحويل نوع الفاتورة · `mnu_Edit_change_F22_225` تحويل الي مرتجع اكسبير · `mnu_Edit_change_F22_224` تحويل الي مرتجع مشتريات- طلبية منصرفة · `mnu_Edit_change_F22_223` تحويل الي مشتريات · `MNU_CAHNEDATE` تعديل تاريخ الفاتورة · `MNUCHANGEDATETOCURRENT` الي التاريخ الحالي للبرنامج · `mnu8347543` الي تاريخ محدد · `mnuunsave` حفظ-الغاء الحفظ · `mnu_Edit_Fatoora_Copy` نسخ الفاتورة · `MnuCopyToSales` الي فاتورة او فواتير مبيعات · `mnu_Edit_Fatoora_Copy_Mosh` كفاتورة مشتريات جديدة · `mnu_Edit_Fatoora_Copy_MoshMort` كفاتورة مرتجع مشتريات · `mnu_delete_contents_only` حذف محتويات الفاتورة فقط · `mnu834753` حذف كامل الفاتورة |
| Tools (purchase discount) | `MNuSep777` - · `mnudisco` ادوات · `mnudisco_to_latest_disco` تحويل الخصم الي خصم اخر شراء  · `MnuResetDisk` ادخل خصم شراء موحد · `mnu_tools_setexpiretolast` اختيار اخر صلاحية تم الشراء بها لكل اصناف الفاتورة الحالية · `MnuRestDate` اعتبار الارصدة صحيحة وتم جردها لهذه الفاتورة |
| Colours, design, go-to | `mnucolors` الوان · `mnucolorsmosh` شاشة التصاميم · `MNuGo` انتقال · `mnuGoS` الي شاشة المبيعات · `mnu_Go_Edit` الي تعديل بيانات الادوية · `mnu_Go_Needs` الي النواقص |
| Print and barcode | `MnuPrint` طباعة · `mnu_print_expired` طباعة تقرير ارتجاع · `mnu_print_a4` طباعة علي ورق ايه فور · `MnuPrintAsSales` طباعة الفاتورة الحالية علي شكل فاتورة بيع · `MnuPrintAsSalesWithQR` طباعه كا مبيعات مع الكيوار · `mnuprintassalesAceel` طباعة الفاتورة الحالية علي شكل فاتورة بيع بدون قيمة  البونص · `mnu34535345` خيارات الباركود · `mnu35353453` عدم طباعة اسعر علي ملصقة الباركود |
| Reports | `mnureports` تقارير · `mnureportcollectalldrugfrommoared` تجميع الادوية الواردة من مورد محدد |
| Pricing | `MNuPricing` تسعير · `mnuadvancedforcurrentInvoice` نسخ السعر المرتفع الي كارت الصنف للفاتورة الحالية · `MNuPricingAny` نسخ السعر كما هو الي كارت الصنف للفاتورة الحالية |
| VAT | `mnuDariba` الضريبة · `mnuChangeDariba` تغيير قيمة الضريبة المضافة   لاصناف الضريبة · `mnusetmeforeulio2020` تخصيص فئات معينه · `MnucopyVattoallitemhere` نسخ الصريبة كما هي الي كروت الاصناف للفاتورة الحالية |
| Advanced | `mnuadvanced` متقدم · `MnuAdvanced_CleanForced` التنظيف الجبري لفاتورة · `MnuAdvancedChangeExpireTotaly` تغيير تواريخ الصلاحية · `mnuimportfrom` استرياد من برنامج اخر  · `mnuadvancedfor100fat` تعميم زيادة الاسعار في اخر 100 فاتورة · `mnuadvancedfor400fat` تعميم زيادة الاسعار في اخر 400 فاتورة · `mnuresertoldvbat` اعادة ضبط قيمة الضريبة في الفوانتير القديمة يدويا · `MNuGoToItemWhenError` الانتقال الي صفحة الصنف عند وجود خلل في العرض |
| Design | `MnuDesign` تصميم · `MnuDesignSaveCurrent` حفظ التصميم الحالي · `MnuDesignAllowColResize` السماح بتغيير عرض الاعمدة · `MnuDesignReady` تصاميم جاهزة · `MnuDesignBackToOrigin` الاصلي · `MnuDesign_1` تصميم....1 · `MnuDesign_2` تصميم....2 · `MnuDesign_3` تصميم....3 · `MnuDesignShowAllColumns` عرض كل الاعمده · `MnuDesignInfo` معلومات |
| Info and help | `mnudedfs` مساعدة · `mnuKeyBordSgortCut` ختصارات لوحة المفاتيح · `mnuMRD` التعامل مع الموردين · `mnuMRD_ADdnew` اضافة مورد جديد الي قائمة الموردين · `mnuMRDPay` دقع مستحقات الشركات والمخازن |
| Item popup (right-click on a line) | `mnu_Inn_popup_For_Table` Inn_popup_For_Table · `mnu_pop_DrugName` Choose Drug · `mnu_pop_separator` - · `MNubuyinfo` معلومات شراء الصنف · `mnueititemsrock` تعديل رصيد هذا الصنف · `mnu_pop_stock` تفاصيل المخزون · `mnu_pop_Drug_run` تتبع حركة الدواء · `mnu_pop_Drug_run_Monthly` تتبع الحركة الشهرية لهذا الدواء · `mnu_Pop_Add_To_Needs` اضافة الي  صفحة النواقص اليدوية · `mnu_need_half_method` تعديل الحد الادني - نظام النواقص نصف الالي · `mnu_pop_SendtoEditWindow` تعديل بيانات هذا الدواء · `mnu_pop_addDrug` اضف دواءا الي هذه الفاتورة · `MNuresetVat` تعديل قيمة ضريبة القيمة المضافة لهذا الصنف · `mnuPrintBarcodeThisonly` طباعة باركود لهذا الصنف منفردا · `mnu_showMsg` عرض رسالة الصنف · `MnuSep` - · `MnuMore` لوحة بيانات الصنف · `mnu_pop_Del_separator` - · `mnu_POP_Delete` حذف الدواء من الفاتورة |

### 5.2 Fields

Header (inferred from captions + menus): `اسم المورد` / `اسم الشركة` (supplier, from the supplier table), `رقم فاتورة المورد`, `تاريخ الفاتورة`, `المخزن` (store/warehouse — the program can be switched from pharmacy to store mode: `MNuASMakhzan`), `خصم الشراء` (purchase discount, per line and per invoice), `الضريبة` (VAT flag per item), `طريقة الدفع`, `المندوب`.

Line grid (verified captions): `الصنف` · `الباتش` · `الصلاحية` · `الكمية` · `سعر الشراء` · `خصم الشراء` · `سعر البيع` · `هامش الربح` · `الضريبة` · `الاجمالي`. The purchase screen is the one that writes the **selling price** back to the item master, which is why it carries the `تسعير` menu and the "copy price to item card" actions. The line is the same `VVV` record as on the sales screen (section 10.1), so the purchase price and the purchase discount land in the same `Price` / `Disc` slots with the invoice type deciding how they are read.

Totals block: same five rows as the sales invoice (`المجموع Total`, `الخصم Total Disc`, `ضريبة ق مضافة Total VAT`, `الصافي بالضريبة Net with VAT`, then paid/credit).

---

## 6. The three return screens

All three are entered from the invoice screens (`mnuFatType` / `mnu_Edit_change_F22` on the purchase screen, `mnuToSellBack` on the sales screen), so they are the same window with a different invoice type, not separate programs. That is **verified** from the menu actions: an invoice can be converted in place between مبيعات / مرتجع مبيعات / مشتريات / مرتجع مشتريات / مرتجع اكسبير.

| Screen | Caption | What it does | Fields that change |
|---|---|---|---|
| Sales return | `مرتجع مبيعات` | reverses a sale; the app refuses to return more than was sold and re-opens the original line's batch and expiry | same grid; quantity is negative, price comes from the original invoice, `الخصم` and `ضريبة` are recomputed |
| Purchase return | `مرتجع مشتريات` | returns goods to the supplier; has an extra mode "طلبية منصرفة" (an order that was already dispensed) | same grid plus the supplier invoice reference |
| Expiry return | `مرتجع اكسبير` | writes off expired stock to the supplier or to the expiry account | grid is keyed by batch + expiry; adds a reason line |

Message that guards returns (verified): `ملاحظه : البضاعة المباعة لا ترد إلا بالفاتورة الأصلية و خلال ثلاثة أيام من تاريخ صدور الفاتورة` and, for refrigerated items, `و اصناف الثلاجة لا ترد بعد ثلاثة أيام` — both printed on the invoice itself.

---

## 7. Stock movement screens

| Screen | Menu entry | Type | What it shows / takes | Storage |
|---|---|---|---|---|
| Shelf screen | `mnudolapscreen` شاشة رف التخزين | large window, FlexGrid, one row per batch | item, batch, expiry, qty on hand per expiry, shelf location; used while putting stock away | reads `tar.phy` (item) and the movement history |
| Drug movement | `mnu_Drugs_Flow` حركة دواء | large window, FlexGrid | every in/out of one item with date, document type, in, out, running balance | movement records |
| Aggregate movement | `mnu_drugs_drug_folow2` حركة تجميعية لدواء | grid, grouped by month | monthly totals per item | movement records |
| Stocktake | `mnuDrugDetails` جرد الأدوية | large window with an entry grid and a count sheet | counted quantity per item/batch against book quantity; produces `طباعة فاتورة جرد` (a stocktake document that posts the difference) | writes an adjustment record |
| Balance adjustment | `mnutadil` تعديل الارصدة | window with a request list | a *requested* balance change with a reason; a second screen `mnutadilAsTask` reviews pending requests before they post | adjustment records |
| Expiry detection | `mnuExpiredDrugs` الكشف عن الاكسبير | grid report | items expiring inside a chosen window | computed from item batches |
| Dead stock | `mnuRakid2` الكشف عن الرواكد / `mnuRakida` تصنيف الادوية وفقا لاخر تعامل | grid report | items with no movement since a date | computed |
| Shortages | `mnu_Need` النواقص → `mnu834523453` بنظام حد الطلب, `mnu_Need_add` بنظام التسجيل اليدوي, `MNuNeedsTotal` شاشة النواقص المجمعة | grid with an order-quantity column | items below minimum, order quantity, best supplier, order stage | shortages file |
| Stock integrity | `mnuDrugHistory` مراقبة سلامة المخزون, `mnu_drugs_ExpireCorrect` مطابقة الارصدة مع الفواتير | window that scans and reports | recomputes balances from documents and reports mismatches | read-only scan + repair |
| Store mode | `MnuMagazine` مخزن الصيدلية | window | the pharmacy's own store, separate from the shelf | item store field |

Field set for a stock row (verified captions from the shelf/shortage screens): `الصنف`, `الباتش`, `الصلاحية`, `الكمية`, `الرصيد`, `الوحدة`, `الحد الادني`, `الحد الاقصي`, `الموزع`, `كمية الطلب`, `تاريخ اخر تعامل`, `الشركة`.

---

## 8. Cash screens

| Screen | Menu entry | Type | Contents |
|---|---|---|---|
| Day movement of cash | `MnuMaliatMonyDetails` حركة النقدية اليوم | grid, one row per movement | time, document, in, out, balance; the day's cash trail |
| Expenses and receipts | `mnu_Financial_WaredMonsarif` مصروفات وواردات | large window: entry form + grid | date, account, description, debit, credit, and the printed report `طباعة التقرير` |
| Journal entries | `Mnudailyquiod` تسجيل القيود اليومية | window with a two-line entry grid | `الي حساب دائن`, `قيمة دائنة`, `الي حساب مدين`, `قيمة مدينة`, description; validated by `ادخل وصف القيد اولا` |
| Accountant screen | `MNUmohasb` شاشة المحاسب | window with a chart-of-accounts tree | account number (1–99 per level), account name, `تعديل` |
| Trial balance | `MnuFinanceMizan` ميزان المراجعه / `MnuFinanceMizanManual` ميزان المراجعة - ادخال يدوي | grid + totals | `صافي الدائن`, `صافي المدين`, detailed variant `ميزان المراجعة تفصيلي` |
| Day close | `mnu_Financial_close` اغلاق و تقفيل → `mnu_End_OF_Day` الي شاشة تقفيل اليوم | window that locks the day | sales total, returns, expenses, cash on hand, drawer count; `اغلاق و تقفيل` and `اغلاق بدون نسخ احتياطي-غير مرغوب` |
| Drawer handover | `mnu_Taslim_Taqarir` تقاريرتسليم الدرج بين الموظفين, `mnu_tawsil` تسليم الشيفت | grid report | per-shift open/close, cash counted vs expected |
| Capital | `mnu_Financial_gard` احصائيات راس المال ونظرة عامة علي الصيدلية, `mnuYearlyRibh` صافي الارياح السنوية, `MnuReportsRasmalNow` تقارير حساب راس المال | dashboard + reports | capital, stock value, receivables, payables |
| Claims | `mnu_Financial_Motalabat` مطالبات | grid | amounts owed to/from companies |
| Cash drawer hardware | `MNUCASHDRAWER*` (6 items) | settings | drawer on printer port or direct port, open on save |

The cash account tree is fixed in the program, not user-defined (verified from the account strings): `اصول.متداولة.نقدية` (with `.كاش`, `.شبكة`, `.عملاء`, `.مخزون`), `اصول.ثابتة`, `خصوم.متداولة` (with `.موردين`, `.قيمة مضافة`), `خصوم.ثابتة`, `حقوق ملكية` (with `.راس المال`, `.ارباح وخسائر`, `.جاري الشريك`), `مصروفات.تشغيلية` (with `.تكلفة مبيعات`, `.متنوع`), `مصروفات.ادارية`, `مصروفات.تاسيسية`, `ايرادات.ايرادات اخري`.

---

## 9. Reports: what exists, and what a report looks like

**Display type.** Every list report in this program is a grid window (`MSFlexGrid`) with the same footer convention, and every printed report is the same grid sent to a printer or to Excel. There is no separate report engine and no `.rpt` file: the reports are windows that fill a grid and then call print/Excel. This is **verified** structurally (one grid class, one Excel-export helper per screen) and **inferred** per report.

**Totals row and position.** Reports carry their totals at the **bottom of the grid**, as a bold last row: `المجموع` / `Total`, and where money is split, `الخصم` / `Total Disc`, `ضريبة ق مضافة` / `Total VAT`, `الصافي بالضريبة` / `Net with VAT`. On printed documents the same four rows sit in a bordered block at the bottom right. Verified from the invoice template strings; the on-screen reports follow the same captions (**inferred**).

**Report inventory from the main menu (verified captions).**

| Menu | Reports |
|---|---|
| تقارير (Reports) | `MnuCharts` الرسومات البيانية · `mnuReportsDailyRecords` سجل رقمي لاخر 1000يوم · `mnuTimeLinestockamdcustome` التسلسل الزمني للارصدة والعملاء · `Mnureportsgeneral` تقارير متعددة · `MnuReportsReadMonthlyData` قراءة البيانات الشهرية · `mnu_takarir_output` تقارير المبيعات · `mnu_takarir_input` تقارير المشتريات · `mnu_takarir_Amils` تقاريرالعملاء · `mnu_takarir_MRD_Mony` تقارير مستحقات الشركات · `mnu_takarir_ehsaia` تقارير اجمالي المبيعات والارباح · `MnuReportsRasmalNow` تقارير حساب راس المال · `mnuDrugFlow` تقارير حجم مبيعات الادوية · `mnudayTimeSell` تقارير مبيعات اثناء اليوم · `mnuHistory` تقارير تاريخ الصيدلية · `mnulog` سجل الانشطة |
| مبيعات | `mnu_Otuput_takarir` تقارير مبيعات · `mnu_tawsil_taqarir` تقارير التوصيل · `mnuTotalmabEhsa` احصائيات مجملة · `mnuQueryShiftat` استعلام مبيعات الشفتات · `mnu_Best100` افضل 200 دواء |
| مشتريات | `mnu_input_Takarir` تقارير مشتريات · `mnuInputEhsaMogmal` احصائيات مجملة · `mnuinn` المسحوبات من الشركات |
| عملاء | `mnu_Amils_Takarir` تقارير العملاء · `mnufast` مشاهدة اجمالية · `MnuCustomerHistory` تتبع تاريخ عميل |
| موردين | `mnu_Mostahakat_Sharikat` تقارير مستحقات الشركات · `Mnu_MrdKshfHisab` كشف حساب مورد |
| ماليات | `mnuReportsVat` تقرير الضريبة المضافة فات · `MnuFinanceMizan` ميزان المراجعه · `mnu_Financial_gard` · `mnuYearlyRibh` |
| الادوية | `mnuExpiredDrugs` الكشف عن الاكسبير · `mnuRakid2` الكشف عن الرواكد · `mnuPriceSearch` شاشة البحث التقريبي · `mnuDrugHistory` مراقبة سلامة المخزون |
| السلسلة | `MNusilsilaReports` تقارير السلسة-الطريقة الحديثة |

**Report columns for the tax invoice (verified captions, in print order):** `الصنف` · `الباتش` · `الكمية` · `سعر الوحدة ق.ض` · `قيمة الخصم` · `قيمة الضريبة` · `الاجمالي`, then `قبل الضريبة` · `ضريبة ق مضافة` · `صافي القيمة` · `جملة الحساب`; totals `المجموع Total` · `الخصم Total Disc` · `ضريبة ق مضافة Total VAT` · `الصافي بالضريبة Net with VAT`. Header block: `رقم الفاتورة`, `تاريخ الفاتورة`, `وقت الفاتورة`, `اسم العميل`, `رقم التليفون`, `رقم السجل التجاري`, `رقم التسجيل الضريبي`, `طريقة الدفع`, `تاريخ الاستحقاق`, `المندوب`. Signature block: `الحسابات`, `المراجع`, `المستلم`. Variants in the same string block: `فاتورة ضريبية` (cash), `فاتورة ضريبية اجلة` (credit), `فاتورة ضريبية - مرتجع` (return), `عرض سعر` (quotation, with `تاريخ عرض السعر` and `تاريخ انتهاءعرض السعر`).

---

## 10. Field → storage mapping

### 10.1 Field names that are actually in the binary (verified)

VB6 compiles its error-handler expressions into plain strings, and a few of them leak the real field names of the invoice-line and customer arrays. These are read verbatim out of `Phye.exe`:

| Expression | What it proves |
|---|---|
| `VVV(I).MaNo` | the invoice line array is `VVV`; field 1 is the **item number** |
| `VVV(I).Pak` | pack / package factor |
| `VVV(I).Unit` / `VVV(I).SUnit` | unit and secondary (sub) unit |
| `VVV(I).Price` | line price |
| `VVV(I).Disc` | line discount |
| `VVV(I).Sum` | line sum |
| `VVV(I).Others` | a free "other" amount on the line |
| `Drug(VVV(I).MaNo).TName` | the item name is reached by indexing the item table with the line's `MaNo`, so **the item key is the `tar.phy` slot number** — there is no separate id column |
| `Drug(G).Store` | the item record carries a store field |
| `TypeAmil(i).Name`, `TypeAmil(L).Rasid` | customer/delegate type array: name plus running balance (`Rasid`) |

So a sales or purchase line record holds, in this order, the item slot number, pack factor, unit, sub-unit, price, discount, sum and an "others" amount, plus the batch and expiry the screen shows. That is the concrete answer to "which column is this field": the field order is verified, the byte offsets inside the 997/1,000-byte record are not.

### 10.2 Screen field → file and slot

Because there are no column names, the mapping below is screen field → **file + record slot**. Only section 2.3 (the item record) is proven to the byte; the rest is inferred from record length and from the field order in 10.1.

| Screen field | File | Slot | Type | Status |
|---|---|---|---|---|
| Item name (الصنف) | `tar.phy` | offset 0, 40 bytes | cp1256 fixed string | verified |
| Arabic name | `tar.phy` | offset 40, 30 bytes | cp1256 fixed string | verified |
| Company (الشركة) | `tar.phy` | offset 70, 20 bytes | cp1256 fixed string | verified |
| Active ingredient (المادة الفعالة) | `tar.phy` | offset 90, 40 bytes | cp1256 fixed string | verified |
| Barcode (الباركود) | `tar.phy` | offset 130 | `Double` (EAN as number) | verified |
| Classification | `tar.phy` | offset 796, 60 bytes | cp1256 fixed string | verified |
| Selling price (سعر البيع) | `tar.phy` | inside 186–795 | `Double` | inferred |
| Purchase price (سعر الشراء) | `tar.phy` | inside 186–795 | `Double` | inferred |
| Stock on hand (الرصيد) | `tar.phy` | inside 186–795 | `Double` | inferred |
| Min / max limit (الحد الادني / الاقصي) | `tar.phy` | inside 186–795 | `Double` | inferred |
| VAT flag / rate | `tar.phy` | inside 186–795 | `Single` | inferred |
| Invoice header (رقم، تاريخ، وقت، عميل، مندوب، مدفوع نقدي/شبكة/اجل، تاريخ الاستحقاق، خصم) | `salesfull.phy` (sales) / `pruchworld.phy` (purchases) | first ~200 bytes of the record, in declaration order | mix of `Long`, OLE-date `Double`, `Double` | inferred — the files ship empty, so no value could be checked |
| Invoice line (صنف، باتش، صلاحية، كمية، سعر، خصم، ضريبة، اجمالي، صافي، وحدة) | same file, further into the record | after the header block | `Double` + text | inferred |
| Customer (اسم، تليفون، عنوان، حد ائتماني، مديونية، نقاط) | `customers.w.phy` | record, in declaration order | text + `Double` | inferred |
| User (اسم المستخدم، كلمة المرور، الصلاحيات، آخر دخول) | `ShogUser.phy` | record, 98 bytes | text + flags | inferred |
| Patient (اسم المريض، الجرعة، الدواء) | `MRDINFO.phy` | record | text + `Double` | gap (record length not determined) |
| Program settings (نسخة، تاريخ البيانات، نوع البرنامج) | `PI3.phy`, `titanver.phy`, `db-date.txt` | whole file | text / 1 byte | verified |

---

## 11. What is verified, what is inferred, what is missing

**Verified**

- Platform, compiler, build date, VB6 object table (286 objects), module list, grid and custom controls, cp1256 encoding, no server database.
- The **entire main menu**: 19 top-level menus, 222 items, in declaration order, with Arabic captions and control names.
- The **sales invoice screen menu** (124 items) and the **purchase invoice screen menu** (113 items), with captions.
- The **.phy format**: headerless fixed-length records; the 856-byte item record with four text fields, a barcode `Double`, a numeric block and a 60-byte classification; verified record lengths for all 15 data files that divide cleanly; the fact that sales, purchases and customers ship empty.
- Every printed-document caption and totals row in section 9, the account-tree names in section 8, and the guard messages in 4.6.
- The **invoice-line field names and their order** (`VVV(I).MaNo`, `.Pak`, `.Unit`, `.SUnit`, `.Price`, `.Disc`, `.Sum`, `.Others`), the fact that an item is addressed by its `tar.phy` slot number (`Drug(VVV(I).MaNo).TName`), and the customer balance field (`TypeAmil(L).Rasid`) — all read as literal strings out of the exe.

**Inferred**

- Menu nesting for the six items that are themselves popups; everything else is order-verified.
- Screen layout (header / grid / totals / key-hint bar), because the data-entry control captions are not fully recoverable.
- Every mapping in section 10 except the item record.
- Record length 1,000 for `salesfull.phy`, `pruchworld.phy`, `customers.w.phy` (997 also divides sales), and 98 for `ShogUser.phy`.

**Gaps**

- Exact on-screen field captions and their tab order for the entry screens; the exe stores them in a property block I could not decode.
- The layout of the sales/purchase/customer records, because those files are empty in this copy. Filling one invoice in a licensed copy would settle it in minutes.
- `MRDINFO.phy` record length.
- Whether the program is a single EXE or uses `emerg.w.exe` as a second entry point (both are VB6; `emerg.w.exe` has no visible menu of its own).
- The Arabic language pack is compiled in, so there is no separate translation file to read.
