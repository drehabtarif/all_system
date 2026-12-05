# E-Stock — Master Data & Admin Screens

Chunk: items, customers, suppliers, users, permissions, settings, backup.
Program: `E-Stock/e-Stock/e-Stock.exe` ("Stock_pharmacy", VB.NET WinForms, .NET 2.0, SQL Server DB `stock` in `stock_Data.MDF`, Crystal Reports embedded, SmartAssembly-obfuscated).

**Evidence legend**
- **[V]** verified: taken from decrypted embedded form resources (control names + Arabic captions), decrypted code string table (7,357 literals incl. 1,334 SQL statements), `setting.ini`, or XML temp files in the repo.
- **[I]** inferred: reconstruction from column naming, parameter usage, and control naming conventions. The exe is obfuscated, so screen-to-control binding is partial; DB column types could not be read from the MDF reliably and are inferred from usage.

General UI conventions [V]: all forms are RightToLeft Arabic. Every master table carries audit columns `insert_uid`, `insert_date` (+ `up_uid`/`up_date` or `update_uid`/`update_date` on some) [V]. Codes are numeric identity columns copied after insert (`Update Products set product_code=product_id`) [V]. Deletes are mostly soft (`deleted` flag) [V].

---

## 1. Items (الأصناف)

### 1.1 Items list — "قائمة الأصناف" (form `Products`)
Type: **large window with grid** [V — from embedded form resources].

Controls seen on screen [V]:
- Title band: big label "قائمة الأصناف".
- Search group box "بحث عن صنف": search text box, "بحث" (Search) button, "..." button, a combo box, "سعر الصنف" (item price) + "الى" (to) range labels with two text boxes (price-range filter).
- Filter checkboxes: "دواء" (drug), "غير دواء" (non-drug), "موقوف" (suspended), "غير موقوف" (not suspended), "التعامل بها؟" (active/dealt-with?), "اصناف خدمية ومخزنية؟" (service & stock items?).
- Main `DataGridView` of items; context menu item "البدائل" (alternatives).
- Buttons: "إضافة" (Add), "نسخ" (Copy), "تعديل" (Edit), "حــذف" (Delete), "طباعة" (Print), "معاينة الاصناف الموقوفة والمحذوفة" (preview suspended & deleted items), "إغلاق" (Close).
- Tab control with tab "استرجاع بيانات" (data restore) containing "نسخ الى البيانات الاساسية" (copy back to master data) — restores suspended/deleted items.
- Footer: "عدد الاصناف" (item count) label + numeric label (totals row position: **bottom of window, under the grid**) [V].

Grid data comes from `Products` joined to `Companys`, `Product_Units`, `Product_amount` [V SQL]:
`product_id 'كود الصنف'`, `product_name_ar 'اسم الصنف'`, `product_name_en 'اسم الصنف انجليزى'`, `sell_price 'سعر البيع'`, `co_name_ar 'الشركة'`, `unit_name_ar 'وحدة الشراء'`, `ISNULL(Product_Vendor.product_disc1, product_disc1) 'الخصم'`, `tax_price 'الضريبة'`, `buy_price 'التكلفة'`, `product_has_expire 'صلاحية'`, `product_print_barcode 'باركود'`. Column order/visibility is user-customizable and persisted in `setting.ini` (`[Sales]/[Purchase] column_order`, `column_visible`) [V].

### 1.2 Item add/edit — popup editor
Type: **popup dialog** (large, tabbed) [I — popup pattern used by all master editors; controls rebound from code].

Fields mapped to `Products` columns [V columns from INSERT/UPDATE statements; label binding I]:

| Field (Arabic UI) | DB column | Type [I] |
|---|---|---|
| كود الصنف (auto) | `product_id` / `product_code` | int identity |
| اسم الصنف عربى | `product_name_ar` | nvarchar |
| اسم الصنف انجليزى | `product_name_en` | nvarchar |
| الاسم العلمى | `product_scientific_name` | nvarchar |
| تصنيف دواء | `product_drug` | nvarchar/int [I] |
| الباركود الدولى (x5) | `product_int_code`..`product_int_code4` | nvarchar |
| كود سريع | `product_fast_code` | nvarchar/int |
| الشركة المنتجة | `company_id` → Companys | int FK |
| صلاحية (has expiry) | `product_has_expire` | bit |
| مكان التخزين (الرف) | `site_id` → Sites | int FK |
| وحدات الشراء 1/2/3 + معامل التحويل | `product_unit1/2/3`, `product_unit1_2`, `product_unit1_3` → Product_Units | int FK / decimal |
| سعر البيع | `sell_price` | money/decimal |
| خصم | `product_disc1` | decimal |
| ضريبة | `tax_price` | decimal |
| التكلفة | `buy_price` | decimal |
| موقوف/نشط | `active` | bit |
| المجموعة | `group_id` → Product_groups | int FK |
| وصف الجرعة | `pd_id` → Product_Dose | int FK |
| طباعة باركود | `product_print_barcode` | bit |
| السماح بالخصم / أقصى خصم | `product_allow_disc`, `product_max_disc` | bit / decimal |
| بلد الصنع | `product_made` | nvarchar |
| صنف سالب (بالسالب) | `product_minus` | bit |
| وحدة البيع + أسعار وحدات البيع | `product_sale_unit`, `product_unit1_sale`, `unit2_sell_price`, `unit3_sell_price` | int / decimal |
| بيع بالجملة (clause prices) | `sell_clause`, `unit2_sell_price_clause`, `unit3_sell_price_clause` | decimal |
| كمية صفرية مسموحة | `amount_zero` | bit |
| عدم طباعة الاسم | `no_print_name` | bit |
| أرقام مرجعية | `product_buy_number`, `product_big_number`, `product_small_number` | int/decimal [I] |

Validation messages seen: "الاسم العربى مكرر" (duplicate Arabic name), "يجب ادخال كود الشركة", "نسبة الخصم الاول اكبر من 100" [V]. A mass price-update statement recalculates `unit2_sell_price = sell_price/product_unit1_2` etc. [V].

### 1.3 Item's vendors — "مورد الصنف" (form `product_vendors`)
Type: **popup window with grid** [V resources]. Links items to suppliers with per-vendor price/discount (`Product_Vendor` table, columns incl. `product_disc1`) [V/I].

### 1.4 Electronic drug guide — "دليل الادوية الالكترونى" (form `Products_online`)
Type: **large window with grid** [V resources]. Search box + "بحث", drug/non-drug checkboxes, price range, grid, "استرجاع بيانات" tab with "نسخ الى البيانات الاساسية" (import online item into master `Products`), alternatives context menu "البدائل", item count footer. Backed by `Products_online` table [V table name in MDF].

### 1.5 Item helper masters (popup + grid each) [V columns]
- **Companies (الشركات)** "إسم الشركة"/"ايقاف الشركة": `Companys(company_code, co_name_ar, co_name_en, mobile, tel, address, deleted, active, insert_uid, insert_date)`.
- **Groups (المجموعات)** "تحديد المجموعة": `Product_groups(group_code, group_name_ar, group_name_en, deleted, …)`.
- **Units (الوحدات)**: `Product_Units(unit_code, unit_name_ar, unit_name_en, …)`.
- **Stores (المخازن)**: `stores(store_code, store_name_ar, store_name_en, active, …)`.
- **Sites/Shelves**: `Sites` table; report `product_Sites_rpt` "أماكن الأصناف".
- **Dose descriptions**: `Product_Dose`, `Product_description`; report `product_description_rpt`.

### 1.6 Item reports (Crystal, shown in preview popup then printed) [V names; columns V where SQL found, else I]
- `Products_rpt` / `Products_print_rpt` — items list (columns as 1.1 grid); totals: item count, at footer.
- `Products_not_active_rpt` — suspended/deleted items (the "معاينة الاصناف الموقوفة والمحذوفة" button).
- `group_product_rpt` — items by group; `company_product_rpt` — items by company; `store_product_rpt`, `store_product_total_amount_rpt` — items per store with quantity totals.
- `product_changes_rpt` — price/data change log (`Product_Changes` table).
- Barcode label family (`barcode_*`, `zebra_*`, `bixolon_*`, `Xprinter_*`, `product_doses`) — small label printouts, printer configured in `setting.ini [Print]` (POS-80C, Xprinter XP-235B) [V].

---

## 2. Customers (العملاء)

### 2.1 Customer list — grid window
Type: **large window with grid** [I]. Search by name/code/phone/insurance code [V SQL]. Grid columns [V]:
`customer_id 'الكود'`, `customer_name_ar 'الأسم العربى'`, `customer_current_money 'الرصيد الحالى'`, `mobile 'الموبايل'`, `tel 'التليفون'`, `address 'العنوان'`, `customer_max_money 'الحد الاقصى'`, `contract_id 'كود العقد'`. Filtered by `customer_class_id` (1=pharmacy/customer, 2=other class [I]) and `active`.

### 2.2 Customer add/edit — "بيانات العميل"
Type: **popup dialog** [I]. Fields [V columns; labels V where quoted, binding I]:

| Field | DB column (`customer`) | Type [I] |
|---|---|---|
| الكود (auto) | `customer_code`/`customer_id` | int |
| اسم العميل عربى / انجليزى | `customer_name_ar`, `customer_name_en` | nvarchar |
| التليفون / الموبايل | `tel`, `mobile` | nvarchar |
| العنوان | `address` | nvarchar |
| الوظيفة | `job_id` | int FK |
| رقم المنزل | `customer_house_no` | nvarchar |
| الحد الاقصى (credit limit) | `customer_max_money` | decimal |
| الرصيد الافتتاحى | `customer_start_money` | decimal |
| نوع التعامل (cash/credit) | `customer_pay_type` | int/bit |
| موقوف | `active` | bit |
| خصم محلى / خصم تعاقد | `customer_disc_local`, `customer_disc_import` | decimal |
| عميل جملة | `customer_major` | bit |
| فئة العميل | `customer_class_id` → customer_class | int FK |
| تاريخ بداية التعامل | `start_work_date` | datetime |
| المندوب | `sales_man` | int FK (Employee) |
| المنطقة | `area_id` | int FK |
| فئة البيع | `sale_class_id` → Sale_classes | int FK |
| سعر البيع المطبق | `sell_price_buy` | int [I] |
| كود التأمين | `customer_insurance_code` | nvarchar |
| كود العقد | `contract_id` | int |

Messages: "يجب إدخال اسم العميل", "ادخل اسم العميل / الكود" [V]. Balance kept in `customer_current_money`, updated on sales/payments [V].

### 2.3 Customer reports (Crystal preview → print) [V names; columns I unless noted]
- `customer_rpt` — customer list (columns as grid above).
- `customer_area_rpt` — customers by area.
- `cust_r_gen_rpt`, `cust_sales_rpt`, `cust_history_rpt`, `cust_product_rpt` — customer statement/sales history (detail belongs to sales chunk).

---

## 3. Suppliers (الموردون)

### 3.1 Supplier list — grid window
Type: **large window with grid** [I]. Grid columns [V SQL]:
`vendor_code 'الكود'`, `vendor_name_ar 'الأسم العربى'`, `vendor_name_en 'الأسم الانجليزى'`, `vendor_current_money 'الرصيد الحالى'`, `vendor_max_money 'الحد الاقصى'`, `active 'موقوف'`. Suspended suppliers view uses `deleted='1'` [V].

### 3.2 Supplier add/edit — "بيانات المورد"
Type: **popup dialog** [I]. Fields [V columns from INSERT; binding I]:

| Field | DB column (`vendor`) | Type [I] |
|---|---|---|
| الكود (auto) | `vendor_code`/`vendor_id` | int |
| اسم المورد عربى / انجليزى | `vendor_name_ar`, `vendor_name_en` | nvarchar |
| التليفون / الموبايل | `tel`, `mobile` | nvarchar |
| العنوان | `address` | nvarchar |
| كود الشركة | `company_code` → Companys | int FK |
| الحد الاقصى | `vendor_max_money` | decimal |
| موقوف | `active` | bit |
| جهات اتصال المورد (مندوب/مشرف منطقة/مسؤول تحصيل + تفاصيل) | `emp_tel`, `emp_tel_details`, `emp_area_manegar`, `emp_area_manegar_details`, `emp_deliv`, `emp_deliv_details`, `emp_get_money`, `emp_get_money_details` | nvarchar |
| ملاحظات | `ven_notes` | nvarchar |
| مرتجع | `ven_return` | nvarchar/bit [I] |

Balance `vendor_current_money` updated by purchases/payments [V].

### 3.3 Supplier reports [V names]
- `vendor_rpt` — supplier list; `Vendor_data_rpt` — supplier card/data; `vendor_history_rpt`, `product_vendor_rpt`, `product_vendor_prices_rpt` — supplier-item price lists (detail in purchase chunk).

---

## 4. Users, login & permissions (المستخدمون والصلاحيات)

Users are employees: table `Employee` doubles as the user account store [V].

### 4.1 Login — "تسجيل الدخول"
Type: **small popup** [I]. Fields: "إسم المستخدم" → `Employee.username` (nvarchar), "كلمة المرور" → `Employee.pass` (nvarchar) [V]. Errors: "خطأ في اسم المستخدم و/او كلمة السر", "هذا المستخدم لا يملك أى صلاحيات لأى شاشة من شاشات البرنامج … شاشة صلاحيات المستخدمين" [V]. Each login writes `user_login(u_id, start_time, compu_name)` [V]; report `user_login_rpt` lists sessions [V name].

### 4.2 Employee/user editor
Type: **popup dialog with tabs** [I]. Fields [V columns from UPDATE; binding I]:
`emp_name_ar`, `emp_name_en`, `emp_gender`, `job_id`, `birth_date`, `hire_date`, `work_date`, `mobile`, `home_tel`, `address`, `card_id`, `card_date`, `card_place`, `active`, `username`, `pass`, "إعادة كلمة المرور"/"كلمة المرور غير مطابقة"/"اسم المستخدم هذا مكرر" [V messages],
limits: `max_disc_per`, `max_disc_money`, `emp_cust_max_money`,
flags: `show_buy` (show cost), `show_cash_disk_history`, `show_total_sales_report`, `use_compu`, `emp_show_money`, `emp_change_cash_disk`,
sales permissions: `emp_add_product`, `emp_edit_product`, `emp_del_product`, `emp_add_cust`, `emp_edit_cust`, `emp_del_cust`, `emp_del_vendor`, `emp_edit_sell_price`, `emp_r_sale_date`, `emp_r_sale_bill_num`, `allaw_r_sale`, `allaw_sale_credit`, `allaw_un_sale`, `allaw_sale_delivery`, `allaw_save_cash_credit`,
payroll: `salary_typ`, `basic_salary`, `more_salary`, `emp_commission1`, `emp_commission2`, `absence_money`, `cash_advance`, `numof_customer`.
Types: names nvarchar, dates datetime, money decimal, flags bit [I].

### 4.3 Screen permissions — "صلاحيات المستخدمين"
Type: **window with checklist/tree of program screens per user** [I; title V]. Per-user per-screen grants stored in `Emp_control` keyed by `emp_id` (`select * from Emp_control where emp_id=…`) [V]; columns are one bit flag per screen [I — MDF shows default constraints `DF__Emp_control__I10…__I16`]. Menu item `emp_controlToolStripMenuItem` opens it [V].

### 4.4 Employee reports
`emp_card` (employee card), `employee_salary_rpt`, `employee_commission_rpt`, `employee_deduction_rpt`, `employee_absence_money_rpt`, `employee_cash_advance_rpt`, `employee_over_commission_rpt`, `emp_day_start_end_rpt` (work-time log; `Employee_work_time` table) [V names].

---

## 5. Settings (الإعدادات)

### 5.1 Company info — "بيانات المؤسسة او الشركة" / "تأكيد بيانات المنشأة"
Type: **popup dialog** [I; titles V]. Fields → `co_inf` (single-row table `id=1`) [V columns]: `com_name_ar`, `com_name_en`, `idl`, `ide` (address lines?), `owner`, `manegar`, `tel`, `fax`, `address`, `logo` (image), `branch_id`, `master_branch_id`, `uid`, `up_date`.

### 5.2 Invoice/print settings [V columns]
`co_inf`: `s_print_type`, `s_intro` (bill header), `s_co_name`, `s_co_tel`, `s_finish` (bill footer), `s_idl`, `s_ide`, `s_cust`, `s_emp`, `mini_money` (min charge?), `num_of_copy`; barcode label setup: `bar_type`, `bar_size`, `bar_name`, `bar_tel`, `p_bar_name`, `p_bar_tel`. Option labels seen: "طباعة اسم العميل", "طباعة تاريخ الصلاحية", "عدد الباركود", "barcode_hight", "barcode_font" [V].

### 5.3 Option flags (expiry & sales behavior) [V labels]
"السماح بتسجيل اصناف منتهية الصلاحية فى المشتريات" (`allow_exp` in setting.ini [Purchase]), "منع بيع منتهي الصلاحية", "ظهور رسالة تحذير تواريخ الصلاحية الاقرب" (`exp_allarm`), `co_inf.no_exp` toggle [V].

### 5.4 Local preferences — `setting.ini` [V, file in repo]
Sections: `[Database] Server=<ip>`; `[General]` store/sale_store, news, `exp_allarm=4`, `shortcoming_days=5`; `[Products]` language & auto-search flags; `[Sales]` cash_disk, r_sales_d=30, money_change, bill_count=10, grid column order/visibility; `[Gedo]` treasury defaults; `[Print]` printer names (POS-80C, Xprinter XP-235B, "Microsoft Print to PDF"), A4 bill type, barcode font/height; `[Purchase]`/`[Buy_Sale]` grid layouts. License/activation keys `Key1..Key11` (encrypted) [V].

---

## 6. Backup (النسخ الاحتياطي)

### 6.1 Manual backup — "اخذ نسخة احتياطية" (`take_backupToolStripMenuItem`, proc `take_backup`)
Type: **save-file dialog** ("Backup File|*.bak", default `e-Stock_Backup.bak`) → runs [V]:
`BACKUP DATABASE [stock] TO DISK=@filename WITH NOFORMAT, INIT, NAME='stock-Full Database Backup', SKIP, NOREWIND, NOUNLOAD, STATS=10` (filename `stock_backup_<date>.bak`).

### 6.2 Scheduled backups — "النسخ الاحتياطى التلقائى" (`auto_backupToolStripMenuItem`)
Type: **window with grid** of jobs [I]. Grid columns [V SQL]: `job_id 'م'`, `job_name 'اسم العملية'`, `job_bath 'مسار الحفظ'`, `every_hour 'حدوث كل'`, `del_backup 'حذف كل'` from `Run_backup`; add/delete jobs (`insert into Run_backup …`, `DELETE FROM Run_backup WHERE job_id=@job_id`) [V]. Each job creates a SQL Server Agent job (`ScheduledBackup_msdb`, `freq_type=4` daily, `freq_subday_type=8` every N hours) [V]. Recent-backup check reads `msdb.dbo.backupset` for DB `stock`, last 30 days, type 'D' [V].

---

## 7. Adjacent screens (owned by other chunks, noted for completeness)
- "الارصدة الافتتاحية للمخزون" (`Start_stock`) and "الجرد الدوري للمخزون" (`Update_stock_barcode`) — large grid windows [V resources]; stock chunk.
- "فاتورة مشتريات" (`purchase`) [V resources]; purchase chunk.
- Item grid column lists for sales/purchase/start-stock/order temp XML files (`start_stock_temp`, `buy_bill_temp`, `order_bill_temp` in repo) match the `bill` XML schema: `code, unit, count, date, sale, d_q, d_n, disc_q, disc_n1, disc_n2, buy, unit_code, unit_ch, bouns` [V].

## Gaps
- Exact control-by-control binding for popup editors (item/customer/supplier/employee) — code is SmartAssembly-obfuscated; field lists are verified from SQL, but per-label binding is inferred.
- DB column data types (MDF system pages not decodable offline reliably); types above are inferred from usage.
- Crystal `.rpt` internals (exact column order/totals placement inside each report layout) — report names and their feeding SQL are verified, layout details inferred.
