# E-Stock (Modern Soft) - menu tree and the main transaction screens

Chunk owner: menu tree plus the day-to-day transaction screens of the E-Stock pharmacy program in `drehabtarif/all_system` - sales, purchases, returns, stock movements and cash.
Companion chunks: `analysis/03-e-stock/rep2.md` covers the reporting layer in depth; this file covers the screens those reports are opened from and the tables they write.

## How to read the tags

* **[V] verified** - read directly out of a file in the repo: a PE version resource, a .NET metadata name, a table or column name recovered from the database catalog, a key in `setting.ini`, or a tag in the XML import samples.
* **[I] inferred** - deduced from a verified name, from the recovered column set, from a configuration key, or from the way the columns are shaped. Plausible, not proven.

Two limits hold for the whole document, stated once:

1. **Screen captions and layout are not readable.** `e-Stock.exe` is a .NET WinForms assembly protected by SmartAssembly: 627 types and 10,704 methods, but the user-string heap holds about 1,100 bytes and most type names are random six-letter names. Only the Crystal report classes survived with readable names (`Stock_pharmacy.*_rpt`). So no Arabic menu caption, button label or grid header can be quoted from the binary. What follows describes each screen from its **verified database columns**, its **verified configuration keys**, its **verified report classes** and the **verified XML import formats** - the shape of the screen, not a transcription of its pixels.
2. **Column types are inferred.** The catalog records in `stock_Data.MDF` gave up table names, column names and column order reliably, but not the type codes. Every "type" cell below is **[I]**, and it follows one consistent convention: `int` for ids and counters, `decimal(18,4)` for money and prices (the XML samples carry prices as `33.0000`), `decimal(18,3)` for quantities (the samples carry quantities as `2.000`), `datetime` for dates, `nvarchar` for names, notes, phones and addresses, `bit` for flags.

---

## 1. Program facts that shape the screens

| Fact | Value | Tag |
| --- | --- | --- |
| Product | "e-Stock Pharmacy Program", internal name `e-Stock.exe`, file version **1.5.8.0**, comments "Store Management Program", company "Modern Soft For Programming", copyright "Modern Soft Company" | [V] |
| Runtime | .NET WinForms (`System.Windows.Forms`), SQL Server client (`System.Data.SqlClient`) | [V] |
| Report engine | Crystal Reports for .NET 13.0.4000.0 - 32 `CrystalDecisions.*` assemblies ship next to the exe, plus `CrystalReportViewer` | [V] |
| Database | SQL Server files `stock_Data.MDF` (27,394,048 bytes) and `stock_Log.LDF` (1,048,576 bytes); logical names `stock_Data` / `stock_Log`, original path `D:\e-stock\يوسف شكر الله\` | [V] |
| Server address | `[Database] Server=26.207.148.215` in `E-Stock/setting.ini` | [V] |
| Schema size | 107 tables recovered with full column lists (132 catalog entries, the extra ones are stale pages from an older schema) | [V] |
| Edition | Multi-branch / networked: table `Branches` carries `branch_ip1`, `branch_ip2`, `is_server`, and every transactional table exists twice - base (`Sales_header`) and branch overlay (`Branches_sales_header` with a leading `branch_id`) | [V] |
| Extra binaries | `e-Stock-MS.dll` (native 445 KB machine-binding/licensing helper), `PharmacySystemUpdate.exe`, `RestartMyPc.exe`, `log4net.dll`, Excel/VBE interop for exports | [V for presence] |
| Locale | Arabic-first; product names, vendor names and bill notes in the samples are Arabic | [V] |
| Workstation identity | Every bill row stores `compu_name` - the till name - and `cashier_disk_id`, the cash-drawer session it was rung in | [V] |

---

## 2. How the data model works (this is what makes the screens behave the way they do)

### 2.1 Three layers per master and per transaction table

* **Base layer** - `Sales_header`, `Sales_details`, `Purchase_header`, `Products`, `Customer`, `Vendor`, `Employee`, `Stores` ... - the single-branch shape, no `branch_id`. [V]
* **Branch overlay** - the same table again with `branch_id` prepended: `Branches_sales_header`, `Branches_sales_details`, `Branches_purchase_header`, `Branches_products_edit`, `Branches_customer`, `Branches_Vendor`, `Branches_employee_edit`, `Branches_stores`, `Branches_cash_depots`, `Branches_shortcoming`, `Branches_Cash_disk_close`, `Branches_convert_header/details`, `Branches_back_purchase_header/details`, `Branches_Product_Amount`, `Branches_Product_amount_Change`, `Branches_convert_*`. [V]
* **Change log per branch** - `Branches_products_edit`, `Branches_customer`, `Branches_employee_edit`, `Branches_description_edit`, `Branches_company_edit`, `Branches_group_edit`, `Branches_unit_edit` all carry `insert_type` (default 0) and their own `*_edit_id` key. That is a replication journal: the branch writes "what changed" and the server pulls it. [V for the columns, I for the mechanism]

The sync bookkeeping lives on the branch row itself: `Branches.rep_last_sales_id` + `rep_sales_date`, `rep_last_purchase_id`, `rep_last_shortcoming_id`, `rep_last_product_id`, `rep_last_cash_disk_id`, `rep_back_purchase_id`, `rep_last_unit_id`, `rep_last_group_id`, `rep_last_pd_id`, `rep_last_company_id`, `rep_last_pa_id`, `rep_last_customer_id`, `rep_last_vendor_id`, `rep_last_cash_disk_close_id`, `rep_last_pa_ch_id`, `rep_last_master_pa_id`, `rep_last_sales_details_id`, each with a matching `*_date`. The server remembers the high-water mark per branch per table. [V]

`Branches_mail` (`mail_id, mail_address, mail_notes, is_read, from_branch, to_branch`) is an internal branch-to-branch message table. [V]

### 2.2 Ids, numbering and audit columns

* Every transactional table has a surrogate key (`sales_id`, `purchase_id`, `back_purchase_id`, `sstock_id`, `cdc_id`, `gf_id`, `branch_order_id`, `store_convert_id`) plus a printed number (`bill_number`) and a line key (`details_id`, `sales_details_id`). [V]
* Audit quartet on nearly every table: `insert_uid`, `insert_date`, `update_uid`, `update_date` - the user id is an integer into `Employee.emp_id` (`Employee.username` / `Employee.pass` are the login). [V]
* `class` appears on sales, purchase, back-purchase, branch-order, store-convert, cash and tuning tables. It is the document class/type discriminator, not a customer class. [V for the column, I for the meaning]
* Soft delete: `deleted` on master tables, `active` on the same tables; nothing is physically removed. [V]

### 2.3 Suspended / unsaved bills

`Sales_header_Temp` (33 cols) and `Sales_details_Temp` (23 cols) mirror the sales tables minus `sale_class`, `network_id`, `money_change`, `delivery_man_id`; `Temp_Purchase_header` (15) / `Temp_Purchase_details` (12) do the same for purchases. `setting.ini` has `[Sales] bill_count=10` and the program ships `sales_unsaved_bill_rpt`. So the till parks a part-rung bill in the `*_Temp` pair and recalls it later; `bill_count` is how many parked bills are kept. [V for tables, keys and report; I for the exact behaviour]

### 2.4 Stock is lot-based, not just a number

`Product_Amount` (`counter_id, product_id, store_id, vendor_id, amount, buy_price, sell_price, tax_price, exp_date`) is the on-hand ledger: one row per **lot** - a `counter_id` per product/store/vendor/expiry. `Branches_Product_Amount` is the same with `branch_id` and `branch_pa_id`. Every bill line stores `product_id` **and** `counter_id` **and** `exp_date`, so a sale or a purchase return is traceable to the exact lot it moved. [V for columns, I for the lot semantics - supported by the fact that `Product_Amount` keys on `counter_id` and every line carries both]

`Product_amount_Change` (`old_amount, new_amount, form_type, form_notice, in_type, vendor_id, sell/buy/tax_price, exp_date`) is the movement journal: every quantity change anywhere writes a row saying which form caused it. [V]

### 2.5 Import/export file formats the screens accept

Three DataSet XML samples sit in the repo, one per import screen. They are `NewDataSet` with repeated `<bill>` elements. [V]

| Folder | Fields per line | What the screen imports |
| --- | --- | --- |
| `E-Stock/buy_bill_temp/22-2024113882648-ابن سينا فارما - القديمة.xml` | `code, count, date, bouns, sale, d_q, d_n, disc_q, disc_n1, disc_n2, buy` | A supplier purchase bill: product code, quantity, expiry, bonus quantity, selling price, two discount fields, net buying price. File name carries vendor code `22`, invoice `2024113882648`, vendor name. |
| `E-Stock/order_bill_temp/29-مخزن الخليل - ميت غمر.xml` | `code, count` | A purchase order to a vendor: product code + requested quantity only. File name carries vendor code `29`. |
| `E-Stock/start_stock_temp/1-2864.xml` | `code, count` | Opening stock: product code + counted quantity. File name carries `2864`. |

---

## 3. Menu tree (reconstructed)

The captions are **[I]**; the modules, and the tables and report classes behind each entry, are **[V]**.

```
e-Stock
├── تسجيل الدخول / Users            user_login, Employee.username+pass, EMP_CONTROL (188 flags)
├── الملف (File)
│   ├── بيانات الشركة والفرع        co_inf (41 cols), Branches (51 cols)
│   ├── المستخدمون والصلاحيات        Employee, EMP_CONTROL
│   ├── النسخ الاحتياطي              Run_Backup, versions, Microsoft.SqlServer.Smo
│   ├── تحديث البرنامج              PharmacySystemUpdate.exe, versions
│   └── خروج
├── البيانات الأساسية (Master data)
│   ├── الأصناف                      Products (61), Products_online (47), Product_Vendor, Product_Dose,
│   │                                Product_description, Product_units, Product_groups, Companys, Sites
│   ├── العملاء                      Customer (31), Customer_Class, Customer_Area, customer_contracts, installment
│   ├── الموردون                     Vendor (27), Product_Vendor
│   ├── الموظفون                     Employee (46), Jobs, Employee_daily_time, Employee_work_time,
│   │                                Employee_salary, Employee_commission, Employee_deduction,
│   │                                Employee_absence_money, Employee_over_commission
│   ├── المخازن والخزائن             Stores, Branches_stores, Cash_depots, Branches_cash_depots, Co_bank
│   ├── الحسابات                     Account_Tree, Tuning_accounts_reason, Sale_classes
│   └── الفروع                       Branches, Gedo_branches
├── الحركات (Transactions)
│   ├── بيع                          Sales_header / Sales_details  (+ Branches_*, *_Temp)
│   ├── مرتجع بيع                    the `back*` columns of the sales tables, r_* report family
│   ├── بيع بالتوصيل / أوردر         Sales_delivery_header / _details, Sales_delivery_del_*
│   ├── شراء                         Purchase_header / Purchase_details (+ Temp_*, Branches_*)
│   ├── مرتجع شراء                   Back_purchase_header / _details (+ Branches_*)
│   ├── طلب شراء / أوردر             Order_header / Order_details, Branch_order_header / _details
│   ├── رصيد افتتاحي                 Start_stock_header / Start_stock_details
│   ├── تسوية / جرد مخزون            Product_amount_update, Product_amount_reg_update, Product_amount_Change
│   ├── تحويل بين المخازن            Store_convert_header / _details
│   ├── تحويل بين الفروع             Branches_convert_header / _details, Branch_money_convert, Branch_money_order
│   ├── النواقص                      Shortcoming, Branches_shortcoming
│   ├── تغيير الأسعار                Product_price_change, Product_Changes, Product_online_Changes
│   ├── إغلاق الوردية / الخزنة       Cash_disk_close, Branches_Cash_disk_close
│   ├── إيراد / مصروف                Gedo_Financial (+ Gedo_customers, Gedo_Vendors, Gedo_employee, Gedo_installment)
│   ├── شيكات                        Checks
│   ├── تقسيط                        installment, installment_state
│   └── تسويات حسابية                Tuning_accounts
├── التقارير (Reports)               117 Crystal report classes, see §5 and rep2.md
└── أدوات (Tools)                    printer setup ([Print]), barcode label design (barcode_temp, 28 barcode classes),
                                     import/export (the three XML formats), branch sync (rep_last_*), news bar (News_bar)
```

---

## 4. The transaction screens

Every screen below follows the same house style: a **large window** with a header block on top (bill number, date, party, warehouse, cashier), a **detail grid** filling the middle, a **totals strip** under the grid, and a button row. That shape is **[I]** - it is forced by the fact that every bill table is a header/detail pair whose header carries the totals and whose detail carries the lines. What each field writes is **[V]**.

### 4.1 Sales bill (point of sale) - the main screen

**Type:** large window, keyboard-driven, opens maximised on the till. [I]

**Header block** - writes `Sales_header` (38 cols) / `Branches_sales_header` (35 cols). [V]

| What the user sees | Column | Type |
| --- | --- | --- |
| Bill number (auto, editable) | `bill_number` | int |
| Date and time | `bill_date` | datetime |
| Warehouse / stockroom the goods leave | `store_id` | int |
| Customer (blank = walk-in cash sale) | `customer_id` | int |
| Customer name snapshot (typed for a walk-in) | `cust_name` | nvarchar |
| Bill class / price list | `sale_class` -> `Sale_classes.sale_class_id` | int |
| Sales rep / delivery man | `delivery_man_id` | int |
| Cashier | `cashier_id` -> `Employee.emp_id` | int |
| Till name (auto) | `compu_name` | nvarchar |
| Cash-drawer session (auto) | `cashier_disk_id` -> `Cash_disk_close.cdc_id` | int |
| Item count (auto) | `product_number` | int |
| Total before discount (auto) | `bill_money_befor` | decimal(18,4) |
| Line discounts total (auto) | `total_product_disc` | decimal(18,4) |
| Bill discount % | `total_disc_per` | decimal(18,4) |
| Bill discount amount | `total_disc_money` | decimal(18,4) |
| Total after discount (auto) | `total_after_disc` | decimal(18,4) |
| Customer contract discount % (from `customer_contracts`) | `customer_disc_per` | decimal(18,4) |
| Contract share paid by the company | `major_customer_part` | decimal(18,4) |
| Net total to pay (auto) | `total_bill_net` | decimal(18,4) |
| Other expenses added to the bill | `bill_other_expenses` | decimal(18,4) |
| Amount tendered | `bill_cash` | decimal(18,4) |
| Change returned | `money_change` | decimal(18,4) |
| Card / network amount | `network_money` | decimal(18,4) |
| Network / card terminal id | `network_id` | int |
| Contract (insurance / company agreement) | `contract_id` -> `customer_contracts.contract_id` | int |
| Treasury voucher generated for this bill | `gf_id` -> `Gedo_Financial.gf_id` | int |
| Notes | `notes` | nvarchar |
| Return flag (this bill is a return) | `back` | bit |
| Ticket / order reference (delivery sales only, on `Sales_header`) | `ticket_name`, `ticket_id`, `ticket_num` | nvarchar / int / int |
| Audit | `insert_uid`, `insert_date`, `update_uid`, `update_date` | int / datetime |
| Branch (branch edition only) | `branch_id` | int |

**Detail grid** - writes `Sales_details` (24 cols) / `Branches_sales_details` (25 cols). One row per scanned line. [V]

| Grid column | Column | Type |
| --- | --- | --- |
| # | `details_id` | int |
| Product code / barcode (scan or type) | `product_id` -> `Products.product_id` | int |
| Product name (auto) | `Products.product_name_ar` / `product_name_en` | nvarchar |
| Batch / lot picked | `counter_id` -> `Product_Amount.counter_id` | int |
| Expiry | `exp_date` | datetime |
| Quantity | `amount` | decimal(18,3) |
| Unit | `sale_unit` -> `Product_units.unit_id`, with `sale_unit_change` as the unit factor | int / decimal |
| Selling price (per unit) | `sell_price` | decimal(18,4) |
| Cost price at the moment of sale | `buy_price` | decimal(18,4) |
| Line discount % | `disc_per` | decimal(18,4) |
| Line discount money | `disc_money` | decimal(18,4) |
| Line total | `total_sell` | decimal(18,4) |
| Returned quantity against this line | `back` | decimal(18,3) |
| Returned quantity in stock units | `back_amount` | decimal(18,3) |
| Return price | `back_price` | decimal(18,4) |
| Return unit and factor | `back_unit`, `back_unit_change` | int / decimal |
| Treasury voucher of the return | `back_gf_id` | int |
| Audit | `insert_uid`, `insert_date`, `update_uid`, `update_date` | int / datetime |

**Behaviour that the columns prove** [V for the columns, I for the flow]:

* The grid is a **lot picker**, not a plain quantity box: each line pins `counter_id` + `exp_date`, so the till chooses which batch leaves the shelf. `[General] exp_allarm=4` in `setting.ini` is the expiry warning threshold (months) that drives it.
* Prices can be overridden per line, but `Employee.max_disc_per` and `Employee.max_disc_money` cap the discount, and `Products.product_allow_disc` + `product_max_disc` cap it per item. [V for the columns]
* A bill is posted with a matching treasury row: `gf_id` on the header, `back_gf_id` on returned lines, and `Gedo_Financial` holds the money movement with `gf_from_type`/`gf_to_type` (cash box, bank, customer, vendor, employee). [V for the columns, I for the one-to-one link]
* `[Sales] cash_disk=1` and `cash_drawer=0` in `setting.ini` mean the drawer session is tracked but the drawer hardware is off. `[Sales] amount_alarm=1`, `money_change=1`, `buy_warn=1` are the warnings on this screen: amount check, change calculator, and a "you are selling below cost" warning. [V for the keys, I for what each one triggers]
* `[Sales] last_unit_warn=1` warns when the last unit of a lot is being sold. [V key, I meaning]
* `[Sales] r_sales_d=30` is the return window in days used by the return screen and the `r_*` report family. [V key, I meaning]
* `[Sales] column_order=0,1,2,7,3,4,5,6,10,11,13,14,15,8,16,9,12,17,18` and `column_visible=1,...` (22 flags) are the saved grid layout: 22 possible grid columns, 19 in use, in this order. The same idea for purchases with 24 order entries. [V]
* `[Products] auto_search=1` = the product picker searches as you type; `search_lang=0`, `product_lang=0`, `insert_product_lang=0` select Arabic as the working language for search and entry. [V keys]
* `[Sales] print_sell=1` with `[Print] print_sale=POS-80C` and `ask_print=0` = the receipt goes to the 80 mm POS printer without a dialog. [V keys]

### 4.2 Sales return (credit note)

**Type:** the same window as the sales bill in return mode, plus a **popup** that fetches the original bill. [I]

There is no separate return table: a return is written into the same sales tables. The header takes `back` = 1, the returned lines carry `back`, `back_amount`, `back_price`, `back_unit`, `back_unit_change` and `back_gf_id` (the refund voucher). The refund is capped by the original line quantity, which is why the fields sit on the line rather than in a return table. [V for the columns, I for the flow]

Fields the user fills: original bill number -> `bill_number`, date, customer, then per line the returned quantity (`back`), the refund price (`back_price`), the refund unit (`back_unit`), and the cash-out voucher (`back_gf_id`). [V]

Report family that goes with it: `r_sales_rpt`, `r_sales_gen_rpt`, `r_sales_bill_product_rpt`, `r_sale_print_cashier_rpt`. [V]

### 4.3 Delivery / order sales

**Type:** large window, same header/grid shape as the sales bill, with a ticket block. [I]

Tables: `Sales_delivery_header` (31) + `Sales_delivery_details` (20), and a second pair `Sales_delivery_del_header` (32) + `Sales_delivery_del_details` (16) that adds `total_product_disc` and drops the return columns - the "delivered/posted" copy. [V]

Extra fields over the sales bill: `ticket_name`, `ticket_id`, `ticket_num` on the header, and on the details the same lot columns but no `back_*` block. The `class` column separates the document kinds. [V]

The defaults on this pair are visible in the catalog as `DF_Sales_delivery_del_header_bill_cash`, `..._contract_id`, `..._cashier_disk_id`, `..._insert_uid`, `..._total_product_disc`, `DF_Sales_delivery_del_details_disc_money`, `..._disc_per`, `..._update_date` - i.e. the delivery header carries the same money block as the sales bill. [V]

### 4.4 Purchase bill

**Type:** large window, header + grid, opened per supplier. [I]

**Header** - `Purchase_header` (27) / `Branches_purchase_header` (28). [V]

| What the user sees | Column | Type |
| --- | --- | --- |
| Purchase number | `bill_number` | int |
| Date | `bill_date` | datetime |
| Supplier | `vendor_id` -> `Vendor.vendor_id` | int |
| Warehouse that receives the goods | `store_id` | int |
| The purchase order this bill closes | `order_id` -> `Order_header.order_id` | int |
| Class | `class` | int |
| Item count | `product_number` | int |
| Total | `total_bill` | decimal(18,4) |
| Bill discount % | `bill_disc_per` | decimal(18,4) |
| Bill discount money | `bill_disc_money` | decimal(18,4) |
| Other expenses (freight, etc.) | `bill_other_expenses` | decimal(18,4) |
| Tax on the bill | `bill_tax` | decimal(18,4) |
| Cashier / receiving user | `cashier_id` | int |
| Return flag | `back` | bit |
| Returned total against this bill | `total_back` | decimal(18,4) |
| Net after returns | `total_after_back` | decimal(18,4) |
| Return bill number | `back_number` | int |
| Selling-return allowed flag | `sell_back` | bit |
| Manual return details flag | `man_back_details` | bit |
| Customer linked to the purchase (branch/contract purchase) | `customer_id` | int |
| Treasury voucher | `gf_id` | int |
| Notes | `notes` | nvarchar |
| Audit | `insert_uid`, `insert_date`, `update_uid`, `update_date` | int / datetime |
| Branch | `branch_id` | int |

**Detail grid** - `Purchase_details` (23) / `Branches_purchase_details` (22). [V]

| Grid column | Column | Type |
| --- | --- | --- |
| Product | `product_id` | int |
| Lot / batch | `counter_id` | int |
| Expiry | `exp_date` | datetime |
| Quantity | `amount` | decimal(18,3) |
| Bonus / free quantity | `bouns` | decimal(18,3) |
| Selling price proposed by the vendor | `sell_price` | decimal(18,4) |
| Buying price | `buy_price` | decimal(18,4) |
| Gain / margin | `gain_price` | decimal(18,4) |
| Tax price | `tax_price`, plus `co_tax_price` (company tax) | decimal(18,4) |
| Returned quantity | `back` | decimal(18,3) |
| Returned amount | `back_amount` | decimal(18,3) |
| Return price | `back_price` | decimal(18,4) |
| Returned bonus | `back_bouns` | decimal(18,3) |
| Returned tax | `back_tax_price` | decimal(18,4) |
| Free-text return detail lines | `back_details_1`, `back_details_2` | nvarchar |
| Audit | `insert_uid`, `insert_date`, `update_uid`, `update_date` | int / datetime |

Behaviour: `[Purchase] allow_exp=0` (do not force an expiry date on a purchase line), `[Purchase] shortcoming_order`, `Branches_shortcoming_order` and `[Purchase] order_column_order` are the saved layouts for the order screen, and `[Purchase] column_order` / `column_visible` (24 entries) is the purchase grid layout. `[Purchase] order_column_order` with 20 entries is the order grid. [V keys]

The import screen reads the `buy_bill_temp` XML: `code, count, date, bouns, sale, d_q, d_n, disc_q, disc_n1, disc_n2, buy` - exactly the fields above. [V]

### 4.5 Purchase return (return to supplier)

**Type:** large window, header + grid, opened from the purchase bill or standalone. [I]

`Back_purchase_header` (11): `back_purchase_id, store_id, vendor_id, total, class, bill_number, gf_id, product_number, notes, insert_uid, insert_date`.
`Back_purchase_details` (11): `details_id, back_purchase_id, product_id, counter_id, amount, exp_date, sell_price, buy_price, tax_price, insert_uid, insert_date`.
Branch variants add `branch_id` and, on the detail, `unit_id` and `unit_ch` - so the branch edition returns in a chosen unit. [V]

Fields: supplier, warehouse, original bill number, per line product + lot + expiry + quantity + buy price + tax, header total. The money side is `gf_id` into `Gedo_Financial`. [V columns, I flow]

Report family: `total_buy_return_rpt`, `product_ret_buy_history_rpt`. [V]

### 4.6 Purchase order (order to supplier)

**Type:** grid screen (list) plus a popup editor. [I]

`Order_header` (6): `order_id, order_class, vendor_id, product_number, insert_uid, insert_date`.
`Order_details` (6): `details_id, order_id, product_id, amount, insert_uid, insert_date`.
`Branch_order_header` (14) / `Branch_order_details` (16) are the inter-branch order pair, with `from_branch_id`, `from_store_id`, `to_branch_id`, `to_store_id`, `total_sell_price`, `total_buy_price`, `is_open`, and on the detail `unit_id`, `vendor_id`, `tax_price`, `unit_change`. [V]

So there are two order screens: **vendor order** (product + quantity only, matching the `order_bill_temp` XML with just `code` and `count`) and **branch order** (a real transfer request with prices and an open/closed flag). [V for the tables and XML, I for the two screens]

Reports: `order_buy_rpt`, `branch_order_rpt`, `branch_order_print_recit_rpt`. [V]

### 4.7 Opening stock (first-time stock entry)

**Type:** large window, header + grid, used once per warehouse at go-live. [I]

`Start_stock_header` (10): `sstock_id, store_id, product_number, total_bill, cashier_id, notes, insert_uid, insert_date, update_uid, update_date`.
`Start_stock_details` (16): `details_id, sstock_id, product_id, counter_id, exp_date, amount, sell_price, buy_price, gain_price, tax_price, unit_id, unit_change, insert_uid, insert_date, update_uid, update_date`. [V]

Grid columns are the detail columns; the totals strip shows `product_number` and `total_bill`. The import screen reads `start_stock_temp` XML (`code`, `count`). Report: `Start_stock_details_rpt`. [V]

### 4.8 Stock adjustment and stock count

**Type:** grid screen with a popup editor per line; the count screen is a full-window grid. [I]

Three tables, three purposes:

* `Product_amount_update` (17) - a manual adjustment document: `old_amount`, `new_amount`, `old_exp_date`, `new_exp_date`, `sell_price`, `tax_price`, `buy_price`, `store_date`, `vendor_id`, `product_unit`, `notes`. This is the "edit the quantity of a lot" screen. [V]
* `Product_amount_reg_update` (18) - the same plus `paru_id`, the parent document id, i.e. a batch count saved as one document with many lines. This is the periodic stock count. [V]
* `Product_amount_Change` (16) - the journal every movement writes: `old_amount`, `new_amount`, `form_type`, `form_notice`, `in_type`, `vendor_id`, prices, `exp_date`. `form_type` names the screen that caused the move. [V]

Reports: `print_stock_rpt`, `print_unupdated_stock_rpt`, `product_stock_update_rpt`, `product_stock_reg_update_rpt`, `product_changes_rpt`. [V]

### 4.9 Stock transfer (store to store, branch to branch)

**Type:** large window, header + grid. [I]

`Store_convert_header` (9): `store_convert_id, from_store_id, to_store_id, total_sell_price, total_buy_price, product_number, notes, insert_uid, insert_date`.
`Store_convert_details` (11): `details_id, store_convert_id, product_id, counter_id, amount, exp_date, unit_id, sell_price, buy_price, insert_uid, insert_date`. [V]

`Branches_convert_header` (12) / `Branches_convert_details` (16) add `from_branch_id`, `to_branch_id`, `is_open` (a transfer is open until the receiving branch confirms) and, on the detail, `vendor_id`, `tax_price`, `unit_change`. [V]

Report: `store_convert_rpt`, `branch_history_rpt`. [V]

### 4.10 Shortage / reorder list

**Type:** grid screen, editable quantities. [I]

`Shortcoming` (12): `id, class, product_id, general, notes, store_id, vendor_id, amount, insert_uid, insert_date, update_uid, update_date`.
`Branches_shortcoming` (13) adds `branch_id`. [V]

`general` is the flag that puts an item on the general (all-branch) shortage list rather than one branch's. `[General] shortcoming_days=5` and `[Sales] shortcoming2=2` are the horizons that decide which items appear. The grid then feeds the purchase order screen. [V keys, I flow]

Reports: `shortcoming_rpt`, `shortcoming_store_rpt`, `branches_shortcoming_rpt`, `Branches_short_stock_rpt`. [V]

### 4.11 Price change

**Type:** popup per product, plus a grid of pending changes. [I]

`Product_price_change` (12): `price_change_id, store_id, product_id, counter_id, old_buy_price, old_tax_price, new_buy_price, new_tax_price, product_amount, unit_id, insert_date, insert_uid` - a price change applied to a specific lot.
`Product_Changes` (15): `product_change_id, product_id, class, sell_price_old, buy_price_old, tax_price_old, unit1_2_old, unit1_3_old, sell_price, buy_price, tax_price, unit1_2, unit1_3` - the master-price change log, including the unit conversion factors.
`Product_online_Changes` (15) is the same log for the online price list (`Products_online`). [V]

### 4.12 Cash drawer / shift close

**Type:** large window with a counted-cash grid and a difference block; ends in a printed close slip. [I]

`Cash_disk_close` (13) / `Branches_Cash_disk_close` (14). [V]

| What the user sees | Column | Type |
| --- | --- | --- |
| Close id (the session every bill points at through `cashier_disk_id`) | `cdc_id` | int |
| Cash box / drawer | `cdc_cash_id` -> `Cash_depots.cash_depot_id` | int |
| Cashier | `cdc_emp_id` | int |
| Shift start time | `cdc_shift_start_time` | datetime |
| Opening float | `cdc_start_cash` | decimal(18,4) |
| Expected cash in the drawer (system) | `cdc_curr_cash` | decimal(18,4) |
| Counted cash (typed by the cashier) | `cdc_act_cash` | decimal(18,4) |
| Cash handed over to | `cdc_to_emp_id` | int |
| Financial close voucher | `cdc_fcs_id` -> `Gedo_Financial.gf_id` | int |
| Transferred value | `cdc_trans_value` | decimal(18,4) |
| Notice / difference note | `cdc_notice` | nvarchar |
| Audit | `insert_uid`, `insert_date` | int / datetime |

The difference is `cdc_act_cash - cdc_curr_cash` **[I]**; `DF_Branches_Cash_disk_close_cdc_fcs_id` and `DF_CBranches_Cash_disk_close_cdc_trans_value` show that both the voucher link and the transferred amount default to 0 in the catalog. [V]

Reports: `cash_disk_rpt`, `cash_disk_close_rpt`, `cash_disk_close_cashire_rpt`, `cash_disk_close_cashire_network_rpt` (a version that splits network/card money from cash), `sales_unsaved_bill_rpt` (bills left parked at close). [V]

### 4.13 Income / expense voucher (the "Gedo" ledger)

**Type:** popup form with a small grid; every money movement in the program lands here. [I]

`Gedo_Financial` (16): `gf_id, gf_code, gf_gedo_type, gf_value, gf_from_type, gf_from_id, gf_to_type, gf_to_id, gf_notes, gf_computer, gf_actual_cashier, gf_form_type, insert_uid, insert_date, update_uid, update_date`. [V]

| Field | Column | Type |
| --- | --- | --- |
| Voucher code | `gf_code` | int |
| Voucher type (income / paid) | `gf_gedo_type` | int |
| Value | `gf_value` | decimal(18,4) |
| From (party type + id: cash box, bank, customer, vendor, employee, branch) | `gf_from_type`, `gf_from_id` | int, int |
| To (party type + id) | `gf_to_type`, `gf_to_id` | int, int |
| Notes | `gf_notes` | nvarchar |
| Machine it was rung on | `gf_computer` | nvarchar |
| Actual cashier | `gf_actual_cashier` | int |
| Which screen created it | `gf_form_type` | int |

The party detail lines live in `Gedo_customers`, `Gedo_Vendors`, `Gedo_employee`, `Gedo_branches`, `Gedo_installment`, each with `gf_id`, `Flag`, `*_type`, the party id, `*_for_him`, `*_for_me` and `total`. [V]

`[Gedo] income_disk=1, paied_disk=1, sh_total=0, income_bank=3, paied_bank=3` in `setting.ini` choose the default cash box and bank accounts for income and paid vouchers. [V keys]

Reports: `income_money_rpt`, `income_check_rpt`, `money_status_rpt`, `gedo_financial_dialy_rpt`, `total_income_paied_rpt`, `total_income_paied_diag_rpt`, `treasury_rpt`, `treasury_history_rpt`. [V]

### 4.14 Cheques

**Type:** grid with a popup editor. [I]

`Checks` (17): `ch_id, gf_id, Flag, out_in, ch_number, ch_date_created, ch_valid_date, ch_status, ch_status_change_date, ch_expenses, name, cashed, gf_id_cash, insert_uid, insert_date, update_uid, update_date`. [V]

`out_in` = incoming/outgoing, `ch_status` + `ch_status_change_date` = collected / bounced / endorsed, `cashed` = realised, `gf_id` and `gf_id_cash` = the two vouchers (receipt and cash-in). [V columns, I meaning]

### 4.15 Money transfer between branches

**Type:** large window, header + amount. [I]

`Branch_money_convert` (11): `branch_money_id, from_branch_id, from_cash_id, to_branch_id, to_cash_id, class, amount, notes, is_open, insert_uid, insert_date`.
`Branch_money_order` (12): the same plus `bill_id`. [V]

Report: `Branch_money_convert_rpt`. [V]

### 4.16 Master-data screens (one line each - they are not this chunk's focus)

| Screen | Table | Columns | Notable |
| --- | --- | --- | --- |
| Products | `Products` | 61 | 15 spare internal codes (`product_int_code1..15`), 3 units + 2 conversion factors, `unit2_sell_price` / `unit3_sell_price` + `sell_clause`, `product_allow_disc` / `product_max_disc`, `amount_zero` |
| Customers | `Customer` | 31 | credit limit `customer_max_money`, running balance `customer_current_money`, pay rate, insurance code, area, sales rep, contract |
| Suppliers | `Vendor` | 27 | limit, balance, four contact roles (area manager, delivery, collection) |
| Employees | `Employee` | 46 | login `username`/`pass`, discount caps, permission flags, commissions, salary |
| Permissions | `EMP_CONTROL` | 188 | `emp_id` + 187 flag columns named `A..A9, B..B28, ...` - one flag per UI control |
| Branches | `Branches` | 51 | IPs, server flag, 20 `rep_last_*` sync pointers |
| Company / print identity | `co_inf` | 41 | receipt header and footer text, logo, barcode type/size, `no_decimal`, `no_exp`, `auto_unsaved` |
| Warehouses | `Stores` / `Branches_stores` | 8 / 10 | code, names, active |
| Cash boxes and banks | `Cash_depots` / `Co_bank` | 12 / 10 | current money per box, bank account number |

---

## 5. Reports opened from these screens

Everything below is a Crystal class in namespace `Stock_pharmacy`, compiled into `e-Stock.exe`, and rendered in a `CrystalReportViewer` window. Two facts are **[V]**: the class exists, and the tables/columns listed are the ones that table really has. The **column list, the totals row and its position are [I]** - there is no `.rpt` file anywhere in the repo, so the layouts cannot be read.

Display conventions across all of them **[V for the mechanism, I for which report uses which]**:

* `popup viewer` - a Crystal viewer window opens with preview, page navigation, zoom, print and Excel export (the program ships Excel interop and `Microsoft.Vbe.Interop`).
* `direct print` - a receipt/label layout goes straight to the printer named in `[Print]`; `ask_print=0` means no dialog. Receipt layouts are the `sale_print_cashier*` family on `POS-80C`; labels are the `barcode*` family on `Xprinter XP-235B`.
* `grid` - a plain on-screen list inside the report window with a totals row at the bottom.

### 5.1 Sales

| Report class | What the user gets [I] | Columns drawn from [I] | Totals row | Display |
| --- | --- | --- | --- | --- |
| `sale_print_cashier_rpt` | The till receipt, 80 mm | `Sales_header.bill_number, bill_date, cust_name, total_bill_net, bill_cash, money_change`; lines from `Sales_details` (`product_id, amount, sell_price, disc_money, total_sell`); header/footer text from `co_inf.s_intro, s_co_name, s_co_tel, s_finish` | Yes - item count, discount, net, paid, change at the foot of the receipt | direct print |
| `sale_print_cashier_2_rpt` ... `_9_rpt` | Eight alternative receipt layouts (different paper widths and layouts, chosen by `[Print] print_bill_a4_type` and `print_uses`) | same data as above | same | direct print |
| `sale_print_cashier_a4_rpt`, `_a4_2` ... `_a4_13` | A4 invoice layouts for customers who want a full invoice | header + lines + `customer_contracts` discount fields | Yes, at the foot of the line table | popup / A4 print |
| `sale_print_cashier_bill_sys_rpt` | Receipt with the system bill number prominent | as receipt | Yes | direct print |
| `r_sale_print_cashier_rpt` | Return (credit-note) receipt | `back`, `back_amount`, `back_price`, `back_gf_id` columns | Yes | direct print |
| `sales_bill_rpt` | List of bills for a date range | `bill_number, bill_date, customer_id/cust_name, cashier_id, product_number, total_bill_net, bill_cash, network_money` | Yes - count of bills, sum of net, cash, network at the bottom | popup viewer |
| `sales_bill_product_rpt` | Bills exploded to lines | adds `product_id, amount, sell_price, disc_per, disc_money, total_sell` | Yes, per bill and a grand total | popup viewer |
| `sales_daily_rpt` | Daily sales summary | `bill_date` grouped by day, `total_bill_net`, `total_disc_money`, `product_number` | Yes - one total per day plus a grand total | popup viewer |
| `sales_daily_emp_class_rpt` | Daily sales split by cashier and bill class | `cashier_id`, `sale_class`, date | Yes per group | popup viewer |
| `sales_daile_emp_rpt` | Same, per employee only | `cashier_id`, date | Yes | popup viewer |
| `sales_emp_total_month_rpt` | Monthly total per employee | `cashier_id`, month of `bill_date` | Yes | popup viewer |
| `sales_product_rpt` | Sales per product | `product_id`, `amount`, `sell_price`, `total_sell`, cost from `buy_price` | Yes - quantity and value at the bottom | popup viewer |
| `sales_total_rate_rpt` | Sales ranked by product or group | product/group + share | Yes | popup viewer |
| `sales_visa_rpt` | Card/network sales only | `network_money`, `network_id`, `bill_date` | Yes | popup viewer |
| `sales_unsaved_bill_rpt` | Bills parked in `Sales_header_Temp` / `Sales_details_Temp` | temp header + lines | Yes | popup viewer |
| `sales_daily_delivery_rpt` | Delivery sales per day | `Sales_delivery_header` money block | Yes | popup viewer |
| `r_sales_rpt`, `r_sales_gen_rpt`, `r_sales_bill_product_rpt` | Returns: list, summary, per product | `back*` columns of the sales tables | Yes | popup viewer |
| `cust_sales_rpt` | Sales per customer | `customer_id`, totals, `customer_current_money` | Yes | popup viewer |
| `company_sale_rpt` | Sales per company (manufacturer) | `Products.company_id` joined | Yes | popup viewer |
| `sale_buy_total_rpt` | Sales value against purchase cost | `total_sell` vs `buy_price` | Yes - margin at the bottom | popup viewer |
| `buy_per_sale_rpt` | Purchase-to-sale ratio per product | product, bought qty, sold qty | Yes | popup viewer |
| `sale_bill_cust_com_rpt`, `sale_bill_cust_com_rpt2`, `sale_bill_product_cust_com_rpt`, `sale_contarct_disc_cust_com_rpt` | Contract/insurance settlements: what the customer pays, what the company pays | `customer_disc_per`, `major_customer_part`, `contract_id` | Yes | popup viewer |
| `Branches_sales_product_rpt` | Sales per product per branch | `branch_id` + product | Yes | popup viewer |

### 5.2 Purchases and purchase returns

| Report class | What the user gets [I] | Columns drawn from [I] | Totals row | Display |
| --- | --- | --- | --- | --- |
| `purchase_header_rpt` | Purchase bills for a range | `bill_number, bill_date, vendor_id, total_bill, bill_disc_money, bill_tax, total_back, total_after_back` | Yes - totals at the foot | popup viewer |
| `purchase_details_rpt` | Purchases exploded to lines | adds `product_id, amount, bouns, buy_price, tax_price, exp_date` | Yes per bill + grand total | popup viewer |
| `Branches_purchase_details_rpt` | Same with `branch_id` | as above + branch | Yes | popup viewer |
| `order_buy_rpt` | Purchase orders and what is still open | `Order_header` + `Order_details` | Yes | popup viewer |
| `total_buy_return_rpt` | Purchase returns | `Back_purchase_header.total`, detail lines | Yes | popup viewer |
| `product_buy_history_rpt` | One product's purchase history | `buy_price`, `amount`, `vendor_id`, `bill_date` over time | No total row (a history) | popup viewer |
| `product_ret_buy_history_rpt` | One product's return history | `Back_purchase_details` | No | popup viewer |
| `product_buy_number_rpt` | Quantities bought per product | `amount`, `bouns` | Yes | popup viewer |
| `product_buy_tax_rpt` | Tax paid per product | `tax_price`, `co_tax_price` | Yes | popup viewer |
| `product_buy_bouns_rpt` | Bonus quantities received | `bouns` | Yes | popup viewer |
| `t_buy_gen_rpt`, `t_sale_gen_rpt` | General purchase / sales ledger | header tables | Yes | popup viewer |

### 5.3 Stock

| Report class | What the user gets [I] | Columns drawn from [I] | Totals row | Display |
| --- | --- | --- | --- | --- |
| `print_stock_rpt` | Current stock, the main inventory report | `Product_Amount`: product, store, `amount`, `buy_price`, `sell_price`, `exp_date` | Yes - quantity and value at the bottom | popup viewer |
| `print_unupdated_stock_rpt` | Lots never touched since a date | `Product_Amount.Product_update`, `Product_update_date` | Yes | popup viewer |
| `product_stock_update_rpt` | Manual adjustments | `Product_amount_update` old/new pairs | Yes | popup viewer |
| `product_stock_reg_update_rpt` | Periodic count documents | `Product_amount_reg_update` | Yes | popup viewer |
| `product_changes_rpt` | Quantity movement journal | `Product_amount_Change`: `old_amount`, `new_amount`, `form_type`, `form_notice` | No | popup viewer |
| `store_product_rpt` | Stock per warehouse | `store_id` + product | Yes | popup viewer |
| `store_product_total_amount_rpt` | Stock value per warehouse | `amount * buy_price` per store | Yes - value per store | popup viewer |
| `store_convert_rpt` | Transfers between warehouses | `Store_convert_header` + details | Yes | popup viewer |
| `shortcoming_rpt` | Reorder list | `Shortcoming` product, `amount`, `vendor_id` | Yes | popup viewer |
| `shortcoming_store_rpt` | Reorder list per warehouse | + `store_id` | Yes | popup viewer |
| `branches_shortcoming_rpt`, `Branches_short_stock_rpt`, `Branches_over_stock_rpt` | Shortage and overstock per branch | `Branches_shortcoming`, `Branches_Product_Amount` | Yes | popup viewer |
| `product_exp_rpt`, `product_exp_rpt2` | Expiry report (`exp_allarm=4` months) | `exp_date`, `amount` | Yes | popup viewer |
| `product_notsales_amount_rpt` | Stock that has not sold | product + last sale from `Sales_details` | Yes | popup viewer |
| `product_unit_chang_rpt` | Unit conversion changes | `Product_Changes.unit1_2/1_3` old vs new | No | popup viewer |
| `Start_stock_details_rpt` | Opening stock sheet | `Start_stock_details` | Yes | popup viewer |
| `Products_print_rpt`, `Products_rpt`, `Products_not_active_rpt` | Product cards / lists | `Products` 61 columns | Sometimes | popup viewer |
| `product_vendor_rpt`, `product_vendor_prices_rpt` | Vendor price list | `Product_Vendor` prices per vendor | Yes | popup viewer |
| `group_product_rpt`, `company_product_rpt`, `product_description_rpt`, `product_Sites_rpt` | Groupings by group / company / dosage form / site | `Product_groups`, `Companys`, `Product_description`, `Sites` | Yes | popup viewer |
| `product_history_rpt`, `product_sales_history_rpt` | One product's card | sales + purchase + adjustment history | No | popup viewer |

### 5.4 Cash and the ledger

| Report class | What the user gets [I] | Columns drawn from [I] | Totals row | Display |
| --- | --- | --- | --- | --- |
| `cash_disk_rpt` | Drawer activity | `cashier_disk_id`, bills and vouchers of the session | Yes | popup viewer |
| `cash_disk_close_rpt` | Shift close slip | `Cash_disk_close`: start, expected, counted, difference, handed to | Yes - difference at the foot | popup / printed slip |
| `cash_disk_close_cashire_rpt` | Close slip per cashier | + `cdc_emp_id` | Yes | popup |
| `cash_disk_close_cashire_network_rpt` | Close slip splitting cash from card money | + `Sales_header.network_money` | Yes | popup |
| `treasury_rpt`, `treasury_history_rpt` | Treasury position and movement | `Gedo_Financial` + `Cash_depots.cash_depot_current_money` | Yes | popup viewer |
| `income_money_rpt` | Income and expense vouchers | `gf_gedo_type, gf_value, gf_from_type/id, gf_to_type/id, gf_notes` | Yes | popup viewer |
| `income_check_rpt` | Cheques received and paid | `Checks` | Yes | popup viewer |
| `money_status_rpt` | Money position by cash box / bank | `Cash_depots`, `Co_bank`, `Account_Tree` | Yes | popup viewer |
| `gedo_financial_dialy_rpt` | Daily ledger | `Gedo_Financial` grouped by day | Yes per day | popup viewer |
| `total_income_paied_rpt`, `total_income_paied_diag_rpt` | Income vs paid summary / chart | `gf_gedo_type`, `gf_value` | Yes | popup viewer |
| `Dividends_paied_rpt` | Dividends paid | `Gedo_Dividends_paied` | Yes | popup viewer |
| `bank_accounts_rpt`, `bank_state_rpt` | Bank accounts and their balance | `Co_bank`, `Cash_depots.account_number` | Yes | popup viewer |
| `Tuning_accounts_rpt` | Manual account adjustments | `Tuning_accounts` + reason | Yes | popup viewer |
| `installment_history_rpt` | Instalment schedules and payments | `installment`, `installment_state` | Yes | popup viewer |
| `Branch_money_convert_rpt` | Money moved between branches | `Branch_money_convert` | Yes | popup viewer |

### 5.5 Label layouts (24 classes)

`barcode_4_17`, `barcode_6_24`, `barcode6_24`, `barcode6_24_1`, `barcode_Xprinter_1/2/3/128`, `barcode_bixolon_01/1/2/3/4`, `barcode_zebra`, `barcode_zebra_01/2/3/4/5/6/7`, `barcode_intermec_38_25_2_1`, plus `Xprinter_product_doses` and `bixolon_product_doses`. Each is a label layout; the data comes from `barcode_temp` (`co_name1..6`, `barcode1..6`, `name1..6`, `code1..6`, `exp1..6`, `sell1..6` - six labels per sheet). `[Print] barcode=Xprinter XP-235B`, `barcode_font=10`, `barcode_hight=1500`, `z_barcode=1` and `co_inf.bar_type` / `bar_size` pick the layout and the size. [V]

---

## 6. Settings that change what these screens do

All from `E-Stock/setting.ini` [V]:

| Key | Value | Effect on the screens |
| --- | --- | --- |
| `[Database] Server` | `26.207.148.215` | SQL Server the tills connect to |
| `[General] store` / `sale_store` | 1 / 1 | Warehouse selection is on; selling is tied to a warehouse |
| `[General] exp_allarm` | 4 | Expiry warning horizon in months |
| `[General] ch_allarm` | 0 | Cheque alarm off |
| `[General] shortcoming_days` | 5 | Shortage horizon in days |
| `[General] news` | 1 | News bar enabled (`News_bar` table) |
| `[Sales] cash_disk` / `cash_drawer` | 1 / 0 | Drawer session tracked, drawer hardware off |
| `[Sales] r_sales_d` | 30 | Return window in days |
| `[Sales] last_unit_warn` | 1 | Warn on the last unit of a lot |
| `[Sales] amount_alarm`, `money_change`, `buy_warn` | 1, 1, 1 | Amount check, change calculator, below-cost warning |
| `[Sales] bill_count` | 10 | How many parked bills are kept |
| `[Sales] column_order` / `column_visible` | 19 of 22 | Saved sales-grid layout |
| `[Sales] shortcoming2` | 2 | Second shortage horizon |
| `[Sales] print_sell` | 1 | Print the receipt at save |
| `[Sales] msg`, `exp_msg` | 1, 1 | On-screen messages and expiry messages |
| `[Purchase] allow_exp` | 0 | Purchase line does not force an expiry date |
| `[Purchase] column_order` / `order_column_order` / `shortcoming_order` | 24 / 20 / 19 entries | Saved purchase, order and shortage grid layouts |
| `[Buy_Sale] buy_column_order`, `sale_column_order` | 22 / 16 entries | A second, simpler buy/sale grid pair |
| `[Products] product_lang`, `search_lang`, `insert_product_lang`, `auto_search` | 0, 0, 0, 1 | Arabic entry/search, search-as-you-type |
| `[Print] print_sale`, `barcode`, `report` | `POS-80C`, `Xprinter XP-235B`, `Microsoft Print to PDF` | Receipt, label and report printers |
| `[Print] ask_print`, `print_bill_a4_type`, `print_uses`, `print_details`, `z_barcode`, `barcode_font`, `barcode_hight` | 0, 3, 1, 0, 1, 10, 1500 | Print behaviour and label geometry |
| `[Gedo] income_disk`, `paied_disk`, `sh_total`, `income_bank`, `paied_bank` | 1, 1, 0, 3, 3 | Default cash box / bank for income and paid vouchers |

`co_inf` carries the rest of the print identity: `s_intro`, `s_co_name`, `s_co_tel`, `s_finish` (the receipt header and footer text), `s_print_type`, `s_cust`, `s_emp`, `num_of_copy`, `logo`, `mini_money` (minimum bill), `no_decimal`, `no_exp` (hide decimals / hide expiry on print), `auto_unsaved` (auto-park a bill), `online_product_id`, `product_price_update_id`, `product_update_id` (the online price list cursors). [V]

---

## 7. Coverage and gaps

**Covered in this file**

* Program identity, packaging, runtime and database facts. [V]
* The three-layer data model (base / branch overlay / change log), the sync pointers, the lot model, the temp-bill model and the three XML import formats. [V]
* A reconstructed menu tree. [I for captions, V for the modules behind them]
* 15 transaction screens with every field mapped to its table and column, plus the grid, the totals strip and the behaviours the columns imply.
* 68 report entries (117 report classes in the assembly, 24 of them label layouts) tied to these screens, with the data they draw on and where their totals sit. [V for the classes and columns, I for layout]
* The configuration keys that change the screens. [V]

**Gaps, and why**

1. **No screen text.** SmartAssembly-protected assembly, ~1.1 KB of user strings for 10,704 methods. Menu captions, button labels, grid headers and message boxes cannot be read. Everything visual in this file is a reconstruction from data shape. The only reliable way to close this is to run the program against a copy of `stock_Data.MDF` on a Windows box.
2. **No column types.** Table and column names and order came out of the catalog; type codes did not. All types here are inferred from naming and from the number of decimals in the XML samples.
3. **No report layouts.** No `.rpt` in the repo. Report columns, grouping and totals position are inferred from the source table.
4. **Not verified at runtime.** Nothing in this file was executed: no bill was rung, no report was previewed. The 15 screens are described from the tables they write, not from observed behaviour.
5. **Deliberately out of scope:** the reporting layer in depth (`rep2.md`), master-data screens beyond the one-line table above, the online/price-list sync, the instalment module and the payroll tables.
