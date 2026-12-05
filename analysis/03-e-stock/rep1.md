# E-Stock (e-Stock.exe) - reports: sales, purchases, stock & expiry

Chunk owner: the sales, purchase and stock/expiry reporting of the E-Stock pharmacy program in `drehabtarif/all_system`. The sibling chunk `rep2.md` owns accounts, cash, customer/supplier balances and profit reports.

Evidence base: `E-Stock/e-Stock/e-Stock.exe` (22.4 MB, .NET WinForms, assembly `e-Stock` 1.0.0.0, SmartAssembly-protected), `E-Stock/e-Stock/e-Stock-MS.dll` (native guard DLL, no business logic), `E-Stock/stock_Data.MDF` (27.4 MB SQL Server database, created on SQL Server 2000 format 539 and upgraded to SQL Server 2008 format 655), `E-Stock/setting.ini`, and the three XML samples under `E-Stock/buy_bill_temp`, `E-Stock/order_bill_temp`, `E-Stock/start_stock_temp`.

How to read the tags (same convention as rep2):

* **[V]** verified. Read directly out of a repo file: a type name in the assembly metadata, a row in the database catalog recovered from `stock_Data.MDF`, a key in `setting.ini`, or a tag in an XML sample.
* **[I]** inferred. Deduced from a verified name, the recovered column set, or the program's configuration. Plausible, not proven.

Two hard limits, stated once (identical to rep2's, confirmed independently in this chunk):

1. **No `.rpt` layouts exist in the repo.** `e-Stock.exe` embeds only two resources, both SmartAssembly protector blobs (`{z}` container, contents compressed/encrypted). Exact report column order, grouping bands and totals placement inside a printed report are therefore **[I]** unless a database view pins them down.
2. **UI text is encrypted.** Strings and control names are obfuscated, so Arabic screen titles and grid headers cannot be read from the binary. Screens are described from verified report class names, verified configuration keys and verified database columns.

---

## 1. What the report layer is made of

| Fact | Value | Tag |
| --- | --- | --- |
| Report engine | Crystal Reports for .NET 13 (`CrystalDecisions.CrystalReports.Engine`, `CrystalDecisions.Windows.Forms` viewer) | [V] |
| Report classes | 120 `Stock_pharmacy` report classes (`*_rpt`, `*_rpt2`, `*_rep`) in `e-Stock.exe`, of which **94 belong to this chunk** (48 sales incl. 18 receipt layouts, 18 purchase, 28 stock/expiry), the remaining 26 to rep2 | [V] |
| Label printing | 29 more `Stock_pharmacy` classes for barcode/label printers (Zebra, Xprinter, Bixolon, Intermec layouts + product-dose labels) | [V] |
| Display pattern | one Crystal `ReportClass` per report shown through the Crystal Windows Forms viewer, then printed or exported; `Microsoft.Office.Interop.Excel` is referenced, so Excel export exists | [V engine / I pattern] |
| Receipt printer | `POS-80C` (`[Print] print_sale`) | [V] |
| Label printer | `Xprinter XP-235B` (`[Print] barcode`) | [V] |
| Report printer | `Microsoft Print to PDF` (`[Print] report`) — a workstation default | [V] |
| Sales report default window | `r_sales_d=30` days (`[Sales]`) | [V] |
| Expiry alarm horizon | `exp_allarm=4` (months, [I]) (`[General]`) | [V key / I unit] |
| Shortcoming horizon | `shortcoming_days=5` (`[General]`) | [V] |
| Bill print behavior | `ask_print=0` (prints without dialog), `print_bill_a4_type=3`, `print_details=0`, `print_uses=1`, `num_of_copy` in `co_inf` | [V] |
| Database server | `26.207.148.215` (`[Database] Server`) — reports run against a shared network SQL Server, not a local file | [V] |
| Grid column customization | `[Sales] column_order` (19 positions), `[Purchase] column_order` (22), `order_column_order` (19), `shortcoming_order` (19), `Branches_shortcoming_order` (19), `[Buy_Sale] buy_column_order` (22) / `sale_column_order` (16), each with a matching `*_visible` mask — users can reorder and hide columns in every transaction grid, and the grids behind reports inherit this | [V] |

---

## 2. Sales reports

### 2.1 Sales report inventory

`r_` prefix = sales **returns** (مرتجع) [I]. `t_` prefix = totals/general [I]. "emp" = employee/cashier, "class" = sale class (`Sale_classes`).

| # | Report class [V] | What it shows [I] | Display [I] |
|---:|---|---|---|
| 1 | `sales_daily_rpt` | Daily sales journal: bills of a day/date range with totals | Viewer popup, print |
| 2 | `sales_daile_emp_rpt` | Daily sales per employee (cashier) | Viewer popup, print |
| 3 | `sales_daily_emp_class_rpt` | Daily sales per employee split by sale class | Viewer popup, print |
| 4 | `sales_daily_delivery_rpt` | Daily sales for delivery orders (uses `delivery_man_id`, `ticket_*`) | Viewer popup, print |
| 5 | `sales_emp_total_month_rpt` | Employee sales totals per month | Viewer popup, print |
| 6 | `sales_product_rpt` | Product sales (qty and value per product over a period) | Viewer popup, print |
| 7 | `sales_bill_rpt` | One full invoice reprint (header + lines) | Viewer popup, print |
| 8 | `sales_bill_product_rpt` | Lines of a selected bill / products per bill | Viewer popup, print |
| 9 | `sales_total_rate_rpt` | Sales totals with ratios (share/percentage per group) | Viewer popup, print |
| 10 | `sales_visa_rpt` | Card sales (uses `Sales_header.network_id`, `network_money`) | Viewer popup, print |
| 11 | `sales_unsaved_bill_rpt` | Suspended/unsaved bills (`Sales_header_Temp`/`Sales_details_Temp`; `co_inf.auto_unsaved` exists) | Viewer popup, print |
| 12 | `t_sale_gen_rpt` | General sales totals (period summary) | Viewer popup, print |
| 13 | `sale_buy_total_rpt` | Sales total vs purchase total (overlap with rep2's profit chunk; listed here because it is a sales report) | Viewer popup, print |
| 14 | `company_sale_rpt` | Sales grouped by drug company (`Companys`) | Viewer popup, print |
| 15 | `Branches_sales_product_rpt` | Product sales across branches (`Branches_sales_*` mirror tables) | Viewer popup, print |
| 16 | `cust_sales_rpt` | Sales per customer | Viewer popup, print |
| 17 | `cust_product_rpt` | Products bought per customer | Viewer popup, print |
| 18 | `cust_history_rpt` | Customer purchase history | Viewer popup, print |
| 19 | `sale_bill_cust_com_rpt` | Invoice print including customer + company data | Print (A4/POS) |
| 20 | `sale_bill_cust_com_rpt2` | Variant of the above (second layout) | Print (A4/POS) |
| 21 | `sale_bill_product_cust_com_rpt` | Invoice lines with customer + company data | Print (A4/POS) |
| 22 | `sale_contarct_disc_cust_com_rpt` | Contract discount per customer (`customer_contracts`, `Customer.cust_contract_id`, `contract_id` on bills) | Viewer popup, print |
| 23 | `product_sales_history_rpt` | One product's sales history (every bill line for a product) | Viewer popup, print |
| 24 | `product_notsales_amount_rpt` | Slow movers: products with stock but no sales in the period (joins `Product_Amount` against `Sales_details`) | Viewer popup, print |
| 25 | `buy_per_sale_rpt` | Purchase-vs-sale comparison per product (name ambiguous; "buy per sale" ratio) | Viewer popup, print |
| 26 | `r_sales_rpt` | Sales returns journal | Viewer popup, print |
| 27 | `r_sales_gen_rpt` | General returns totals | Viewer popup, print |
| 28 | `r_sales_bill_product_rpt` | Returned lines per bill | Viewer popup, print |
| 29 | `cust_r_gen_rpt` | Customer returns, general | Viewer popup, print |
| 30-47 | `sale_print_cashier_rpt`, `sale_print_cashier_2_rpt` ... `sale_print_cashier_9_rpt`, `sale_print_cashier_bill_sys_rpt`, `sale_print_cashier_a4_rpt`, `sale_print_cashier_a4_2_rpt`, `_a4_3`, `_a4_4`, `_a4_5`, `_a4_7`, `_a4_13`, `r_sale_print_cashier_rpt` | 18 receipt/invoice print layouts: POS-80C thermal receipts (`cashier` series), A4 invoice layouts (`a4` series, selected by `print_bill_a4_type=3`), one "bill system" layout, one return-receipt (`r_sale_print_cashier_rpt`) | Direct print, no viewer (`ask_print=0`) |

### 2.2 The sales report screen (what the user sees)

The main sales-report window [I for layout, V for everything it draws on]:

* **Type:** a normal large window (not a popup) with a filter panel on top and a Crystal `CrystalReportViewer` filling the rest, or a viewer popup opened on top of the filter window. [I]
* **Filters [I]:** date-from / date-to (default span = `r_sales_d=30` days [V]), store (`Stores`), cashier/employee (`Employee`; hidden unless `Employee.show_total_sales_report='1'` for the logged-in user [V flag exists]), sale class (`Sale_classes`), customer, sale type cash/credit (`Sales_header.class`, `bill_cash`), and card-only (`network_id`). [I from the columns the reports aggregate]
* **Result:** the Crystal viewer shows the chosen report as a printable document — Arabic RTL, grouped, with a **totals row at the bottom of each group and a grand-total row at the end of the report** [I, standard Crystal layout]; the viewer toolbar offers print (to the `[Print] report` printer [V]) and export (Excel [V reference]).
* **Grid alternative:** transaction grids (sales journal) expose 19 reorderable/hideable columns via `[Sales] column_order` / `column_visible` [V]; the columns correspond to the `Sales_header`/`Sales_details` fields in section 5 [I].

### 2.3 The sales invoice / receipt prints

At bill save (or reprint), one of 17 layouts prints straight to the `POS-80C` [V] without a dialog (`ask_print=0` [V]). Header lines come from `co_inf` (`s_co_name`, `s_co_tel`, `s_intro`, `s_finish` = custom header/footer text, `num_of_copy` copies [V]). The `a4_*` variants are A4 invoice layouts; `print_bill_a4_type=3` picks the active one [V]. Money-change (`money_change=1`) prints paid/change (`Sales_header.money_change` [V]).

---

## 3. Purchase reports

### 3.1 Purchase report inventory

| # | Report class [V] | What it shows [I] | Display [I] |
|---:|---|---|---|
| 1 | `purchase_header_rpt` | Purchase bills journal (headers: vendor, bill no/date, totals) — view `item_purchasing` pins the columns (section 6) | Viewer popup, print |
| 2 | `purchase_details_rpt` | Purchase bill lines (product, qty, bonus, prices, expiry) — also fed by `item_purchasing` | Viewer popup, print |
| 3 | `Branches_purchase_details_rpt` | Purchase lines across branches (`Branches_purchase_*`) | Viewer popup, print |
| 4 | `order_buy_rpt` | Purchase orders (`Order_header`/`Order_details`, temp order XML) | Viewer popup, print |
| 5 | `branch_order_rpt` | Branch transfer orders (`Branch_order_header/details`) | Viewer popup, print |
| 6 | `branch_order_print_recit_rpt` | Branch order receipt printout | Print |
| 7 | `product_buy_history_rpt` | One product's purchase history | Viewer popup, print |
| 8 | `product_ret_buy_history_rpt` | One product's purchase-return history (view `item_return_purchasing`) | Viewer popup, print |
| 9 | `product_buy_bouns_rpt` | Bonus quantities received per product | Viewer popup, print |
| 10 | `product_buy_tax_rpt` | Tax price / tax value per product purchase | Viewer popup, print |
| 11 | `product_buy_number_rpt` | Purchase quantities per product (count-focused) | Viewer popup, print |
| 12 | `total_buy_return_rpt` | Purchase returns totals | Viewer popup, print |
| 13 | `t_buy_gen_rpt` | General purchase totals (period summary) | Viewer popup, print |
| 14 | `buy_per_sale_rpt` | (also listed under sales) purchase-vs-sale comparison | Viewer popup, print |
| 15 | `vendor_rpt` | Supplier list printout (`Vendor`) | Viewer popup, print |
| 16 | `Vendor_data_rpt` | Supplier card/details printout | Viewer popup, print |
| 17 | `vendor_history_rpt` | Supplier purchase history (balance side belongs to rep2) | Viewer popup, print |
| 18 | `product_vendor_rpt` | Vendors per product (`Product_Vendor`) | Viewer popup, print |
| 19 | `product_vendor_prices_rpt` | Vendor price comparison per product (`Product_Vendor.PV_code`, prices, 3 discount tiers) | Viewer popup, print |

### 3.2 The purchase report screen

Same anatomy as sales: filter window → Crystal viewer popup. Purchase-specific filters [I]: vendor (`Vendor`), store, bill class (`Purchase_header.class`, 2 chars: cash/credit/other [I]), date range, and "include returns" (`back`, `total_back`, `total_after_back`). The returns side reads `Back_purchase_header`/`Back_purchase_details` (via view `item_return_purchasing` [V]). Purchase journal grid: 22 reorderable columns (`[Purchase] column_order` [V]); order screen grid: 19 (`order_column_order` [V]).

---

## 4. Stock & expiry reports

### 4.1 Stock/expiry report inventory

| # | Report class [V] | What it shows [I] | Display [I] |
|---:|---|---|---|
| 1 | `product_exp_rpt` | Expiry report: batches expiring within `exp_allarm=4` months (`Product_Amount.exp_date`) | Viewer popup, print |
| 2 | `product_exp_rpt2` | Expiry report, second layout (likely already-expired vs near-expiry split) | Viewer popup, print |
| 3 | `print_stock_rpt` | Current stock printout — view `store_item_qty` pins columns (section 6) | Print/viewer |
| 4 | `print_unupdated_stock_rpt` | Stock rows never refreshed by a stocktake (`Product_Amount.Product_update` flag + `Stores.start_update_date`) | Viewer popup, print |
| 5 | `product_stock_update_rpt` | Manual quantity corrections log (`Product_amount_update`) — view `item_qty_update_report` | Viewer popup, print |
| 6 | `product_stock_reg_update_rpt` | Registered stocktake adjustments (`Product_amount_reg_update`) | Viewer popup, print |
| 7 | `store_product_rpt` | Products per store | Viewer popup, print |
| 8 | `store_product_total_amount_rpt` | Stock value totals per store | Viewer popup, print |
| 9 | `store_convert_rpt` | Inter-store transfers — view `store_convert_report` pins columns | Viewer popup, print |
| 10 | `Branches_over_stock_rpt` | Over-stock items across branches | Viewer popup, print |
| 11 | `Branches_short_stock_rpt` | Under-stock items across branches | Viewer popup, print |
| 12 | `shortcoming_rpt` | Shortage/reorder list (`Shortcoming`), horizon `shortcoming_days=5` | Viewer popup, print |
| 13 | `shortcoming_store_rpt` | Shortage list per store; grid has its own 19-column layout (`shortcoming_order`) | Viewer popup, print |
| 14 | `branches_shortcoming_rpt` | Shortage list across branches (`Branches_shortcoming_order`) | Viewer popup, print |
| 15 | `Start_stock_details_rpt` | Opening-stock entry lines (`Start_stock_*`) | Viewer popup, print |
| 16 | `start_stock_product_rep` | Opening stock per product | Viewer popup, print |
| 17 | `Products_rpt` | Product catalog printout | Viewer popup, print |
| 18 | `Products_print_rpt` | Product catalog, print layout | Print |
| 19 | `Products_not_active_rpt` | Inactive products (`Products.active='0'`) | Viewer popup, print |
| 20 | `product_Sites_rpt` | Products per shelf/site (`Sites`) | Viewer popup, print |
| 21 | `product_description_rpt` | Products per description/category (`Product_description`) | Viewer popup, print |
| 22 | `group_product_rpt` | Products per group (`Product_groups`) | Viewer popup, print |
| 23 | `company_product_rpt` | Products per company (`Companys`) | Viewer popup, print |
| 24 | `product_changes_rpt` | Price/unit change log (`Product_Changes`) — view `item_changes_report` pins columns | Viewer popup, print |
| 25 | `product_unit_chang_rpt` | Unit conversion changes (`product_unit1_2`, `product_unit1_3` old/new) | Viewer popup, print |
| 26 | `product_history_rpt` | Full product movement card (all in/out) | Viewer popup, print |
| 27 | `branch_history_rpt` | Branch sync history | Viewer popup, print |

Plus the **29 barcode/label classes** [V]: `barcode_4_17`, `barcode6_24`, `barcode6_24_1`, `barcode_bixolon_01/_1.._4`, `barcode_intermec_38_25_2_1`, `barcode_Xprinter_1/_2/_3/_128`, `barcode_zebra(_01/_7/_2.._6)`, `zebra_barcode`, `zebra_product_doses`, `Xprinter_product_doses`, `bixolon_product_doses`, `uses_zebra_01/02` — shelf/product label layouts for Zebra, Xprinter XP-235B, Bixolon and Intermec printers, sized by `barcode_font=10`, `barcode_hight=1500`, `z_barcode=1` [V]. They print product name + barcode + price (and dose labels from `Product_Dose`) [I].

### 4.2 The expiry screen

The expiry alarm/report [I for layout, V for data]: a viewer popup (or grid) listing every `Product_Amount` batch whose `exp_date` falls within the alarm window (`exp_allarm=4` [V key, I unit months]), showing product name, store, batch counter (`counter_id`), remaining `amount`, `exp_date`, and buy/sell/tax prices — exactly the `Product_Amount` columns in section 5. Only products with `Products.product_has_expire='1'` are tracked [V flag / I rule].

### 4.3 The shortcoming (reorder) screen

A grid-based window with its own 19-column order/visibility set (`[Purchase] shortcoming_order` [V]): products whose stock fell below threshold within `shortcoming_days=5` [V], rows from `Shortcoming` (class, product, store, vendor, amount, notes, `general` flag) [V columns / I layout]. It feeds the purchase-order screen (`order_column_order` 19 columns [V]).

---

## 5. Data model behind the reports (verified from `stock_Data.MDF`)

Recovered by parsing the SQL Server 2008 system catalog (`sysschobjs`/`syscolpars`) out of the MDF: **107 user tables, 8 views** [V]. Legacy constraint names (`DF_Sales_trans_h_*`, `PK_Pur_trans_d`, ...) [V] show the tables were renamed: `Sales_trans_h→Sales_header`, `Sales_trans_d→Sales_details`, `Pur_trans_h→Purchase_header`, `Pur_trans_d→Purchase_details`, `*_temp→Temp_Purchase_*`, `Store_trans_*→Store_convert_*`, `order_trans_*→Order_*` [V names / I mapping]. The views in section 6 still use the old column identifiers (`pth_`, `ptd_`, `itm_`, `sto_`, `ven_`).

Note: this MDF is a template/deployment copy — the `Products` catalog is fully loaded (~2247 data pages, the national drug database) while transaction tables are nearly empty [V].

### Sales tables

#### `Sales_header` (38 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sales_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `customer_id` | decimal(18,0) |
| 4 | `class` | int |
| 5 | `product_number` | int |
| 6 | `bill_money_befor` | money |
| 7 | `total_bill` | money |
| 8 | `total_after_disc` | money |
| 9 | `total_bill_net` | money |
| 10 | `total_disc_per` | decimal(18,0) |
| 11 | `total_disc_money` | money |
| 12 | `total_product_disc` | money |
| 13 | `customer_disc_per` | decimal(18,0) |
| 14 | `bill_cash` | money |
| 15 | `cashier_id` | varchar(50) |
| 16 | `notes` | varchar(200) |
| 17 | `bill_other_expenses` | money |
| 18 | `gf_id` | decimal(18,0) |
| 19 | `contract_id` | decimal(18,0) |
| 20 | `major_customer_part` | money |
| 21 | `bill_number` | varchar(50) |
| 22 | `back` | char(1) |
| 23 | `bill_date` | datetime |
| 24 | `compu_name` | varchar(150) |
| 25 | `cashier_disk_id` | decimal(18,0) |
| 26 | `insert_uid` | varchar(20) |
| 27 | `insert_date` | datetime |
| 28 | `update_uid` | varchar(20) |
| 29 | `update_date` | datetime |
| 30 | `cust_name` | varchar(75) |
| 31 | `sale_class` | int |
| 32 | `network_id` | decimal(18,0) |
| 33 | `network_money` | money |
| 34 | `money_change` | money |
| 35 | `delivery_man_id` | decimal(8,0) |
| 36 | `ticket_name` | char(100) |
| 37 | `ticket_id` | char(50) |
| 38 | `ticket_num` | char(50) |

#### `Sales_details` (24 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `sales_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `exp_date` | datetime |
| 6 | `amount` | float |
| 7 | `sale_unit_change` | decimal(18,0) |
| 8 | `sale_unit` | int |
| 9 | `sell_price` | money |
| 10 | `buy_price` | money |
| 11 | `disc_money` | money |
| 12 | `disc_per` | decimal(18,3) |
| 13 | `total_sell` | money |
| 14 | `back` | char(1) |
| 15 | `back_amount` | float |
| 16 | `back_unit_change` | decimal(18,0) |
| 17 | `back_price` | money |
| 18 | `back_unit` | int |
| 19 | `back_gf_id` | decimal(18,0) |
| 20 | `insert_uid` | varchar(20) |
| 21 | `insert_date` | datetime |
| 22 | `update_uid` | varchar(20) |
| 23 | `update_date` | datetime |
| 24 | `sales_details_id` | decimal(18,0) |

#### `Sales_header_Temp` (33 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sales_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `customer_id` | decimal(18,0) |
| 4 | `class` | int |
| 5 | `product_number` | int |
| 6 | `bill_money_befor` | money |
| 7 | `total_bill` | money |
| 8 | `total_after_disc` | money |
| 9 | `total_bill_net` | money |
| 10 | `total_disc_per` | decimal(18,0) |
| 11 | `total_disc_money` | money |
| 12 | `total_product_disc` | money |
| 13 | `customer_disc_per` | decimal(18,0) |
| 14 | `bill_cash` | money |
| 15 | `cashier_id` | varchar(50) |
| 16 | `notes` | varchar(200) |
| 17 | `bill_other_expenses` | money |
| 18 | `gf_id` | decimal(18,0) |
| 19 | `contract_id` | decimal(18,0) |
| 20 | `major_customer_part` | money |
| 21 | `bill_number` | varchar(50) |
| 22 | `back` | char(1) |
| 23 | `bill_date` | datetime |
| 24 | `compu_name` | varchar(150) |
| 25 | `cashier_disk_id` | decimal(18,0) |
| 26 | `insert_uid` | varchar(20) |
| 27 | `insert_date` | datetime |
| 28 | `update_uid` | varchar(20) |
| 29 | `update_date` | datetime |
| 30 | `cust_name` | varchar(75) |
| 31 | `ticket_name` | char(100) |
| 32 | `ticket_id` | char(50) |
| 33 | `ticket_num` | char(50) |

#### `Sales_details_Temp` (23 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `sales_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `exp_date` | datetime |
| 6 | `amount` | float |
| 7 | `sale_unit_change` | decimal(18,0) |
| 8 | `sale_unit` | int |
| 9 | `sell_price` | money |
| 10 | `buy_price` | money |
| 11 | `disc_money` | money |
| 12 | `disc_per` | decimal(18,0) |
| 13 | `total_sell` | money |
| 14 | `back` | char(1) |
| 15 | `back_amount` | float |
| 16 | `back_unit_change` | decimal(18,0) |
| 17 | `back_price` | money |
| 18 | `back_unit` | int |
| 19 | `back_gf_id` | decimal(18,0) |
| 20 | `insert_uid` | varchar(20) |
| 21 | `insert_date` | datetime |
| 22 | `update_uid` | varchar(20) |
| 23 | `update_date` | datetime |

#### `Sales_delivery_header` (31 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sales_delivery_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `customer_id` | decimal(18,0) |
| 4 | `class` | int |
| 5 | `product_number` | int |
| 6 | `total_bill` | money |
| 7 | `total_after_disc` | money |
| 8 | `total_bill_net` | money |
| 9 | `total_disc_per` | decimal(18,0) |
| 10 | `total_disc_money` | money |
| 11 | `customer_disc_per` | decimal(18,0) |
| 12 | `bill_cash` | money |
| 13 | `cashier_id` | varchar(20) |
| 14 | `notes` | varchar(200) |
| 15 | `bill_other_expenses` | money |
| 16 | `gf_id` | decimal(18,0) |
| 17 | `contract_id` | decimal(18,0) |
| 18 | `major_customer_part` | money |
| 19 | `bill_number` | varchar(50) |
| 20 | `back` | char(1) |
| 21 | `bill_date` | datetime |
| 22 | `compu_name` | varchar(150) |
| 23 | `cashier_disk_id` | decimal(18,0) |
| 24 | `insert_uid` | varchar(20) |
| 25 | `insert_date` | datetime |
| 26 | `update_uid` | varchar(20) |
| 27 | `update_date` | datetime |
| 28 | `sale_class` | int |
| 29 | `ticket_name` | char(100) |
| 30 | `ticket_id` | char(50) |
| 31 | `ticket_num` | char(50) |

#### `Sales_delivery_details` (20 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `sales_delivery_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `exp_date` | datetime |
| 6 | `amount` | float |
| 7 | `sale_unit` | int |
| 8 | `sell_price` | money |
| 9 | `buy_price` | money |
| 10 | `disc_money` | money |
| 11 | `disc_per` | decimal(18,0) |
| 12 | `total_sell` | money |
| 13 | `back` | char(1) |
| 14 | `back_amount` | float |
| 15 | `back_price` | money |
| 16 | `back_unit` | int |
| 17 | `insert_uid` | varchar(20) |
| 18 | `insert_date` | datetime |
| 19 | `update_uid` | varchar(20) |
| 20 | `update_date` | datetime |

#### `Sales_delivery_del_header` (32 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sales_delivery_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `customer_id` | decimal(18,0) |
| 4 | `class` | int |
| 5 | `product_number` | int |
| 6 | `total_bill` | money |
| 7 | `total_after_disc` | money |
| 8 | `total_bill_net` | money |
| 9 | `total_disc_per` | decimal(18,0) |
| 10 | `total_disc_money` | money |
| 11 | `customer_disc_per` | decimal(18,0) |
| 12 | `bill_cash` | money |
| 13 | `cashier_id` | varchar(20) |
| 14 | `notes` | varchar(200) |
| 15 | `bill_other_expenses` | money |
| 16 | `gf_id` | decimal(18,0) |
| 17 | `contract_id` | decimal(18,0) |
| 18 | `major_customer_part` | money |
| 19 | `bill_number` | varchar(50) |
| 20 | `back` | char(1) |
| 21 | `bill_date` | datetime |
| 22 | `compu_name` | varchar(150) |
| 23 | `cashier_disk_id` | decimal(18,0) |
| 24 | `insert_uid` | varchar(20) |
| 25 | `insert_date` | datetime |
| 26 | `update_uid` | varchar(20) |
| 27 | `update_date` | datetime |
| 28 | `sale_class` | int |
| 29 | `ticket_name` | char(100) |
| 30 | `ticket_id` | char(50) |
| 31 | `ticket_num` | char(50) |
| 32 | `total_product_disc` | money |

#### `Sales_delivery_del_details` (16 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `sales_delivery_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `exp_date` | datetime |
| 6 | `amount` | float |
| 7 | `sale_unit` | int |
| 8 | `sell_price` | money |
| 9 | `buy_price` | money |
| 10 | `disc_money` | money |
| 11 | `disc_per` | decimal(18,0) |
| 12 | `total_sell` | money |
| 13 | `insert_uid` | varchar(20) |
| 14 | `insert_date` | datetime |
| 15 | `update_uid` | varchar(20) |
| 16 | `update_date` | datetime |

### Purchase tables

#### `Purchase_header` (27 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `purchase_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `vendor_id` | decimal(18,0) |
| 4 | `order_id` | decimal(18,0) |
| 5 | `class` | varchar(2) |
| 6 | `product_number` | int |
| 7 | `total_bill` | money |
| 8 | `bill_disc_per` | float |
| 9 | `bill_disc_money` | money |
| 10 | `bill_other_expenses` | money |
| 11 | `cashier_id` | varchar(10) |
| 12 | `bill_number` | varchar(50) |
| 13 | `bill_date` | datetime |
| 14 | `back` | char(1) |
| 15 | `total_back` | money |
| 16 | `total_after_back` | money |
| 17 | `notes` | text |
| 18 | `gf_id` | decimal(18,0) |
| 19 | `back_number` | varchar(20) |
| 20 | `insert_uid` | varchar(10) |
| 21 | `insert_date` | datetime |
| 22 | `update_uid` | varchar(10) |
| 23 | `update_date` | datetime |
| 24 | `sell_back` | char(1) |
| 25 | `man_back_details` | varchar(50) |
| 26 | `customer_id` | decimal(18,0) |
| 27 | `bill_tax` | money |

#### `Purchase_details` (23 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `purchase_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `exp_date` | datetime |
| 6 | `amount` | float |
| 7 | `bouns` | float |
| 8 | `sell_price` | money |
| 9 | `buy_price` | money |
| 10 | `gain_price` | money |
| 11 | `tax_price` | money |
| 12 | `back` | char(1) |
| 13 | `back_amount` | float |
| 14 | `back_price` | money |
| 15 | `back_bouns` | decimal(18,0) |
| 16 | `back_tax_price` | money |
| 17 | `back_details_1` | money |
| 18 | `back_details_2` | money |
| 19 | `insert_uid` | varchar(10) |
| 20 | `insert_date` | datetime |
| 21 | `update_uid` | varchar(10) |
| 22 | `update_date` | datetime |
| 23 | `co_tax_price` | money |

#### `Temp_Purchase_header` (15 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `temp_purchase_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `vendor_id` | decimal(18,0) |
| 4 | `class` | varchar(2) |
| 5 | `product_number` | int |
| 6 | `total_bill` | money |
| 7 | `bill_disc_per` | float |
| 8 | `bill_disc_money` | money |
| 9 | `bill_other_expenses` | money |
| 10 | `bill_number` | varchar(50) |
| 11 | `bill_date` | datetime |
| 12 | `notes` | varchar(100) |
| 13 | `insert_uid` | varchar(20) |
| 14 | `insert_date` | datetime |
| 15 | `bill_tax` | money |

#### `Temp_Purchase_details` (12 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `temp_purchase_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `exp_date` | datetime |
| 5 | `amount` | float |
| 6 | `bouns` | float |
| 7 | `sell_price` | money |
| 8 | `buy_price` | money |
| 9 | `gain_price` | money |
| 10 | `tax_price` | money |
| 11 | `insert_uid` | varchar(20) |
| 12 | `insert_date` | datetime |

#### `Back_purchase_header` (11 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `back_purchase_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `vendor_id` | decimal(18,0) |
| 4 | `total` | money |
| 5 | `class` | char(1) |
| 6 | `bill_number` | varchar(20) |
| 7 | `gf_id` | decimal(18,0) |
| 8 | `product_number` | int |
| 9 | `notes` | text |
| 10 | `insert_uid` | varchar(10) |
| 11 | `insert_date` | datetime |

#### `Back_purchase_details` (11 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `back_purchase_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `amount` | float |
| 6 | `exp_date` | datetime |
| 7 | `sell_price` | money |
| 8 | `buy_price` | money |
| 9 | `tax_price` | money |
| 10 | `insert_uid` | varchar(10) |
| 11 | `insert_date` | datetime |

#### `Order_header` (6 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `order_id` | decimal(18,0) |
| 2 | `order_class` | char(1) |
| 3 | `vendor_id` | decimal(18,0) |
| 4 | `product_number` | int |
| 5 | `insert_uid` | varchar(20) |
| 6 | `insert_date` | datetime |

#### `Order_details` (6 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `order_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `amount` | float |
| 5 | `insert_uid` | decimal(18,0) |
| 6 | `insert_date` | datetime |

### Stock & expiry tables

#### `Product_Amount` (16 columns) [V]

| # | Column | Type |
|---:|---|---|
| 2 | `counter_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `store_id` | decimal(18,0) |
| 5 | `vendor_id` | decimal(18,0) |
| 6 | `amount` | float |
| 7 | `buy_price` | money |
| 8 | `sell_price` | money |
| 9 | `tax_price` | money |
| 10 | `exp_date` | datetime |
| 11 | `insert_uid` | varchar(10) |
| 12 | `insert_date` | datetime |
| 13 | `update_uid` | varchar(10) |
| 14 | `update_date` | datetime |
| 15 | `Product_update` | char(1) |
| 16 | `Product_update_date` | datetime |
| 17 | `pa_id` | decimal(18,0) |

#### `Product_amount_Change` (16 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `id` | decimal(18,0) |
| 2 | `counter_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `store_id` | decimal(18,0) |
| 5 | `old_amount` | float |
| 6 | `new_amount` | float |
| 7 | `exp_date` | datetime |
| 8 | `form_type` | int |
| 9 | `form_notice` | varchar(50) |
| 10 | `insert_uid` | varchar(10) |
| 11 | `insert_date` | datetime |
| 12 | `sell_price` | money |
| 13 | `buy_price` | money |
| 14 | `tax_price` | money |
| 15 | `vendor_id` | decimal(18,0) |
| 16 | `in_type` | char(1) |

#### `Product_amount_update` (17 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `id` | decimal(18,0) |
| 2 | `product_id` | decimal(18,0) |
| 3 | `store_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `old_amount` | float |
| 6 | `new_amount` | float |
| 7 | `new_exp_date` | datetime |
| 8 | `old_exp_date` | datetime |
| 9 | `sell_price` | money |
| 10 | `tax_price` | money |
| 11 | `buy_price` | money |
| 12 | `store_date` | datetime |
| 13 | `vendor_id` | decimal(18,0) |
| 14 | `product_unit` | decimal(18,0) |
| 15 | `notes` | varchar(50) |
| 16 | `insert_uid` | varchar(20) |
| 17 | `insert_date` | datetime |

#### `Product_amount_reg_update` (18 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `id` | decimal(18,0) |
| 2 | `paru_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `store_id` | decimal(18,0) |
| 5 | `counter_id` | decimal(18,0) |
| 6 | `old_amount` | float |
| 7 | `new_amount` | float |
| 8 | `new_exp_date` | datetime |
| 9 | `old_exp_date` | datetime |
| 10 | `sell_price` | money |
| 11 | `tax_price` | money |
| 12 | `buy_price` | money |
| 13 | `store_date` | datetime |
| 14 | `vendor_id` | decimal(18,0) |
| 15 | `product_unit` | decimal(18,0) |
| 16 | `notes` | varchar(50) |
| 17 | `insert_uid` | decimal(18,0) |
| 18 | `insert_date` | datetime |

#### `Start_stock_header` (10 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sstock_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `product_number` | int |
| 4 | `total_bill` | money |
| 5 | `cashier_id` | decimal(18,0) |
| 6 | `notes` | text |
| 7 | `insert_uid` | decimal(18,0) |
| 8 | `insert_date` | datetime |
| 9 | `update_uid` | decimal(18,0) |
| 10 | `update_date` | datetime |

#### `Start_stock_details` (16 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `sstock_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `exp_date` | datetime |
| 6 | `amount` | float |
| 7 | `sell_price` | money |
| 8 | `buy_price` | money |
| 9 | `gain_price` | money |
| 10 | `tax_price` | money |
| 11 | `insert_uid` | decimal(18,0) |
| 12 | `insert_date` | datetime |
| 13 | `update_uid` | decimal(18,0) |
| 14 | `update_date` | datetime |
| 15 | `unit_id` | decimal(18,0) |
| 16 | `unit_change` | decimal(18,0) |

#### `Store_convert_header` (9 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `store_convert_id` | decimal(18,0) |
| 2 | `from_store_id` | decimal(18,0) |
| 3 | `to_store_id` | decimal(18,0) |
| 4 | `total_sell_price` | money |
| 5 | `total_buy_price` | money |
| 6 | `product_number` | int |
| 7 | `notes` | varchar(100) |
| 8 | `insert_uid` | varchar(20) |
| 9 | `insert_date` | datetime |

#### `Store_convert_details` (11 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `details_id` | decimal(18,0) |
| 2 | `store_convert_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `amount` | float |
| 6 | `exp_date` | datetime |
| 7 | `unit_id` | decimal(18,0) |
| 8 | `sell_price` | money |
| 9 | `buy_price` | money |
| 10 | `insert_uid` | varchar(50) |
| 11 | `insert_date` | datetime |

#### `Shortcoming` (12 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `id` | decimal(18,0) |
| 2 | `class` | char(1) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `general` | char(1) |
| 5 | `notes` | varchar(50) |
| 6 | `store_id` | decimal(18,0) |
| 7 | `insert_uid` | varchar(20) |
| 8 | `insert_date` | datetime |
| 9 | `update_uid` | varchar(20) |
| 10 | `update_date` | datetime |
| 11 | `vendor_id` | decimal(18,0) |
| 12 | `amount` | float |

#### `barcode_temp` (42 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `co_tel1` | varchar(50) |
| 2 | `co_name1` | varchar(50) |
| 3 | `barcode1` | varchar(50) |
| 4 | `name1` | varchar(50) |
| 5 | `code1` | varchar(50) |
| 6 | `exp1` | varchar(50) |
| 7 | `sell1` | varchar(50) |
| 8 | `co_tel2` | varchar(50) |
| 9 | `co_name2` | varchar(50) |
| 10 | `barcode2` | varchar(50) |
| 11 | `name2` | varchar(50) |
| 12 | `code2` | varchar(50) |
| 13 | `exp2` | varchar(50) |
| 14 | `sell2` | varchar(50) |
| 15 | `co_tel3` | varchar(50) |
| 16 | `co_name3` | varchar(50) |
| 17 | `barcode3` | varchar(50) |
| 18 | `name3` | varchar(50) |
| 19 | `code3` | varchar(50) |
| 20 | `exp3` | varchar(50) |
| 21 | `sell3` | varchar(50) |
| 22 | `co_tel4` | varchar(50) |
| 23 | `co_name4` | varchar(50) |
| 24 | `barcode4` | varchar(50) |
| 25 | `name4` | varchar(50) |
| 26 | `code4` | varchar(50) |
| 27 | `exp4` | varchar(50) |
| 28 | `sell4` | varchar(50) |
| 29 | `co_tel5` | varchar(50) |
| 30 | `co_name5` | varchar(50) |
| 31 | `barcode5` | varchar(50) |
| 32 | `name5` | varchar(50) |
| 33 | `code5` | varchar(50) |
| 34 | `exp5` | varchar(50) |
| 35 | `sell5` | varchar(50) |
| 36 | `co_tel6` | varchar(50) |
| 37 | `co_name6` | varchar(50) |
| 38 | `barcode6` | varchar(50) |
| 39 | `name6` | varchar(50) |
| 40 | `code6` | varchar(50) |
| 41 | `exp6` | varchar(50) |
| 42 | `sell6` | varchar(50) |

### Lookups referenced by these reports

#### `Products` (61 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `product_id` | decimal(18,0) |
| 2 | `product_code` | varchar(50) |
| 3 | `product_fast_code` | varchar(20) |
| 4 | `product_int_code` | varchar(20) |
| 5 | `product_name_ar` | varchar(100) |
| 6 | `product_name_en` | varchar(100) |
| 7 | `product_scientific_name` | nvarchar(200) |
| 8 | `product_drug` | char(1) |
| 9 | `company_id` | decimal(18,0) |
| 10 | `product_has_expire` | char(1) |
| 11 | `site_id` | decimal(18,0) |
| 12 | `product_buy_number` | decimal(18,0) |
| 13 | `product_big_number` | decimal(18,0) |
| 14 | `product_small_number` | decimal(18,0) |
| 15 | `sell_price` | money |
| 16 | `product_disc1` | decimal(10,0) |
| 17 | `product_disc2` | decimal(18,0) |
| 18 | `tax_price` | money |
| 19 | `buy_price` | money |
| 20 | `deleted` | char(1) |
| 21 | `active` | char(1) |
| 22 | `product_unit1` | decimal(18,0) |
| 23 | `product_unit2` | decimal(18,0) |
| 24 | `product_unit3` | decimal(18,0) |
| 25 | `product_unit1_2` | decimal(18,0) |
| 26 | `product_unit1_3` | decimal(18,0) |
| 27 | `group_id` | decimal(18,0) |
| 28 | `pd_id` | decimal(18,0) |
| 29 | `product_print_barcode` | int |
| 30 | `product_allow_disc` | int |
| 31 | `product_max_disc` | float |
| 32 | `insert_date` | datetime |
| 33 | `insert_uid` | varchar(9) |
| 34 | `up_date` | datetime |
| 35 | `up_uid` | varchar(9) |
| 36 | `notes` | varchar(300) |
| 37 | `product_minus` | char(1) |
| 38 | `product_made` | char(1) |
| 39 | `product_int_code1` | varchar(50) |
| 40 | `product_int_code2` | varchar(50) |
| 41 | `product_int_code3` | varchar(50) |
| 42 | `product_int_code4` | varchar(50) |
| 43 | `product_sale_unit` | decimal(18,0) |
| 44 | `product_unit1_sale` | decimal(18,0) |
| 45 | `unit2_sell_price` | money |
| 46 | `unit3_sell_price` | money |
| 47 | `sell_clause` | money |
| 48 | `unit2_sell_price_clause` | money |
| 49 | `unit3_sell_price_clause` | money |
| 50 | `amount_zero` | char(1) |
| 51 | `product_int_code5` | char(1) |
| 52 | `product_int_code6` | char(1) |
| 53 | `product_int_code7` | char(1) |
| 54 | `product_int_code8` | char(1) |
| 55 | `product_int_code9` | char(1) |
| 56 | `product_int_code10` | char(1) |
| 57 | `product_int_code11` | char(1) |
| 58 | `product_int_code12` | char(1) |
| 59 | `product_int_code13` | char(1) |
| 60 | `product_int_code14` | char(1) |
| 61 | `product_int_code15` | char(1) |

#### `Product_units` (7 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `unit_id` | decimal(18,0) |
| 2 | `unit_code` | varchar(10) |
| 3 | `unit_name_ar` | varchar(50) |
| 4 | `unit_name_en` | varchar(50) |
| 5 | `deleted` | char(1) |
| 6 | `insert_date` | datetime |
| 7 | `insert_uid` | varchar(9) |

#### `Product_groups` (7 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `group_id` | decimal(18,0) |
| 2 | `group_code` | varchar(20) |
| 3 | `group_name_ar` | varchar(50) |
| 4 | `group_name_en` | varchar(50) |
| 5 | `deleted` | char(1) |
| 6 | `insert_date` | datetime |
| 7 | `insert_uid` | varchar(9) |

#### `Product_description` (7 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `pd_id` | decimal(18,0) |
| 2 | `pd_code` | varchar(10) |
| 3 | `pd_name_ar` | varchar(50) |
| 4 | `pd_name_en` | varchar(50) |
| 5 | `deleted` | char(1) |
| 6 | `insert_date` | datetime |
| 7 | `insert_uid` | varchar(9) |

#### `Product_Vendor` (12 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `PV_id` | decimal(18,0) |
| 2 | `product_id` | decimal(18,0) |
| 3 | `vendor_id` | decimal(18,0) |
| 4 | `PV_code` | varchar(20) |
| 5 | `buy_price` | money |
| 6 | `tax_price` | money |
| 7 | `sell_price` | money |
| 8 | `product_disc1` | decimal(18,0) |
| 9 | `product_disc2` | decimal(18,0) |
| 10 | `product_disc3` | decimal(18,0) |
| 11 | `insert_date` | datetime |
| 12 | `insert_uid` | varchar(9) |

#### `Product_price_change` (12 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `price_change_id` | decimal(18,0) |
| 2 | `store_id` | decimal(18,0) |
| 3 | `product_id` | decimal(18,0) |
| 4 | `counter_id` | decimal(18,0) |
| 5 | `old_buy_price` | money |
| 6 | `old_tax_price` | money |
| 7 | `new_buy_price` | money |
| 8 | `new_tax_price` | money |
| 9 | `product_amount` | decimal(18,0) |
| 10 | `unit_id` | decimal(18,0) |
| 11 | `insert_date` | datetime |
| 12 | `insert_uid` | varchar(20) |

#### `Companys` (11 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `company_id` | decimal(18,0) |
| 2 | `company_code` | varchar(10) |
| 3 | `co_name_ar` | varchar(50) |
| 4 | `co_name_en` | varchar(50) |
| 5 | `mobile` | varchar(20) |
| 6 | `tel` | varchar(20) |
| 7 | `address` | varchar(100) |
| 8 | `deleted` | char(1) |
| 9 | `active` | char(1) |
| 10 | `insert_date` | datetime |
| 11 | `insert_uid` | varchar(9) |

#### `Customer` (31 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `customer_id` | decimal(18,0) |
| 2 | `customer_code` | varchar(25) |
| 3 | `customer_name_ar` | varchar(50) |
| 4 | `customer_name_en` | varchar(50) |
| 5 | `job_id` | varchar(50) |
| 6 | `mobile` | varchar(20) |
| 7 | `tel` | varchar(20) |
| 8 | `address` | varchar(250) |
| 9 | `customer_class_id` | decimal(18,0) |
| 10 | `customer_major` | decimal(18,0) |
| 11 | `active` | char(1) |
| 12 | `start_work_date` | datetime |
| 13 | `customer_max_money` | money |
| 14 | `customer_current_money` | money |
| 15 | `customer_rate_pay` | float |
| 16 | `customer_house_no` | varchar(25) |
| 17 | `customer_pay_type` | int |
| 18 | `customer_start_money` | money |
| 19 | `deleted` | char(1) |
| 20 | `contract_id` | decimal(18,0) |
| 21 | `insert_uid` | varchar(20) |
| 22 | `insert_date` | datetime |
| 23 | `update_uid` | varchar(20) |
| 24 | `update_date` | datetime |
| 25 | `area_id` | decimal(18,0) |
| 26 | `sales_man` | decimal(18,0) |
| 27 | `sale_class_id` | decimal(18,0) |
| 28 | `sell_price_buy` | char(1) |
| 29 | `customer_disc_local` | float |
| 30 | `customer_disc_import` | float |
| 31 | `customer_insurance_code` | varchar(100) |

#### `Customer_Class` (5 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `customer_class_id` | decimal(18,0) |
| 2 | `class_name_ar` | varchar(50) |
| 3 | `class_name_en` | varchar(50) |
| 4 | `insert_date` | datetime |
| 5 | `insert_uid` | varchar(20) |

#### `Customer_Area` (9 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `area_id` | decimal(18,0) |
| 2 | `area_code` | varchar(20) |
| 3 | `area_name_ar` | varchar(100) |
| 4 | `area_name_en` | varchar(100) |
| 5 | `deleted` | char(1) |
| 6 | `insert_uid` | varchar(50) |
| 7 | `insert_date` | datetime |
| 8 | `update_uid` | varchar(50) |
| 9 | `update_date` | datetime |

#### `Vendor` (27 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `vendor_id` | decimal(18,0) |
| 2 | `vendor_code` | varchar(20) |
| 3 | `vendor_name_ar` | varchar(50) |
| 4 | `vendor_name_en` | varchar(50) |
| 5 | `tel` | varchar(20) |
| 6 | `mobile` | varchar(20) |
| 7 | `address` | varchar(100) |
| 8 | `company_code` | varchar(20) |
| 9 | `vendor_max_money` | money |
| 10 | `vendor_current_money` | money |
| 11 | `deleted` | char(1) |
| 12 | `active` | char(1) |
| 13 | `vendor_start_money` | money |
| 14 | `insert_date` | datetime |
| 15 | `insert_uid` | varchar(9) |
| 16 | `update_uid` | varchar(20) |
| 17 | `update_date` | datetime |
| 18 | `emp_tel` | varchar(1) |
| 19 | `emp_tel_details` | varchar(1) |
| 20 | `emp_area_manegar` | varchar(1) |
| 21 | `emp_area_manegar_details` | varchar(1) |
| 22 | `emp_deliv` | varchar(1) |
| 23 | `emp_deliv_details` | varchar(1) |
| 24 | `emp_get_money` | varchar(1) |
| 25 | `emp_get_money_details` | varchar(1) |
| 26 | `ven_notes` | varchar(1) |
| 27 | `ven_return` | varchar(1) |

#### `Stores` (8 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `store_id` | decimal(18,0) |
| 2 | `store_code` | varchar(20) |
| 3 | `store_name_ar` | varchar(50) |
| 4 | `store_name_en` | varchar(50) |
| 5 | `active` | char(1) |
| 6 | `insert_date` | datetime |
| 7 | `insert_uid` | varchar(9) |
| 8 | `start_update_date` | datetime |

#### `Sites` (8 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `site_id` | decimal(18,0) |
| 2 | `site_code` | varchar(20) |
| 3 | `site_name` | varchar(50) |
| 4 | `site_full_name` | varchar(150) |
| 5 | `site_major` | decimal(18,0) |
| 6 | `deleted` | char(1) |
| 7 | `insert_date` | datetime |
| 8 | `insert_uid` | varchar(9) |

#### `Sale_classes` (5 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sale_class_id` | decimal(18,0) |
| 2 | `sale_class_code` | varchar(20) |
| 3 | `sale_class_name` | varchar(100) |
| 4 | `insert_uid` | varchar(50) |
| 5 | `insert_date` | datetime |

#### `Employee` (46 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `emp_id` | decimal(18,0) |
| 2 | `emp_code` | varchar(20) |
| 3 | `emp_name_ar` | varchar(50) |
| 4 | `emp_name_en` | varchar(50) |
| 5 | `emp_gender` | varchar(20) |
| 6 | `job_id` | decimal(18,0) |
| 7 | `birth_date` | smalldatetime |
| 8 | `hire_date` | smalldatetime |
| 9 | `work_date` | smalldatetime |
| 10 | `mobile` | varchar(20) |
| 11 | `home_tel` | varchar(20) |
| 12 | `address` | varchar(100) |
| 13 | `card_id` | varchar(50) |
| 14 | `card_date` | datetime |
| 15 | `card_place` | varchar(50) |
| 16 | `active` | char(1) |
| 17 | `max_disc_per` | decimal(19,4) |
| 18 | `max_disc_money` | money |
| 19 | `show_buy` | char(1) |
| 20 | `show_cash_disk_history` | char(1) |
| 21 | `show_total_sales_report` | char(1) |
| 22 | `use_compu` | char(1) |
| 23 | `username` | varchar(50) |
| 24 | `pass` | varchar(50) |
| 25 | `insert_date` | datetime |
| 26 | `insert_uid` | varchar(20) |
| 27 | `update_uid` | varchar(20) |
| 28 | `update_date` | datetime |
| 29 | `deleted` | char(1) |
| 30 | `salary_typ` | varchar(20) |
| 31 | `basic_salary` | money |
| 32 | `more_salary` | money |
| 33 | `emp_cust_max_money` | char(1) |
| 34 | `emp_add_product` | char(1) |
| 35 | `emp_edit_product` | char(1) |
| 36 | `emp_r_sale_date` | char(1) |
| 37 | `emp_r_sale_bill_num` | int |
| 38 | `emp_add_cust` | char(1) |
| 39 | `emp_edit_cust` | char(1) |
| 40 | `emp_del_cust` | char(1) |
| 41 | `emp_commission1` | float |
| 42 | `emp_commission2` | float |
| 43 | `emp_edit_sell_price` | char(1) |
| 44 | `absence_money` | money |
| 45 | `allaw_r_sale` | char(1) |
| 46 | `numof_customer` | int |

#### `co_inf` (41 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `id` | decimal(10,0) |
| 2 | `com_name_ar` | varchar(50) |
| 3 | `com_name_en` | varchar(50) |
| 4 | `idl` | varchar(50) |
| 5 | `ide` | varchar(50) |
| 6 | `owner` | varchar(50) |
| 7 | `manegar` | varchar(50) |
| 8 | `tel` | varchar(20) |
| 9 | `fax` | varchar(20) |
| 10 | `address` | varchar(100) |
| 11 | `up_date` | datetime |
| 12 | `uid` | varchar(9) |
| 13 | `s_print_type` | char(1) |
| 14 | `s_intro` | varchar(100) |
| 15 | `s_co_name` | varchar(50) |
| 16 | `s_co_tel` | varchar(50) |
| 17 | `s_finish` | varchar(100) |
| 18 | `s_idl` | varchar(50) |
| 19 | `s_ide` | varchar(50) |
| 20 | `s_cust` | char(1) |
| 21 | `s_emp` | char(1) |
| 22 | `mini_money` | money |
| 23 | `num_of_copy` | int |
| 24 | `bar_name` | varchar(50) |
| 25 | `bar_tel` | varchar(50) |
| 26 | `p_bar_name` | char(1) |
| 27 | `p_bar_tel` | char(1) |
| 28 | `bar_type` | char(1) |
| 29 | `bar_size` | char(1) |
| 30 | `syndicate_id` | decimal(18,0) |
| 31 | `branch_id` | int |
| 32 | `master_branch_id` | int |
| 33 | `logo` | image |
| 34 | `main_eg1` | image |
| 35 | `main_eg2` | image |
| 36 | `online_product_id` | decimal(18,0) |
| 37 | `product_price_update_id` | decimal(18,0) |
| 38 | `product_update_id` | decimal(18,0) |
| 39 | `no_decimal` | char(1) |
| 40 | `no_exp` | char(1) |
| 41 | `auto_unsaved` | char(1) |

---

## 6. Report-supporting views

#### `item_purchasing` (43 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `sto_id` | decimal(18,0) |
| 2 | `s_name_ar` | varchar(50) |
| 3 | `pth_id` | decimal(18,0) |
| 4 | `ven_id` | decimal(18,0) |
| 5 | `ven_name_ar` | varchar(50) |
| 6 | `pur_typ` | varchar(2) |
| 7 | `no_of_items` | int |
| 8 | `total_bill` | money |
| 9 | `total_disc_per` | float |
| 10 | `total_disc_mon` | money |
| 11 | `p_other_expenses` | money |
| 12 | `emp_id` | varchar(10) |
| 13 | `e_name_ar` | varchar(50) |
| 14 | `ven_bill_no` | varchar(50) |
| 15 | `ven_bill_date` | datetime |
| 16 | `back` | char(1) |
| 17 | `total_back` | money |
| 18 | `total_after_back` | money |
| 19 | `back_no` | varchar(20) |
| 20 | `ven_details` | varchar(50) |
| 21 | `pth_notice` | text |
| 22 | `pth_sell_back` | char(1) |
| 23 | `cust_id` | decimal(18,0) |
| 24 | `ptd_id` | decimal(18,0) |
| 25 | `itm_id` | decimal(18,0) |
| 26 | `itm_name_ar` | varchar(100) |
| 27 | `itm_name_en` | varchar(100) |
| 28 | `exp_date` | datetime |
| 29 | `u_name_ar` | varchar(50) |
| 30 | `quanty` | float |
| 31 | `bouns` | float |
| 32 | `itm_sell` | money |
| 33 | `itm_cost` | money |
| 34 | `itm_pur_price` | money |
| 35 | `itm_tax_price` | money |
| 36 | `itm_back` | char(1) |
| 37 | `itm_back_qty` | decimal(18,0) |
| 38 | `itm_back_pharm` | money |
| 39 | `itm_back_bouns` | decimal(18,0) |
| 40 | `itm_back_tax` | money |
| 41 | `cust_name_ar` | varchar(50) |
| 42 | `insert_date` | datetime |
| 43 | `update_date` | datetime |

#### `item_return_purchasing` (22 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `phr_id` | decimal(18,0) |
| 2 | `phr_sto_id` | decimal(18,0) |
| 3 | `s_name_ar` | varchar(50) |
| 4 | `phr_ven_id` | decimal(18,0) |
| 5 | `ven_name_ar` | varchar(50) |
| 6 | `phr_total_value` | money |
| 7 | `phr_type` | char(1) |
| 8 | `phr_bill_no` | varchar(20) |
| 9 | `phr_itm_no` | int |
| 10 | `insert_date` | datetime |
| 11 | `pdr_id` | decimal(18,0) |
| 12 | `pdr_itm_id` | decimal(18,0) |
| 13 | `itm_name_ar` | varchar(100) |
| 14 | `itm_name_en` | varchar(100) |
| 15 | `pdr_qty` | decimal(18,0) |
| 16 | `pdr_exp_date` | datetime |
| 17 | `pdr_sell_price` | money |
| 18 | `pdr_pharm_price` | money |
| 19 | `pdr_tax_price` | money |
| 20 | `insert_uid` | varchar(10) |
| 21 | `e_name_ar` | varchar(50) |
| 22 | `u_name_ar` | varchar(50) |

#### `store_item_qty` (18 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `c_id` | decimal(18,0) |
| 2 | `sto_id` | decimal(18,0) |
| 3 | `ven_id` | decimal(18,0) |
| 4 | `itm_id` | decimal(18,0) |
| 5 | `itm_name_ar` | varchar(100) |
| 6 | `itm_name_en` | varchar(100) |
| 7 | `itm_qty` | float |
| 8 | `u_name_ar` | varchar(50) |
| 9 | `itm_exp_date` | datetime |
| 10 | `pharm_price` | money |
| 11 | `sell_price` | money |
| 12 | `sell_tax` | money |
| 13 | `co_name_ar` | varchar(50) |
| 14 | `co_id` | decimal(18,0) |
| 15 | `itm_group` | decimal(18,0) |
| 16 | `itm_format` | decimal(18,0) |
| 17 | `itm_location` | decimal(18,0) |
| 18 | `s_name_ar` | varchar(50) |

#### `store_convert_report` (20 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `stoh_id` | decimal(18,0) |
| 2 | `stoh_f_sto_id` | decimal(18,0) |
| 3 | `f_s_name_ar` | varchar(50) |
| 4 | `stoh_t_sto_id` | decimal(18,0) |
| 5 | `t_s_name_ar` | varchar(50) |
| 6 | `stoh_total_sell_value` | money |
| 7 | `stoh_total_cost_value` | money |
| 8 | `stoh_no_items` | int |
| 9 | `stoh_notes` | varchar(100) |
| 10 | `e_name_ar` | varchar(50) |
| 11 | `stod_id` | decimal(18,0) |
| 12 | `stod_itm_id` | decimal(18,0) |
| 13 | `itm_name_ar` | varchar(100) |
| 14 | `itm_name_en` | varchar(100) |
| 15 | `u_name_ar` | varchar(50) |
| 16 | `stod_itm_exp_date` | datetime |
| 17 | `stod_itm_qty` | decimal(18,0) |
| 18 | `stod_itm_sell` | money |
| 19 | `stod_itm_cost` | money |
| 20 | `insert_date` | datetime |

#### `item_changes_report` (20 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `itm_id` | decimal(18,0) |
| 2 | `itm_name_ar` | varchar(100) |
| 3 | `itm_name_en` | varchar(100) |
| 4 | `co_name_ar` | varchar(50) |
| 5 | `itm_deleted` | char(1) |
| 6 | `ic_type` | char(1) |
| 7 | `ic_sell_price_old` | money |
| 8 | `ic_pharm_price_old` | money |
| 9 | `ic_tax_price_old` | money |
| 10 | `ic_unit1_unit2_old` | decimal(18,0) |
| 11 | `ic_unit1_unit3_old` | decimal(18,0) |
| 12 | `ic_sell_price` | money |
| 13 | `ic_pharm_price` | money |
| 14 | `ic_tax_price` | money |
| 15 | `ic_unit1_unit2` | decimal(18,0) |
| 16 | `ic_unit1_unit3` | decimal(18,0) |
| 17 | `insert_date` | datetime |
| 18 | `e_name_ar` | varchar(50) |
| 19 | `u_name_ar` | varchar(50) |
| 20 | `co_id` | decimal(18,0) |

#### `item_qty_chang_report` (13 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `itm_id` | decimal(18,0) |
| 2 | `itm_name_ar` | varchar(100) |
| 3 | `itm_name_en` | varchar(100) |
| 4 | `sto_id` | decimal(18,0) |
| 5 | `old_qty` | float |
| 6 | `qty` | float |
| 7 | `new_qty` | float |
| 8 | `itm_exp_date` | datetime |
| 9 | `form_type` | int |
| 10 | `form_notice` | varchar(50) |
| 11 | `e_name_ar` | varchar(50) |
| 12 | `insert_date` | datetime |
| 13 | `s_name_ar` | varchar(50) |

#### `item_qty_update_report` (17 columns) [V]

| # | Column | Type |
|---:|---|---|
| 1 | `itm_id` | decimal(18,0) |
| 2 | `itm_name_ar` | varchar(100) |
| 3 | `itm_name_en` | varchar(100) |
| 4 | `co_name_ar` | varchar(50) |
| 5 | `iqu_sto_id` | decimal(18,0) |
| 6 | `s_name_ar` | varchar(50) |
| 7 | `iqu_old_qty` | decimal(18,0) |
| 8 | `itm_qty` | decimal(19,0) |
| 9 | `iqu_new_qty` | decimal(18,0) |
| 10 | `iqu_new_exp_date` | datetime |
| 11 | `iqu_sell_price` | money |
| 12 | `iqu_pharm_price` | money |
| 13 | `iqu_notes` | varchar(50) |
| 14 | `u_name_ar` | varchar(50) |
| 15 | `insert_date` | datetime |
| 16 | `e_name_ar` | varchar(50) |
| 17 | `insert_uid` | varchar(20) |

#### `item_catalog_date` [V]

View name recovered from the catalog; its column rows were not recovered. Purpose [I]: product catalog with dates, probably feeds an item list / catalogue report.

---
These views are the actual SELECT sources behind several reports above — they pin those reports' columns to **[V]**. View SQL text is stored encrypted in the catalog, so joins/filters are [I].

**Report → view mapping:** `purchase_header_rpt`/`purchase_details_rpt` → `item_purchasing`; `product_ret_buy_history_rpt`/`total_buy_return_rpt` → `item_return_purchasing`; `print_stock_rpt`/`store_product_rpt`/expiry reports → `store_item_qty`; `store_convert_rpt` → `store_convert_report`; `product_changes_rpt` → `item_changes_report`; `product_stock_update_rpt` → `item_qty_update_report`; quantity corrections → `item_qty_chang_report` [V views / I mapping by name].

---

## 7. Bill import/export XML schemas (verified)

The program exchanges bills as ADO.NET `DataSet` XML files (`NewDataSet`/`bill`), used by the buy-bill, order and opening-stock screens and their prints.

**Purchase bill temp** (`buy_bill_temp/22-....xml`) [V]:

| XML tag | Maps to | Type |
|---|---|---|
| `code` | product code (`Products.product_code`) | int |
| `count` | quantity (`Purchase_details.amount`) | decimal |
| `date` | expiry (`Purchase_details.exp_date`) | date `dd/mm/yyyy` |
| `bouns` | bonus qty (`Purchase_details.bouns`) | decimal |
| `sale` | sell price (`Purchase_details.sell_price`) | money |
| `d_q` | discount qty value | decimal |
| `d_n` | discount % | decimal |
| `disc_q` | discount amount | decimal |
| `disc_n1` / `disc_n2` | discount % 1 / 2 (`Products.product_disc1/2` style) | decimal |
| `buy` | buy price (`Purchase_details.buy_price`) | money |

**Order temp** (`order_bill_temp/29-....xml`) adds `unit` (name), `unit_code` (`Product_units.unit_id`), `unit_ch` (unit conversion factor) [V].

**Opening stock temp** (`start_stock_temp/1-2864.xml`): `code` + `count` only [V].

---

## 8. Report-related configuration (`setting.ini`, verified)

| Key | Value | Meaning [I] |
|---|---|---|
| `[Sales] r_sales_d` | 30 | default sales-report period in days |
| `[Sales] bill_count` | 10 | bills per page / recent-bill count in sales screens |
| `[Sales] last_unit_warn` | 1 | warn when selling the last unit (feeds shortcoming) |
| `[Sales] amount_alarm` | 1 | low-amount alarm on |
| `[Sales] buy_warn` | 1 | warn when selling below buy price |
| `[Sales] msg` / `exp_msg` | 1 / 1 | show messages / expiry messages at sale time |
| `[General] exp_allarm` | 4 | expiry alarm horizon (months) |
| `[General] shortcoming_days` | 5 | shortage horizon (days) |
| `[General] news` | 1 | news bar on (`News_bar` table) |
| `[Sales] cash_disk` / `ch_sales_store` | 1 / 0 | cashier shift module on; store choice per sale off |
| `[Purchase] allow_exp` | 0 | expiry not mandatory on purchase entry |
| `[Print] print_sale` | POS-80C | receipt printer |
| `[Print] barcode` | Xprinter XP-235B | label printer |
| `[Print] report` | Microsoft Print to PDF | report printer default |
| `[Print] ask_print` / `print_details` / `print_uses` | 0 / 0 / 0 | no print dialog; no details on receipt; no usage print |
| `[Print] print_bill_a4_type` | 3 | active A4 invoice layout (of `sale_print_cashier_a4_*`) |
| `[Print] barcode_font` / `barcode_hight` / `z_barcode` | 10 / 1500 / 1 | label sizing + Zebra mode |
| `[Sales] column_order` / `column_visible` | 19 positions / all 1 | sales grid layout |
| `[Purchase] column_order` / `column_visible` | 22 positions / all 1 | purchase grid layout |
| `[Purchase] order_column_order` | 19 positions | purchase-order grid layout |
| `[Purchase] shortcoming_order` / `Branches_shortcoming_order` | 19 positions each | shortage grids (single branch / all branches) |
| `[Buy_Sale] buy_column_order` / `sale_column_order` | 22 / 16 positions | buy-vs-sale inquiry grids |

`co_inf` (company info, one row) supplies report headers: `s_co_name`, `s_co_tel`, `s_intro`, `s_finish`, `num_of_copy`, `logo` (image), barcode header options `p_bar_name`/`p_bar_tel`, and flags `no_decimal`, `no_exp`, `auto_unsaved` [V columns / I use].

---

## 9. Gaps and limits of this chunk

1. **Report internals (column order, grouping, totals rows/position, Arabic titles) are [I]** except where a view pins the column set — the Crystal `.rpt` templates are inside a SmartAssembly-encrypted embedded resource in `e-Stock.exe` and there are no `.rpt` files in the repo. If exact layouts matter, the exe must be deobfuscated (de4dot handles SmartAssembly 6/7 resource encryption) or a `.rpt` set obtained from the vendor.
2. **View SQL is encrypted** in the database (`WITH ENCRYPTION`); view column lists are [V], their joins/filters [I].
3. **`item_catalog_date` view**: name recovered, columns not recovered.
4. **Form layouts** (filter panels, button captions, grid headers) are [I] — all UI strings are SmartAssembly-encrypted.
5. Totals: every report class in the inventory implies a totals row [I]; Crystal convention places group totals at group footers and the grand total at the report footer, but this is not verifiable from the repo.
6. The MDF is a deployment copy: `Products` (drug catalog) is fully populated; transaction tables are essentially empty, so real report *output* could not be sampled.
