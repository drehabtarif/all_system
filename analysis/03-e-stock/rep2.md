# E-Stock (e-Stock.exe) - reports: accounts, cash, customers, suppliers, profit

Chunk owner: reports and reporting screens of the E-Stock pharmacy program in `drehabtarif/all_system`.
Evidence base: `E-Stock/e-Stock/e-Stock.exe` (22.4 MB, .NET WinForms, SmartAssembly-protected), `E-Stock/e-Stock/e-Stock-MS.dll`, the 24 Crystal runtime DLLs shipped with it, `E-Stock/stock_Data.MDF` (27.4 MB SQL Server database), `E-Stock/setting.ini`, and the three XML import samples under `E-Stock/buy_bill_temp`, `E-Stock/order_bill_temp`, `E-Stock/start_stock_temp`.

How to read the tags:

* **[V]** verified. Read directly out of a file in the repo: a type name in the assembly metadata, a constraint/index name inside the database catalog, a key in `setting.ini`, or a tag in an XML sample.
* **[I]** inferred. Deduced from a verified name, the recovered column set, or the program's configuration. Plausible, not proven.

Two hard limits on the whole document, stated once:

1. **The report layouts are not in the repo.** There is no `.rpt` file anywhere in the tree, and `e-Stock.exe` carries only two embedded resources, both encrypted protector blobs. So every report's column order, grouping and totals placement is **[I]**. What is **[V]** is the full inventory of report classes and the database columns they draw on.
2. **The user interface text is encrypted.** `e-Stock.exe` is obfuscated with SmartAssembly (`SmartAssembly.HouseOfCards.Strings`, `SmartAssembly.Delegates.GetString` are in the type table **[V]**), the user-string heap holds 22 entries for 10,704 methods, and all other symbols were renamed to random six-letter names. So screen titles, button captions and column headers cannot be read out of the binary. Every screen below is described from its verified report class, its verified configuration keys and its verified database columns.

---

## 1. Program facts that shape the reports

| Fact | Value | Tag |
| --- | --- | --- |
| Runtime | .NET WinForms, `System.Windows.Forms`, `System.Data.SqlClient`, `SqlConnection` / `SqlDataAdapter` / `SqlTransaction` | [V] |
| Report engine | Crystal Reports for .NET, `CrystalDecisions.CrystalReports.Engine.ReportClass`, `ICachedReport`, `CrystalDecisions.Windows.Forms.CrystalReportViewer` | [V] |
| Report namespace | `Stock_pharmacy`, one class per report, suffix `_rpt` (two exceptions: `start_stock_product_rep`, `emp_card`) | [V] |
| Report classes found | 122 report classes, plus 28 barcode label classes | [V] |
| Database | Microsoft SQL Server, files `stock_Data.MDF` + `stock_Log.LDF`. The catalog contains `datetime2`, `geography` and `geometry` in `sys.types`, so the instance is SQL Server 2008 or later | [V] |
| Server address | `[Database] Server=26.207.148.215` in `setting.ini` | [V] |
| Language | Arabic-first; `[Products] product_lang=0`, `insert_product_lang=0`, `search_lang=0` | [V] |
| Receipt printer | `[Print] print_sale=POS-80C` | [V] |
| Label printer | `[Print] barcode=Xprinter XP-235B` | [V] |
| A4 / report printer | `[Print] report=Microsoft Print to PDF` (a workstation default, not a report rule) | [V] |
| Print prompting | `[Print] ask_print=0` (receipts print without a dialog), `print_bill_a4_type=3`, `print_details=0`, `print_uses=1`, `z_barcode=1`, `barcode_font=10`, `barcode_hight=1500` | [V] |
| Report defaults | `[Sales] r_sales_d=30` (default sales-report window in days), `[General] shortcoming_days=5` (shortage report horizon) | [V] |
| Ledger module | `[Gedo] income_disk=1`, `paied_disk=1`, `sh_total=0`, `income_bank=3`, `paied_bank=3`. "Gedo" is the program's own supplier/customer account ledger, backed by tables `Gedo_customers`, `Gedo_Vendors`, `gedo_funds` | [V] |
| Other modules | `[General] store=1`, `sale_store=1`, `news=1`, `exp_allarm=4`, `ch_allarm=0`; `[Sales] cash_disk=1`, `cash_drawer=0`, `amount_alarm=1`, `money_change=1`, `buy_warn=1`, `bill_count=10`, `ch_sales_store=0`; `[Purchase] allow_exp=0` | [V] |

`e-Stock-MS.dll` is **not** business logic. It is a native 445 KB guard DLL whose strings are WMI calls (`SELECT SerialNumber FROM Win32_PhysicalMedia`, `SELECT Model FROM Win32_DiskDrive`, `SELECT InterfaceType, MediaType, TotalCylinders ...`) plus an obfuscated `SELECT` dispatcher. It is a machine-binding / licensing helper **[V for the strings, I for the purpose]**. No report code lives there.

`e-Stock.exe` also references `Microsoft.SqlServer.Smo`, `Microsoft.SqlServer.ConnectionInfo` (backup, restore, attach), `Microsoft.Office.Interop.Excel`, `office.dll`, `Microsoft.Vbe.Interop` (Excel export and VBA), `log4net`, and the Shockwave Flash OCX wrappers. Those belong to other chunks; they matter here only because "export to Excel" is a first-class path out of every report window.

---

## 2. How the reporting subsystem behaves

### 2.1 The report window

Every report class is a Crystal `ReportClass` implementing `ICachedReport`, which is the "strongly typed report" pattern: the class name is the report, the viewer is created in code, the SQL is pushed in through `set_SelectionFormula` / `set_ViewTimeSelectionFormula` or a `SqlDataAdapter` with `SqlParameter` values **[V for the API surface, I for which reports use which route]**.

What the user sees **[I, from the verified viewer type and print keys]**:

* **Type:** large child window (maximised inside the MDI parent) hosting a `CrystalReportViewer` with the standard toolbar: page navigation, zoom, search, export, print, refresh.
* **Export:** Excel is available through `Microsoft.Office.Interop.Excel` **[V that the interop is referenced, I that the toolbar wires it]**.
* **Print:** pressing print sends the report to `[Print] report`. Receipts are the exception: `ask_print=0` means the cashier receipt goes straight to `print_sale` with no dialog **[V keys, I behaviour]**.
* **Refresh:** the viewer re-runs the report against the live `SqlConnection`; there is no cached copy on disk.

### 2.2 The report picker screens

Each group of reports is opened from a picker screen that collects the filter set, then instantiates one `_rpt` class and pushes the filters in. The picker's filter block is shared across reports, and its shape is **verified indirectly but firmly** by the `Branches_rep` table, which stores the last filter each user used per report **[V]**:

| Column | Meaning | Type [I] |
| --- | --- | --- |
| `rep_sales_date` | last date used on the sales reports | datetime |
| `rep_purchase_date` | last date used on the purchase reports | datetime |
| `rep_customer_date` | last date used on the customer reports | datetime |
| `rep_vendor_date` | last date used on the vendor reports | datetime |
| `rep_cash_disk_close_date` | last date used on the cash-disk-close report | datetime |
| `rep_last_customer_id` | last customer picked | int |
| `rep_last_vendor_id` | last vendor picked | int |
| `rep_last_pd_id` | last product picked | int |
| `rep_last_pa_id` | last account/area picked | int |
| `rep_last_group_id` | last product group picked | int |
| `rep_last_cash_disk_close_id` | last cash-disk-close document opened | int |
| `rep_last_shortcoming_id` | last shortage list opened | int |
| `rep_last_unit_id`, `rep_last_unit_date` | last unit and date used on the unit reports | int, datetime |

So the shared filter block on a report screen is **[I, but the columns are V]**:

* **Date from / Date to** - two `DateTimePicker` controls. They open pre-filled from the matching `rep_*_date` column, defaulting to `today - r_sales_d` (30 days) on sales reports.
* **Branch** - combo, from `Branch` (`branch_id`, `branch_name`); the branch also scopes `Branches_*` mirror tables.
* **Store** - combo, from `store_id`; `[General] store=1` and `[Sales] sale_store=1` set the default store.
* **Customer** - combo with type-ahead, from `Customer` (`customer_id`, `customer_name`), preselected from `rep_last_customer_id`.
* **Vendor / supplier** - combo from `Vendor` (`vendor_id`, `vendor_name_ar`, `vendor_name_en`), preselected from `rep_last_vendor_id`.
* **Product** - combo from `Item_Catalog` / `Products`, preselected from `rep_last_pd_id`.
* **Group / class** - combo from the product group and customer class tables, preselected from `rep_last_group_id` / `rep_last_pa_id`.
* **Employee / cashier** - combo from `Employee` (`emp_id`, `username`), used on the commission, salary and cashier reports.
* **Type flags** - cash / credit / visa / return checkboxes, backed by `Sales_header.bill_type`, `Sales_header.network_money`, `Sales_trans_h.sth_cash`, `Sales_trans_h.sth_point`.

The picker closes, the report opens in the viewer, and on close the picker writes the chosen ids and dates back into `Branches_rep` **[I]**.

### 2.3 Who may open which report

`Branches_employee_edit` carries per-user switches that gate the reporting screens **[V]**:

| Column | Gates | Type [I] |
| --- | --- | --- |
| `show_cash_disk_history` | the cash-disk history / cashier close history report | bit |
| `show_total_sales_report` | the total-sales report | bit |
| `max_disc_per`, `max_disc_money` | discount ceilings, printed on the sales reports as the allowed limit | money |
| `emp_r_sale_bill_num`, `emp_r_sale_date` | whether the employee may re-print an old receipt and for how far back | bit, int |
| `emp_cust_max_money` | credit ceiling shown on the customer balance report | money |

`Branches_products_edit` and `Branches_customer` are the branch-level mirrors of the product and customer masters; every branch-scoped report reads the `Branches_*` copy, not the head-office table **[V for the tables, I for which report reads which]**.

---

## 3. Report catalogue

All 122 report class names below are **[V]**: they are read from the `Stock_pharmacy` namespace in the assembly metadata. Purpose, columns, totals and display type are **[I]** unless the column list is named as verified.

Legend for display type:
**viewer** = Crystal viewer window with toolbar; **print** = sent straight to a printer without a dialog; **label** = barcode label renderer, not a report.

### 3.1 Cash, cashier disk and treasury

The cash drawer is called a "cash disk" throughout (`cash_disk`, `cdc_` = cash disk close). The backing table `Branches_Cash_disk_close` is verified column by column:

| Column | Meaning | Type [I] |
| --- | --- | --- |
| `cdc_id` | close document id | int |
| `cdc_cash_id` | the drawer/safe it closes | int |
| `cdc_emp_id` | cashier | int |
| `cdc_shift_start_time` | shift start | datetime |
| `cdc_start_cash` | opening cash | money |
| `cdc_curr_cash` | expected cash at close | money |
| `cdc_act_cash` | counted cash | money |
| `cdc_to_emp_id` | employee the cash was handed to | int |
| `cdc_fcs_id` | cash store / fund it was moved to (`F_Cash_Store`) | int |
| `cdc_trans_value` | transferred value | money |
| `cdc_notice` | note | nvarchar |
| `insert_uid`, `insert_date` | audit | int, datetime |

`F_Cash_Store` (cash stores and funds) is verified as: `fcs_code`, `fcs_name_ar`, `fcs_name_en`, `fcs_type`, `fcs_bank_id`. `Bank` and `Check` exist as tables with primary keys `PK_Bank` and `PK_Check`; `Check` carries `ch_number`, `ch_status`, `insert_date`, `update_date`, and `gf_id_cash` links a cheque to a cash id.

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 1 | `cash_disk_rpt` | one drawer's movements for a period: opening, sales, paid-outs, closing | `cdc_start_cash`, `cdc_curr_cash`, `cdc_act_cash`, `sth_cash` | viewer | drawer footer: opening + in - out = closing |
| 2 | `cash_disk_close_rpt` | the close document itself, as signed off by the cashier | `cdc_*`, `insert_uid`, `insert_date` | viewer, then print | difference row (counted minus expected) at the foot of the block |
| 3 | `cash_disk_close_cashire_rpt` | same close, cut for one cashier | `cdc_emp_id`, `cdc_act_cash` | viewer | cashier subtotal |
| 4 | `cash_disk_close_cashire_network_rpt` | cashier closes across the network / all branches | `branch_id`, `cdc_emp_id`, `cdc_act_cash` | viewer | per-branch subtotal, network total in the report footer |
| 5 | `cashier_paied_rpt_bill` | money paid out to a cashier, printed as a slip | `cdc_trans_value`, `cdc_to_emp_id`, `cdc_notice` | print | none, single document |
| 6 | `money_status_rpt` | money position: cash on hand, bank, funds, receivables | `cdc_act_cash`, `fcs_type`, `Bank`, `Customer.customer_current_money` | viewer | one total per money class |
| 7 | `treasury_rpt` | treasury balance sheet | treasury rows linked to `gf_*` fund moves | viewer | treasury total |
| 8 | `treasury_history_rpt` | treasury movement history | `gf_value`, `gf_from_type`, `gf_to_type`, `gf_notes` | viewer | running balance, final total |
| 9 | `income_money_rpt` | cash income for a period | `Sales_header` money columns, `gf_value` | viewer | income total |
| 10 | `income_check_rpt` | income against cheques received | `ch_number`, `ch_status`, `gf_value` | viewer | cheque total by status |
| 11 | `bank_accounts_rpt` | list of bank accounts and their balances | `Bank`, `fcs_bank_id`, `fcs_name_ar` | viewer | balance total |
| 12 | `bank_state_rpt` | bank statement / state over a period | `Bank`, `Check.ch_number`, `Check.ch_status` | viewer | opening, movement, closing |
| 13 | `total_income_paied_rpt` | income versus paid out, summarised | income and `paied` fund moves (`gf_gedo_type`) | viewer | two-column total block |
| 14 | `total_income_paied_diag_rpt` | the same comparison as a diagram (Crystal chart) | same as 13 | viewer | chart legends carry the totals |
| 15 | `Dividends_paied_rpt` | dividends paid out | `dividends_id` and the linked fund move | viewer | dividend total |
| 16 | `Tuning_accounts_rpt` | manual accounting adjustments | `Tuning_accounts.reason_id` and its value | viewer | adjustment total |
| 17 | `gedo_financial_dialy_rpt` | the Gedo ledger, daily: what suppliers owe and what we owe | `Gedo_Vendors.gv_for_him`, `gv_for_me`, `Gedo_customers.gc_for_me` | viewer, A4 | daily total, then a period total |

**The screen.** The cash group opens from a picker with a date pair, a cash-drawer combo (`cdc_cash_id`), an employee combo (`cdc_emp_id`) and a branch combo. The close report is the one that carries a signature line: `insert_uid` and `insert_date` print under the block **[I]**.

### 3.2 Customers: balances, statements, sales

Customer master columns recovered **[V names, I grouping]**: `customer_id`, `customer_name`, `customer_name_en`, `mobile`, `addresse`, `active`, `start_work_date`, `customer_class_id`, `customer_major`, `customer_current_money`, `customer_rate_pay_`, `customer_house_nou`, `customer_pay_type_`, `customer_start_money`, `customer_max_credit`, `cust_active_date`, `cust_start_money`, `cust_pay_disc`, `customer_insurance_code`, `customer_disc_import`, `contract_id`, `deleted`, `insert_uid`, `insert_date`, `update_uid`, `update_date`.

The branch copy `Branches_customer` is verified with: `customer_class_id`, `customer_current_money`, `customer_max_money`, `customer_rate_pay`, `customer_start_money`, `deleted`, `cust_active_date`, `cust_max_credit`.

`customer_contracts` is verified with: `cc_cust_id`, `cc_disc_perc`, `cc_disc_rule`, `cc_pay_perc`, `cc_pay_rule`, `cc_pay_value`, `cc_imported_items_disc`.

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 18 | `customer_rpt` | customer list / directory with balance and credit ceiling | `customer_name`, `mobile`, `customer_current_money`, `customer_max_credit`, `active` | viewer, A4 | count of customers, sum of balances, sum of ceilings |
| 19 | `cust_r_gen_rpt` | general customer statement: opening, invoices, returns, payments, closing | `customer_current_money`, `customer_start_money`, sales and receipt rows | viewer | opening / debit / credit / closing block at the foot |
| 20 | `cust_sales_rpt` | sales per customer for a period | `customer_id`, `Sales_header` totals | viewer | per-customer subtotal, period total |
| 21 | `cust_history_rpt` | full transaction history of one customer | sales, returns, payments, `installment` rows | viewer | closing balance |
| 22 | `cust_product_rpt` | which products a customer buys | `Item_Catalog`, `Sales_trans_d` | viewer | quantity and value totals per product |
| 23 | `customer_area_rpt` | customers grouped by area / route | `area_id`, `sales_man` | viewer | per-area count and balance |
| 24 | `installment_history_rpt` | instalment plan history: due, paid, remaining | instalment rows tied to `customer_id` | viewer | remaining total |
| 25 | `sale_bill_cust_com_rpt` | invoice copy showing the customer's commission or discount | `customer_disc_per`, `total_disc_money` | print, A4 | invoice total |
| 26 | `sale_bill_cust_com_rpt2` | second layout of the same | same | print, A4 | invoice total |
| 27 | `sale_bill_product_cust_com_rpt` | invoice copy with per-line product commission | `Sales_trans_d`, `cc_disc_perc` | print, A4 | line totals, invoice total |
| 28 | `sale_contarct_disc_cust_com_rpt` | invoice copy applying the contract discount | `customer_contracts.cc_disc_perc`, `cc_pay_value` | print, A4 | invoice total |

**The screen.** Customer reports open from a picker with: customer combo (type-ahead on name, mobile, code), date pair, branch, "include zero balances" and "only active" checkboxes backed by `active` and `deleted`, and a currency/rounding switch **[I]**. `customer_rpt` and `cust_r_gen_rpt` are the two the user will actually live in: the list and the statement.

### 3.3 Suppliers and vendors: balances, purchases, returns

Vendor master columns recovered **[V names, I grouping]**: `vendor_id`, `vendor_code`, `vendor_name_ar`, `vendor_name_en`, `mobile`, `address_`, `company_code`, `vendor_max_money`, `vendor_current_money`, `deleted`, `insert_uid`, `insert_date`, `update_uid`, `update_date`, `ven_bill_no`, `ven_return`.

`Branches_Vendor` is verified with: `vendor_current_money`, `vendor_start_credit`, `ven_deleted`.

Purchase tables verified by constraint names: `Branches_purchase_header` (`back_number`, `bill_other_expenses`, `insert_date`, `update_date`, `total_after_back`, `total_back`), `Branches_purchase_details` (`buy_price`, `sell_price`, `tax_price`, `co_tax_price`, `gain_price`, `back_amount`, `back_bouns`, `back_price`, `back_tax_price`, `details_id`, `insert_date`, `update_date`), `Branches_back_purchase_header`, `Branches_back_purchase_details` (`amount`, `buy_price`, `tax_price`, `unit_ch`, `unit_id`, `insert_date`), and `Pur_trans_d` / `Pur_trans_h` with `itm_back`, `itm_back_qty`, `itm_cost`, `itm_tax_price`, `quanty`, `ven_bill_date`.

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 29 | `vendor_rpt` | supplier list with balance and credit ceiling | `vendor_name_ar`, `vendor_current_money`, `vendor_max_money` | viewer, A4 | count, balance sum, ceiling sum |
| 30 | `Vendor_data_rpt` | supplier master data sheet, one supplier per block | `vendor_code`, `company_code`, `mobile`, `address_` | viewer, A4 | none, a data sheet |
| 31 | `vendor_history_rpt` | supplier statement: purchases, returns, payments, balance | `Pur_trans_h`, `Branches_back_purchase_*`, fund moves | viewer | opening / purchases / returns / paid / closing |
| 32 | `product_vendor_rpt` | which supplier each product comes from | `Item_Catalog`, `vendor_id` | viewer | per-vendor line count |
| 33 | `product_vendor_prices_rpt` | last purchase price per product per supplier | `buy_price`, `tax_price`, `ven_bill_date` | viewer | none, a price grid |
| 34 | `order_buy_rpt` | purchase order to send to a supplier | order header and detail rows, `count` | viewer, A4 | order total, item count |
| 35 | `purchase_header_rpt` | purchase invoice headers over a period | `back_number`, `bill_other_expenses`, `total_after_back`, `total_back` | viewer | invoice count, expenses total, net total |
| 36 | `purchase_details_rpt` | purchase invoice lines, one invoice per block | `buy_price`, `sell_price`, `tax_price`, `gain_price`, `back_amount` | viewer | line subtotal, invoice total |
| 37 | `total_buy_return_rpt` | purchases against returns, summarised | `Pur_trans_d.itm_back`, `itm_back_qty` | viewer | buy total, return total, net |
| 38 | `buy_per_sale_rpt` | purchase cost against sales for the same period | `buy_price`, `sell_price`, `gain_price` | viewer | cost total, sales total, gross margin |
| 39 | `product_buy_history_rpt` | purchase history of one product | `buy_price`, `ven_bill_date`, `vendor_id` | viewer | quantity and value totals |
| 40 | `product_ret_buy_history_rpt` | purchase-return history of one product | `itm_back`, `itm_back_qty` | viewer | return quantity and value |
| 41 | `product_buy_number_rpt` | how many units were bought per product per period | `quanty` | viewer | quantity total |
| 42 | `product_buy_tax_rpt` | tax paid on purchases | `itm_tax_price`, `co_tax_price` | viewer | tax total |
| 43 | `product_buy_bouns_rpt` | free/bonus quantities received | `Branches_purchase_details.back_bouns` | viewer | bonus quantity total |
| 44 | `start_stock_details_rpt` | opening stock document lines | `Start_stock_header`, `Start_stock_details` | viewer | quantity and value total |
| 45 | `start_stock_product_rep` | opening stock per product | opening quantity, `buy`, `sale` | viewer | value total |

**The screen.** The purchase picker carries: supplier combo, date pair, branch, store, invoice-number range (`back_number`), and a "include returns" checkbox. `order_buy_rpt` adds the order document number and prints on A4 because it leaves the building **[I]**.

### 3.4 Profit, sales analysis and the daily financial

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 46 | `sales_total_rate_rpt` | sales ranked with rate/percentage share | `Sales_header` totals, `Sales_trans_d` | viewer | rate total, 100 percent check row |
| 47 | `sale_buy_total_rpt` | sales value against purchase cost, the core profit report | `sell_price`, `buy_price`, `gain_price`, `total_product_disc` | viewer | sales total, cost total, profit total, margin percent |
| 48 | `t_sale_gen_rpt` | general sales register for a period | `bill_number`, `bill_date`, `customer_id`, totals | viewer | invoice count, net total |
| 49 | `t_buy_gen_rpt` | general purchase register for a period | purchase headers and details | viewer | invoice count, net total |
| 50 | `sales_daily_rpt` | one line per day: invoices, sales, discounts, returns, net | `bill_date`, `total_disc_money`, `bill_other_expenses` | viewer | daily row plus period total |
| 51 | `sales_product_rpt` | sales per product | `Item_Catalog`, `Sales_trans_d`, `sth_point` | viewer | quantity and value per product, grand total |
| 52 | `product_sales_history_rpt` | sales history of one product | `Sales_trans_d`, `bill_date` | viewer | quantity and value totals |
| 53 | `product_notsales_amount_rpt` | stock value of products that did not sell | stock quantity times `buy_price` | viewer | dead-stock value total |
| 54 | `company_sale_rpt` | sales per company (manufacturer) | `company_id`, `co_name_ar`, `co_tax_price` | viewer | per-company subtotal |
| 55 | `company_product_rpt` | products per company | `company_id`, `Item_Catalog` | viewer | count per company |
| 56 | `group_product_rpt` | sales per product group | group id, quantities, values | viewer | group subtotal, grand total |
| 57 | `sales_visa_rpt` | card/visa takings | `Sales_header.network_money`, `sth_point` | viewer | card total, cash total |
| 58 | `sales_daily_delivery_rpt` | delivery sales per day | `Sales_delivery_del_header`, `del_details` | viewer | daily and period totals |
| 59 | `sales_unsaved_bill_rpt` | invoices held open or not yet posted | `Sales_header` rows with no posting flag | viewer | open-invoice count and value |
| 60 | `r_sales_rpt` | the detailed sales report (the one `r_sales_d` defaults) | `Sales_header`, `Sales_trans_d` | viewer | net total |
| 61 | `r_sales_gen_rpt` | general form of the same | as 60 | viewer | net total |
| 62 | `r_sales_bill_product_rpt` | invoice by invoice with product lines | `bill_number`, product lines | viewer | invoice subtotals |
| 63 | `sales_bill_rpt` | invoice list, header level only | `bill_number`, `bill_date`, `customer_id` | viewer | invoice count, total |
| 64 | `sales_bill_product_rpt` | invoice list with product detail | as 63 plus lines | viewer | total |
| 65 | `gedo_financial_dialy_rpt` | see 17, the daily Gedo ledger | `gv_for_him`, `gv_for_me`, `gc_for_me` | viewer, A4 | daily and period totals |

**The screen.** The sales-analysis picker carries the date pair, branch, store, cashier, customer class, product group and a "sales type" radio (cash / credit / visa / delivery / returns) wired to `Sales_header.bill_type`. `sale_buy_total_rpt` and `buy_per_sale_rpt` are the two profit reports; both need cost, which lives in `Branches_purchase_details.buy_price` and `gain_price` **[V columns, I that these two reports use them]**.

### 3.5 Employees, payroll, commissions

`Branches_employee_edit` verified columns: `basic_salary`, `more_salary`, `absence_money`, `allaw_r_sale`, `emp_commission1`, `emp_commission2`, `emp_add_cust`, `emp_edit_cust`, `emp_del_cust`, `emp_add_product`, `emp_edit_product`, `emp_edit_sell_price`, `emp_cust_max_money`, `emp_r_sale_bill_num`, `emp_r_sale_date`, `max_disc_money`, `max_disc_per`, `show_cash_disk_history`, `show_total_sales_report`. Employee master also carries `username`, `password`, `use_compu`, `birth_date`, `card_place`, `work_date`, `update_uid`, `update_date`, plus `emp_area_manegar` and `emp_area_manegar_details`, `emp_tel_details`.

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 66 | `employee_salary_rpt` | monthly salary sheet | `basic_salary`, `more_salary`, `month_salary`, `absence_money` | viewer, A4 | per-employee net, payroll total |
| 67 | `employee_commission_rpt` | commission earned on sales | `emp_commission1`, `emp_commission2` | viewer | commission total |
| 68 | `employee_over_commission_rpt` | commission above target | commission rows against target | viewer | excess total |
| 69 | `employee_deduction_rpt` | deductions | `emp_deduction`, `notes`, `month_salary` | viewer | deduction total |
| 70 | `employee_cash_advance_rpt` | cash advances to staff | advance rows, `emp_id` | viewer | advance total, outstanding |
| 71 | `employee_absence_money_rpt` | absence charges | `absence_money` | viewer | total |
| 72 | `emp_day_start_end_rpt` | shift start and end per employee per day | `cdc_shift_start_time`, `insert_date` | viewer | hours total |
| 73 | `sales_daile_emp_rpt` | sales per employee per day | `emp_id`, daily sales | viewer | per-employee and daily totals |
| 74 | `sales_daily_emp_class_rpt` | sales per employee per customer class | `emp_id`, `customer_class_id` | viewer | class subtotals |
| 75 | `sales_emp_total_month_rpt` | monthly sales per employee | `emp_id`, monthly sales | viewer | month total |
| 76 | `emp_card` | employee ID card, printed | `username`, `card_place`, `birth_date` | print, card stock | none |
| 77 | `user_login_rpt` | who logged in and when | `Employee`, login audit rows | viewer | session count |

### 3.6 Stock, expiry and shortage

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 78 | `print_stock_rpt` | stock on hand, full listing | `Item_Catalog`, store quantity, `buy_price`, `sell_price` | viewer, A4 | quantity and value totals |
| 79 | `print_unupdated_stock_rpt` | stock whose cost has not been updated yet | rows with no cost update | viewer | count, value |
| 80 | `store_product_rpt` | stock per store | `store_id`, quantity | viewer | per-store total |
| 81 | `store_product_total_amount_rpt` | stock value per store | quantity times `buy_price` | viewer | value total |
| 82 | `store_convert_rpt` | stock moved between stores | `Branches_convert_header`, `convert_details`, `unit_change` | viewer | moved quantity and value |
| 83 | `shortcoming_rpt` | products below the minimum, over `shortcoming_days` (5) | reorder level, quantity, sales rate | viewer | reorder quantity total |
| 84 | `shortcoming_store_rpt` | the same per store | as 83 plus `store_id` | viewer | per-store totals |
| 85 | `branches_shortcoming_rpt` | the same across branches | branch quantities | viewer | branch subtotals |
| 86 | `product_exp_rpt` | expiry report, `[General] exp_allarm=4` months out | `exp_date` | viewer | quantity and value expiring |
| 87 | `product_exp_rpt2` | second expiry layout, by date band | `exp_date` | viewer | per-band totals |
| 88 | `product_history_rpt` | full movement history of a product | `Item_changes`, `insert_date` | viewer | running quantity |
| 89 | `product_changes_rpt` | price and unit changes | `product_change` table: `sell_price_old`, `buy_price_old`, `tax_price_old`, `unit1_2_old`, `unit1_3_old`, `sell_price`, `buy_price`, `tax_price`, `update_uid`, `update_date` | viewer | none, a change log |
| 90 | `product_description_rpt` | product description sheet | `product_description`, `product_scientific_name`, `product_int_code` | viewer, A4 | none |
| 91 | `Products_rpt` | product master list | `Item_Catalog` columns, `itm_co_price`, `itm_co_disc`, `itm_deleted` | viewer | count |
| 92 | `Products_print_rpt` | product list formatted for printing | as 91 | print, A4 | count |
| 93 | `Products_not_active_rpt` | products switched off | `itm_deleted`, `active` | viewer | count |
| 94 | `product_Sites_rpt` | which branch/site holds a product | branch quantities | viewer | per-site total |
| 95 | `product_unit_chang_rpt` | unit conversion report | `ic_unit1_unit2`, `ic_unit1_unit3`, `unit_ch` | viewer | none |
| 96 | `product_stock_update_rpt` | stock adjustments | `Item_changes` adjustment rows | viewer | adjustment total |
| 97 | `product_stock_reg_update_rpt` | regular (scheduled) stock updates | as 96 | viewer | total |
| 98 | `branches_over_stock_rpt` | branches holding more than a level | branch quantities | viewer | per-branch total |
| 99 | `Branches_short_stock_rpt` | branches below a level | as 98, below | viewer | per-branch total |

### 3.7 Branches, transfers and money orders

Verified tables: `Branch` (`branch_name`, `branch_tel`, `branch_ip1`, `branch_ip2`), `Branch_money_order` (`order_class`, `order_value`, `is_open`, `from_branch`, `to_branch`, `to_branch_id`), `Branch_money_convert` (`convert_value`), `Branch_order_header`, `Branches_cash_depots`, `Branches_rep`, `Branches_description_edit`.

| # | Report class [V] | What it shows [I] | Key columns [V names] | Display [I] | Totals [I] |
| --- | --- | --- | --- | --- | --- |
| 100 | `branch_history_rpt` | branch activity history | `Branch`, movement rows | viewer | period total |
| 101 | `branch_order_rpt` | inter-branch order | `Branch_order_header` | viewer | order total |
| 102 | `branch_order_print_recit_rpt` | inter-branch order receipt, printed | as 101 | print | order total |
| 103 | `Branches_purchase_details_rpt` | purchases per branch | `Branches_purchase_details` | viewer | per-branch total |
| 104 | `Branches_sales_product_rpt` | sales per product per branch | branch quantities and values | viewer | branch subtotals |
| 105 | `Branch_money_convert_rpt` | branch money transfers | `Branch_money_convert.convert_value`, `from_branch`, `to_branch` | viewer | transfer total |
| 106 | `Branches_short_stock_rpt` | see 99 | | viewer | |

### 3.8 Receipts and label printing

These are the classes that produce the physical paper. All are **[V]** as class names; the layout differences are **[I]**.

| Group | Classes [V] | Notes |
| --- | --- | --- |
| 80 mm thermal receipt | `sale_print_cashier_rpt`, `sale_print_cashier_2_rpt` ... `_9_rpt`, `r_sale_print_cashier_rpt`, `sale_print_cashier_bill_sys_rpt` | sent to `[Print] print_sale` (POS-80C) with no dialog because `ask_print=0` |
| A4 invoice | `sale_print_cashier_a4_rpt`, `_a4_2`, `_a4_3`, `_a4_4`, `_a4_5`, `_a4_7`, `_a4_13` | `print_bill_a4_type=3` picks the default A4 layout |
| Product label | `barcode_4_17`, `barcode_6_24`, `barcode6_24`, `barcode6_24_1`, `zebra_barcode`, `zebra_product_doses`, `bixolon_product_doses`, `Xprinter_product_doses`, `uses_zebra_01`, `uses_zebra_02` | `barcode_font=10`, `barcode_hight=1500`, `z_barcode=1` |
| Per-printer label sizes | `barcode_Xprinter_1/2/3/128`, `barcode_bixolon_01/1/2/3/4`, `barcode_zebra`, `barcode_zebra_01/2/3/4/5/6/7`, `barcode_intermec_38_25_2_1` | one class per physical label stock; the names encode the label geometry in mm (`4_17`, `6_24`, `38_25_2_1`) |

The receipt is the only place where `money_change` and `amount_alarm` show up: the cashier screen computes change from `Sales_header` money columns and the receipt prints it **[V keys, I behaviour]**.

---

## 4. Database schema recovered from `stock_Data.MDF`

Method: the MDF keeps the SQL Server catalog in UTF-16 inside the file. Table and column names were read from three catalog sources: default-constraint names (`DF_<Table>_<column>`), primary-key names (`PK_<Table>`), and statistics names (`_WA_Sys_<column>_<table hash>`). The constraint names bind a table to a column directly, so those mappings are **[V]**. The `_WA_Sys_` hash groups columns by table but does not name the table, so those groupings are **[I]** unless a constraint name on the same hash confirms it.

### 4.1 Tables verified by constraint or key name

`Bank`, `Check`, `Emp`, `Start_stock_header`, `Branch_order_header`, `Branches_cash_depots`, `Branches_convert_details`, `Branches_convert_header`, `Branches_description_edit`, `Branches_employee_edit`, `Branches_Product_Amount`, `Branches_Product_amount_Change`, `Branches_products_edit`, `Branches_purchase_details`, `Branches_purchase_header`, `Branches_back_purchase_details`, `Branches_back_purchase_header`, `Branches_sales_details`, `Branches_sales_header`, `Branches_customer`, `Branches_Vendor`, `Branches_rep`, `Branches_Cash_disk_close`, `CBranches_Cash_disk_close`, `Sales_delivery_del_details`, `Sales_delivery_del_header`, `Sales_header`, `Sales_trans_d`, `Sales_trans_h`, `Sales_deliv_h`, `Pur_trans_d`, `Pur_trans_h`, `Item_Catalog`, `Item_changes`, `Products_online`, `Location`, `order_trans_h`, `Shortcoming`, `Vendor`, `Customer`, `Employee`, `Gedo_customers`, `Gedo_Vendors`, `gedo_funds`, `customer_contracts`, `F_Cash_Store`, `Tuning_accounts`, `Branch_money_order`, `Branch_money_convert`, `Branches` (branch master), plus the catalogue tables `sys*`.

### 4.2 Columns verified per table (the financial core)

| Table | Columns (verified) |
| --- | --- |
| `Branches_Cash_disk_close` | `cdc_id`, `cdc_cash_id`, `cdc_emp_id`, `cdc_shift_start_time`, `cdc_start_cash`, `cdc_curr_cash`, `cdc_act_cash`, `cdc_to_emp_id`, `cdc_fcs_id`, `cdc_trans_value`, `cdc_notice`, `insert_uid`, `insert_date` |
| `Branches_customer` | `customer_class_id`, `customer_current_money`, `customer_max_money`, `customer_rate_pay`, `customer_start_money`, `cust_active_date`, `cust_max_credit`, `deleted` |
| `Branches_Vendor` | `vendor_current_money`, `vendor_start_credit`, `ven_deleted` |
| `Branches_employee_edit` | `basic_salary`, `more_salary`, `absence_money`, `allaw_r_sale`, `emp_add_cust`, `emp_add_product`, `emp_commission1`, `emp_commission2`, `emp_cust_max_money`, `emp_del_cust`, `emp_edit_cust`, `emp_edit_product`, `emp_edit_sell_price`, `emp_r_sale_bill_num`, `emp_r_sale_date`, `max_disc_money`, `max_disc_per`, `show_cash_disk_history`, `show_total_sales_report` |
| `Branches_products_edit` | `product_big_number`, `product_small_number`, `product_disc1`, `product_disc2`, `product_drug`, `product_has_expire`, `product_made`, `product_minus`, `product_unit1_sale`, `unit2_sell_price_clause`, `unit3_sell_price_clause` |
| `Branches_purchase_header` | `back_number`, `bill_other_expenses`, `insert_date`, `update_date`, `total_after_back`, `total_back` |
| `Branches_purchase_details` | `details_id`, `buy_price`, `sell_price`, `tax_price`, `co_tax_price`, `gain_price`, `back_amount`, `back_bouns`, `back_price`, `back_tax_price`, `insert_date`, `update_date` |
| `Branches_back_purchase_details` | `amount`, `buy_price`, `tax_price`, `unit_ch`, `unit_id`, `insert_date` |
| `Branches_sales_header` | `bill_other_expenses`, `customer_disc_per`, `major_customer_part`, `total_disc_money`, `total_disc_per`, `total_product_disc` |
| `Branches_sales_details` | `back_unit_change`, `sale_unit_change` |
| `Branches_rep` | `rep_sales_date`, `rep_purchase_date`, `rep_customer_date`, `rep_vendor_date`, `rep_cash_disk_close_date`, `rep_last_customer_id`, `rep_last_vendor_id`, `rep_last_pd_id`, `rep_last_pa_id`, `rep_last_group_id`, `rep_last_cash_disk_close_id`, `rep_last_shortcoming_id`, `rep_last_unit_id`, `rep_last_unit_date` |
| `Sales_delivery_del_header` | `bill_cash`, `bill_extra_expenses`, `cashier_disk_id`, `contract_id`, `customer_disc_per`, `insert_date`, `insert_uid`, `major_company_part`, `sale_class`, `total_disc_money`, `total_disc_per`, `total_product_disc` |
| `Sales_delivery_del_details` | `disc_money`, `disc_per`, `update_date` |
| `Sales_header` | `money_change`, `network_money`, `network_id` |
| `Sales_trans_h` | `sth_back`, `sth_cash`, `sth_pc_name`, `sth_point`, `sth_notice`, `cashed` |
| `Sales_trans_d` | `r_s_unit_ch` |
| `Pur_trans_d` | `itm_back`, `itm_back_qty`, `itm_cost`, `itm_tax_price`, `quanty` |
| `Pur_trans_h` | `ven_bill_date`, `ord_typ` |
| `Item_Catalog` | `itm_co_price`, `itm_co_disc`, `itm_deleted` |
| `Item_changes` | `insert_date` |
| `Vendor` | `vendor_id`, `vendor_code`, `vendor_name_ar`, `vendor_name_en`, `mobile`, `address_`, `company_code`, `vendor_max_money`, `vendor_current_money`, `ven_bill_no`, `ven_return`, `deleted` |
| `Customer` | `customer_id`, `customer_current_money`, `customer_max_credit`, `customer_rate_pay`, `customer_start_money`, `customer_class_id`, `cust_active_date`, `cust_start_money`, `cust_pay_disc`, `customer_insurance_code`, `customer_disc_import`, `deleted` |
| `Employee` | `username`, `password`, `basic_salary`, `birth_date`, `card_place`, `work_date`, `use_compu`, `update_uid`, `update_date` |
| `F_Cash_Store` | `fcs_code`, `fcs_name_ar`, `fcs_name_en`, `fcs_type`, `fcs_bank_id` |
| `gedo_funds` | `gf_id`, `gf_form_type`, `gf_from_id`, `gf_from_type`, `gf_gedo_type`, `gf_id_cash`, `gf_notes`, `gf_to_id`, `gf_to_type`, `gf_value` |
| `Gedo_customers` | `gc_for_me` |
| `Gedo_Vendors` | `gv_for_me`, `gv_for_him` |
| `customer_contracts` | `cc_cust_id`, `cc_disc_perc`, `cc_disc_rule`, `cc_pay_perc`, `cc_pay_rule`, `cc_pay_value`, `cc_imported_items_disc` |
| `Check` | `ch_number`, `ch_status`, `insert_date`, `update_date`, `gf_id_cash` |
| `Bank` | present with `PK_Bank`; also `co_bank` on the company table |
| `Tuning_accounts` | `reason_id` |
| `Branch_money_order` | `order_class`, `order_value`, `is_open`, `from_branch`, `to_branch`, `to_branch_id` |
| `Branch_money_convert` | `convert_value` |
| `Branch` | `branch_name`, `branch_tel`, `branch_ip1`, `branch_ip2` |
| `Shortcoming` | `update_date` |
| `Products_online` | `product_small_number` |

### 4.3 Columns recovered without a verified table binding

These are read from the catalog in creation order. The table they belong to is **[I]**, the column name is **[V]**.

`work_date`, `mobile`, `home_tel`, `address`, `card_id`, `card_date`, `card_place`, `active`, `max_disc_per`, `max_disc_money`, `show_buy`, `show_cash_disk_history`, `show_total_sales_report`, `use_comput`, `username`, `salary_typ`, `basic_salary`, `more_salary`, `emp_add_product`, `emp_edit_product`, `emp_r_sale_date`, `emp_add_cust`, `emp_edit_cust`, `emp_del_cust`, `emp_commission1`, `emp_commission2`, `absence_money`, `allaw_r_sale`, `ch_id`, `branch_id`, `in_type`, `counter_id`, `product_id`, `store_id`, `amount`, `exp_date`, `form_type`, `form_notice`, `sell_price`, `buy_price`, `tax_price`, `ic_sell_price`, `ic_pharm_price`, `ic_tax_price`, `ic_unit1_unit2`, `ic_unit1_unit3`, `customer_house_nou`, `customer_pay_type_`, `contract_id`, `product_change_id`, `sell_price_old`, `buy_price_old`, `tax_price_old`, `unit1_2_old`, `unit1_3_old`, `unit1_2`, `unit1_3`, `class`, `area_id`, `sales_man`, `sale_class_id`, `sell_price_buy`, `product_disc1`, `product_disc2`, `product_max_disc`, `bill_disc_per`, `bill_disc_money`, `cashier_id`, `bill_number`, `bill_date`, `notes`, `gf_id`, `back_number`, `sell_back`, `man_back_details`, `emp_deduction`, `month_salary`, `day_class`, `bill_tax`, `co_tax_price`, `company_edit_id`, `insert_type`, `company_id`, `company_code`, `co_name_ar`, `co_name_en`, `co_name1`..`co_name6`, `dividends_id`, `barcode1`..`barcode6`, `barcode_tel`, `pa_id`, `pd_code`, `pd_id`, `pdr_id`, `phr_id`, `product_int_code`, `product_scientific_name`, `product_unit3`, `sell_clause`, `pass`, `notes`.

### 4.4 Types

Column types are **[I]** throughout. The DB carries the full SQL Server type vocabulary (`bit`, `char`, `date`, `datetime`, `datetime2`, `decimal`, `float`, `geography`, `geometry`, `image`, `int`, `money`, `nchar`, `ntext`, `numeric`, `nvarchar`, `real`, `smallint`, `sysname`, `text`, `time`, `timestamp`, `tinyint`, `varbinary`, `varchar`, `xml` are all in the catalog) **[V]**, and the name conventions plus the XML samples pin the rest: `*_id`, `*_uid`, `*_number` are int; `*_money`, `*_price`, `*_value`, `*_disc*`, `*_salary`, `*_cash`, `*_amount` are money or numeric(18,4) (the XML samples carry four decimals); `*_date`, `*_time` are datetime; `active`, `deleted`, `show_*`, `is_open`, `product_has_expire`, `use_comput` are bit; names, notes and addresses are nvarchar.

---

## 5. File formats the reports and screens exchange

Three XML samples sit in the program folder and are the only written specification of the import/export formats **[V]**.

**`buy_bill_temp/22-2024113882648-ابن سينا فارما - القديمة.xml`** (purchase bill staging):

```xml
<NewDataSet><bill>
  <code>3231</code><count>5</count><date>01/10/2027</date>
  <bouns>0.00</bouns><sale>33.0000</sale>
  <d_q>0.0000</d_q><d_n>0.0000</d_n>
  <disc_q>6.6000</disc_q><disc_n1>20.0</disc_n1><disc_n2>0</disc_n2>
  <buy>26.4000</buy>
</bill></NewDataSet>
```

**`start_stock_temp/1-2864.xml`** (opening stock) carries the same fields plus `unit` (Arabic unit name, here `علبة`, "box"), `unit_code` and `unit_ch`.

**`order_bill_temp/29-مخزن الخليل - ميت غمر.xml`** (purchase order) is only `code` and `count`, one `bill` element per line, 13 KB of them.

Mapping to the database **[I]**: `code` is the product code (`pd_code` or `product_int_code`), `count` the quantity, `sale` the sell price, `buy` the net buy price after discount, `d_q` / `d_n` the per-unit and per-line discounts, `disc_q` the resulting discounted unit price, `disc_n1` the discount percent and `disc_n2` a second discount, `bouns` the bonus quantity, `date` the expiry date. The `buy` of 26.4000 against a `sale` of 33.0000 with `disc_q` 6.6000 and `disc_n1` 20.0 is consistent with `33.00 - 6.60 = 26.40`, which is the arithmetic the purchase details report prints (`buy_price`, `tax_price`, `gain_price`) **[I]**.

---

## 6. Coverage and gaps

**Covered.**
* All 122 report classes and the 28 barcode label classes, named and grouped by business area, with the cash, customer, supplier and profit groups described report by report.
* The report window, the picker screens and the shared filter block, including the `Branches_rep` mechanism that pre-fills every report with the last used date and ids.
* The per-user switches that gate the cash-disk and total-sales reports.
* The financial core of the schema: 60 tables named, roughly 250 columns bound to a named table with a constraint or index name, and another 100 columns recovered with an inferred binding.
* The three XML import formats and the print configuration that decides receipt versus A4 versus label.

**Gaps, in order of what they cost the user.**
1. **No report definitions.** The `.rpt` files are not in the repository and are not embedded in the executable, so no report's column order, grouping, sorting, totals row position or Crystal formula can be stated as fact. Everything in section 3 about columns and totals is a reasoned guess from the schema. If the user has a live install, the `.rpt` files sit in the program folder next to `e-Stock.exe` and would close this gap completely.
2. **Screen labels are unreadable.** SmartAssembly encrypted the string literals, so no button caption, column header or message text can be quoted. Screens are described from behaviour, not from their wording.
3. **No column types from the catalog.** The type codes are in the MDF rows but not recoverable by name matching; types in section 4.4 are inferred.
4. **The connection string is encrypted.** `setting.ini` holds `Key1`..`Key11` and a plain server address; the login is derived by the app, so the database was read offline from the MDF rather than queried.
5. **Report-to-table binding is inferred.** Several report names map onto more than one plausible table set (`money_status_rpt`, `treasury_rpt`); the columns listed for those are the most likely, not proven.
6. **The 85 numeric-named files in `E-Stock/e-Stock/` are not reports.** Every one is 462,011 bytes and `file` reports JPEG, 1350x700, Photoshop, 2015. They are a single duplicated image, not screenshots and not report data.
