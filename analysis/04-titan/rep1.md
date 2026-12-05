# TITAN (Phye.exe) - Reports on sales, purchases, stock and expiry (rep1)

Program folder: `TITAN.W1/`. Main exe: `Phye.exe` (8.09 MB). Chunk owner: rep1.
Method: static analysis only, on scratch copies in `/tmp`. No original file was changed. The program was never run.

Legend: **[V]** = read directly from the binary (form resources, string pool). **[I]** = inferred. Anything not marked is [V].

---------------------------------------------------------------------

## 0. What Phye.exe is and how I read it

| Fact | Status |
|---|---|
| PE32 GUI, Visual Basic 6 native-compiled (imports `MSVBVM60.DLL`; `msflxgrd.ocx` is shipped in `Files/DB`), project path string `...\Titan-work\World-in-flash\Development\V010\Tt.W01511\Phye.vbp` | [V] |
| 341 VB objects (forms, modules, classes). 165 forms named `FormXxx`. Custom controls: `Project1.Labutton`, `PhyeButton`, `PhyeButtonBlue`, `CustomButton`, `XuButton`, `Command` | [V] |
| Every data grid is an `MSFlexGridLib.MSFlexGrid` (names `FLX1`, `FLEX1`, `Xxx`, `Flx1/Flx2`) | [V] |
| UI language is Arabic, RTL. Captions are stored in the form resource as Windows-1256 bytes | [V] |
| Code strings (grid headers, messages) are in the VB6 constant pool (UTF-16). I recovered them per form through each form's `ObjectInfo.lpConstants` table | [V] |
| No SQL engine for the main data: there is no `SELECT` text for sales/stock. Data is read from `Files\DBI\*.phy` fixed-record files (section 1). The only SQL strings are in `FormChainBuy` | [V] |
| `ChainBuyStore` / `ChainBuyUsers` tables are on a remote web host (`phycodsystems-001-site12.htempurl.com`; the URL is in the exe, the link between the two is inferred) | [I] |

How I extracted per form: parse the VB header (`VB5!` at file offset 0x31290), walk ObjectTable -> ObjectInfo -> constants array, plus the Form binary resource that lists control names and captions. Header strings of the form `"a   b   c"` (3 spaces between names) are grid column headers. Strings like `684-2508-1428` are grid column widths in twips (the `10-20-10-...` ones are percent widths for printed output).

Limits (important):
* Grid cell **formulas** live in native x86 code. I did not decompile it. Where I describe a total or a formula it is from labels/captions, marked [I] when it is a guess.
* Form size, modal/popup flag, BorderStyle are binary properties of the form resource that I did not decode. "Display" below is: **grid** (form with an MSFlexGrid), **print** only where a print button/menu or printer message exists in that form, **popup** only when the form is tiny or a dialog by its caption. Treat as [I] unless noted.

---------------------------------------------------------------------

## 1. Data files behind these reports (`TITAN.W1/Files/DBI/`)

No `.mdb`, no SQL database. Files with the extension `.phy` are **VB6 `Get/Put` random-access files with fixed-length records** (records are VB `Type` structures: fixed `String * n` padded with spaces, `Single`/`Double`, `Integer`) [I]. Evidence: round file sizes, long zero runs, `00 00 00 00 00 00 f0 3f` (= Double 1.0) patterns.

| File | Size | Finding |
|---|---|---|
| `tar.phy` | 27,392,000 | **Drug master (item card).** Record size **428 bytes**, 64,000 slots, 63,999 non-empty [I: tested every divisor; only 428 gives 244 distinct non-zero byte columns]. |
| `salesfull.phy` | 49,850,000 | Sales invoice lines ("oot" = مبيعات). In this repo copy it is an **empty template** (only 5 non-zero bytes at offsets 28..52). Record size not verifiable. Size is a multiple of 997, 4985, 5000 [I]. |
| `pruchworld.phy` | 26,170,000 | Purchase invoice lines ("inn" = مشتريات). **Empty template** (5 non-zero bytes, offsets 248..384). Size is a multiple of 2617 / 5234 [I]. |
| `customers.w.phy` | 4,710,000 | Customers. All zero. |
| `MRDINFO.phy` | 1,279,928 | Suppliers (`FormMoared` loads `\Files\DBI\MRDINFO.phy`). Sparse (333 non-zero bytes). |
| `titanver.phy` | 4 | text `351` (data version). |
| `PI3.phy`, `Flex/FormAmilShow.flx` | 2,767 / 1,865 | **Text** exports, `^` separated, one row per line, Windows-1256. `FormAmilShow.flx` row: `customer name (30 padded) ^ balance ^ DD-MM-YYYY ^ 0 ^ date serial` (45348 = 26-02-2024). Shows that grid dumps are saved as caret-delimited text. |
| Other files named in code for these screens | | `usersmony.phy` (staff cash), `login-h.phy` (login history), `lastoot.txt` (one-way sales entry log), `rc.txt` (stock-correction log), `usbflash.txt`, `processing.txt`, `\Files\Accounting\monthly\*.xml` and `\Files\accounting\moves\*` (trial balance), `iznsarf.phy` (payment orders), `Mcr.phy`, `Dailymax.phy`, `Foloos.phy`, `Tarhil.phy`, `Marid.phy`, `DealsInfo.phy`, `RCore.phy`, `workperiod.phy`, `LastEdited.phy`, `masrofat.phy`, `actionlog.phy`, `trackdt.phy`, `delhis.phy` [V names only, layouts not read] |

### 1.1 `tar.phy` record layout (428 bytes), partly decoded

Decoded from 5 sample records. Text is Windows-1256, space padded.

| Offset | Len | Type | Meaning | Status |
|---|---|---|---|---|
| 0 | 40 | String*40 | English trade name (e.g. `DERMOTRACIN AEROSOL POWDER 150 ML`) | V |
| 40 | 30 | String*30 | Arabic trade name | V |
| 70 | 20 | String*20 | Manufacturer / company (e.g. `MUP`, `HI-PHARM`) | V |
| 90 | 40 | String*40 | Active ingredient(s) (e.g. `BACITRACIN+NEOMYCIN`) | V |
| 130 | 8 | Double | unique id / stamp (large number) | I |
| 134 | 4 | Single | about 75.3 in most rows, looks like a default constant, not a price | I |
| 166 | 4 | Single | price-like value (10.35 in a sample) | I |
| 196 | 2 | Integer | value 1 in all samples (flag) | I |
| 210, 226 | 4 + 4 | Single x2 | same value twice (sell price and official price?) | I |
| 234 | 8 | Double | 1.0 constant | V pattern |
| 246, 264 | 2 + 2 | Integer | small counts | I |
| 368-425 | 58 | text | another text block (e.g. `TOPICAL-ANTIBIOTIC`) | V text |

Stock balance, minimum, maximum, monthly rate and expiry dates were not found at named offsets, so I could not tie the grid columns **الرصيد / الحد الادني / الاقصي** to a byte offset. Expiry data is probably in a separate per-batch file whose name I did not find [I].

So **column to DB mapping in this document is by label and logical meaning only**. Byte-level DB column + type per grid column needs a native-code decompile. Types given are [I] from the label (count = Integer/Single, money = Single/Currency, date = text `YYYY-MM-DD` or `YYMMDD`).

---------------------------------------------------------------------

## 2. Report hub: `FormReportsGeneral` - "تقارير عامة" (General reports)

Type: **large window**, one MSFlexGrid `Xxx`, timer `Timer1`, menu bar. All reports in this hub show in that one grid, chosen from the menu. Screen text: "نحاول في هذه الشاشة ان نجمع كل التقارير في مكان واحد" / "جاري استكمال التقارير في الاصدارات القادمة".

Header controls: `LLLTitle` (report title), `Label2 من صباح يوم` + `LLLDate` (from date), `Label1 حتي مساء يوم` + `LLLDate` (to date), `LLLNoDate حتي تاريخ اليوم`. Dates are `YYYY-MM-DD`; date-times `YYYY-MM-DD HH:NN`.

Menu items common to every report: ترتيب (sort) > رقمي / ابجدي للعمود الحالي; اكسيل > حفظ الجدول في ملف اكسيل سريع; فلترة > الابقاء علي (keep rows containing text) / ازالة (remove); طباعة > طباعة الجدول الحالي (**print** current grid); ادوات > عرض عدد الصفوف في الجدول; توضيح > شرح هذه الشاشة.

Totals: Titan puts totals in a label row above the grid or as the last grid row. The binary does not say which, so position is [I] unless stated.

### 2.1 Menu: الاصناف (Items)

| Menu item | Meaning | Grid columns (RTL header names, in order) | Display | Notes |
|---|---|---|---|---|
| تقارير الصلاحيه للموردين | Expiry report per supplier | المورد، الدواء، الكميه، الصلاحيه | grid | title "تقرير الصلاحيات". Totals: none found |
| ترتيب حسب الاكثر مبيعا | Sort by best selling | re-sorts the current grid | grid | |
| اصناف غير مربوطة في فواتير المشتريات او المبيعات | Items not linked to any invoice | رقم الدواء، الصنف | grid | title "اصناف غير مربوطة" |
| حركة دواء في فواتير المبيعات | Item movement in invoices | فاتورة، رقم الدواء، سعر الصنف، العميل، التاريخ، النوع (widths 15-20-15-20-15-15 %) | grid | النوع uses: مبيعات / مرتجع مبيعات / مرتجع اكسبير / مرتجع مشتريات / مشتريات / تصحيح / تسوية مديوينة |
| تتبع الادوية التي حدث عليها تصحيح الرصيد | Items whose stock was corrected | مسلسل، الصنف، الرصيد، من قاعدة البيانات، من تعديل الرصيد، تاريخ اخر تعديل | grid | title "اصناف تم تصحيح ارصدتها تلقائيا"; log file `rc.txt` |
| ارصدة الاصناف في بداية الاشهر | Item stock at month starts | الصنف، سعر، الرصيد، عدد شهري، قيمة شهرية، اخر شراء (widths 30-12-12-12-14-20 %) | grid | title "ارصدة الاصناف ومعدلات الصنف" |
| ارصدة الاصنف عند تاريخ | Stock of all items at a chosen date | رقم الدواء، اسم الصنف، الرصيد، السعر شامل الضريبة، الاجمالي | grid | date asked by dialog, snapshot prefix `titan-date`. **Total** = الاجمالي (price incl. VAT x stock) [I] |
| مقارنة سجل تعديل الرصيد مع قاعدة البيانات | Compare balance-edit log with database | as balance-correction report | grid | |
| اصناف ذات فايكود مختلف عن رقم الصنف | Items whose phycode differs from item number | رقم الدواء، الفايكود | grid | title "اصناف لها فايكود مختلف عن كارت الصنف" |
| اصناف سعرها مختلف عن كارت الصنف | Items priced differently from the item card | رقم الصنف، رقم الفاتوره، اسم الصنف، سعر فاتورة مشتريات، سعر كارت الصنف (widths 10-15-45-15-15 %) | grid | title "اصناف سعرها في كارت الصنف اقل من فاتورة المشتريات" |

### 2.2 Menu: المبيعات (Sales)

| Menu item | Meaning | Grid columns | Display | Notes |
|---|---|---|---|---|
| فواتير المبيعات عن فترة | Sales invoices for a period | مسلسل، تاريخ، عميل، الصافي، الضريبه، مستحق بدون ضريبه، صفريه، كاش، شبكه، اجل، الربط (11 cols; widths 888-1440-2256-1476-1200-1944-1428-1368-1356-1380-1296 twips) | grid | Columns show how each invoice was paid (cash / network / credit). Total row: sums of الصافي..اجل, last row [I]. الربط = e-invoice link status [I] |
| فواتير المبيعات عن فترة - تفاصيل الضريبه | Same with VAT detail | same plus VAT columns | grid | |
| فواتير المبيعات - العملاء فقط | Invoices of named customers (not walk-ins) | same 11 columns | grid | title "فواتير المبيعات للعملاء فقط" |
| المرتجعات فقط | Sales returns only | مسلسل، تاريخ، سعر رسمي، سعر بيع، مدفوع، اجل، عميل (widths 10-20-10-10-10-10-30 %) | grid | سعر رسمي = official list price. Title "فواتير مرتجع المبيعات" |
| تسديدات العملاء | Invoices that contain customer payments | مسلسل، تاريخ، سعر رسمي، سعر بيع، مدفوع كاش، مدفوع فيزا، اجل، عميل | grid | title "فواتير المبيعات تحتوي علي تسديدات" |
| تتبع الفواتير التي تم التعديل عليها بعد وقت الانشاء | Invoices edited after creation (audit) | مسلسل، تاريخ الانشاء، تاريخ التعديل، عميل | grid | asks `YYYY-MM-DD HH:NN` range; title "فواتير مبيعات تم التعديل عليها بعد يوم من انشائها" |
| مقارنة المبيعات في الايام التي تم التعديل فيها بعد الاغلاق | Sales of last 3 years, before vs after edit | التاريخ، المبيعات بعد التعديل، المبيعات قبل التعديل، الفارق | grid | purpose printed: detect tampering with old invoices |
| عرض الفواتير باسعار صحيحة | Invoices with true prices | فاتورة، رقم، اسم الصنف، الكمية، سعر، خصم، اجمالي، عميل، مستخدم، تاريخ | grid | |
| سجل الادخال الموازي | One-way entry log | رقم الفاتورة، الصف، الصنف، التاريخ | grid | asks number of last operations; file `lastoot.txt` |
| تتبع التاريخ ... المختلف عن التسلسل | Invoices whose date breaks the sequence | رقم الفاتورة، تاريخ الفاتورة، التاريخ المثالي وفقا للتسلسل | grid | |
| المزيد > بحث عن فواتير مسعرة بطريقة خاطئة | Wrongly priced invoices | مسلسل، تاريخ، اعادة التسعير، السعر السابق، مدفوع، كاتب، عميل | grid | |

### 2.3 Menu: المشتريات (Purchases)

| Menu item | Meaning | Grid columns | Display | Notes |
|---|---|---|---|---|
| فواتير المشتريات عن فترة | Purchase invoices for a period | مسلسل، تاريخ، سعر بيع، سعر شراء، مدفوع، اجل، اسم المورد (widths 10-15-10-10-10-10-35 %) | grid | also by invoice-number range ("بدءا من فاتورة رقم" / "حتي فاتورة رقم") |
| مشتروات مورد محدد | Purchases of one supplier | same | grid | title "فواتير مشتريات المورد عن فترة"; item columns الصنف، الكمية، التاريخ in the detail view |
| مبيعات اصناف مورد محدد (1 and 2) | Sales of one supplier's items in a period | مسلسل، الصنف، السعر، الخصم، اجمالي المباع، تكلفة المباع، الرصيد الحالي، البيع قبل الخصم، البيع بعد الخصم، الخصم في البيع، تكلفة الرصيد (11 cols; widths 48-4320-888-696-720-804-768-924-900-876-1008) | grid | version 2 title "مبيعات اصناف مورد محدد عن مشتريات و مبيعات فترة محددة". Totals under the value columns [I] |
| مبيعات اصناف مورد محدد لعميل محدد (1 and 2) | Same for one customer | مسلسل، الصنف، السعر، الفرق، الكمية المباعه للعميل، الكمية المشتراه من المورد (9 cols) | grid | |
| المرتجعات فقط | Purchase returns only | as purchases list | grid | |
| فواتير مشتريات تم ادخال قيمتها يدويا | Purchase invoices with a typed total | مسلسل، تاريخ، القيمة المحسوبة، القيمة اليدوية، الفارق، اسم المورد (widths 12-15-12-12-12-37 %) | grid | |
| تقرير فواتير المشتريات بارقام الفواتير | Purchases by invoice-number range | as purchases | grid | |

### 2.4 Other menus in the same hub (outside my chunk, listed for completeness)

العملاء: كل العملاء ومديونياتهم (مسلسل، اسم العميل، المديونية، التعاملات، زيارات، الموبايل، أعمار الديون 0-30 / 30-60 / >60), نقاط العملاء (مسلسل، اسم العميل، المديونية، نقطة لكل عملة، الحالي، مرحلة). الموظفين: فواتير مبيعات موظف (رقم الفاتورة، التاريخ، الصنف، الكمية، القيمة), سجل تسجيل الدخول (الموظف، التاريخ، توقيت الدخول), لستة التحفيذ x3 (رقم الموظف، اسم الموظف، مبيعات اجمالي، مبيعات مستحقة، القيمة المستحقة; thresholds 25/35/45/55/65/75 % discount). الموردين: مدفوعات الموردين (مسلسل، تاريخ، مدفوع، اسم المورد). النقدية: كشف حساب البنوك (رقم العملية، تاريخ، وارد، صادر، الوصف), كشف الصندوق, كشف كاش وشبكة شهري (الشهر، كاش وارد، كاش صادر، ج كاش، شبكة وارد، شبكة صادر، ج شبكة، اجمالي). سجلات: اوقات وجود الفلاشة. وصفتي: تقرير شهري (مسلسل، تاريخ، سعر رسمي، سعر بيع، مدفوع، اجل، الربح، عميل), كل المبيعات بدون وصفتي.

---------------------------------------------------------------------

## 3. Stand-alone sales report screens

All are **large windows** with an MSFlexGrid unless noted.

### 3.1 `FormootThisDay` - "مبيعات هذا اليوم" (Today's sales)
Grid. Top: `LLLdateSelect اختر تاريخ` (date), `LLLDate`, view switches `LLLTHisDayAllFats كل فواتير اليوم`, `LLLCustomersAllTHisDay فواتير العملاء هذا اليوم`, `LLLCustomerThisAllHistory تاريخ العميل الحالي`; status tags `LLLMortaga مرتجعات`, `LLLHaveDesk تشتمل خصما`, `LLLUnSaved غير محفوظة`; button `LLLsaveToexcell حفظ في اكسيل`, `LLLClose`. Column headers are not in the string pool; likely invoice no., customer, total, paid, credit, user, time [I]. Totals label above the grid [I].

### 3.2 `FormDrugsLastDays` - "تجميع الادوية المباعة في فترة معينة"
Grid. Four period buttons: بين فاتورتين (two invoice numbers), بين تاريخين (two dates), هذا اليوم, اخر الايام; `Label4 ادوية مرتجعة` (returns). Hint: "يمكنك تعديل رصيد اي دواء او اضافته لصفحات النواقص مباشرة في هذا الجدول". Menu اكسيل: modern full / traditional csv. Columns [I]: drug, qty sold, value, balance.

### 3.3 `FormDrugFlow` - "حجم مبيعات الادوية" (Drug sales volume)
Grid `FLX1` plus about 35 buttons (`PhyeButtonBlue1..14`, `BTNArrange` sort buttons, `PPPOptions` panel). Columns (widths 4404-984-1056-1092-1284-1200-1296-1296-0 twips): **Drug Name، سعره، خصمه، الكمية، اجمالي الشراء، اجمالي البيع، اجمالي الربح، الرصيد الحالي، الرصيد الحالي عشري** (last one hidden, width 0). Also monthly average by count and by value ("المعدل الشهري بالعدد / بالقيمة"). Filters: drug class (تصنيف), date range `DD-MM-YYYY`, user number, mark number. Messages: "لابد ان يكون تاريخ نهاية فترة البحث احدث من تاريخ بداية البحث", "هذا الدواء لم يتم بيعه في هذه الفترة". **Print**: title "تقرير مبيعات الادوية", columns Drug name / السعر / الخصم / الشراء / البيع, footer "Biggest N Drugs = ... % from all sells out" (share of top N in total sales); message "لا يوجد طابعة" if no printer. Menu ملف > استرجاع الجدول / حفظ الجدول. **Totals**: top buttons `PhyeButtonBlueCount`, `PhyeButtonBlueSUM`, `PhyeButtonBlueBUY`, `PhyeButtonBlueMaksab` (count, sales, purchase, profit) [V names, I meaning].

### 3.4 `FormBest100` - Top 100
Only an MSFlexGrid, no captions in the resource. Columns [I]: rank, drug, qty/value. Caption not stored.

### 3.5 `FormDrugMonthly` - "عرض الحركة الشهرية للدواء" (Monthly movement of one item)
Grid and labels: `LLLDrug` (pick a drug), `Label2 رصيد حالي` -> `LLLstock`, `Label4 متوسط شهري` -> `LLLmonthly` (average of last 6 months or since first sale, whichever is shorter), `Label5 تاريخ اول مبيعات` -> `LLLDateFirstSold`, `Label6 اخر خصم شراء` -> `LLLlastDisk`, `Label1 "بيان بحركة الدواء في الشهرية المبيعات"`. Grid rows: one per month [I]. Also holds panel `FFFRCAccept` "قبول طلبات تعديل الارصدة" (accept stock edit requests: grid `FileTask`, buttons `BtnRefuse`, `BtnUserName`).

### 3.6 `FormDrugMoveMonthly` - "الحركة الشهرية للاصناف"
Grid, button `BtnDrugName`, timer. Same data as 3.5 for all items [I].

### 3.7 `FormSellTime` - "احصائيات بيع وفقا للوقت من اليوم" (Sales by time of day)
Two grids (`Flx1`, `Flx2`) and a summary block. Inputs: `LLLdate1` من صباح يوم / `LLLdate2` الي مساء يوم (menu "اختيار بداية فترة / اختر نهاية الفترة"), `LLLTime1` من توقيت / `LLLTime2` الي توقيت (HH:MM:SS; error "Time Format must be like 05:22:00 or 18:05:15"). Summary labels (the totals): الاجمالي المالي بالسعر الرسمي، بسعر الصرف، بسعر الشراء، اجمالي الربح، اجمالي ما تم خصمه، اجمالي ما تم دفعه كاش، اجمالي ما تم دفعه شبكة، مجمل رقمي عن الفترات المحددة من الايام المختارة.

### 3.8 `FormDaysShortNote` - "سجل احصائيات الايام" (Daily statistics log)
One grid; view buttons `BtnSales`, `BtnAll`, `BtnAllMonthly`, `BtnDaysoot`, `Labutton1/2`. Sort menu: حسب عدد الفواتير / حسب اجمالي البيع / حسب الاجل. Excel menu: new version / traditional csv. Columns [I]: date, invoice count, total sales, credit.

### 3.9 `FormDailyQuiod` - "شاشة القيود اليومية" (Daily journal)
Grid `Xxx` (columns رقم، التاريخ، فترة1، فترة2، فترة3). Buttons: `BtnEhsaToDay` (today's statistics), `BtnMonyThisDay`, `Btnfatarta`, `BtnMasrofat`, `BtnReportShanel`, `BtnRasMal`, `BtnSave`, `BtnCancel`. Today's stats list: نقدية دخلت الدرج اليوم، اجمالي المدفوع فيزا، اجمالي الاجل، اجمالي خصومات العملاء، مبيعات اليوم بسعر الشراء، مبيعات اليوم بسعر البيع، اجمالي نسبة الخصم للصيدلي. Labels: اجمالي دخل الدرج، المتبقي في الدرج، اجمالي البنوك والفيزا حتي تاريخه، اجمالي النقدية حتي تاريخه. Edit log columns: تاريخ التعديل، القائم بالتعديل، القيم المتغيرة.

### 3.10 `FormMonyDetails` - "حركة النقدية" (Cash movement of a day)
Fixed layout, no grid. Two value columns: كاش and شبكات. Rows: نقدية مرحلة من الامس; نقدية دخلت من شاشة المبيعات (`LLLsales`, `LLLsalesViza`, `LLLsalesAll`); نقدية خرجت من شاشة المشتريات (`LLLMoshtariat*`); نقدية خرجت كمصروفات (`LLLMasrofat*`); حركة مالية (`LLLharaka*`); صافي هذا اليوم الحالي (`LLLTotalAll`); الاجماليات حتي الان. Navigation: `LLLBack عرض اليوم الاسبق`, `LLLFor عرض اليوم التالي`, `LLLDate`. Totals are the bottom rows.

### 3.11 `FormUsersMony` - "حسابات الموظفين" (Staff money)
Grid `Xxx`, columns: ID، التاريخ، الشهر، الموظف، المبلغ، البيان. Operations "*اضافة*" / "*خصم*". Menu تقارير: العمليات بين تاريخين / حسابات الموظفين بالشهر / مستحقات الموظفين حتي تاريخه (columns الموظف، المبلغ، مستحقاته حتي الان). File `usersmony.phy`. Only the last entry can be deleted (confirm by typing 99). Net total in `LLLNetTotal`.

### 3.12 `FormSafiarbah` - "صافي الارباح السنوية" (Net annual profit)
Fixed labels, no grid. من صباح يوم / حتي مساء يوم, عدد الايام, اجمالي مبيعات الاصناف (`LLLSalse`), اجمالي الارباح (`LLLRibh`), اجمالي مصروفات مهلكة تخصم من الارباح (`LLLMasroufat`), الحركة المالية, الارباح الموزعة علي اصحاب المشروع (`LLLRibhBack`), الارباح المحتجزة (`LLLSafiRibh`), **صافي الارباح** (last, total) [formula I].

### 3.13 `FormGardMohasaby` - "جرد محاسبي"
Fixed labels. Inputs: بداية من صباح يوم, حتي مساء يوم, button احسب. Outputs: عدد ايام فترة المحاسبة، راس مال الصيدلية في التاريخ الاول / الثاني، خروج مال، ضخ مال، صافي الارباح في الفترة، معدل الربح الشهري. Formula [I]: net profit = capital2 - capital1 + withdrawals - injections.

### 3.14 `FormRasMal` - "راس مال الصيدلية"
Fixed labels, two buttons. Rows: نقدية بالدرج، نقدية في خزينة الصيدلية، ادوية الصيدلية بسعر الشراء، مجموع قيمة اجل العملاء، مجموع النقدية والادوية و اجل العملاء، مجموع ما علينا (supplier debts), للشركات عندنا, **راس مال الصيدلية** (final) [labels V, formula I].

### 3.15 `FormMizan` / `FormMizanCreate` - "ميزان مراجعه" (Trial balance)
Label matrix, no grid. Rows: النقدية، العملاء، المخزون، الموردين، ايرادات، المصروفات، راس المال، جاري الشريك، ضريبة القيمة المضافة. Column groups: رصيد اول المدة / حركة خلال الفتره / رصيد اخر المده, each split مدين / دائن. Year chooser `BtnSelectYear`. Source: monthly XML `\Files\Accounting\monthly\YYYYMM.xml` with keys sales-cost-no-vat, sales-with-vat, sales-vat, sales-payed-cash, sales-payed-visa, purchases-with-vat, purchases-vat, purchases-payed-cash, purchases-payed-visa, masrofat-cash/visa/vat, shereek-cash/visa, banque-now, cash-now, total-Cost-no-vat, creditor, debtor [V]. These are the only readable aggregate field names for sales and purchases. Menu ملف > اعادة تخليق الملفات.

### 3.16 `FormTaslimReport` - "تقارير تسليم الدرج بين الفترات"
Grid, buttons `BtnAll`, `BtnEmplo`, `BtnSelectWmplo`, `BtnSelectPeriod`; menu المزيد > كل الفترات حديثا (last 30 days) / كل الموظفين حديثا. Related: "تسليم مبيعات الموظفين / الفترات".

### 3.17 `FormPrintSales` - "اعدادات فاتورة المبيعات" (Receipt layout settings)
Not a report. Toggles for the printed sales receipt: فاتورة الكترونية، عمود سعر الصنف، عمود الخصم البيع، اسم المشروع، تليفون، عنوان، رقم التسجيل الضريبي، اسم العميل، رقم الفاتورة، بيانات العميل، نقاط العميل، المديونية حتي الان، الاجمالي قبل الخصم، صافي الفاتورة، المدفوع، المتبقي في الاجل، الضريبة، تاريخ الفاتورة، تاريخ الطباعة. Paper width mm (30-90), receipt messages, models 56 mm and 77 mm. This list is the field list of the printed sales invoice.

### 3.18 `FormOrood1` - "قوائم العروض" (Offers lists)
Two lists, buttons. Fields: الخصم (`LLLDisco`), اسم العرض (`LLLArdName`), نهاية العرض (`LLLdateEnd`). Small dialog [I].

---------------------------------------------------------------------

## 4. Purchase report screens

### 4.1 `FormInnSum` - "تجميع اخر فواتير مشتريات"
Grid and summary. Labels: الفواتير الاخيرة, عدد الفواتير, عدد الاصناف (`LLLItemsCount`), الضريبه (`LLLDariba`), الاجمالي (`LLLSumSelected`), "الفواتير المرتبطة برقم توريد هذه الفاتوره". Button اغلاق. Dialog-size window [I]. Totals are labels above the grid.

### 4.2 `FormOotSum` - "تجميع قيم الفواتير" (Sum selected invoices)
Grid; instruction "قم باختيار الفواتير التي تريد تجميعها". Columns: رقم الفاتورة، الاصناف الاولي من الفاتورة، الاجمالي. Labels: الاجمالي (`LLLSumSelected`), عدد الفواتير (`BtnCount`), اغلاق. Companion panel `FFFParseQR` "استخراج الباركود الدولي من الكيو ار": fields Expiry (`TttExpire`), Batch (`TttBatch`), Serial, GTIN, GS1; button نسخ الباركود الدولي.

### 4.3 `FormLiveBuyInfo` - "الوصف الحي للمخزون"
Small window: grid, `Label2 اسم الصنف` -> `LLLDrugName`, `Label3 الرصيد الحالي` -> `LLLStock`. Batches of the chosen item [I].

### 4.4 `FormDrugsLastDate` - "ادوية راكدة" (Idle drugs)
Grid `FLX1`; filter buttons كل الادوية / ادوية لها رصيد / ادوية ليس لها رصيد; columns **Drug Name، تاريخ اخر تعامل، الرصيد الحالي**. Menu ملف > اكسيل > حفظ الي اكسيل.

### 4.5 `FormRawakid` - "شاشة الرواكد" (Slow movers)
Grid `FLX1`; buttons Start, "قم باضافة" (add to shortages). Columns (widths 0-4524-732-876-1092-708-1056-1428-2724): **Drug name، السعر، الرصيد، ق.الرصيد، المباع، قيمة المباع، اخر شراء، اخر مورد، النسبة**. On-screen notes: red items are more stagnant than blue; colour is based on sales rate and last purchase date; items are judged on last year's sales rate; most stagnant on top. Menu ترتيب > حسب الاسم التجاري / حسب الشركة المنتجة; ادوات > اكسيل. Opening an item needs permission "ينبغي ان تمتلك صلاحيات فتح شاشة حركة دواء هذا الصنف".

### 4.6 `FormChainBuy` - "مجموعة صيدليات التجمع - ادارة المشتريات" (Group purchasing)
The one screen with real SQL (SQL Server style `N'...'`). Grid: **الصنف، السعر، الصلاحية، الخصم، تاريخ الاضافة، حد ادني، المطلوب**. Tables [V from SQL text]:
* `ChainBuyStore(DrugName, price, Expire, SellDisc, IdDateTime, Minimum)` read with `SELECT * FROM ChainBuyStore ORDER BY DrugName DESC`.
* `ChainBuyUsers(PharmacistTel, Expire, IdDateTime, Quant, DrugName, SellDisc, Mohafaza, Markaz, SourceIdDateTime, price)` written by `INSERT INTO ChainBuyUsers (...) VALUES (...)`, read with `WHERE PharmacistTel LIKE N'%...%'`.
Types [I]: DrugName nvarchar, price numeric, IdDateTime text `yymmddhhnnss`, Quant numeric. Message: "الكمية التي طلبتها اقل من الحد الادني للطلب".

### 4.7 `FormMoared` - "شركات ومخازن الادوية" (Suppliers)
Not a report: supplier master. Fields: رقم المورد (`LLLMRDID`), اسم المورد, نوع المورد (شركة / مخزن), المديونية, مرحلة (opening balance), فواتير (count), اجمالي, الحساب البنكي, التسجيل الضريبي او الربط السحابي, احتساب القيمة المضافة (enter 500 = charge VAT, 750 = no VAT), GLN. Stored in `MRDINFO.phy`. Prints "امر صرف داخلي". Reserved names: `*جرد*اول*` (opening stock), `*معدوم*` (destroyed), `*شرا*موردين*`.

---------------------------------------------------------------------

## 5. Stock and expiry report screens

### 5.1 `FormExpiredDrugs` - "ادوية منتهية الصلاحية" (Expired / soon to expire)
**Large window.** Menus: ترتيب > حسب تاريخ الصلاحية / حسب القيمة; اكسيل > تصدير الي ملف منسق / ملف عادي (limit 2,000 drugs per export "to prevent database misuse").
What the user sees:
* Top: "اصناف ستنتهي صلاحيتها" with `عدد الشهور من الان` (months from now), or "فترة محددة" with `حدد المدة` (two month pickers `MM-YYYY`, `LLLMin` ... `الي نهاية` `LLLela`), button `ابدأ البحث`. Also "اصناف انتهت صلاحيتها" (already expired).
* Filter buttons: كل الادوية / ادوية قابلة للارتجاع / ادوية لا ترتجع. `تصنيف` = class filter.
* Sub-title `LLLInfo`: "اصناف ستنتهي او انتهت صلاحيتها في الفترة من بداية شهر ..." or "هذه الاصناف انتهت صلاحيتها وتم عرضها بناءا علي المدة المختارة".
* Grid `FLEX1`: **الدواء (DRUG NAME)، الكمية، تاريخ الانتهاء (MM-YYYY)، السعر (الشراء / البيع)**. Print adds العدد، الاجمالي, plus a returnable/non-returnable split (`الصلاحيات`).
* **Totals** (labels over the grid): قيمة الادوية بسعر الشراء (`LLLBuy`), قيمة الادوية بسعر البيع (`LLLRealSum`).
* Buttons: تصدير (Excel), طباعة (**print**, title "تقرير اكسبير"; "لا يوجد طابعة" / "Printer Error").
* Error: "لابد ان تدخل تاريخين للبحث بينهما".
Field map: item name -> `tar.phy` English name at offset 0 [V]; quantity -> batch quantity [I]; expiry -> batch expiry date (`MM-YYYY`) [I]; price -> buy price and sell price [I].

### 5.2 `FormExpireDetails` - expiry details of one item
Small dialog [I]. Grid `XXX`. Summary labels: الكمية الاجمالية (`LLLTotalQ`), سعر الشراء الكلي (`LLLTotalBuy`), خصم الشراء (`LLLDisc`). Button Exit. Rows: one per expiry batch [I].

### 5.3 `FormAutoExpire` - "الصلاحيات وفقا لمعدلات الصرف" (Expiry risk by usage rate)
Grid `FLX1`, button نفذ. Rule printed on screen: an item is at risk when its current balance is larger than everything sold in the last year. Total: `مجموع قيم الكميات المهددة بسعر الشراء` (`LLLSumBuy`). Menu جدول > حفظ الجلسة / استرجاع اخر جلسة.

### 5.4 `FormExpiresControl` - "التحكم في تواريخ الصلاحية"
Utility panel (labels used as buttons): table name, from, to, function name, years count, apply. Maintenance tool [I], not a report.

### 5.5 `FormExpireCorrect` - "ضبط تواريخ الصلاحية"
Utility: `CmdDrugName استدعاء دواء`, buttons صلاحيات سالبة (negative balances) and اصناف لها اكثر من صلاحية, fields عبوة (pack), جزء (part), تاريخ الصلاحية. Check text: "يجب ان تكون قيمة الرصيد متساوية قبل وبعد".

### 5.6 `FormStockNow` - "ارصدة الادوية - مديونيات العملاء - عند تواريخ مختلفة"
Grid `File1` and three buttons. Lets the user reopen daily snapshots (`titan-date` files) [I].

### 5.7 `FormDrugStckAtMonths` - "ارصدة صنف عن نهايات الاشهر" (Item stock at month ends)
Grid, buttons `BtnDrugName`, `BtnStockNow`; progress panel `FFFIB` (`LLLCounter` / `LLLCounterMax`). Columns [I]: month end, stock.

### 5.8 `FormMinimumControl` - "الحد الادني والاقصي" (Min / max control)
Grid `Xxx`, columns (widths 0-4320-840-645-795-825-750-1230): **الصنف، السعر، الادني، الاقصي، الشهري، الرصيد، اخر تعامل**. Menu عرض filters: min equal to zero / above zero; items that appeared in sales (all / zero / above zero); items absent from sales; items with a large minimum; min not matching monthly rate; max needing adjustment. Inputs: الشركة, الحد الادني / الاقصي (consumption days). Menu متقدم > automatic min/max from last six months (warning: deletes current min/max and rewrites them).

### 5.9 `FormNeedsAll` - "كشف النواقص - الطريقة الالية الكاملة" (Shortage list)
Grid `FLX1`; shortage page tabs (`CmdPage*`: "نواقص يومية اعتيادية", "نواقص ايام ..."); modes: النظام الالي الكامل / النظام نصف الالي / كشكول النواقص اليدوي. Columns (widths 630-3945-825-960-1245-915-675-960-2355 ...): **Drug name، شهري، مطلوب، رصيد، سعر، صفحة، افضل خصم، افضل موزع**. Menu: excel, sort (الاسم التجاري / رقم صفحة النواقص / الموزع / كمية الطلب), classify (النوع، العلامة المميزة، التاريخ), edit (link all rows to a page, delete all manual shortages). Row popup: monthly history, buy history, time added, edit min/max, store discounts. "تكفي لايام" = cover days.

### 5.10 `FormNeedsDetails` - "ادوية ناقصة" (Shortage details)
Grid `FLX1`; columns **Drug Name، سعره، خصمه، الحد الادني، البونص، الرصيد الان**. Menu: excel, جدول > حفظ / استرجاع. Sort buttons `BTNArrange`.

### 5.11 `FormGardByRaf` - "جرد الصيدلية بواسطة رف التخزين" (Inventory by shelf)
Lists items by storage code of 4 digits: 2 digits block + 2 digits shelf (example `0403` = block 4, shelf 3; `1508` = block 15, shelf 8). Needs shelf data in the item card first. Label `دولاب التخزين`. Printed on the reports printer. Columns [I]: item, shelf, balance.

### 5.12 `FormDrugHistory` - "مراقبة سلامة قاعدة بيانات الدواء" (Drug DB integrity check)
Grid, buttons Start and اصلاح (repair), menu تصدير الي ملف اكسيل. Maintenance, not a business report.

---------------------------------------------------------------------

## 6. Gaps

1. **DB column and type for each grid column** cannot be read from the binary without decompiling native code. I give verified labels and inferred meaning. Real record layouts: `tar.phy` partly, and the chain-buy SQL tables (remote, fully).
2. `salesfull.phy` and `pruchworld.phy` in this repo are blank templates, so the invoice record layouts are unknown.
3. Totals row position, popup vs window and print layout are inferred from control names unless stated.
4. Headers not recovered: `FormootThisDay`, `FormDrugsLastDays`, `FormDaysShortNote`, `FormBest100`, `FormDrugMonthly`, `FormDrugStckAtMonths`, `FormGardByRaf` (built from variables or non-pool strings).
5. Nothing was executed. Tools: Python parsing of PE and VB6 structures, `strings`. No decompiler, no emulator.
6. Customer, account and settings screens (`FormAmilTakarir`, `FormAmilShow`, `FormDailyManual*`) are left to other chunks.
