# E-Stock: database schema (stock_Data.MDF)

Program folder: `E-Stock/` in `drehabtarif/all_system`.
Files examined: `E-Stock/stock_Data.MDF` (27,394,048 bytes), `E-Stock/stock_Log.LDF` (1,048,576 bytes),
`E-Stock/setting.ini`, `E-Stock/e-Stock/e-Stock.exe` (22.4 MB), `E-Stock/e-Stock/e-Stock-MS.dll`,
`E-Stock/buy_bill_temp/*.xml`, `E-Stock/order_bill_temp/*.xml`, `E-Stock/start_stock_temp/*.xml`.

Everything below was read from a scratch copy downloaded into a sandbox. No original file and no live
database was opened for writing, and nothing was changed anywhere.

## Verification legend

Every statement carries one of these marks:

* **[V]** verified by reading the bytes. Either decoded from the SQL Server catalog inside `stock_Data.MDF`
  (`sys.sysschobjs` object names, `sys.syscolpars` column names and ordinals), or read from a file in the repo.
* **[I]** inferred. A reasonable reading of the evidence (naming, related columns, the program's own XML
  import files, the report list), but not proven by a direct read.

Where I could not establish something at all, it is listed in "Gaps" at the end rather than guessed.

## 1. What this program is

E-Stock is an Arabic, multi-branch stock and pharmacy-inventory program. The database is SQL Server and the
application is a .NET 4 WinForms desktop program (`e-Stock.exe`, assembly `e-Stock 1.0.0.0`, CLR v4.0.30319)
that prints through Crystal Reports. **[V]**

The functional reach, judged from the table and report names: purchases and purchase returns, sales and sales
delivery, POS cashier shifts and cash-drawer closing, stock on hand per store and expiry, price and quantity
change history, customer and vendor accounts with running balances, instalment sales, post-dated cheques,
a general ledger ("Gedo") module, employee salaries and commissions, branch replication, and a permissions
matrix per employee. **[V for the table names, I for the reading of what each module does]**

Two consequences of how it is built matter for anyone designing a replacement:

* **The application logic is not in the database.** There are no user stored procedures and no user views in
  `stock_Data.MDF`; the only procedure text in the file is SQL Server's own `dbo.dt_*` upgrade helper set. All
  business rules live in the obfuscated .NET assembly (SmartAssembly, with encrypted string literals), so no
  SQL statement or formula can be read out of the executable. **[V]**
* **The database carries its own denormalised copies.** Several tables duplicate live data
  (`Products_online`, `item_purchasing`, `item_changes_report`, `Sales_details_Temp`, `pur_trans_h_temp`,
  `Branches_*`), so a single fact can exist in two or three places. **[V]**

## 2. Facts about the database file

| Fact | Value | Mark |
|---|---|---|
| Engine | Microsoft SQL Server data file, 8 KB pages, 3,344 pages | [V] |
| System catalog present | `sys.sysschobjs` (57 pages), `sys.syscolpars` (85 pages), `sysallocunits`, `sysrowsets`, `sysrscols`, `sysidxstats`, `sysiscols`, `sysscalartypes`, `syssingleobjrefs`, `sysmultiobjrefs`, `sysowners`, `syscerts`, `sysxml*` | [V] |
| Lineage | upgraded from a SQL Server 2000 database: `dtproperties` plus the `dbo.dt_*` helper procedures are the SQL 2000 upgrade leftovers | [V] |
| Transaction log | 1 MB, i.e. shrunk or grown only to minimum. No useful history is recoverable from it | [V] |
| Service Broker / FILESTREAM | enabled (queue tables `queue_messages_*`, `filestream_tombstone_*`, `sys.services`). Not used by the program | [V] |
| Objects carrying column metadata | 208 | [V] |
| Business tables resolved by name | 139 | [V] |
| Business columns | 2,248 | [V] |
| `PK_` primary-key constraints | 59 | [V] |
| `DF_` default constraints | 457 | [V] |
| Foreign keys | none. No `FK_` object exists and no constraint carries a foreign-key name | [V] |
| User views / procedures / triggers | none | [V] |
| `rowversion` / `timestamp` column | none anywhere | [V] |
| Connection settings | `setting.ini`: `[Database] Server=...` (a single server address) plus eleven encrypted keys and print/POS settings | [V] |

## 3. Naming conventions that reveal the design

These are consistent enough to read the schema without the source code. **[V for the names, I for the reading]**

* `Branches_<something>` is a per-branch replica of `<something>`: `Branches_sales_header`,
  `Branches_purchase_details`, `Branches_products_edit`, `Branches_customer`, `Branches_Vendor`,
  `Branches_employee_edit`, and so on. Each has its own `PK_` and its own `insert_*`/`update_*` columns.
* `Gedo_*` is the ledger and instalment module (`Gedo_Financial`, `Gedo_installment`, `Gedo_Dividends_paied`,
  `Gedo_Vendors`, `Gedo_customers`, `Gedo_branches`, `Gedo_employee`).
* `item_*` and `Product_*` are the stock side: `item_purchasing`, `item_return_purchasing`,
  `item_changes_report`, `item_qty_update_report`, `Product_Amount`, `Product_Changes`, `Product_price_change`.
* `pur_trans_*` and `Sales_delivery_*` are an older naming layer that still exists next to the newer
  `Purchase_*` / `Sales_*` tables (`pur_trans_h_temp`, `Pur_trans_d_itm`, `Sales_deliv_h`).
* `*_edit` tables are change logs (`Branches_products_edit` with `insert_type` and `product_edit_id`).
* `*_report`, `*_online`, `*_Temp` are derived copies, not sources of truth.
* Column suffixes carry the type: `_id` int key, `_code` business code, `_name_ar` / `_name_en` text,
  `_date` datetime, `_money` / `_price` / `total_*` money, `_per` percentage, `_uid` user id, `_type` / `_class`
  small code.
* Every editable table carries `insert_uid`, `insert_date` and usually `update_uid`, `update_date`. These are
  the only change-tracking columns in the database.

## 4. Column types

This is the one part of the schema I could not read exactly. **[V for the limitation]**

The SQL Server catalog stores each column's type in a binary record layout inside `sys.syscolpars`. I could
decode the object id, the ordinal and the column name of every column, and I verified the decode against
tables whose shape is known from the program itself (`sysallocunits` ordinals 6 to 9 line up exactly), but the
type/size fields in that record could not be isolated with certainty offline. Rather than publish a table of
types that might be wrong, the type below is **inferred from the column's role and from the program's own
export files**:

| Column pattern | Inferred type | Evidence |
|---|---|---|
| `*_id`, `*_uid`, `id`, `counter_id`, `class` | `int` | used as join keys and ordinals throughout [I] |
| `*_date`, `bill_date`, `exp_date`, `insert_date`, `update_date` | `datetime` | XML import files carry `01/10/2027`, `01/00/2000` date strings [V for the format, I for the storage type] |
| `*_money`, `*_price`, `total_*`, `bill_cash`, `*_amount` (money sense), `gain_price`, `tax_price`, `bouns` | `decimal(18,4)` (or `money`) | the program's own import XML writes four decimals: `125.0000`, `26.4000`, `6.6000` [V] |
| `*_per`, `disc_per`, `bill_disc_per`, `total_disc_per` | `decimal(9,4)` or `decimal(5,2)` | percentages are written as `20.0`, `0.0` in the same XML [V] |
| `amount`, `quanty`, `*_qty`, `bouns` (quantity sense) | `decimal(18,3)` | the same XML writes `3.501`, `0.950` for quantities and `1.000` for integers [V] |
| `active`, `deleted`, `back`, `is_server`, `product_has_expire`, `product_allow_disc`, `amount_zero`, `no_decimal`, `no_exp`, `auto_unsaved`, `cashed` | `bit` | they are 0/1 flags with `DF_` defaults of `((0))` or `((1))` [V] |
| `*_name_ar`, `*_name_en`, `*_address`, `notes`, `tel`, `mobile`, `*_code` | `nvarchar(...)` | Arabic text is stored, and names are bilingual pairs [V] |
| `*_type`, `*_class`, `status`, `pur_typ` | `smallint` / `tinyint` | small code sets [I] |

If the exact types matter for the rebuild, they can be dumped in one query against a restored copy:

```sql
SELECT TABLE_NAME, ORDINAL_POSITION, COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH,
       NUMERIC_PRECISION, NUMERIC_SCALE, IS_NULLABLE, COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
ORDER BY TABLE_NAME, ORDINAL_POSITION;
```

That query is the only thing standing between this document and a byte-exact schema.

## 5. Keys, defaults, and what is missing

**Primary keys.** 59 tables carry a constraint named `PK_<Table>`. The list is in the inventory below. The
notable absences are the live transaction tables themselves: `Sales_header`, `Sales_details`,
`Purchase_header`, `Purchase_details`, `Sales_delivery_header`, `Sales_delivery_details`, `Product_Amount`,
`Customer_cust`, `Vendor_ven`, `installment`, `Checks`, `Tuning_accounts`, `item_purchasing`,
`Products_online`, `Sales_details_Temp`, `pur_trans_h_temp` and about 60 more have no `PK_` constraint.
Their per-branch copies (`Branches_sales_header`, `Branches_purchase_header`, `Branches_sales_details`,
`Branches_purchase_details`) do have one. **[V for the constraint names]**

In practice the identity of a document row is `sales_id` / `purchase_id` / `details_id`, allocated by the
application, not by the database. Nothing in the database prevents a duplicate id. **[I]**

**Foreign keys.** There are none. No `FK_` object exists, and the only constraint families in the catalog are
`PK_` and `DF_`. Every relationship described in section 6 is enforced, if at all, by application code.
Consequences: deleting a header leaves its detail rows behind, a detail row can point at a product that no
longer exists, and no cascade or restrict rule protects a bill from being orphaned. **[V]**

**Defaults.** 457 `DF_<Table>_<column>` constraints could be attributed to a table and a column (the catalog holds more constraint names than I could strip cleanly, so this is a floor). They mark the columns the program always writes with a
zero or a date: for example `DF_Products_deleted`, `DF_Products_buy_price`, `DF_Products_tax_price`,
`DF_Sales_header_network_money`, `DF_co_inf_num_of_copy`, `DF_Start_stock_header_insert_date`,
`DF_Branches_purchase_header_insert_date`. A column that has a default is a column the app treats as
"always present, usually zero". **[V]**

**Indexes.** No `IX_` or `_WA_Sys_` names exist in the catalog. Any index that exists was created without an
explicit name, or there are none beyond the clustered primary keys. `Products` alone occupies 2,255 pages
(about 18 MB of the 27 MB file), so it almost certainly has at least a clustered index on `product_id`. **[I]**

**Change tracking.** No `rowversion`, no history table for document edits, no trigger. `Branches_*_edit`
tables record master-data edits only (products, customers, vendors, employees, units, groups, descriptions,
companies), each with `insert_type` and its own `*_edit_id`. **[V]**

## 6. Relations

None of these are enforced by the database. Each is read from column names and from the id columns that
appear on both sides. **[I, with the column names themselves verified]**

**Documents and their lines**

```
Sales_header.sales_id       1 ── n  Sales_details.sales_id
Sales_header.sales_id       1 ── n  Sales_details_Temp.sales_id        (unsaved/held bill)
Sales_header.sales_id       1 ── n  Branches_sales_details.sales_id
Sales_header.sales_id       1 ── n  Branches_sales_details_back.sales_id
Purchase_header.purchase_id 1 ── n  Purchase_details.purchase_id
Purchase_header.purchase_id 1 ── n  Branches_purchase_details.purchase_id
Purchase_header.purchase_id 1 ── n  Branches_purchase_details_back.purchase_id
Purchase_header.order_id    1 ── 1  Order_header.order_id
Back_purchase_header        1 ── n  Back_purchase_details
Sales_delivery_header       1 ── n  Sales_delivery_details
Branches_sales_header       1 ── n  Branches_sales_details
Branches_purchase_header    1 ── n  Branches_purchase_details
```

**Parties**

```
Sales_header.customer_id      ── Customer.customer_id
Sales_header.cashier_id       ── Employee.emp_id
Sales_header.store_id         ── Stores.store_id
Sales_header.gf_id            ── Gedo_Financial.gf_id
Sales_header.contract_id      ── customer_contracts.contract_id
Sales_header.delivery_man_id  ── Employee.emp_id
Purchase_header.vendor_id     ── Vendor.vendor_id
Purchase_header.customer_id   ── Customer.customer_id     (customer returns)
Purchase_header.gf_id         ── Gedo_Financial.gf_id
Checks.gf_id                  ── Gedo_Financial.gf_id
Checks.gf_id_cash             ── Gedo_Financial.gf_id
```

**Stock**

```
Sales_details.product_id      ── Products.product_id
Purchase_details.product_id   ── Products.product_id
Product_Amount.product_id     ── Products.product_id
Product_Amount.store_id       ── Stores.store_id
Product_Amount.vendor_id      ── Vendor.vendor_id
Products.group_id             ── Product_groups.group_id
Products.company_id           ── Companys.company_id
Products.site_id              ── Sites.site_id
Products.pd_id                ── Product_description.pd_id
Products.product_unit1/2/3    ── Product_units.unit_id
Start_stock_header            ── Start_stock_details
Shortcoming.product_id        ── Products.product_id
```

**The ledger is polymorphic.** `Gedo_Financial` has no fixed counterparty: it stores
`gf_from_type` + `gf_from_id` and `gf_to_type` + `gf_to_id`, plus `gf_value`, `gf_gedo_type`, `gf_form_type`,
`gf_computer` and `gf_actual_cashier`. That means one journal table serves customers, vendors, employees,
banks, cash boxes and the treasury, and the meaning of `gf_from_id` depends on the value of `gf_from_type`.
The same pattern repeats in `Tuning_accounts` (`who_class` + `who_id`) and `Shortcoming` (`class` +
`product_id`). **[V for the columns, I for the reading]**

**Branch replication.** `Branches` is the replication register: for each entity it stores the highest id seen
(`rep_last_sales_id`, `rep_last_purchase_id`, `rep_last_product_id`, `rep_last_customer_id`,
`rep_last_vendor_id`, `rep_last_pa_id`, `rep_last_master_pa_id`, `rep_last_sales_details_id`,
`rep_last_cash_disk_close_id`, and so on, 30 such columns) with a companion `rep_*_date` for most of them,
plus `is_server`. **[V]**

## 7. Money and quantities: what is stored, what is derived

This is the part of the schema that decides whether a rebuild can be trusted, so it is worth being blunt: in
E-Stock almost every total is **stored**, and almost nothing is recomputed from the lines.

### 7.1 Totals stored on the document header

`Sales_header` keeps the whole arithmetic of the bill on the header row:

| Column | Meaning |
|---|---|
| `product_number` | number of lines on the bill |
| `bill_money_befor` | bill value before discount |
| `total_bill` | bill value |
| `total_after_disc` | value after discount |
| `total_bill_net` | net payable |
| `total_disc_per` | discount percentage, stored |
| `total_disc_money` | discount amount, stored |
| `total_product_disc` | sum of per-line product discounts, stored |
| `customer_disc_per` | customer-level discount percentage, stored |
| `bill_cash` | cash tendered |
| `bill_other_expenses` | other charges |
| `major_customer_part` | the customer's share, stored |
| `network_money`, `money_change` | card/network amount and change |

`Purchase_header` does the same with `total_bill`, `bill_disc_per`, `bill_disc_money`,
`bill_other_expenses`, `bill_tax`, `total_back`, `total_after_back`, `back_number`, `sell_back`. **[V]**

`Sales_details` stores `total_sell` per line, next to `amount`, `sell_price`, `disc_money` and `disc_per`.
`Purchase_details` stores `gain_price`, `tax_price` and `co_tax_price` per line. **[V]**

So a bill's total is a fact written once, at save time, by the application. Nothing in the database derives it
from the lines. **[V for the columns, I for the "written at save time" part, since the writer is app code]**

### 7.2 Balances stored on the party row

| Table | Stored balance columns |
|---|---|
| `Customer` | `customer_current_money`, `customer_start_money`, `customer_max_money`, `customer_rate_pay`, `customer_pay_type` |
| `Vendor` | `vendor_current_money`, `vendor_start_money`, `vendor_max_money`, `ven_return` |
| `installment` | `cu_total`, `cu_start`, `cu_end`, `cu_month_num`, `cu_month_money`, `cu_current_credit` |
| `Customer_cust`, `Vendor_ven` | per-branch copies of the same running balances |
| `Gedo_Vendors`, `Gedo_customers` | ledger-side balances |

**[V]**

`customer_current_money` is a running balance kept on the customer row, not the sum of the customer's
documents. `installment.cu_current_credit` is the remaining debt on an instalment sale, also stored. **[I]**

### 7.3 Stock stored as a quantity, not derived from movements

`Product_Amount` holds one row per product + store + vendor + expiry, with `amount`, `buy_price`,
`sell_price`, `tax_price`, `exp_date` and a `pa_id`. `store_item_qty` and `Product_amount_update` carry the
same idea in other shapes. Stock on hand is therefore a stored number that the application increments and
decrements; it is not the sum of purchase lines minus sales lines minus returns. **[V for the columns, I for
the mechanism]**

### 7.4 Returns live inside the original line

There is no separate return document for a sale. The line carries the return:

* `Sales_details`: `back` (flag), `back_amount`, `back_price`, `back_unit`, `back_unit_change`, `back_gf_id`
* `Purchase_details`: `back`, `back_amount`, `back_price`, `back_bouns`, `back_tax_price`, `back_details_1`,
  `back_details_2`
* Header: `Sales_header.back`, `Purchase_header.back` + `total_back` + `total_after_back` + `back_number`

**[V]**

Net quantity is therefore `amount - back_amount`, computed at read time. The original bill, once printed,
never changes; the row behind it does. A report that asks "what was sold on 3 March" and a report that asks
"what was sold on 3 March, net of what came back in April" give different answers from the same row, and
neither can be dated without the return date, which is not stored on the line. **[I, strongly implied by the
absence of a back_date column]**

### 7.5 What breaks on delete

Because there are no foreign keys and no cascade, and because totals, balances and stock are stored rather
than derived, a delete is not a single event:

1. Deleting a `Sales_header` row leaves its `Sales_details` rows pointing at a `sales_id` that no longer
   exists. Nothing rejects the delete. **[V]**
2. The customer's `customer_current_money`, the product's `Product_Amount.amount`, and the `Gedo_Financial`
   row created for the bill are only corrected if the application performs three further writes. If the
   delete happens any other way (a manual statement, a failed save, a restored backup, a replication
   conflict), those three numbers stay wrong. **[I]**
3. `item_purchasing` and `Products_online` keep their own copy of the deleted data. They are not tied to the
   source row by any constraint. **[V]**
4. Nothing records that a document ever existed. There is no deletion log and no `deleted` flag on the
   transaction tables; `deleted` exists only on master data (`Products.deleted`, `Customer.deleted`,
   `Vendor.deleted`). **[V]**

### 7.6 What breaks on a backdated edit

* `bill_date` is entered by the user. `insert_date` carries a `DF_` default of the current date. The two are
  independent, and only `bill_date` is what reports filter on. **[V for the columns, I for the filtering]**
* There is no posting flag, no closed-period table and no lock date anywhere in the schema, so a bill dated
  into last month is indistinguishable from one that was entered last month. **[V for the absence]**
* `update_date` is written only when the application performs an update. A row changed by any other route
  keeps its old `update_date`, and with no `rowversion` there is no way to detect that the row changed. **[V]**
* **Replication misses it.** `Branches` tracks each entity by highest id (`rep_last_sales_id`,
  `rep_last_purchase_id`, `rep_last_product_id`, ...). A new row gets a higher id and replicates; an **edit
  or a delete of an older row sits below the watermark and never replicates**, and a correction applied to a
  past document is invisible to every other branch. This is the same failure the program shows in its own
  design, and it is the reason the branch copies can drift from the master. **[V for the columns, I for the
  watermark behaviour]**
* The date columns that do exist (`rep_sales_date`, `rep_purchase_date`, `rep_product_date` and their
  siblings) suggest the program tried a date-based pass as well, but they sit next to the id columns and
  there is no rule in the database that says which one wins. **[I]**

### 7.7 The reconciliation the vendor already built

Two tables exist only because stored balances drift: `Tuning_accounts` (`class`, `who_class`, `who_id`,
`Tuning_accounts_reason_id`, `Tuning_accounts_money`, `notes`) and `Tuning_accounts_reason`. Together with
`Gedo_Financial` they are the manual correction path: someone posts an adjustment against a party, with a
reason, to make the stored balance match reality. Their existence is the clearest evidence that the stored
balances are not self-healing. **[V for the tables, I for the reading]**

`Cash_disk_close` follows the same pattern inside the shift: `cdc_start_cash`, `cdc_curr_cash`,
`cdc_act_cash`, `cdc_trans_value`, `cdc_fcs_id`. The expected cash and the counted cash are both stored, so
the difference is a stored fact rather than a computed one. **[V]**

## 8. The permission model

`EMP_CONTROL` is 178 columns: `emp_id` plus 177 permission columns named `A1` to `A10`, `B0` to `B33`, `C1` to
`C7`, `D1` to `D11`, `E1` to `E8`, `F1` to `F26`, `G1` to `G30`, `GA` to `GA6`, `H1`, `H2`, `I1` to `I18`,
`J1` to `J24`, plus lowercase strays (`g25`, `j19` to `j24`). Each column is one screen or one action, and
119 of them carry `DF_` defaults. Adding a screen means adding a column to a live table with 178 columns. **[V]**

`user_login` is the login table (5 columns). `co_inf` holds company identity and POS behaviour:
`mini_money`, `num_of_copy`, `no_decimal`, `no_exp`, `auto_unsaved`, `bar_type`, `bar_size`,
`s_print_type`, `s_intro`, `s_co_name`, `s_co_tel`, `s_finish`, and the online-sync pointers
`online_product_id`, `product_price_update_id`, `product_update_id`. **[V]**

## 9. Where the screens read and write

The chunk assigned to me is the schema, not the screens, so this is a map rather than a description:

| Screen family (from report and table names) | Writes | Reads |
|---|---|---|
| Purchase invoice / purchase order | `Purchase_header`, `Purchase_details`, `Product_Amount`, `Gedo_Financial`, `item_purchasing` | `Products`, `Vendor`, `Stores` |
| Purchase return | `Back_purchase_header`, `Back_purchase_details`, `Branches_back_purchase_*`, `Purchase_details.back_*` | same |
| Sales / POS | `Sales_header`, `Sales_details`, `Product_Amount`, `Gedo_Financial`, `Customer.customer_current_money` | `Products`, `Customer`, `Employee` |
| Sales delivery | `Sales_delivery_header`, `Sales_delivery_details`, `Sales_deliv_h` | `Customer`, `Products` |
| Held / unsaved bill | `Sales_details_Temp`, `pur_trans_h_temp` | - |
| Stock take / shortage | `Shortcoming`, `Branches_shortcoming`, `Start_stock_header`, `Start_stock_details` | `Product_Amount` |
| Cash drawer | `Cash_disk_close`, `Branches_Cash_disk_close` | `Employee`, `Gedo_Financial` |
| Customer / vendor account | `Customer`, `Vendor`, `Customer_cust`, `Vendor_ven`, `Gedo_Financial`, `Tuning_accounts` | documents |
| Instalments | `installment`, `installment_state`, `Gedo_installment` | `Sales_header` |
| Cheques | `Checks` | `Gedo_Financial` |
| Products / price lists | `Products`, `Product_Amount`, `Product_price_change`, `Product_Changes`, `Branches_products_edit` | `Product_groups`, `Companys`, `Product_units` |
| Branches / replication | `Branches`, all `Branches_*` | everything |
| Users / permissions | `user_login`, `EMP_CONTROL` | - |

**[V for the table names, I for the mapping]**

## 10. Full table and column inventory

139 tables resolved by name, 2,248 columns, in the order the database stores them. The `default` column marks
a `DF_` default constraint on that column. Types are the inferred ones from section 4.

| # | column | inferred type | default |
|---|---|---|---|

#### `Products` (61 columns) · PK `PK_Products`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `product_id` | int |  |
| 2 | `product_code` | nvarchar/int |  |
| 3 | `product_fast_code` | nvarchar/int |  |
| 4 | `product_int_code` | nvarchar/int |  |
| 5 | `product_name_ar` | nvarchar |  |
| 6 | `product_name_en` | nvarchar |  |
| 7 | `product_scientific_name` | ? |  |
| 8 | `product_drug` | ? |  |
| 9 | `company_id` | int |  |
| 10 | `product_has_expire` | bit |  |
| 11 | `site_id` | int |  |
| 12 | `product_buy_number` | int |  |
| 13 | `product_big_number` | int |  |
| 14 | `product_small_number` | int |  |
| 15 | `sell_price` | decimal(18,4) |  |
| 16 | `product_disc1` | ? | yes |
| 17 | `product_disc2` | ? | yes |
| 18 | `tax_price` | decimal(18,4) | yes |
| 19 | `buy_price` | decimal(18,4) | yes |
| 20 | `deleted` | bit | yes |
| 21 | `active` | bit |  |
| 22 | `product_unit1` | ? |  |
| 23 | `product_unit2` | ? |  |
| 24 | `product_unit3` | ? |  |
| 25 | `product_unit1_2` | ? |  |
| 26 | `product_unit1_3` | ? |  |
| 27 | `group_id` | int |  |
| 28 | `pd_id` | int |  |
| 29 | `product_print_barcode` | bit |  |
| 30 | `product_allow_disc` | bit |  |
| 31 | `product_max_disc` | ? |  |
| 32 | `insert_date` | datetime |  |
| 33 | `insert_uid` | int |  |
| 34 | `up_date` | datetime |  |
| 35 | `up_uid` | int |  |
| 36 | `notes` | nvarchar |  |
| 37 | `product_minus` | bit |  |
| 38 | `product_made` | ? |  |
| 39 | `product_int_code1` | ? |  |
| 40 | `product_int_code2` | ? |  |
| 41 | `product_int_code3` | ? |  |
| 42 | `product_int_code4` | ? |  |
| 43 | `product_sale_unit` | ? |  |
| 44 | `product_unit1_sale` | ? |  |
| 45 | `unit2_sell_price` | decimal(18,4) |  |
| 46 | `unit3_sell_price` | decimal(18,4) |  |
| 47 | `sell_clause` | bit |  |
| 48 | `unit2_sell_price_clause` | decimal(18,4) |  |
| 49 | `unit3_sell_price_clause` | decimal(18,4) |  |
| 50 | `amount_zero` | decimal(18,4) |  |
| 51 | `product_int_code5` | ? |  |
| 52 | `product_int_code6` | ? |  |
| 53 | `product_int_code7` | ? |  |
| 54 | `product_int_code8` | ? |  |
| 55 | `product_int_code9` | ? |  |
| 56 | `product_int_code10` | ? |  |
| 57 | `product_int_code11` | ? |  |
| 58 | `product_int_code12` | ? |  |
| 59 | `product_int_code13` | ? |  |
| 60 | `product_int_code14` | ? |  |
| 61 | `product_int_code15` | ? |  |

#### `co_inf` (41 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `com_name_ar` | nvarchar |  |
| 3 | `com_name_en` | nvarchar |  |
| 4 | `idl` | ? |  |
| 5 | `ide` | ? |  |
| 6 | `owner` | ? |  |
| 7 | `manegar` | ? |  |
| 8 | `tel` | nvarchar |  |
| 9 | `fax` | ? |  |
| 10 | `address` | nvarchar |  |
| 11 | `up_date` | datetime | yes |
| 12 | `uid` | ? |  |
| 13 | `s_print_type` | smallint/tinyint |  |
| 14 | `s_intro` | ? |  |
| 15 | `s_co_name` | ? |  |
| 16 | `s_co_tel` | ? |  |
| 17 | `s_finish` | ? |  |
| 18 | `s_idl` | ? |  |
| 19 | `s_ide` | ? |  |
| 20 | `s_cust` | ? | yes |
| 21 | `s_emp` | ? | yes |
| 22 | `mini_money` | decimal(18,4) | yes |
| 23 | `num_of_copy` | ? | yes |
| 24 | `bar_name` | ? |  |
| 25 | `bar_tel` | ? |  |
| 26 | `p_bar_name` | ? | yes |
| 27 | `p_bar_tel` | ? |  |
| 28 | `bar_type` | smallint/tinyint | yes |
| 29 | `bar_size` | ? | yes |
| 30 | `syndicate_id` | int |  |
| 31 | `branch_id` | int |  |
| 32 | `master_branch_id` | int |  |
| 33 | `logo` | ? |  |
| 34 | `main_eg1` | ? |  |
| 35 | `main_eg2` | ? |  |
| 36 | `online_product_id` | int |  |
| 37 | `product_price_update_id` | int |  |
| 38 | `product_update_id` | int |  |
| 39 | `no_decimal` | bit |  |
| 40 | `no_exp` | bit |  |
| 41 | `auto_unsaved` | bit |  |

#### `Sales_header` (38 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sales_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `customer_id` | int |  |
| 4 | `class` | smallint/tinyint |  |
| 5 | `product_number` | int |  |
| 6 | `bill_money_befor` | decimal(18,4) |  |
| 7 | `total_bill` | decimal(18,4) |  |
| 8 | `total_after_disc` | decimal(18,4) |  |
| 9 | `total_bill_net` | decimal(18,4) |  |
| 10 | `total_disc_per` | decimal(9,4) |  |
| 11 | `total_disc_money` | decimal(18,4) |  |
| 12 | `total_product_disc` | decimal(18,4) |  |
| 13 | `customer_disc_per` | decimal(9,4) |  |
| 14 | `bill_cash` | decimal(18,4) |  |
| 15 | `cashier_id` | int |  |
| 16 | `notes` | nvarchar |  |
| 17 | `bill_other_expenses` | ? |  |
| 18 | `gf_id` | int |  |
| 19 | `contract_id` | int |  |
| 20 | `major_customer_part` | ? |  |
| 21 | `bill_number` | ? |  |
| 22 | `back` | bit |  |
| 23 | `bill_date` | datetime |  |
| 24 | `compu_name` | ? |  |
| 25 | `cashier_disk_id` | int |  |
| 26 | `insert_uid` | int |  |
| 27 | `insert_date` | datetime |  |
| 28 | `update_uid` | int |  |
| 29 | `update_date` | datetime |  |
| 30 | `cust_name` | ? |  |
| 31 | `sale_class` | smallint/tinyint |  |
| 32 | `network_id` | int | yes |
| 33 | `network_money` | decimal(18,4) | yes |
| 34 | `money_change` | decimal(18,4) | yes |
| 35 | `delivery_man_id` | int |  |
| 36 | `ticket_name` | ? |  |
| 37 | `ticket_id` | int |  |
| 38 | `ticket_num` | ? |  |

#### `Companys` (11 columns) · PK `PK_Companys`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `company_id` | int |  |
| 2 | `company_code` | nvarchar/int |  |
| 3 | `co_name_ar` | nvarchar |  |
| 4 | `co_name_en` | nvarchar |  |
| 5 | `mobile` | nvarchar |  |
| 6 | `tel` | nvarchar |  |
| 7 | `address` | nvarchar |  |
| 8 | `deleted` | bit |  |
| 9 | `active` | bit |  |
| 10 | `insert_date` | datetime |  |
| 11 | `insert_uid` | int |  |

#### `Product_description` (7 columns) · PK `PK_Product_description`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `pd_id` | int |  |
| 2 | `pd_code` | nvarchar/int |  |
| 3 | `pd_name_ar` | nvarchar |  |
| 4 | `pd_name_en` | nvarchar |  |
| 5 | `deleted` | bit |  |
| 6 | `insert_date` | datetime |  |
| 7 | `insert_uid` | int |  |

#### `Product_Amount` (16 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 2 | `counter_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `store_id` | int |  |
| 5 | `vendor_id` | int |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `buy_price` | decimal(18,4) |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `tax_price` | decimal(18,4) |  |
| 10 | `exp_date` | datetime |  |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime |  |
| 13 | `update_uid` | int |  |
| 14 | `update_date` | datetime |  |
| 15 | `Product_update` | ? |  |
| 16 | `Product_update_date` | datetime |  |
| 17 | `pa_id` | int |  |

#### `Product_groups` (7 columns) · PK `PK_Product_groups`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `group_id` | int |  |
| 2 | `group_code` | nvarchar/int |  |
| 3 | `group_name_ar` | nvarchar |  |
| 4 | `group_name_en` | nvarchar |  |
| 5 | `deleted` | bit |  |
| 6 | `insert_date` | datetime |  |
| 7 | `insert_uid` | int |  |

#### `Start_stock_header` (10 columns) · PK `PK_Start_stock_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sstock_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `product_number` | int |  |
| 4 | `total_bill` | decimal(18,4) |  |
| 5 | `cashier_id` | int |  |
| 6 | `notes` | nvarchar |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime | yes |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime | yes |

#### `Account_Tree` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `account_id` | int |  |
| 2 | `account_code` | nvarchar/int |  |
| 3 | `account_name_ar` | nvarchar |  |
| 4 | `account_name_en` | nvarchar |  |
| 5 | `account_major` | ? |  |
| 6 | `account_start_money` | decimal(18,4) |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime |  |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime |  |

#### `EMP_CONTROL` (178 columns) · PK `PK_EMP_CONTROL`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `emp_id` | int |  |
| 3 | `A1` | ? | yes |
| 4 | `A2` | ? | yes |
| 5 | `A3` | ? | yes |
| 6 | `A4` | ? | yes |
| 7 | `A5` | ? | yes |
| 8 | `A6` | ? | yes |
| 9 | `A7` | ? | yes |
| 10 | `A8` | ? | yes |
| 11 | `A9` | ? | yes |
| 13 | `B1` | ? | yes |
| 14 | `B2` | ? | yes |
| 15 | `B3` | ? | yes |
| 16 | `B4` | ? | yes |
| 17 | `B5` | ? | yes |
| 18 | `B6` | ? | yes |
| 19 | `B7` | ? | yes |
| 20 | `B8` | ? | yes |
| 21 | `B9` | ? | yes |
| 22 | `B10` | ? | yes |
| 23 | `B11` | ? | yes |
| 24 | `B12` | ? | yes |
| 25 | `B13` | ? | yes |
| 26 | `B14` | ? | yes |
| 27 | `B15` | ? | yes |
| 28 | `B16` | ? | yes |
| 29 | `B17` | ? | yes |
| 30 | `B18` | ? | yes |
| 31 | `B19` | ? | yes |
| 32 | `B20` | ? | yes |
| 33 | `B21` | ? | yes |
| 34 | `B22` | ? | yes |
| 35 | `B23` | ? | yes |
| 36 | `B24` | ? | yes |
| 37 | `B25` | ? | yes |
| 38 | `B26` | ? | yes |
| 39 | `B27` | ? | yes |
| 40 | `B28` | ? | yes |
| 42 | `C1` | ? | yes |
| 43 | `C2` | ? | yes |
| 44 | `C3` | ? | yes |
| 45 | `C4` | ? | yes |
| 46 | `C5` | ? | yes |
| 47 | `C6` | ? | yes |
| 48 | `C7` | ? | yes |
| 50 | `D1` | ? | yes |
| 51 | `D2` | ? | yes |
| 52 | `D3` | ? | yes |
| 53 | `D4` | ? | yes |
| 54 | `D5` | ? | yes |
| 55 | `D6` | ? | yes |
| 56 | `D7` | ? | yes |
| 57 | `D8` | ? | yes |
| 58 | `D9` | ? | yes |
| 60 | `E1` | ? | yes |
| 61 | `E2` | ? | yes |
| 62 | `E3` | ? | yes |
| 63 | `E4` | ? | yes |
| 64 | `E5` | ? | yes |
| 66 | `F1` | ? | yes |
| 67 | `F2` | ? | yes |
| 68 | `F3` | ? | yes |
| 69 | `F4` | ? | yes |
| 70 | `F5` | ? | yes |
| 71 | `F6` | ? | yes |
| 72 | `F7` | ? | yes |
| 73 | `F8` | ? | yes |
| 74 | `F9` | ? | yes |
| 75 | `F10` | ? | yes |
| 76 | `F11` | ? | yes |
| 77 | `F12` | ? | yes |
| 78 | `F13` | ? | yes |
| 79 | `F14` | ? | yes |
| 80 | `F15` | ? | yes |
| 81 | `F16` | ? | yes |
| 82 | `F17` | ? | yes |
| 84 | `GA` | ? | yes |
| 85 | `GA1` | ? | yes |
| 86 | `GA2` | ? | yes |
| 87 | `GA3` | ? | yes |
| 88 | `GA4` | ? | yes |
| 89 | `GA5` | ? | yes |
| 90 | `GA6` | ? | yes |
| 91 | `G1` | ? | yes |
| 92 | `G2` | ? | yes |
| 93 | `G3` | ? | yes |
| 94 | `G4` | ? | yes |
| 95 | `G5` | ? | yes |
| 96 | `G6` | ? | yes |
| 97 | `G7` | ? | yes |
| 98 | `G8` | ? | yes |
| 99 | `G9` | ? | yes |
| 100 | `G10` | ? | yes |
| 101 | `G11` | ? | yes |
| 102 | `G12` | ? | yes |
| 103 | `G13` | ? | yes |
| 104 | `G14` | ? | yes |
| 105 | `G15` | ? | yes |
| 106 | `G16` | ? | yes |
| 107 | `G17` | ? | yes |
| 108 | `G18` | ? | yes |
| 109 | `G19` | ? | yes |
| 110 | `G20` | ? | yes |
| 112 | `H1` | ? | yes |
| 113 | `H2` | ? | yes |
| 115 | `I1` | ? | yes |
| 116 | `I2` | ? | yes |
| 117 | `I3` | ? | yes |
| 118 | `I4` | ? | yes |
| 119 | `I5` | ? | yes |
| 120 | `I6` | ? | yes |
| 121 | `G21` | ? |  |
| 122 | `G22` | ? |  |
| 123 | `F18` | ? |  |
| 124 | `E6` | ? |  |
| 125 | `E7` | ? |  |
| 126 | `F19` | ? |  |
| 127 | `F20` | ? | yes |
| 128 | `F21` | ? |  |
| 129 | `I7` | ? |  |
| 130 | `I8` | ? |  |
| 131 | `I9` | ? |  |
| 132 | `I10` | ? | yes |
| 133 | `I11` | ? |  |
| 134 | `I12` | ? |  |
| 135 | `I13` | ? |  |
| 136 | `I14` | ? |  |
| 137 | `I15` | ? |  |
| 138 | `I16` | ? |  |
| 139 | `I17` | ? |  |
| 140 | `I18` | ? |  |
| 141 | `B29` | ? |  |
| 142 | `G23` | ? |  |
| 143 | `D10` | ? | yes |
| 144 | `G24` | ? |  |
| 145 | `A10` | ? | yes |
| 146 | `B0` | ? | yes |
| 147 | `F22` | ? | yes |
| 148 | `F23` | ? | yes |
| 149 | `E8` | ? |  |
| 150 | `B30` | ? | yes |
| 151 | `B31` | ? |  |
| 153 | `J1` | ? |  |
| 154 | `J2` | ? |  |
| 155 | `J3` | ? |  |
| 156 | `J4` | ? |  |
| 157 | `J5` | ? |  |
| 158 | `J6` | ? |  |
| 159 | `J7` | ? |  |
| 160 | `J8` | ? |  |
| 161 | `J9` | ? |  |
| 162 | `J10` | ? |  |
| 163 | `J11` | ? |  |
| 164 | `J12` | ? |  |
| 165 | `J13` | ? |  |
| 166 | `J14` | ? |  |
| 167 | `J15` | ? |  |
| 168 | `J16` | ? |  |
| 169 | `J17` | ? |  |
| 170 | `J18` | ? |  |
| 171 | `F24` | ? |  |
| 172 | `B32` | ? |  |
| 173 | `g25` | ? |  |
| 174 | `j19` | ? |  |
| 175 | `j20` | ? |  |
| 176 | `j21` | ? |  |
| 177 | `j22` | ? |  |
| 178 | `j23` | ? |  |
| 179 | `j24` | ? |  |
| 180 | `B33` | ? |  |
| 181 | `F25` | ? |  |
| 182 | `G26` | ? |  |
| 183 | `G27` | ? |  |
| 184 | `G28` | ? |  |
| 185 | `G29` | ? |  |
| 186 | `G30` | ? | yes |
| 187 | `F26` | ? |  |
| 188 | `D11` | ? |  |

#### `Purchase_details` (23 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `purchase_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `exp_date` | datetime |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `bouns` | decimal(18,4) |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `buy_price` | decimal(18,4) |  |
| 10 | `gain_price` | decimal(18,4) |  |
| 11 | `tax_price` | decimal(18,4) |  |
| 12 | `back` | bit |  |
| 13 | `back_amount` | decimal(18,4) |  |
| 14 | `back_price` | decimal(18,4) |  |
| 15 | `back_bouns` | decimal(18,4) |  |
| 16 | `back_tax_price` | decimal(18,4) |  |
| 17 | `back_details_1` | ? |  |
| 18 | `back_details_2` | ? |  |
| 19 | `insert_uid` | int |  |
| 20 | `insert_date` | datetime |  |
| 21 | `update_uid` | int |  |
| 22 | `update_date` | datetime |  |
| 23 | `co_tax_price` | decimal(18,4) |  |

#### `Co_bank` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `bank_id` | int |  |
| 2 | `bank_code` | nvarchar/int |  |
| 3 | `bank_name_ar` | nvarchar |  |
| 4 | `bank_name_en` | nvarchar |  |
| 5 | `bank_address` | ? |  |
| 6 | `bank_tel` | ? |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime |  |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime |  |

#### `Jobs` (8 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `job_id` | int |  |
| 2 | `job_code` | nvarchar/int |  |
| 3 | `job_name_ar` | nvarchar |  |
| 4 | `job_name_en` | nvarchar |  |
| 5 | `insert_date` | datetime |  |
| 6 | `insert_uid` | int |  |
| 7 | `update_date` | datetime |  |
| 8 | `update_uid` | int |  |

#### `Tuning_accounts_reason` (8 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `Tuning_accounts_reason_id` | int |  |
| 2 | `Tuning_accounts_reason_name_ar` | nvarchar |  |
| 3 | `Tuning_accounts_reason_name_en` | nvarchar |  |
| 4 | `deleted` | bit |  |
| 5 | `insert_uid` | int |  |
| 6 | `insert_date` | datetime |  |
| 7 | `update_uid` | int |  |
| 8 | `update_date` | datetime |  |

#### `Sites` (8 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `site_id` | int |  |
| 2 | `site_code` | nvarchar/int |  |
| 3 | `site_name` | ? |  |
| 4 | `site_full_name` | ? |  |
| 5 | `site_major` | ? |  |
| 6 | `deleted` | bit |  |
| 7 | `insert_date` | datetime |  |
| 8 | `insert_uid` | int |  |

#### `Product_units` (7 columns) · PK `PK_Product_units`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `unit_id` | int |  |
| 2 | `unit_code` | nvarchar/int |  |
| 3 | `unit_name_ar` | nvarchar |  |
| 4 | `unit_name_en` | nvarchar |  |
| 5 | `deleted` | bit |  |
| 6 | `insert_date` | datetime |  |
| 7 | `insert_uid` | int |  |

#### `Customer_Class` (5 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `customer_class_id` | int |  |
| 2 | `class_name_ar` | nvarchar |  |
| 3 | `class_name_en` | nvarchar |  |
| 4 | `insert_date` | datetime |  |
| 5 | `insert_uid` | int |  |

#### `Employee` (46 columns) · PK `PK_Employee`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `emp_id` | int |  |
| 2 | `emp_code` | nvarchar/int |  |
| 3 | `emp_name_ar` | nvarchar |  |
| 4 | `emp_name_en` | nvarchar |  |
| 5 | `emp_gender` | ? |  |
| 6 | `job_id` | int |  |
| 7 | `birth_date` | datetime |  |
| 8 | `hire_date` | datetime |  |
| 9 | `work_date` | datetime |  |
| 10 | `mobile` | nvarchar |  |
| 11 | `home_tel` | ? |  |
| 12 | `address` | nvarchar |  |
| 13 | `card_id` | int |  |
| 14 | `card_date` | datetime |  |
| 15 | `card_place` | ? |  |
| 16 | `active` | bit |  |
| 17 | `max_disc_per` | decimal(9,4) | yes |
| 18 | `max_disc_money` | decimal(18,4) | yes |
| 19 | `show_buy` | ? | yes |
| 20 | `show_cash_disk_history` | decimal(18,4) | yes |
| 21 | `show_total_sales_report` | decimal(18,4) | yes |
| 22 | `use_compu` | ? | yes |
| 23 | `username` | ? |  |
| 24 | `pass` | ? |  |
| 25 | `insert_date` | datetime | yes |
| 26 | `insert_uid` | int |  |
| 27 | `update_uid` | int |  |
| 28 | `update_date` | datetime |  |
| 29 | `deleted` | bit | yes |
| 30 | `salary_typ` | ? | yes |
| 31 | `basic_salary` | ? | yes |
| 32 | `more_salary` | ? | yes |
| 33 | `emp_cust_max_money` | decimal(18,4) |  |
| 34 | `emp_add_product` | ? |  |
| 35 | `emp_edit_product` | ? |  |
| 36 | `emp_r_sale_date` | datetime |  |
| 37 | `emp_r_sale_bill_num` | ? |  |
| 38 | `emp_add_cust` | ? |  |
| 39 | `emp_edit_cust` | ? |  |
| 40 | `emp_del_cust` | ? |  |
| 41 | `emp_commission1` | ? |  |
| 42 | `emp_commission2` | ? |  |
| 43 | `emp_edit_sell_price` | decimal(18,4) |  |
| 44 | `absence_money` | decimal(18,4) |  |
| 45 | `allaw_r_sale` | ? | yes |
| 46 | `numof_customer` | ? |  |

#### `Customer` (31 columns) · PK `PK_Customer`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `customer_id` | int |  |
| 2 | `customer_code` | nvarchar/int |  |
| 3 | `customer_name_ar` | nvarchar |  |
| 4 | `customer_name_en` | nvarchar |  |
| 5 | `job_id` | int |  |
| 6 | `mobile` | nvarchar |  |
| 7 | `tel` | nvarchar |  |
| 8 | `address` | nvarchar |  |
| 9 | `customer_class_id` | int |  |
| 10 | `customer_major` | ? |  |
| 11 | `active` | bit |  |
| 12 | `start_work_date` | datetime |  |
| 13 | `customer_max_money` | decimal(18,4) |  |
| 14 | `customer_current_money` | decimal(18,4) |  |
| 15 | `customer_rate_pay` | ? |  |
| 16 | `customer_house_no` | int |  |
| 17 | `customer_pay_type` | smallint/tinyint |  |
| 18 | `customer_start_money` | decimal(18,4) |  |
| 19 | `deleted` | bit |  |
| 20 | `contract_id` | int |  |
| 21 | `insert_uid` | int |  |
| 22 | `insert_date` | datetime |  |
| 23 | `update_uid` | int |  |
| 24 | `update_date` | datetime |  |
| 25 | `area_id` | int |  |
| 26 | `sales_man` | ? |  |
| 27 | `sale_class_id` | int |  |
| 28 | `sell_price_buy` | decimal(18,4) | yes |
| 29 | `customer_disc_local` | ? | yes |
| 30 | `customer_disc_import` | ? | yes |
| 31 | `customer_insurance_code` | decimal(18,4) |  |

#### `Vendor` (27 columns) · PK `PK_Vendor`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `vendor_id` | int |  |
| 2 | `vendor_code` | nvarchar/int |  |
| 3 | `vendor_name_ar` | nvarchar |  |
| 4 | `vendor_name_en` | nvarchar |  |
| 5 | `tel` | nvarchar |  |
| 6 | `mobile` | nvarchar |  |
| 7 | `address` | nvarchar |  |
| 8 | `company_code` | nvarchar/int |  |
| 9 | `vendor_max_money` | decimal(18,4) |  |
| 10 | `vendor_current_money` | decimal(18,4) |  |
| 11 | `deleted` | bit |  |
| 12 | `active` | bit |  |
| 13 | `vendor_start_money` | decimal(18,4) |  |
| 14 | `insert_date` | datetime | yes |
| 15 | `insert_uid` | int |  |
| 16 | `update_uid` | int |  |
| 17 | `update_date` | datetime |  |
| 18 | `emp_tel` | ? |  |
| 19 | `emp_tel_details` | ? |  |
| 20 | `emp_area_manegar` | ? |  |
| 21 | `emp_area_manegar_details` | ? |  |
| 22 | `emp_deliv` | ? |  |
| 23 | `emp_deliv_details` | ? |  |
| 24 | `emp_get_money` | decimal(18,4) |  |
| 25 | `emp_get_money_details` | decimal(18,4) |  |
| 26 | `ven_notes` | ? |  |
| 27 | `ven_return` | ? |  |

#### `Start_stock_details` (16 columns) · PK `PK_Start_stock_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int | yes |
| 2 | `sstock_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `exp_date` | datetime |  |
| 6 | `amount` | decimal(18,4) | yes |
| 7 | `sell_price` | decimal(18,4) | yes |
| 8 | `buy_price` | decimal(18,4) | yes |
| 9 | `gain_price` | decimal(18,4) | yes |
| 10 | `tax_price` | decimal(18,4) | yes |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime | yes |
| 13 | `update_uid` | int |  |
| 14 | `update_date` | datetime | yes |
| 15 | `unit_id` | int | yes |
| 16 | `unit_change` | ? | yes |

#### `company_Owner` (15 columns) · PK `PK_company_Owner`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `coow_id` | int |  |
| 2 | `coow_code` | nvarchar/int |  |
| 3 | `coow_name_ar` | nvarchar |  |
| 4 | `coow_name_en` | nvarchar |  |
| 5 | `tel` | nvarchar |  |
| 6 | `mobile` | nvarchar |  |
| 7 | `address` | nvarchar |  |
| 8 | `coow_current_money` | decimal(18,4) |  |
| 9 | `deleted` | bit | yes |
| 10 | `active` | bit | yes |
| 11 | `coow_start_money` | decimal(18,4) |  |
| 12 | `insert_date` | datetime | yes |
| 13 | `insert_uid` | int |  |
| 14 | `update_uid` | int |  |
| 15 | `update_date` | datetime |  |

#### `Employee_work_time` (11 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `employee_id` | int |  |
| 3 | `day_start` | ? |  |
| 4 | `daily_start` | ? |  |
| 5 | `day_end` | ? |  |
| 6 | `daily_end` | ? |  |
| 7 | `insert_date` | datetime |  |
| 8 | `insert_uid` | int |  |
| 9 | `update_date` | datetime |  |
| 10 | `update_uid` | int |  |
| 11 | `day_class` | smallint/tinyint |  |

#### `Gedo_employee` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `ge_id` | int |  |
| 2 | `gf_id` | int |  |
| 3 | `flag` | ? |  |
| 4 | `ge_type` | smallint/tinyint |  |
| 5 | `emp_id` | int |  |
| 6 | `ge_for_him` | ? |  |
| 7 | `ge_for_me` | ? |  |
| 8 | `total` | decimal(18,4) |  |
| 9 | `insert_uid` | int |  |
| 10 | `insert_date` | datetime |  |

#### `Gedo_customers` (10 columns) · PK `PK_Gedo_customers`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `gc_id` | int |  |
| 2 | `gf_id` | int |  |
| 3 | `Flag` | ? |  |
| 4 | `gc_type` | smallint/tinyint | yes |
| 5 | `customer_id` | int |  |
| 6 | `gc_for_him` | ? | yes |
| 7 | `gc_for_me` | ? | yes |
| 8 | `total` | decimal(18,4) | yes |
| 9 | `insert_date` | datetime | yes |
| 10 | `insert_uid` | int |  |

#### `Tuning_accounts` (9 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `Tuning_accounts_id` | int |  |
| 2 | `class` | smallint/tinyint |  |
| 3 | `who_class` | smallint/tinyint |  |
| 4 | `who_id` | int |  |
| 5 | `Tuning_accounts_reason_id` | int |  |
| 6 | `Tuning_accounts_money` | decimal(18,4) |  |
| 7 | `notes` | nvarchar |  |
| 8 | `insert_uid` | int |  |
| 9 | `insert_date` | datetime |  |

#### `Customer_Area` (9 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `area_id` | int |  |
| 2 | `area_code` | nvarchar/int |  |
| 3 | `area_name_ar` | nvarchar |  |
| 4 | `area_name_en` | nvarchar |  |
| 5 | `deleted` | bit |  |
| 6 | `insert_uid` | int |  |
| 7 | `insert_date` | datetime |  |
| 8 | `update_uid` | int |  |
| 9 | `update_date` | datetime |  |

#### `Stores` (8 columns) · PK `PK_Stores`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `store_id` | int |  |
| 2 | `store_code` | nvarchar/int |  |
| 3 | `store_name_ar` | nvarchar |  |
| 4 | `store_name_en` | nvarchar |  |
| 5 | `active` | bit | yes |
| 6 | `insert_date` | datetime | yes |
| 7 | `insert_uid` | int |  |
| 8 | `start_update_date` | datetime |  |

#### `Order_header` (6 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `order_id` | int |  |
| 2 | `order_class` | smallint/tinyint |  |
| 3 | `vendor_id` | int |  |
| 4 | `product_number` | int |  |
| 5 | `insert_uid` | int |  |
| 6 | `insert_date` | datetime |  |

#### `Order_details` (6 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `order_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `amount` | decimal(18,4) |  |
| 5 | `insert_uid` | int |  |
| 6 | `insert_date` | datetime |  |

#### `user_login` (5 columns) · PK `PK_user_login`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `lu_id` | int |  |
| 2 | `u_id` | int |  |
| 3 | `start_time` | ? |  |
| 4 | `end_time` | ? |  |
| 5 | `compu_name` | ? |  |

#### `Sale_classes` (5 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sale_class_id` | int |  |
| 2 | `sale_class_code` | nvarchar/int |  |
| 3 | `sale_class_name` | ? |  |
| 4 | `insert_uid` | int |  |
| 5 | `insert_date` | datetime |  |

#### `Flag` (3 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `f_id` | int |  |
| 2 | `f_code` | nvarchar/int |  |
| 3 | `f_name` | ? |  |

#### `Branches_products_edit` (52 columns) · PK `PK_Branches_products_edit`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `product_edit_id` | int |  |
| 2 | `product_id` | int |  |
| 3 | `insert_type` | smallint/tinyint |  |
| 4 | `product_code` | nvarchar/int |  |
| 5 | `product_fast_code` | nvarchar/int |  |
| 6 | `product_int_code` | nvarchar/int |  |
| 7 | `product_name_ar` | nvarchar |  |
| 8 | `product_name_en` | nvarchar |  |
| 9 | `product_scientific_name` | ? |  |
| 10 | `product_drug` | ? | yes |
| 11 | `company_id` | int | yes |
| 12 | `product_has_expire` | bit | yes |
| 13 | `site_id` | int | yes |
| 14 | `product_buy_number` | int |  |
| 15 | `product_big_number` | int | yes |
| 16 | `product_small_number` | int | yes |
| 17 | `sell_price` | decimal(18,4) | yes |
| 18 | `product_disc1` | ? | yes |
| 19 | `product_disc2` | ? | yes |
| 20 | `tax_price` | decimal(18,4) | yes |
| 21 | `buy_price` | decimal(18,4) | yes |
| 22 | `deleted` | bit | yes |
| 23 | `active` | bit | yes |
| 24 | `product_unit1` | ? |  |
| 25 | `product_unit2` | ? |  |
| 26 | `product_unit3` | ? |  |
| 27 | `product_unit1_2` | ? |  |
| 28 | `product_unit1_3` | ? |  |
| 29 | `product_sale_unit` | ? |  |
| 30 | `group_id` | int | yes |
| 31 | `pd_id` | int | yes |
| 32 | `product_print_barcode` | bit |  |
| 33 | `product_allow_disc` | bit |  |
| 34 | `product_max_disc` | ? |  |
| 35 | `insert_date` | datetime | yes |
| 36 | `insert_uid` | int |  |
| 37 | `up_date` | datetime | yes |
| 38 | `up_uid` | int |  |
| 39 | `notes` | nvarchar |  |
| 40 | `product_minus` | bit | yes |
| 41 | `product_made` | ? | yes |
| 42 | `product_int_code1` | ? |  |
| 43 | `product_int_code2` | ? |  |
| 44 | `product_int_code3` | ? |  |
| 45 | `product_int_code4` | ? |  |
| 46 | `product_unit1_sale` | ? | yes |
| 47 | `unit2_sell_price` | decimal(18,4) |  |
| 48 | `unit3_sell_price` | decimal(18,4) |  |
| 49 | `sell_clause` | bit | yes |
| 50 | `unit2_sell_price_clause` | decimal(18,4) | yes |
| 51 | `unit3_sell_price_clause` | decimal(18,4) | yes |
| 52 | `amount_zero` | decimal(18,4) | yes |

#### `Branches` (51 columns) · PK `PK_Branches`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `branch_code` | nvarchar/int |  |
| 3 | `branch_name` | ? |  |
| 4 | `branch_address` | ? |  |
| 5 | `branch_tel` | ? |  |
| 6 | `branch_mobile` | ? |  |
| 7 | `active` | bit | yes |
| 8 | `branch_ip1` | ? |  |
| 9 | `branch_ip2` | ? |  |
| 10 | `rep_last_sales_id` | int | yes |
| 11 | `rep_sales_date` | datetime | yes |
| 12 | `rep_last_purchase_id` | int | yes |
| 13 | `rep_purchase_date` | datetime | yes |
| 14 | `rep_last_shortcoming_id` | int | yes |
| 15 | `rep_shortcoming_date` | datetime | yes |
| 16 | `rep_last_product_id` | int | yes |
| 17 | `rep_last_product_date` | datetime | yes |
| 18 | `rep_last_cash_disk_id` | int | yes |
| 19 | `rep_cash_disk_date` | datetime | yes |
| 20 | `rep_back_purchase_id` | int | yes |
| 21 | `rep_back_purchase_date` | datetime | yes |
| 22 | `rep_store_id` | int | yes |
| 23 | `insert_date` | datetime | yes |
| 24 | `insert_uid` | int | yes |
| 25 | `update_date` | datetime |  |
| 26 | `update_uid` | int |  |
| 27 | `rep_last_unit_id` | int | yes |
| 28 | `rep_last_group_id` | int | yes |
| 29 | `rep_last_pd_id` | int | yes |
| 30 | `rep_last_company_id` | int | yes |
| 31 | `rep_last_unit_date` | datetime | yes |
| 32 | `rep_last_group_date` | datetime | yes |
| 33 | `rep_last_pd_date` | datetime | yes |
| 34 | `rep_last_company_date` | datetime | yes |
| 35 | `rep_last_pa_id` | int | yes |
| 36 | `rep_last_pa_date` | datetime | yes |
| 37 | `rep_last_customer_id` | int | yes |
| 38 | `rep_customer_date` | datetime | yes |
| 39 | `rep_last_vendor_id` | int | yes |
| 40 | `rep_vendor_date` | datetime | yes |
| 41 | `rep_last_cash_disk_close_id` | int | yes |
| 42 | `rep_cash_disk_close_date` | datetime | yes |
| 43 | `is_server` | bit | yes |
| 44 | `barcode_name` | nvarchar |  |
| 45 | `barcode_tel` | nvarchar |  |
| 46 | `rep_last_pa_ch_id` | int | yes |
| 47 | `rep_last_master_pa_id` | int |  |
| 48 | `rep_last_master_pa_date` | datetime |  |
| 49 | `rep_last_emp_id` | int |  |
| 50 | `rep_last_master_pa_ch_id` | int |  |
| 51 | `rep_last_sales_details_id` | int |  |

#### `Products_online` (47 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `product_id` | int |  |
| 2 | `product_code` | nvarchar/int |  |
| 3 | `product_fast_code` | nvarchar/int |  |
| 4 | `product_int_code` | nvarchar/int |  |
| 5 | `product_name_ar` | nvarchar |  |
| 6 | `product_name_en` | nvarchar |  |
| 7 | `product_scientific_name` | ? |  |
| 8 | `product_drug` | ? |  |
| 9 | `company_id` | int | yes |
| 10 | `product_has_expire` | bit | yes |
| 11 | `site_id` | int | yes |
| 12 | `product_buy_number` | int |  |
| 13 | `product_big_number` | int | yes |
| 14 | `product_small_number` | int | yes |
| 15 | `sell_price` | decimal(18,4) | yes |
| 16 | `product_disc1` | ? | yes |
| 17 | `product_disc2` | ? | yes |
| 18 | `tax_price` | decimal(18,4) | yes |
| 19 | `buy_price` | decimal(18,4) | yes |
| 20 | `deleted` | bit | yes |
| 21 | `active` | bit |  |
| 22 | `product_unit1` | ? |  |
| 23 | `product_unit2` | ? |  |
| 24 | `product_unit3` | ? |  |
| 25 | `product_unit1_2` | ? |  |
| 26 | `product_unit1_3` | ? |  |
| 27 | `group_id` | int | yes |
| 28 | `pd_id` | int | yes |
| 29 | `product_print_barcode` | bit |  |
| 30 | `product_allow_disc` | bit |  |
| 31 | `product_max_disc` | ? |  |
| 32 | `insert_date` | datetime | yes |
| 33 | `insert_uid` | int |  |
| 34 | `up_date` | datetime | yes |
| 35 | `up_uid` | int |  |
| 36 | `notes` | nvarchar |  |
| 37 | `product_minus` | bit | yes |
| 38 | `product_made` | ? | yes |
| 39 | `product_int_code1` | ? |  |
| 40 | `product_int_code2` | ? |  |
| 41 | `product_int_code3` | ? |  |
| 42 | `product_int_code4` | ? |  |
| 43 | `product_sale_unit` | ? |  |
| 44 | `product_unit1_sale` | ? | yes |
| 45 | `unit2_sell_price` | decimal(18,4) |  |
| 46 | `unit3_sell_price` | decimal(18,4) |  |
| 47 | `amount_zero` | decimal(18,4) | yes |

#### `Branches_employee_edit` (47 columns) · PK `PK_Branches_employee_edit`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `emp_edit_id` | int |  |
| 2 | `insert_type` | smallint/tinyint |  |
| 3 | `emp_id` | int |  |
| 4 | `emp_code` | nvarchar/int |  |
| 5 | `emp_name_ar` | nvarchar |  |
| 6 | `emp_name_en` | nvarchar |  |
| 7 | `emp_gender` | ? | yes |
| 8 | `job_id` | int |  |
| 9 | `birth_date` | datetime |  |
| 10 | `hire_date` | datetime |  |
| 11 | `work_date` | datetime |  |
| 12 | `mobile` | nvarchar |  |
| 13 | `home_tel` | ? |  |
| 14 | `address` | nvarchar |  |
| 15 | `card_id` | int |  |
| 16 | `card_date` | datetime |  |
| 17 | `card_place` | ? |  |
| 18 | `active` | bit | yes |
| 19 | `max_disc_per` | decimal(9,4) | yes |
| 20 | `max_disc_money` | decimal(18,4) | yes |
| 21 | `show_buy` | ? | yes |
| 22 | `show_cash_disk_history` | decimal(18,4) | yes |
| 23 | `show_total_sales_report` | decimal(18,4) | yes |
| 24 | `use_compu` | ? | yes |
| 25 | `username` | ? |  |
| 26 | `pass` | ? |  |
| 27 | `insert_date` | datetime | yes |
| 28 | `insert_uid` | int |  |
| 29 | `update_uid` | int |  |
| 30 | `update_date` | datetime |  |
| 31 | `deleted` | bit | yes |
| 32 | `salary_typ` | ? | yes |
| 33 | `basic_salary` | ? | yes |
| 34 | `more_salary` | ? | yes |
| 35 | `emp_cust_max_money` | decimal(18,4) | yes |
| 36 | `emp_add_product` | ? | yes |
| 37 | `emp_edit_product` | ? | yes |
| 38 | `emp_r_sale_date` | datetime | yes |
| 39 | `emp_r_sale_bill_num` | ? | yes |
| 40 | `emp_add_cust` | ? | yes |
| 41 | `emp_edit_cust` | ? | yes |
| 42 | `emp_del_cust` | ? | yes |
| 43 | `emp_commission1` | ? | yes |
| 44 | `emp_commission2` | ? | yes |
| 45 | `emp_edit_sell_price` | decimal(18,4) | yes |
| 46 | `absence_money` | decimal(18,4) | yes |
| 47 | `allaw_r_sale` | ? | yes |

#### `item_purchasing` (43 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sto_id` | int |  |
| 2 | `s_name_ar` | nvarchar |  |
| 3 | `pth_id` | int |  |
| 4 | `ven_id` | int |  |
| 5 | `ven_name_ar` | nvarchar |  |
| 6 | `pur_typ` | smallint/tinyint |  |
| 7 | `no_of_items` | ? |  |
| 8 | `total_bill` | decimal(18,4) |  |
| 9 | `total_disc_per` | decimal(9,4) |  |
| 10 | `total_disc_mon` | decimal(18,4) |  |
| 11 | `p_other_expenses` | ? |  |
| 12 | `emp_id` | int |  |
| 13 | `e_name_ar` | nvarchar |  |
| 14 | `ven_bill_no` | int |  |
| 15 | `ven_bill_date` | datetime |  |
| 16 | `back` | bit |  |
| 17 | `total_back` | decimal(18,4) |  |
| 18 | `total_after_back` | decimal(18,4) |  |
| 19 | `back_no` | int |  |
| 20 | `ven_details` | ? |  |
| 21 | `pth_notice` | ? |  |
| 22 | `pth_sell_back` | ? |  |
| 23 | `cust_id` | int |  |
| 24 | `ptd_id` | int |  |
| 25 | `itm_id` | int |  |
| 26 | `itm_name_ar` | nvarchar |  |
| 27 | `itm_name_en` | nvarchar |  |
| 28 | `exp_date` | datetime |  |
| 29 | `u_name_ar` | nvarchar |  |
| 30 | `quanty` | decimal(18,4) |  |
| 31 | `bouns` | decimal(18,4) |  |
| 32 | `itm_sell` | ? |  |
| 33 | `itm_cost` | decimal(18,4) |  |
| 34 | `itm_pur_price` | decimal(18,4) |  |
| 35 | `itm_tax_price` | decimal(18,4) |  |
| 36 | `itm_back` | ? |  |
| 37 | `itm_back_qty` | decimal(18,4) |  |
| 38 | `itm_back_pharm` | ? |  |
| 39 | `itm_back_bouns` | decimal(18,4) |  |
| 40 | `itm_back_tax` | decimal(18,4) |  |
| 41 | `cust_name_ar` | nvarchar |  |
| 42 | `insert_date` | datetime |  |
| 43 | `update_date` | datetime |  |

#### `Branches_sales_header` (35 columns) · PK `PK_Branches_sales_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `sales_id` | int |  |
| 3 | `store_id` | int |  |
| 4 | `customer_id` | int |  |
| 5 | `class` | smallint/tinyint | yes |
| 6 | `product_number` | int |  |
| 7 | `bill_money_befor` | decimal(18,4) |  |
| 8 | `total_bill` | decimal(18,4) |  |
| 9 | `total_after_disc` | decimal(18,4) |  |
| 10 | `total_bill_net` | decimal(18,4) |  |
| 11 | `total_disc_per` | decimal(9,4) | yes |
| 12 | `total_disc_money` | decimal(18,4) | yes |
| 13 | `total_product_disc` | decimal(18,4) | yes |
| 14 | `customer_disc_per` | decimal(9,4) | yes |
| 15 | `bill_cash` | decimal(18,4) | yes |
| 16 | `cashier_id` | int |  |
| 17 | `notes` | nvarchar |  |
| 18 | `bill_other_expenses` | ? | yes |
| 19 | `gf_id` | int |  |
| 20 | `contract_id` | int | yes |
| 21 | `major_customer_part` | ? | yes |
| 22 | `bill_number` | ? |  |
| 23 | `back` | bit | yes |
| 24 | `bill_date` | datetime |  |
| 25 | `compu_name` | ? |  |
| 26 | `cashier_disk_id` | int |  |
| 27 | `insert_uid` | int |  |
| 28 | `insert_date` | datetime | yes |
| 29 | `update_uid` | int |  |
| 30 | `update_date` | datetime |  |
| 31 | `cust_name` | ? |  |
| 32 | `sale_class` | smallint/tinyint | yes |
| 33 | `money_change` | decimal(18,4) |  |
| 34 | `network_money` | decimal(18,4) |  |
| 35 | `network_id` | int |  |

#### `pur_trans_h_temp` (33 columns) · PK `PK_pur_trans_h_temp`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sales_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `customer_id` | int |  |
| 4 | `class` | smallint/tinyint |  |
| 5 | `product_number` | int |  |
| 6 | `bill_money_befor` | decimal(18,4) |  |
| 7 | `total_bill` | decimal(18,4) | yes |
| 8 | `total_after_disc` | decimal(18,4) |  |
| 9 | `total_bill_net` | decimal(18,4) |  |
| 10 | `total_disc_per` | decimal(9,4) | yes |
| 11 | `total_disc_money` | decimal(18,4) |  |
| 12 | `total_product_disc` | decimal(18,4) |  |
| 13 | `customer_disc_per` | decimal(9,4) |  |
| 14 | `bill_cash` | decimal(18,4) |  |
| 15 | `cashier_id` | int |  |
| 16 | `notes` | nvarchar |  |
| 17 | `bill_other_expenses` | ? |  |
| 18 | `gf_id` | int |  |
| 19 | `contract_id` | int |  |
| 20 | `major_customer_part` | ? |  |
| 21 | `bill_number` | ? |  |
| 22 | `back` | bit |  |
| 23 | `bill_date` | datetime |  |
| 24 | `compu_name` | ? |  |
| 25 | `cashier_disk_id` | int |  |
| 26 | `insert_uid` | int |  |
| 27 | `insert_date` | datetime | yes |
| 28 | `update_uid` | int |  |
| 29 | `update_date` | datetime |  |
| 30 | `cust_name` | ? |  |
| 31 | `ticket_name` | ? |  |
| 32 | `ticket_id` | int |  |
| 33 | `ticket_num` | ? |  |

#### `Sales_delivery_del_header` (32 columns) · PK `PK_Sales_delivery_del_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sales_delivery_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `customer_id` | int |  |
| 4 | `class` | smallint/tinyint | yes |
| 5 | `product_number` | int |  |
| 6 | `total_bill` | decimal(18,4) |  |
| 7 | `total_after_disc` | decimal(18,4) |  |
| 8 | `total_bill_net` | decimal(18,4) |  |
| 9 | `total_disc_per` | decimal(9,4) | yes |
| 10 | `total_disc_money` | decimal(18,4) | yes |
| 11 | `customer_disc_per` | decimal(9,4) | yes |
| 12 | `bill_cash` | decimal(18,4) | yes |
| 13 | `cashier_id` | int |  |
| 14 | `notes` | nvarchar |  |
| 15 | `bill_other_expenses` | ? |  |
| 16 | `gf_id` | int |  |
| 17 | `contract_id` | int | yes |
| 18 | `major_customer_part` | ? |  |
| 19 | `bill_number` | ? |  |
| 20 | `back` | bit | yes |
| 21 | `bill_date` | datetime |  |
| 22 | `compu_name` | ? |  |
| 23 | `cashier_disk_id` | int | yes |
| 24 | `insert_uid` | int | yes |
| 25 | `insert_date` | datetime | yes |
| 26 | `update_uid` | int |  |
| 27 | `update_date` | datetime |  |
| 28 | `sale_class` | smallint/tinyint | yes |
| 29 | `ticket_name` | ? |  |
| 30 | `ticket_id` | int |  |
| 31 | `ticket_num` | ? |  |
| 32 | `total_product_disc` | decimal(18,4) | yes |

#### `Sales_delivery_header` (31 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `sales_delivery_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `customer_id` | int |  |
| 4 | `class` | smallint/tinyint |  |
| 5 | `product_number` | int |  |
| 6 | `total_bill` | decimal(18,4) |  |
| 7 | `total_after_disc` | decimal(18,4) |  |
| 8 | `total_bill_net` | decimal(18,4) |  |
| 9 | `total_disc_per` | decimal(9,4) |  |
| 10 | `total_disc_money` | decimal(18,4) |  |
| 11 | `customer_disc_per` | decimal(9,4) |  |
| 12 | `bill_cash` | decimal(18,4) |  |
| 13 | `cashier_id` | int |  |
| 14 | `notes` | nvarchar |  |
| 15 | `bill_other_expenses` | ? |  |
| 16 | `gf_id` | int |  |
| 17 | `contract_id` | int |  |
| 18 | `major_customer_part` | ? |  |
| 19 | `bill_number` | ? |  |
| 20 | `back` | bit |  |
| 21 | `bill_date` | datetime |  |
| 22 | `compu_name` | ? |  |
| 23 | `cashier_disk_id` | int |  |
| 24 | `insert_uid` | int |  |
| 25 | `insert_date` | datetime |  |
| 26 | `update_uid` | int |  |
| 27 | `update_date` | datetime |  |
| 28 | `sale_class` | smallint/tinyint |  |
| 29 | `ticket_name` | ? |  |
| 30 | `ticket_id` | int |  |
| 31 | `ticket_num` | ? |  |

#### `Branches_customer` (30 columns) · PK `PK_Branches_customer`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `customer_id` | int |  |
| 3 | `customer_code` | nvarchar/int |  |
| 4 | `customer_name_ar` | nvarchar |  |
| 5 | `customer_name_en` | nvarchar |  |
| 6 | `job_id` | int |  |
| 7 | `mobile` | nvarchar |  |
| 8 | `tel` | nvarchar |  |
| 9 | `address` | nvarchar |  |
| 10 | `customer_class_id` | int | yes |
| 11 | `customer_major` | ? | yes |
| 12 | `active` | bit | yes |
| 13 | `start_work_date` | datetime | yes |
| 14 | `customer_max_money` | decimal(18,4) | yes |
| 15 | `customer_current_money` | decimal(18,4) | yes |
| 16 | `customer_disc_local` | ? |  |
| 17 | `customer_house_no` | int |  |
| 18 | `customer_pay_type` | smallint/tinyint |  |
| 19 | `customer_start_money` | decimal(18,4) | yes |
| 20 | `deleted` | bit | yes |
| 21 | `contract_id` | int | yes |
| 22 | `insert_uid` | int |  |
| 23 | `insert_date` | datetime |  |
| 24 | `update_uid` | int |  |
| 25 | `update_date` | datetime |  |
| 26 | `area_id` | int | yes |
| 27 | `sales_man` | ? | yes |
| 28 | `sale_class_id` | int | yes |
| 29 | `sell_price_buy` | decimal(18,4) | yes |
| 30 | `customer_disc_import` | ? |  |

#### `Branches_Vendor` (28 columns) · PK `PK_Branches_Vendor`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `vendor_id` | int |  |
| 3 | `vendor_code` | nvarchar/int |  |
| 4 | `vendor_name_ar` | nvarchar |  |
| 5 | `vendor_name_en` | nvarchar |  |
| 6 | `tel` | nvarchar |  |
| 7 | `mobile` | nvarchar |  |
| 8 | `address` | nvarchar |  |
| 9 | `company_code` | nvarchar/int |  |
| 10 | `vendor_max_money` | decimal(18,4) |  |
| 11 | `vendor_current_money` | decimal(18,4) | yes |
| 12 | `deleted` | bit | yes |
| 13 | `active` | bit | yes |
| 14 | `vendor_start_money` | decimal(18,4) |  |
| 15 | `insert_date` | datetime |  |
| 16 | `insert_uid` | int |  |
| 17 | `update_uid` | int |  |
| 18 | `update_date` | datetime |  |
| 19 | `emp_tel` | ? |  |
| 20 | `emp_tel_details` | ? |  |
| 21 | `emp_area_manegar` | ? |  |
| 22 | `emp_area_manegar_details` | ? |  |
| 23 | `emp_deliv` | ? |  |
| 24 | `emp_deliv_details` | ? |  |
| 25 | `emp_get_money` | decimal(18,4) |  |
| 26 | `emp_get_money_details` | decimal(18,4) |  |
| 27 | `ven_notes` | ? |  |
| 28 | `ven_return` | ? |  |

#### `Branches_purchase_header` (28 columns) · PK `PK_Branches_purchase_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `purchase_id` | int |  |
| 3 | `store_id` | int |  |
| 4 | `vendor_id` | int |  |
| 5 | `order_id` | int | yes |
| 6 | `class` | smallint/tinyint |  |
| 7 | `product_number` | int |  |
| 8 | `total_bill` | decimal(18,4) |  |
| 9 | `bill_disc_per` | decimal(9,4) |  |
| 10 | `bill_disc_money` | decimal(18,4) |  |
| 11 | `bill_other_expenses` | ? | yes |
| 12 | `cashier_id` | int |  |
| 13 | `bill_number` | ? |  |
| 14 | `bill_date` | datetime | yes |
| 15 | `back` | bit | yes |
| 16 | `total_back` | decimal(18,4) | yes |
| 17 | `total_after_back` | decimal(18,4) | yes |
| 18 | `notes` | nvarchar |  |
| 19 | `gf_id` | int | yes |
| 20 | `back_number` | int | yes |
| 21 | `insert_uid` | int |  |
| 22 | `insert_date` | datetime | yes |
| 23 | `update_uid` | int |  |
| 24 | `update_date` | datetime | yes |
| 25 | `sell_back` | ? | yes |
| 26 | `man_back_details` | ? |  |
| 27 | `customer_id` | int |  |
| 28 | `bill_tax` | decimal(18,4) | yes |

#### `Purchase_header` (27 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `purchase_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `vendor_id` | int |  |
| 4 | `order_id` | int |  |
| 5 | `class` | smallint/tinyint |  |
| 6 | `product_number` | int |  |
| 7 | `total_bill` | decimal(18,4) |  |
| 8 | `bill_disc_per` | decimal(9,4) |  |
| 9 | `bill_disc_money` | decimal(18,4) |  |
| 10 | `bill_other_expenses` | ? |  |
| 11 | `cashier_id` | int |  |
| 12 | `bill_number` | ? |  |
| 13 | `bill_date` | datetime |  |
| 14 | `back` | bit |  |
| 15 | `total_back` | decimal(18,4) |  |
| 16 | `total_after_back` | decimal(18,4) |  |
| 17 | `notes` | nvarchar |  |
| 18 | `gf_id` | int |  |
| 19 | `back_number` | int |  |
| 20 | `insert_uid` | int |  |
| 21 | `insert_date` | datetime |  |
| 22 | `update_uid` | int |  |
| 23 | `update_date` | datetime |  |
| 24 | `sell_back` | ? |  |
| 25 | `man_back_details` | ? |  |
| 26 | `customer_id` | int |  |
| 27 | `bill_tax` | decimal(18,4) |  |

#### `Customer_cust` (26 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 2 | `customer_id` | int |  |
| 3 | `customer_code` | nvarchar/int |  |
| 4 | `customer_name_ar` | nvarchar |  |
| 5 | `customer_name_en` | nvarchar |  |
| 8 | `tel` | nvarchar |  |
| 9 | `address` | nvarchar |  |
| 10 | `customer_class_id` | int |  |
| 11 | `customer_major` | ? |  |
| 12 | `active` | bit | yes |
| 13 | `start_work_date` | datetime |  |
| 14 | `customer_max_money` | decimal(18,4) |  |
| 15 | `customer_current_money` | decimal(18,4) |  |
| 16 | `customer_rate_pay` | ? |  |
| 17 | `customer_house_no` | int |  |
| 18 | `customer_pay_type` | smallint/tinyint |  |
| 19 | `customer_start_money` | decimal(18,4) |  |
| 20 | `deleted` | bit | yes |
| 21 | `contract_id` | int | yes |
| 22 | `insert_uid` | int |  |
| 23 | `insert_date` | datetime |  |
| 24 | `update_uid` | int |  |
| 25 | `update_date` | datetime |  |
| 26 | `area_id` | int |  |
| 27 | `sales_man` | ? |  |
| 28 | `sale_class_id` | int |  |
| 29 | `sell_price_buy` | decimal(18,4) |  |

#### `Branches_sales_details` (25 columns) · PK `PK_Branches_sales_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `details_id` | int |  |
| 3 | `sales_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `exp_date` | datetime |  |
| 7 | `amount` | decimal(18,4) |  |
| 8 | `sale_unit_change` | ? | yes |
| 9 | `sale_unit` | ? |  |
| 10 | `sell_price` | decimal(18,4) |  |
| 11 | `buy_price` | decimal(18,4) |  |
| 12 | `disc_money` | decimal(18,4) | yes |
| 13 | `disc_per` | decimal(9,4) | yes |
| 14 | `total_sell` | decimal(18,4) |  |
| 15 | `back` | bit | yes |
| 16 | `back_amount` | decimal(18,4) | yes |
| 17 | `back_unit_change` | ? | yes |
| 18 | `back_price` | decimal(18,4) | yes |
| 19 | `back_unit` | ? |  |
| 20 | `back_gf_id` | int |  |
| 21 | `insert_uid` | int |  |
| 22 | `insert_date` | datetime | yes |
| 23 | `update_uid` | int |  |
| 24 | `update_date` | datetime |  |
| 25 | `sales_details_id` | int |  |

#### `Sales_deliv_h` (25 columns) · PK `PK_Sales_deliv_h`

| # | column | inferred type | default |
|---|---|---|---|
| 2 | `sales_id` | int |  |
| 3 | `store_id` | int |  |
| 4 | `customer_id` | int |  |
| 5 | `class` | smallint/tinyint |  |
| 6 | `product_number` | int |  |
| 8 | `total_bill` | decimal(18,4) |  |
| 9 | `total_after_disc` | decimal(18,4) |  |
| 10 | `total_bill_net` | decimal(18,4) |  |
| 11 | `total_disc_per` | decimal(9,4) | yes |
| 12 | `total_disc_money` | decimal(18,4) | yes |
| 13 | `total_product_disc` | decimal(18,4) |  |
| 14 | `customer_disc_per` | decimal(9,4) |  |
| 15 | `bill_cash` | decimal(18,4) |  |
| 17 | `notes` | nvarchar |  |
| 19 | `gf_id` | int |  |
| 20 | `contract_id` | int |  |
| 23 | `back` | bit |  |
| 24 | `bill_date` | datetime |  |
| 25 | `compu_name` | ? |  |
| 27 | `insert_uid` | int | yes |
| 28 | `insert_date` | datetime | yes |
| 29 | `update_uid` | int |  |
| 30 | `update_date` | datetime |  |
| 31 | `cust_name` | ? |  |
| 32 | `sale_class` | smallint/tinyint |  |

#### `Vendor_ven` (25 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 7 | `job_id` | int |  |
| 9 | `hire_date` | datetime |  |
| 10 | `work_date` | datetime |  |
| 11 | `mobile` | nvarchar |  |
| 12 | `home_tel` | ? |  |
| 13 | `address` | nvarchar |  |
| 17 | `active` | bit | yes |
| 18 | `max_disc_per` | decimal(9,4) |  |
| 19 | `max_disc_money` | decimal(18,4) |  |
| 20 | `show_buy` | ? |  |
| 21 | `show_cash_disk_history` | decimal(18,4) |  |
| 22 | `show_total_sales_report` | decimal(18,4) |  |
| 23 | `use_compu` | ? |  |
| 24 | `username` | ? |  |
| 25 | `pass` | ? |  |
| 26 | `insert_date` | datetime |  |
| 27 | `insert_uid` | int |  |
| 28 | `update_uid` | int |  |
| 29 | `update_date` | datetime |  |
| 30 | `deleted` | bit | yes |
| 31 | `salary_typ` | ? |  |
| 32 | `basic_salary` | ? |  |
| 33 | `more_salary` | ? |  |
| 45 | `absence_money` | decimal(18,4) |  |
| 46 | `allaw_r_sale` | ? |  |

#### `Sales_details` (24 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `sales_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `exp_date` | datetime |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `sale_unit_change` | ? |  |
| 8 | `sale_unit` | ? |  |
| 9 | `sell_price` | decimal(18,4) |  |
| 10 | `buy_price` | decimal(18,4) |  |
| 11 | `disc_money` | decimal(18,4) |  |
| 12 | `disc_per` | decimal(9,4) |  |
| 13 | `total_sell` | decimal(18,4) |  |
| 14 | `back` | bit |  |
| 15 | `back_amount` | decimal(18,4) |  |
| 16 | `back_unit_change` | ? |  |
| 17 | `back_price` | decimal(18,4) |  |
| 18 | `back_unit` | ? |  |
| 19 | `back_gf_id` | int |  |
| 20 | `insert_uid` | int |  |
| 21 | `insert_date` | datetime |  |
| 22 | `update_uid` | int |  |
| 23 | `update_date` | datetime |  |
| 24 | `sales_details_id` | int |  |

#### `Sales_details_Temp` (23 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `sales_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `exp_date` | datetime |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `sale_unit_change` | ? |  |
| 8 | `sale_unit` | ? |  |
| 9 | `sell_price` | decimal(18,4) |  |
| 10 | `buy_price` | decimal(18,4) |  |
| 11 | `disc_money` | decimal(18,4) |  |
| 12 | `disc_per` | decimal(9,4) |  |
| 13 | `total_sell` | decimal(18,4) |  |
| 14 | `back` | bit |  |
| 15 | `back_amount` | decimal(18,4) |  |
| 16 | `back_unit_change` | ? |  |
| 17 | `back_price` | decimal(18,4) |  |
| 18 | `back_unit` | ? |  |
| 19 | `back_gf_id` | int |  |
| 20 | `insert_uid` | int |  |
| 21 | `insert_date` | datetime |  |
| 22 | `update_uid` | int |  |
| 23 | `update_date` | datetime |  |

#### `item_return_purchasing` (22 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `phr_id` | int |  |
| 2 | `phr_sto_id` | int |  |
| 3 | `s_name_ar` | nvarchar |  |
| 4 | `phr_ven_id` | int |  |
| 5 | `ven_name_ar` | nvarchar |  |
| 6 | `phr_total_value` | decimal(18,4) |  |
| 7 | `phr_type` | smallint/tinyint |  |
| 8 | `phr_bill_no` | int |  |
| 9 | `phr_itm_no` | int |  |
| 10 | `insert_date` | datetime |  |
| 11 | `pdr_id` | int |  |
| 12 | `pdr_itm_id` | int |  |
| 13 | `itm_name_ar` | nvarchar |  |
| 14 | `itm_name_en` | nvarchar |  |
| 15 | `pdr_qty` | decimal(18,4) |  |
| 16 | `pdr_exp_date` | datetime |  |
| 17 | `pdr_sell_price` | decimal(18,4) |  |
| 18 | `pdr_pharm_price` | decimal(18,4) |  |
| 19 | `pdr_tax_price` | decimal(18,4) |  |
| 20 | `insert_uid` | int |  |
| 21 | `e_name_ar` | nvarchar |  |
| 22 | `u_name_ar` | nvarchar |  |

#### `Branches_purchase_details` (22 columns) · PK `PK_Branches_purchase_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `details_id` | int | yes |
| 3 | `purchase_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `exp_date` | datetime |  |
| 7 | `amount` | decimal(18,4) | yes |
| 8 | `bouns` | decimal(18,4) | yes |
| 9 | `sell_price` | decimal(18,4) | yes |
| 10 | `buy_price` | decimal(18,4) | yes |
| 11 | `gain_price` | decimal(18,4) | yes |
| 12 | `tax_price` | decimal(18,4) | yes |
| 13 | `back` | bit | yes |
| 14 | `back_amount` | decimal(18,4) | yes |
| 15 | `back_price` | decimal(18,4) | yes |
| 16 | `back_bouns` | decimal(18,4) | yes |
| 17 | `back_tax_price` | decimal(18,4) | yes |
| 18 | `insert_uid` | int |  |
| 19 | `insert_date` | datetime | yes |
| 20 | `update_uid` | int |  |
| 21 | `update_date` | datetime | yes |
| 22 | `co_tax_price` | decimal(18,4) | yes |

#### `Sales_delivery_details` (20 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `sales_delivery_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `exp_date` | datetime |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `sale_unit` | ? |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `buy_price` | decimal(18,4) |  |
| 10 | `disc_money` | decimal(18,4) |  |
| 11 | `disc_per` | decimal(9,4) |  |
| 12 | `total_sell` | decimal(18,4) |  |
| 13 | `back` | bit |  |
| 14 | `back_amount` | decimal(18,4) |  |
| 15 | `back_price` | decimal(18,4) |  |
| 16 | `back_unit` | ? |  |
| 17 | `insert_uid` | int |  |
| 18 | `insert_date` | datetime |  |
| 19 | `update_uid` | int |  |
| 20 | `update_date` | datetime |  |

#### `item_changes_report` (20 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `itm_id` | int |  |
| 2 | `itm_name_ar` | nvarchar |  |
| 3 | `itm_name_en` | nvarchar |  |
| 4 | `co_name_ar` | nvarchar |  |
| 5 | `itm_deleted` | ? |  |
| 6 | `ic_type` | smallint/tinyint |  |
| 7 | `ic_sell_price_old` | decimal(18,4) |  |
| 8 | `ic_pharm_price_old` | decimal(18,4) |  |
| 9 | `ic_tax_price_old` | decimal(18,4) |  |
| 10 | `ic_unit1_unit2_old` | ? |  |
| 11 | `ic_unit1_unit3_old` | ? |  |
| 12 | `ic_sell_price` | decimal(18,4) |  |
| 13 | `ic_pharm_price` | decimal(18,4) |  |
| 14 | `ic_tax_price` | decimal(18,4) |  |
| 15 | `ic_unit1_unit2` | ? |  |
| 16 | `ic_unit1_unit3` | ? |  |
| 17 | `insert_date` | datetime |  |
| 18 | `e_name_ar` | nvarchar |  |
| 19 | `u_name_ar` | nvarchar |  |
| 20 | `co_id` | int |  |

#### `store_convert_report` (20 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `stoh_id` | int |  |
| 2 | `stoh_f_sto_id` | int |  |
| 3 | `f_s_name_ar` | nvarchar |  |
| 4 | `stoh_t_sto_id` | int |  |
| 5 | `t_s_name_ar` | nvarchar |  |
| 6 | `stoh_total_sell_value` | decimal(18,4) |  |
| 7 | `stoh_total_cost_value` | decimal(18,4) |  |
| 8 | `stoh_no_items` | ? |  |
| 9 | `stoh_notes` | ? |  |
| 10 | `e_name_ar` | nvarchar |  |
| 11 | `stod_id` | int |  |
| 12 | `stod_itm_id` | int |  |
| 13 | `itm_name_ar` | nvarchar |  |
| 14 | `itm_name_en` | nvarchar |  |
| 15 | `u_name_ar` | nvarchar |  |
| 16 | `stod_itm_exp_date` | datetime |  |
| 17 | `stod_itm_qty` | decimal(18,4) |  |
| 18 | `stod_itm_sell` | ? |  |
| 19 | `stod_itm_cost` | decimal(18,4) |  |
| 20 | `insert_date` | datetime |  |

#### `installment` (20 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `cu_id` | int |  |
| 2 | `cu_name` | ? |  |
| 3 | `cu_code` | nvarchar/int |  |
| 4 | `cu_tel` | ? |  |
| 5 | `cu_address` | ? |  |
| 6 | `cu_man_name` | ? |  |
| 7 | `cu_man_code` | nvarchar/int |  |
| 8 | `cu_man_tel` | ? |  |
| 9 | `cu_man_address` | ? |  |
| 10 | `cu_total` | decimal(18,4) |  |
| 11 | `cu_start` | ? |  |
| 12 | `cu_end` | ? |  |
| 13 | `cu_month_num` | ? |  |
| 14 | `cu_month_money` | decimal(18,4) |  |
| 15 | `cu_sth_id` | int |  |
| 16 | `cu_emp` | ? |  |
| 17 | `cu_current_credit` | ? |  |
| 18 | `insert_uid` | int |  |
| 19 | `insert_date` | datetime |  |
| 20 | `notes` | nvarchar |  |

#### `store_item_qty` (18 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `c_id` | int |  |
| 2 | `sto_id` | int |  |
| 3 | `ven_id` | int |  |
| 4 | `itm_id` | int |  |
| 5 | `itm_name_ar` | nvarchar |  |
| 6 | `itm_name_en` | nvarchar |  |
| 7 | `itm_qty` | decimal(18,4) |  |
| 8 | `u_name_ar` | nvarchar |  |
| 9 | `itm_exp_date` | datetime |  |
| 10 | `pharm_price` | decimal(18,4) |  |
| 11 | `sell_price` | decimal(18,4) |  |
| 12 | `sell_tax` | decimal(18,4) |  |
| 13 | `co_name_ar` | nvarchar |  |
| 14 | `co_id` | int |  |
| 15 | `itm_group` | ? |  |
| 16 | `itm_format` | ? |  |
| 17 | `itm_location` | ? |  |
| 18 | `s_name_ar` | nvarchar |  |

#### `customer_contracts` (18 columns) · PK `PK_customer_contracts`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `contract_id` | int |  |
| 2 | `customer_id` | int |  |
| 3 | `contract_code` | nvarchar/int |  |
| 4 | `contract_name` | ? |  |
| 5 | `max_bill_money` | decimal(18,4) |  |
| 6 | `bill_disc` | ? |  |
| 7 | `customer_pay_rate` | ? |  |
| 8 | `customer_pay_value` | ? |  |
| 9 | `bill_disc_rule` | ? |  |
| 10 | `company_pay_rule` | ? |  |
| 11 | `active` | bit |  |
| 12 | `product_disc` | ? |  |
| 13 | `local_product_disc` | ? |  |
| 14 | `imported_product_disc` | ? |  |
| 15 | `insert_date` | datetime | yes |
| 16 | `insert_uid` | int |  |
| 17 | `update_date` | datetime | yes |
| 18 | `update_uid` | int |  |

#### `Product_amount_reg_update` (18 columns) · PK `PK_Product_amount_reg_update`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `paru_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `store_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `old_amount` | decimal(18,4) |  |
| 7 | `new_amount` | decimal(18,4) |  |
| 8 | `new_exp_date` | datetime |  |
| 9 | `old_exp_date` | datetime |  |
| 10 | `sell_price` | decimal(18,4) |  |
| 11 | `tax_price` | decimal(18,4) |  |
| 12 | `buy_price` | decimal(18,4) |  |
| 13 | `store_date` | datetime |  |
| 14 | `vendor_id` | int |  |
| 15 | `product_unit` | ? |  |
| 16 | `notes` | nvarchar |  |
| 17 | `insert_uid` | int |  |
| 18 | `insert_date` | datetime |  |

#### `Pur_trans_d_itm` (18 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 2 | `details_id` | int |  |
| 3 | `purchase_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 7 | `amount` | decimal(18,4) |  |
| 9 | `sell_price` | decimal(18,4) |  |
| 11 | `gain_price` | decimal(18,4) |  |
| 12 | `tax_price` | decimal(18,4) | yes |
| 13 | `back` | bit | yes |
| 14 | `back_amount` | decimal(18,4) |  |
| 15 | `back_price` | decimal(18,4) |  |
| 16 | `back_bouns` | decimal(18,4) | yes |
| 17 | `back_tax_price` | decimal(18,4) |  |
| 18 | `insert_uid` | int |  |
| 19 | `insert_date` | datetime |  |
| 20 | `update_uid` | int |  |
| 21 | `update_date` | datetime |  |
| 22 | `co_tax_price` | decimal(18,4) |  |

#### `Branches_Product_amount_Change` (18 columns) · PK `PK_Branches_Product_amount_Change`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `ch_id` | int |  |
| 2 | `branch_id` | int |  |
| 3 | `id` | int |  |
| 4 | `in_type` | smallint/tinyint |  |
| 5 | `counter_id` | int |  |
| 6 | `product_id` | int |  |
| 7 | `store_id` | int |  |
| 8 | `amount` | decimal(18,4) |  |
| 9 | `exp_date` | datetime |  |
| 10 | `form_type` | smallint/tinyint |  |
| 11 | `form_notice` | ? |  |
| 12 | `sell_price` | decimal(18,4) | yes |
| 13 | `buy_price` | decimal(18,4) | yes |
| 14 | `tax_price` | decimal(18,4) | yes |
| 15 | `vendor_id` | int | yes |
| 16 | `insert_uid` | int |  |
| 17 | `insert_date` | datetime |  |
| 18 | `stock` | ? |  |

#### `item_qty_update_report` (17 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `itm_id` | int |  |
| 2 | `itm_name_ar` | nvarchar |  |
| 3 | `itm_name_en` | nvarchar |  |
| 4 | `co_name_ar` | nvarchar |  |
| 5 | `iqu_sto_id` | int |  |
| 6 | `s_name_ar` | nvarchar |  |
| 7 | `iqu_old_qty` | decimal(18,4) |  |
| 8 | `itm_qty` | decimal(18,4) |  |
| 9 | `iqu_new_qty` | decimal(18,4) |  |
| 10 | `iqu_new_exp_date` | datetime |  |
| 11 | `iqu_sell_price` | decimal(18,4) |  |
| 12 | `iqu_pharm_price` | decimal(18,4) |  |
| 13 | `iqu_notes` | ? |  |
| 14 | `u_name_ar` | nvarchar |  |
| 15 | `insert_date` | datetime |  |
| 16 | `e_name_ar` | nvarchar |  |
| 17 | `insert_uid` | int |  |

#### `Checks` (17 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `ch_id` | int |  |
| 2 | `gf_id` | int |  |
| 3 | `Flag` | ? |  |
| 4 | `out_in` | ? | yes |
| 5 | `ch_number` | int |  |
| 6 | `ch_date_created` | ? |  |
| 7 | `ch_valid_date` | datetime |  |
| 8 | `ch_status` | ? |  |
| 9 | `ch_status_change_date` | datetime |  |
| 10 | `ch_expenses` | ? |  |
| 11 | `name` | ? |  |
| 12 | `cashed` | decimal(18,4) | yes |
| 13 | `gf_id_cash` | decimal(18,4) |  |
| 14 | `insert_uid` | int |  |
| 15 | `insert_date` | datetime |  |
| 16 | `update_uid` | int |  |
| 17 | `update_date` | datetime |  |

#### `Product_amount_update` (17 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `product_id` | int |  |
| 3 | `store_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `old_amount` | decimal(18,4) |  |
| 6 | `new_amount` | decimal(18,4) |  |
| 7 | `new_exp_date` | datetime |  |
| 8 | `old_exp_date` | datetime |  |
| 9 | `sell_price` | decimal(18,4) |  |
| 10 | `tax_price` | decimal(18,4) |  |
| 11 | `buy_price` | decimal(18,4) |  |
| 12 | `store_date` | datetime |  |
| 13 | `vendor_id` | int |  |
| 14 | `product_unit` | ? |  |
| 15 | `notes` | nvarchar |  |
| 16 | `insert_uid` | int |  |
| 17 | `insert_date` | datetime |  |

#### `Branches_Vendor` (17 columns) · PK `PK_Branches_Vendor`

| # | column | inferred type | default |
|---|---|---|---|
| 2 | `vendor_id` | int |  |
| 3 | `vendor_code` | nvarchar/int |  |
| 4 | `vendor_name_ar` | nvarchar |  |
| 5 | `vendor_name_en` | nvarchar |  |
| 6 | `tel` | nvarchar |  |
| 7 | `mobile` | nvarchar |  |
| 8 | `address` | nvarchar |  |
| 9 | `company_code` | nvarchar/int |  |
| 10 | `vendor_max_money` | decimal(18,4) |  |
| 11 | `vendor_current_money` | decimal(18,4) | yes |
| 12 | `deleted` | bit | yes |
| 13 | `active` | bit | yes |
| 14 | `vendor_start_money` | decimal(18,4) |  |
| 15 | `insert_date` | datetime |  |
| 16 | `insert_uid` | int |  |
| 17 | `update_uid` | int |  |
| 18 | `update_date` | datetime |  |

#### `Sales_delivery_del_details` (16 columns) · PK `PK_Sales_delivery_del_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `sales_delivery_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `exp_date` | datetime |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `sale_unit` | ? |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `buy_price` | decimal(18,4) |  |
| 10 | `disc_money` | decimal(18,4) | yes |
| 11 | `disc_per` | decimal(9,4) | yes |
| 12 | `total_sell` | decimal(18,4) |  |
| 13 | `insert_uid` | int |  |
| 14 | `insert_date` | datetime |  |
| 15 | `update_uid` | int |  |
| 16 | `update_date` | datetime | yes |

#### `Branches_convert_details` (16 columns) · PK `PK_Branches_convert_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `from_branch_id` | int |  |
| 3 | `branch_convert_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `exp_date` | datetime |  |
| 8 | `unit_id` | int |  |
| 9 | `sell_price` | decimal(18,4) |  |
| 10 | `buy_price` | decimal(18,4) |  |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime | yes |
| 13 | `vendor_id` | int | yes |
| 14 | `tax_price` | decimal(18,4) | yes |
| 15 | `is_open` | ? | yes |
| 16 | `unit_change` | ? | yes |

#### `Product_amount_Change` (16 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `counter_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `store_id` | int |  |
| 5 | `old_amount` | decimal(18,4) |  |
| 6 | `new_amount` | decimal(18,4) |  |
| 7 | `exp_date` | datetime |  |
| 8 | `form_type` | smallint/tinyint |  |
| 9 | `form_notice` | ? |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime |  |
| 12 | `sell_price` | decimal(18,4) |  |
| 13 | `buy_price` | decimal(18,4) |  |
| 14 | `tax_price` | decimal(18,4) |  |
| 15 | `vendor_id` | int |  |
| 16 | `in_type` | smallint/tinyint |  |

#### `Branch_order_details` (16 columns) · PK `PK_Branch_order_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `from_branch_id` | int |  |
| 3 | `branch_order_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `exp_date` | datetime |  |
| 8 | `unit_id` | int |  |
| 9 | `vendor_id` | int | yes |
| 10 | `sell_price` | decimal(18,4) |  |
| 11 | `buy_price` | decimal(18,4) |  |
| 12 | `insert_uid` | int |  |
| 13 | `insert_date` | datetime | yes |
| 14 | `tax_price` | decimal(18,4) | yes |
| 15 | `is_open` | ? | yes |
| 16 | `unit_change` | ? | yes |

#### `Branches_Product_Amount` (16 columns) · PK `PK_Branches_Product_Amount`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `counter_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `store_id` | int |  |
| 5 | `vendor_id` | int |  |
| 6 | `amount` | decimal(18,4) |  |
| 7 | `buy_price` | decimal(18,4) |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `tax_price` | decimal(18,4) |  |
| 10 | `exp_date` | datetime |  |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime |  |
| 13 | `update_uid` | int |  |
| 14 | `update_date` | datetime |  |
| 15 | `pa_id` | int |  |
| 16 | `branch_pa_id` | int |  |

#### `Gedo_Financial` (16 columns) · PK `PK_Gedo_Financial`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `gf_id` | int |  |
| 2 | `gf_code` | nvarchar/int |  |
| 3 | `gf_gedo_type` | smallint/tinyint |  |
| 4 | `gf_value` | ? |  |
| 5 | `gf_from_type` | smallint/tinyint |  |
| 6 | `gf_from_id` | int |  |
| 7 | `gf_to_type` | smallint/tinyint |  |
| 8 | `gf_to_id` | int |  |
| 9 | `gf_notes` | ? |  |
| 10 | `gf_computer` | ? |  |
| 11 | `gf_actual_cashier` | decimal(18,4) |  |
| 12 | `gf_form_type` | smallint/tinyint |  |
| 13 | `insert_uid` | int |  |
| 14 | `insert_date` | datetime | yes |
| 15 | `update_uid` | int |  |
| 16 | `update_date` | datetime | yes |

#### `queue_messages_687393568` (15 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `status` | smallint/tinyint |  |
| 2 | `priority` | ? |  |
| 3 | `queuing_order` | ? |  |
| 4 | `conversation_group_id` | int |  |
| 5 | `conversation_handle` | ? |  |
| 6 | `message_sequence_number` | int |  |
| 7 | `message_id` | int |  |
| 8 | `message_type_id` | int |  |
| 9 | `service_id` | int |  |
| 10 | `service_contract_id` | int |  |
| 11 | `validation` | ? |  |
| 12 | `next_fragment` | ? |  |
| 13 | `fragment_size` | ? |  |
| 14 | `fragment_bitmap` | ? |  |
| 15 | `binary_message_body` | ? |  |

#### `queue_messages_719393682` (15 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `status` | smallint/tinyint |  |
| 2 | `priority` | ? |  |
| 3 | `queuing_order` | ? |  |
| 4 | `conversation_group_id` | int |  |
| 5 | `conversation_handle` | ? |  |
| 6 | `message_sequence_number` | int |  |
| 7 | `message_id` | int |  |
| 8 | `message_type_id` | int |  |
| 9 | `service_id` | int |  |
| 10 | `service_contract_id` | int |  |
| 11 | `validation` | ? |  |
| 12 | `next_fragment` | ? |  |
| 13 | `fragment_size` | ? |  |
| 14 | `fragment_bitmap` | ? |  |
| 15 | `binary_message_body` | ? |  |

#### `queue_messages_751393796` (15 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `status` | smallint/tinyint |  |
| 2 | `priority` | ? |  |
| 3 | `queuing_order` | ? |  |
| 4 | `conversation_group_id` | int |  |
| 5 | `conversation_handle` | ? |  |
| 6 | `message_sequence_number` | int |  |
| 7 | `message_id` | int |  |
| 8 | `message_type_id` | int |  |
| 9 | `service_id` | int |  |
| 10 | `service_contract_id` | int |  |
| 11 | `validation` | ? |  |
| 12 | `next_fragment` | ? |  |
| 13 | `fragment_size` | ? |  |
| 14 | `fragment_bitmap` | ? |  |
| 15 | `binary_message_body` | ? |  |

#### `Product_Changes` (15 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `product_change_id` | int |  |
| 2 | `product_id` | int |  |
| 3 | `class` | smallint/tinyint |  |
| 4 | `sell_price_old` | decimal(18,4) |  |
| 5 | `buy_price_old` | decimal(18,4) |  |
| 6 | `tax_price_old` | decimal(18,4) |  |
| 7 | `unit1_2_old` | ? |  |
| 8 | `unit1_3_old` | ? |  |
| 9 | `sell_price` | decimal(18,4) |  |
| 10 | `buy_price` | decimal(18,4) |  |
| 11 | `tax_price` | decimal(18,4) |  |
| 12 | `unit1_2` | ? |  |
| 13 | `unit1_3` | ? |  |
| 14 | `insert_uid` | int |  |
| 15 | `insert_date` | datetime |  |

#### `Branches_back_purchase_details` (14 columns) · PK `PK_Branches_back_purchase_details`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `details_id` | int |  |
| 3 | `back_purchase_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `amount` | decimal(18,4) | yes |
| 7 | `exp_date` | datetime |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `buy_price` | decimal(18,4) | yes |
| 10 | `tax_price` | decimal(18,4) | yes |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime | yes |
| 13 | `unit_id` | int | yes |
| 14 | `unit_ch` | ? | yes |

#### `Item_catalog_date` (14 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `itm_id` | int |  |
| 2 | `itm_name_ar` | nvarchar |  |
| 3 | `itm_name_en` | nvarchar |  |
| 4 | `co_id` | int |  |
| 5 | `co_name_ar` | nvarchar |  |
| 6 | `itm_sell_price` | decimal(18,4) |  |
| 7 | `insert_date` | datetime |  |
| 8 | `e_name_ar` | nvarchar |  |
| 9 | `itm_group` | ? |  |
| 10 | `g_name_ar` | nvarchar |  |
| 11 | `itm_format` | ? |  |
| 12 | `f_name_ar` | nvarchar |  |
| 13 | `itm_location` | ? |  |
| 14 | `l_location` | ? |  |

#### `Branch_order_header` (14 columns) · PK `PK_Branch_order_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_order_id` | int |  |
| 2 | `bill_id` | int |  |
| 3 | `from_branch_id` | int |  |
| 4 | `from_store_id` | int |  |
| 5 | `to_branch_id` | int |  |
| 6 | `to_store_id` | int |  |
| 7 | `class` | smallint/tinyint | yes |
| 8 | `total_sell_price` | decimal(18,4) |  |
| 9 | `total_buy_price` | decimal(18,4) |  |
| 10 | `product_number` | int |  |
| 11 | `notes` | nvarchar |  |
| 12 | `is_open` | ? | yes |
| 13 | `insert_uid` | int |  |
| 14 | `insert_date` | datetime | yes |

#### `Branches_Cash_disk_close` (14 columns) · PK `PK_Branches_Cash_disk_close`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `cdc_id` | int |  |
| 3 | `cdc_cash_id` | int |  |
| 4 | `cdc_emp_id` | int |  |
| 5 | `cdc_shift_start_time` | ? |  |
| 6 | `cdc_start_cash` | decimal(18,4) |  |
| 7 | `cdc_curr_cash` | decimal(18,4) |  |
| 8 | `cdc_act_cash` | decimal(18,4) |  |
| 9 | `cdc_to_emp_id` | int |  |
| 10 | `cdc_fcs_id` | int | yes |
| 11 | `cdc_trans_value` | ? |  |
| 12 | `cdc_notice` | ? |  |
| 13 | `insert_uid` | int |  |
| 14 | `insert_date` | datetime |  |

#### `Branches_shortcoming` (13 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `class` | smallint/tinyint |  |
| 3 | `product_id` | int |  |
| 4 | `general` | ? |  |
| 5 | `notes` | nvarchar |  |
| 6 | `store_id` | int |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime |  |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime |  |
| 11 | `vendor_id` | int |  |
| 12 | `amount` | decimal(18,4) |  |
| 13 | `branch_id` | int |  |

#### `item_qty_chang_report` (13 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `itm_id` | int |  |
| 2 | `itm_name_ar` | nvarchar |  |
| 3 | `itm_name_en` | nvarchar |  |
| 4 | `sto_id` | int |  |
| 5 | `old_qty` | decimal(18,4) |  |
| 6 | `qty` | decimal(18,4) |  |
| 7 | `new_qty` | decimal(18,4) |  |
| 8 | `itm_exp_date` | datetime |  |
| 9 | `form_type` | smallint/tinyint |  |
| 10 | `form_notice` | ? |  |
| 11 | `e_name_ar` | nvarchar |  |
| 12 | `insert_date` | datetime |  |
| 13 | `s_name_ar` | nvarchar |  |

#### `Employee_daily_timetime` (13 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `emp_code` | nvarchar/int |  |
| 2 | `start_end` | ? |  |
| 3 | `Saturday` | ? |  |
| 4 | `Sunday` | ? |  |
| 5 | `Monday` | ? |  |
| 6 | `Tuesday` | ? |  |
| 7 | `Wednesday` | ? |  |
| 8 | `Thursday` | ? |  |
| 9 | `Friday` | ? |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime |  |
| 12 | `update_date` | datetime |  |
| 13 | `update_uid` | int |  |

#### `Branches_cash_depots` (13 columns) · PK `PK_Branches_cash_depots`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `cash_depot_id` | int |  |
| 3 | `cash_depot_code` | decimal(18,4) |  |
| 4 | `cash_depot_name_ar` | decimal(18,4) |  |
| 5 | `cash_depot_name_en` | decimal(18,4) |  |
| 6 | `cash_depot_class` | decimal(18,4) |  |
| 7 | `cash_depot_current_money` | decimal(18,4) |  |
| 8 | `account_number` | int |  |
| 9 | `bank_id` | int |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime | yes |
| 12 | `update_uid` | int |  |
| 13 | `update_date` | datetime |  |

#### `Branches_company_edit` (13 columns) · PK `PK_Branches_company_edit`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `company_edit_id` | int |  |
| 2 | `insert_type` | smallint/tinyint | yes |
| 3 | `company_id` | int |  |
| 4 | `company_code` | nvarchar/int |  |
| 5 | `co_name_ar` | nvarchar |  |
| 6 | `co_name_en` | nvarchar |  |
| 7 | `mobile` | nvarchar |  |
| 8 | `tel` | nvarchar |  |
| 9 | `address` | nvarchar |  |
| 10 | `deleted` | bit | yes |
| 11 | `active` | bit | yes |
| 12 | `insert_date` | datetime | yes |
| 13 | `insert_uid` | int |  |

#### `Cash_disk_close` (13 columns) · PK `PK_Cash_disk_close`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `cdc_id` | int |  |
| 2 | `cdc_cash_id` | int |  |
| 3 | `cdc_emp_id` | int |  |
| 4 | `cdc_shift_start_time` | ? |  |
| 5 | `cdc_start_cash` | decimal(18,4) |  |
| 6 | `cdc_curr_cash` | decimal(18,4) |  |
| 7 | `cdc_act_cash` | decimal(18,4) |  |
| 8 | `cdc_to_emp_id` | int |  |
| 9 | `cdc_fcs_id` | int | yes |
| 10 | `cdc_trans_value` | ? | yes |
| 11 | `cdc_notice` | ? |  |
| 12 | `insert_uid` | int |  |
| 13 | `insert_date` | datetime |  |

#### `Product_price_change` (12 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `price_change_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `old_buy_price` | decimal(18,4) |  |
| 6 | `old_tax_price` | decimal(18,4) |  |
| 7 | `new_buy_price` | decimal(18,4) |  |
| 8 | `new_tax_price` | decimal(18,4) |  |
| 9 | `product_amount` | decimal(18,4) |  |
| 10 | `unit_id` | int |  |
| 11 | `insert_date` | datetime |  |
| 12 | `insert_uid` | int |  |

#### `Shortcoming` (12 columns) · PK `PK_Shortcoming`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `class` | smallint/tinyint |  |
| 3 | `product_id` | int |  |
| 4 | `general` | ? |  |
| 5 | `notes` | nvarchar |  |
| 6 | `store_id` | int |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime | yes |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime | yes |
| 11 | `vendor_id` | int |  |
| 12 | `amount` | decimal(18,4) |  |

#### `Employee_salary` (12 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `salary_id` | int |  |
| 2 | `emp_id` | int |  |
| 3 | `state` | ? |  |
| 4 | `basic_salary` | ? |  |
| 5 | `emp_commission` | ? |  |
| 6 | `emp_over_commission` | ? |  |
| 7 | `emp_deduction` | ? |  |
| 8 | `emp_absence_money` | decimal(18,4) |  |
| 9 | `total` | decimal(18,4) |  |
| 10 | `month_salary` | ? |  |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime |  |

#### `Branches_purchase_details_back` (12 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `temp_purchase_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `exp_date` | datetime |  |
| 5 | `amount` | decimal(18,4) | yes |
| 6 | `bouns` | decimal(18,4) | yes |
| 7 | `sell_price` | decimal(18,4) |  |
| 8 | `buy_price` | decimal(18,4) |  |
| 9 | `gain_price` | decimal(18,4) |  |
| 10 | `tax_price` | decimal(18,4) | yes |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime |  |

#### `Bank` (12 columns) · PK `PK_Bank`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `class` | smallint/tinyint |  |
| 3 | `product_id` | int |  |
| 4 | `general` | ? |  |
| 5 | `notes` | nvarchar |  |
| 6 | `store_id` | int |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime | yes |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime | yes |
| 11 | `vendor_id` | int |  |
| 12 | `amount` | decimal(18,4) |  |

#### `Branch_money_order` (12 columns) · PK `PK_Branch_money_order`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_money_id` | int |  |
| 2 | `bill_id` | int | yes |
| 3 | `from_branch_id` | int |  |
| 4 | `from_cash_id` | int |  |
| 5 | `to_branch_id` | int |  |
| 6 | `to_cash_id` | int |  |
| 7 | `class` | smallint/tinyint | yes |
| 8 | `amount` | decimal(18,4) |  |
| 9 | `notes` | nvarchar |  |
| 10 | `is_open` | ? | yes |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime | yes |

#### `Branches_back_purchase_header` (12 columns) · PK `PK_Branches_back_purchase_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `back_purchase_id` | int |  |
| 3 | `store_id` | int |  |
| 4 | `vendor_id` | int |  |
| 5 | `total` | decimal(18,4) |  |
| 6 | `class` | smallint/tinyint |  |
| 7 | `bill_number` | ? |  |
| 8 | `gf_id` | int |  |
| 9 | `product_number` | int |  |
| 10 | `notes` | nvarchar |  |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime | yes |

#### `Branches_convert_header` (12 columns) · PK `PK_Branches_convert_header`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_convert_id` | int |  |
| 2 | `from_branch_id` | int |  |
| 3 | `from_store_id` | int |  |
| 4 | `to_branch_id` | int |  |
| 5 | `to_store_id` | int |  |
| 6 | `total_sell_price` | decimal(18,4) |  |
| 7 | `total_buy_price` | decimal(18,4) |  |
| 8 | `product_number` | int |  |
| 9 | `notes` | nvarchar |  |
| 10 | `is_open` | ? | yes |
| 11 | `insert_uid` | int |  |
| 12 | `insert_date` | datetime | yes |

#### `Branches_sales_details_back` (12 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `from_branch_id` | int |  |
| 4 | `product_id` | int |  |
| 5 | `counter_id` | int |  |
| 6 | `amount` | decimal(18,4) | yes |
| 8 | `unit_id` | int |  |
| 9 | `vendor_id` | int |  |
| 10 | `sell_price` | decimal(18,4) |  |
| 12 | `insert_uid` | int |  |
| 13 | `insert_date` | datetime |  |
| 14 | `tax_price` | decimal(18,4) |  |
| 16 | `unit_change` | ? | yes |

#### `Back_purchase_details` (11 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `back_purchase_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `amount` | decimal(18,4) |  |
| 6 | `exp_date` | datetime |  |
| 7 | `sell_price` | decimal(18,4) |  |
| 8 | `buy_price` | decimal(18,4) |  |
| 9 | `tax_price` | decimal(18,4) |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime |  |

#### `Store_convert_details` (11 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `details_id` | int |  |
| 2 | `store_convert_id` | int |  |
| 3 | `product_id` | int |  |
| 4 | `counter_id` | int |  |
| 5 | `amount` | decimal(18,4) |  |
| 6 | `exp_date` | datetime |  |
| 7 | `unit_id` | int |  |
| 8 | `sell_price` | decimal(18,4) |  |
| 9 | `buy_price` | decimal(18,4) |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime |  |

#### `Back_purchase_header` (11 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `back_purchase_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `vendor_id` | int |  |
| 4 | `total` | decimal(18,4) |  |
| 5 | `class` | smallint/tinyint |  |
| 6 | `bill_number` | ? |  |
| 7 | `gf_id` | int |  |
| 8 | `product_number` | int |  |
| 9 | `notes` | nvarchar |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime |  |

#### `Branch_money_convert` (11 columns) · PK `PK_Branch_money_convert`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_money_id` | int |  |
| 2 | `from_branch_id` | int |  |
| 3 | `from_cash_id` | int |  |
| 4 | `to_branch_id` | int |  |
| 5 | `to_cash_id` | int |  |
| 6 | `class` | smallint/tinyint | yes |
| 7 | `amount` | decimal(18,4) |  |
| 8 | `notes` | nvarchar |  |
| 9 | `is_open` | ? | yes |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime | yes |

#### `Gedo_installment` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `gi_id` | int |  |
| 2 | `f_id` | int |  |
| 3 | `flag` | ? |  |
| 4 | `gi_type` | smallint/tinyint |  |
| 5 | `cu_id` | int |  |
| 6 | `gi_for_him` | ? |  |
| 7 | `gi_for_me` | ? |  |
| 8 | `total` | decimal(18,4) |  |
| 9 | `insert_uid` | int |  |
| 10 | `insert_date` | datetime |  |

#### `Gedo_Vendors` (10 columns) · PK `PK_Gedo_Vendors`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `gv_id` | int |  |
| 2 | `gf_id` | int |  |
| 3 | `Flag` | ? |  |
| 4 | `gv_type` | smallint/tinyint | yes |
| 5 | `vendor_id` | int |  |
| 6 | `gv_for_him` | ? | yes |
| 7 | `gv_for_me` | ? | yes |
| 8 | `total` | decimal(18,4) |  |
| 9 | `insert_date` | datetime | yes |
| 10 | `insert_uid` | int |  |

#### `Gedo_branches` (10 columns) · PK `PK_Gedo_branches`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `gb_id` | int |  |
| 2 | `gf_id` | int |  |
| 3 | `Flag` | ? |  |
| 4 | `gb_type` | smallint/tinyint | yes |
| 5 | `branch_id` | int |  |
| 6 | `gb_for_him` | ? | yes |
| 7 | `gb_for_me` | ? | yes |
| 8 | `total` | decimal(18,4) | yes |
| 9 | `insert_date` | datetime | yes |
| 10 | `insert_uid` | int |  |

#### `installment_state` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `details_id` | int |  |
| 3 | `cu_id` | int |  |
| 4 | `state` | ? |  |
| 5 | `pay_month` | ? |  |
| 6 | `installment_value` | ? |  |
| 7 | `insert_uid` | int |  |
| 8 | `insert_date` | datetime |  |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime |  |

#### `dt_checkinobject` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@chObjectType` | ? |  |
| 2 | `@vchObjectName` | ? |  |
| 3 | `@vchComment` | ? |  |
| 4 | `@vchLoginName` | ? |  |
| 5 | `@vchPassword` | ? |  |
| 6 | `@iVCSFlags` | ? |  |
| 7 | `@iActionFlag` | ? |  |
| 8 | `@txStream1` | ? |  |
| 9 | `@txStream2` | ? |  |
| 10 | `@txStream3` | ? |  |

#### `dt_checkinobject_u` (10 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@chObjectType` | ? |  |
| 2 | `@vchObjectName` | ? |  |
| 3 | `@vchComment` | ? |  |
| 4 | `@vchLoginName` | ? |  |
| 5 | `@vchPassword` | ? |  |
| 6 | `@iVCSFlags` | ? |  |
| 7 | `@iActionFlag` | ? |  |
| 8 | `@txStream1` | ? |  |
| 9 | `@txStream2` | ? |  |
| 10 | `@txStream3` | ? |  |

#### `Branches_stores` (10 columns) · PK `PK_Branches_stores`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `branch_id` | int |  |
| 2 | `store_id` | int |  |
| 3 | `store_code` | nvarchar/int |  |
| 4 | `store_name_ar` | nvarchar |  |
| 5 | `store_name_en` | nvarchar |  |
| 6 | `active` | bit | yes |
| 7 | `insert_date` | datetime | yes |
| 8 | `insert_uid` | int |  |
| 9 | `update_uid` | int |  |
| 10 | `update_date` | datetime |  |

#### `Branches_mail` (10 columns) · PK `PK_Branches_mail`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `mail_id` | int |  |
| 2 | `mail_address` | ? |  |
| 3 | `mail_notes` | ? |  |
| 4 | `is_read` | ? |  |
| 5 | `insert_date` | datetime | yes |
| 6 | `insert_uid` | int |  |
| 7 | `update_date` | datetime |  |
| 8 | `update_uid` | int |  |
| 9 | `from_branch` | ? |  |
| 10 | `to_branch` | ? |  |

#### `Branches_description_edit` (9 columns) · PK `PK_Branches_description_edit`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `pd_edit_id` | int |  |
| 2 | `insert_type` | smallint/tinyint | yes |
| 3 | `pd_id` | int |  |
| 4 | `pd_code` | nvarchar/int |  |
| 5 | `pd_name_ar` | nvarchar |  |
| 6 | `pd_name_en` | nvarchar |  |
| 7 | `deleted` | bit | yes |
| 8 | `insert_date` | datetime | yes |
| 9 | `insert_uid` | int |  |

#### `filestream_tombstone_783393910` (9 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `oplsn_fseqno` | ? |  |
| 2 | `oplsn_bOffset` | ? |  |
| 3 | `oplsn_slotid` | ? |  |
| 4 | `file_id` | int |  |
| 5 | `rowset_guid` | ? |  |
| 6 | `column_guid` | ? |  |
| 7 | `filestream_value_name` | ? |  |
| 8 | `transaction_sequence_num` | ? |  |
| 9 | `status` | smallint/tinyint |  |

#### `News_bar` (9 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `news_id` | int |  |
| 3 | `news` | ? |  |
| 4 | `insert_date` | datetime |  |
| 5 | `syndicate_id` | int |  |
| 6 | `company_id` | int |  |
| 7 | `news_insert_date` | datetime |  |
| 8 | `deleted` | bit |  |
| 9 | `deleted_date` | datetime |  |

#### `Store_convert_header` (9 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `store_convert_id` | int |  |
| 2 | `from_store_id` | int |  |
| 3 | `to_store_id` | int |  |
| 4 | `total_sell_price` | decimal(18,4) |  |
| 5 | `total_buy_price` | decimal(18,4) |  |
| 6 | `product_number` | int |  |
| 7 | `notes` | nvarchar |  |
| 8 | `insert_uid` | int |  |
| 9 | `insert_date` | datetime |  |

#### `Branches_group_edit` (9 columns) · PK `PK_Branches_group_edit`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `group_edit_id` | int |  |
| 2 | `insert_type` | smallint/tinyint | yes |
| 3 | `group_id` | int |  |
| 4 | `group_code` | nvarchar/int |  |
| 5 | `group_name_ar` | nvarchar |  |
| 6 | `group_name_en` | nvarchar |  |
| 7 | `deleted` | bit | yes |
| 8 | `insert_date` | datetime | yes |
| 9 | `insert_uid` | int |  |

#### `Branches_unit_edit` (9 columns) · PK `PK_Branches_unit_edit`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `unit_edit_id` | int |  |
| 2 | `insert_type` | smallint/tinyint | yes |
| 3 | `unit_id` | int |  |
| 4 | `unit_code` | nvarchar/int |  |
| 5 | `unit_name_ar` | nvarchar |  |
| 6 | `unit_name_en` | nvarchar |  |
| 7 | `deleted` | bit | yes |
| 8 | `insert_date` | datetime | yes |
| 9 | `insert_uid` | int |  |

#### `Gedo_Dividends_paied` (7 columns) · PK `PK_Gedo_Dividends_paied`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `dividends_id` | int |  |
| 2 | `coow_id` | int |  |
| 3 | `yaer_id` | int |  |
| 4 | `gf_id` | int |  |
| 5 | `paied_money` | decimal(18,4) | yes |
| 6 | `insert_uid` | int |  |
| 7 | `insert_date` | datetime | yes |

#### `Product_Dose` (7 columns) · PK `PK_Product_Dose`

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `dose_id` | int |  |
| 2 | `dose_code` | nvarchar/int |  |
| 3 | `dose_name_ar` | nvarchar |  |
| 4 | `dose_name_en` | nvarchar |  |
| 5 | `deleted` | bit | yes |
| 6 | `insert_date` | datetime | yes |
| 7 | `insert_uid` | int |  |

#### `dtproperties` (7 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `id` | int |  |
| 2 | `objectid` | ? |  |
| 3 | `property` | ? |  |
| 4 | `value` | ? |  |
| 5 | `uvalue` | ? |  |
| 6 | `lvalue` | ? |  |
| 7 | `version` | ? |  |

#### `dt_checkoutobject_u` (7 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@chObjectType` | ? |  |
| 2 | `@vchObjectName` | ? |  |
| 3 | `@vchComment` | ? |  |
| 4 | `@vchLoginName` | ? |  |
| 5 | `@vchPassword` | ? |  |
| 6 | `@iVCSFlags` | ? |  |
| 7 | `@iActionFlag` | ? |  |

#### `Employee_commission` (6 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `emp_id` | int |  |
| 2 | `emp_commission` | ? |  |
| 3 | `month_salary` | ? |  |
| 4 | `notes` | nvarchar |  |
| 5 | `insert_date` | datetime |  |
| 6 | `insert_uid` | int |  |

#### `F_Account_Chart` (6 columns) · PK `PK_F_Account_Chart`

| # | column | inferred type | default |
|---|---|---|---|
| 8 | `account_number` | int |  |
| 9 | `bank_id` | int |  |
| 10 | `insert_uid` | int |  |
| 11 | `insert_date` | datetime | yes |
| 12 | `update_uid` | int |  |
| 13 | `update_date` | datetime | yes |

#### `F_Cash_Store` (6 columns) · PK `PK_F_Cash_Store`

| # | column | inferred type | default |
|---|---|---|---|
| 5 | `insert_date` | datetime | yes |
| 6 | `insert_uid` | int |  |
| 7 | `update_date` | datetime | yes |
| 8 | `update_uid` | int |  |
| 9 | `from_branch` | ? |  |
| 10 | `to_branch` | ? |  |

#### `dt_addtosourcecontrol` (5 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@vchSourceSafeINI` | ? |  |
| 2 | `@vchProjectName` | ? |  |
| 3 | `@vchComment` | ? |  |
| 4 | `@vchLoginName` | ? |  |
| 5 | `@vchPassword` | ? |  |

#### `dt_addtosourcecontrol_u` (5 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@vchSourceSafeINI` | ? |  |
| 2 | `@vchProjectName` | ? |  |
| 3 | `@vchComment` | ? |  |
| 4 | `@vchLoginName` | ? |  |
| 5 | `@vchPassword` | ? |  |

#### `dt_whocheckedout_u` (4 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@chObjectType` | ? |  |
| 2 | `@vchObjectName` | ? |  |
| 3 | `@vchLoginName` | ? |  |
| 4 | `@vchPassword` | ? |  |

#### `dt_setpropertybyid` (4 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |
| 2 | `@property` | ? |  |
| 3 | `@value` | ? |  |
| 4 | `@lvalue` | ? |  |

#### `dt_setpropertybyid_u` (4 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |
| 2 | `@property` | ? |  |
| 3 | `@uvalue` | ? |  |
| 4 | `@lvalue` | ? |  |

#### `dt_getpropertiesbyid_vcs` (3 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |
| 2 | `@property` | ? |  |
| 3 | `@value` | ? |  |

#### `dt_isundersourcecontrol_u` (3 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@vchLoginName` | ? |  |
| 2 | `@vchPassword` | ? |  |
| 3 | `@iWhoToo` | ? |  |

#### `dt_getpropertiesbyid` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |
| 2 | `@property` | ? |  |

#### `dt_getpropertiesbyid_u` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |
| 2 | `@property` | ? |  |

#### `dt_droppropertiesbyid` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |
| 2 | `@property` | ? |  |

#### `dt_displayoaerror` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@iObject` | ? |  |
| 2 | `@iresult` | ? |  |

#### `dt_displayoaerror_u` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@iObject` | ? |  |
| 2 | `@iresult` | ? |  |

#### `dt_getobjwithprop` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@property` | ? |  |
| 2 | `@value` | ? |  |

#### `dt_getobjwithprop_u` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@property` | ? |  |
| 2 | `@uvalue` | ? |  |

#### `dt_validateloginparams_u` (2 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@vchLoginName` | ? |  |
| 2 | `@vchPassword` | ? |  |

#### `dt_dropuserobjectbyid` (1 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@id` | ? |  |

#### `dt_generateansiname` (1 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@name` | ? |  |

#### `dt_adduserobject_vcs` (1 columns) · no primary key

| # | column | inferred type | default |
|---|---|---|---|
| 1 | `@vchProperty` | ? |  |
## 11. Tables whose name could not be recovered

These objects have column metadata in the catalog but their name row could not be decoded. They are
listed by object id so nothing is lost. Most are small; two are not (`2128726636` with 42 columns,
`829298064` with 51). **[V for the columns, gap for the name]**


#### object id `829298064` (51 columns)

`product_edit_id`, `product_id`, `insert_type`, `product_code`, `product_fast_code`, `product_int_code`, `product_name_ar`, `product_name_en`, `product_scientific_name`, `product_drug`, `company_id`, `product_has_expire`, `site_id`, `product_buy_number`, `product_big_number`, `product_small_number`, `sell_price`, `product_disc1`, `product_disc2`, `tax_price`, `deleted`, `active`, `product_unit1`, `product_unit2`, `product_unit3`, `product_unit1_2`, `product_unit1_3`, `product_sale_unit`, `group_id`, `pd_id`, `product_print_barcode`, `product_allow_disc`, `product_max_disc`, `insert_date`, `insert_uid`, `up_date`, `up_uid`, `notes`, `product_minus`, `product_made`, `product_int_code1`, `product_int_code2`, `product_int_code3`, `product_int_code4`, `product_unit1_sale`, `unit2_sell_price`, `unit3_sell_price`, `sell_clause`, `unit2_sell_price_clause`, `unit3_sell_price_clause`, `amount_zero`


#### object id `2128726636` (42 columns)

`co_tel1`, `co_name1`, `barcode1`, `name1`, `code1`, `exp1`, `sell1`, `co_tel2`, `co_name2`, `barcode2`, `name2`, `code2`, `exp2`, `sell2`, `co_tel3`, `co_name3`, `barcode3`, `name3`, `code3`, `exp3`, `sell3`, `co_tel4`, `co_name4`, `barcode4`, `name4`, `code4`, `exp4`, `sell4`, `co_tel5`, `co_name5`, `barcode5`, `name5`, `code5`, `exp5`, `sell5`, `co_tel6`, `co_name6`, `barcode6`, `name6`, `code6`, `exp6`, `sell6`


#### object id `93295442` (37 columns)

`active`, `rep_last_sales_id`, `rep_sales_date`, `rep_last_purchase_id`, `rep_purchase_date`, `rep_last_shortcoming_id`, `rep_shortcoming_date`, `rep_last_product_id`, `rep_last_product_date`, `rep_last_cash_disk_id`, `rep_cash_disk_date`, `rep_back_purchase_id`, `rep_back_purchase_date`, `rep_store_id`, `insert_date`, `insert_uid`, `update_date`, `update_uid`, `rep_last_unit_id`, `rep_last_group_id`, `rep_last_pd_id`, `rep_last_company_id`, `rep_last_unit_date`, `rep_last_group_date`, `rep_last_pd_date`, `rep_last_company_date`, `rep_last_pa_id`, `rep_last_pa_date`, `rep_last_customer_id`, `rep_customer_date`, `rep_last_vendor_id`, `rep_vendor_date`, `rep_last_cash_disk_close_id`, `rep_cash_disk_close_date`, `barcode_name`, `barcode_tel`, `rep_last_sales_details_id`


#### object id `1710681192` (20 columns)

`details_id`, `sales_id`, `product_id`, `counter_id`, `amount`, `sale_unit_change`, `sale_unit`, `sell_price`, `total_sell`, `back`, `back_amount`, `back_unit_change`, `back_price`, `back_unit`, `back_gf_id`, `insert_uid`, `insert_date`, `update_uid`, `update_date`, `sales_details_id`


#### object id `1486680394` (20 columns)

`purchase_id`, `store_id`, `vendor_id`, `order_id`, `class`, `product_number`, `total_bill`, `bill_date`, `back`, `total_back`, `total_after_back`, `notes`, `gf_id`, `back_number`, `insert_uid`, `insert_date`, `update_uid`, `update_date`, `sell_back`, `customer_id`


#### object id `1227203472` (15 columns)

`product_change_id`, `product_id`, `class`, `sell_price_old`, `buy_price_old`, `tax_price_old`, `unit1_2_old`, `unit1_3_old`, `sell_price`, `buy_price`, `tax_price`, `unit1_2`, `unit1_3`, `insert_uid`, `insert_date`


#### object id `1840725610` (15 columns)

`temp_purchase_id`, `store_id`, `vendor_id`, `class`, `product_number`, `total_bill`, `bill_disc_per`, `bill_disc_money`, `bill_other_expenses`, `bill_number`, `bill_date`, `notes`, `insert_uid`, `insert_date`, `bill_tax`


#### object id `1640444968` (13 columns)

`emp_code`, `start_end`, `Saturday`, `Sunday`, `Monday`, `Tuesday`, `Wednesday`, `Thursday`, `Friday`, `insert_uid`, `insert_date`, `update_date`, `update_uid`


#### object id `4963144` (13 columns)

`emp_code`, `start_end`, `Saturday`, `Sunday`, `Monday`, `Tuesday`, `Wednesday`, `Thursday`, `Friday`, `insert_uid`, `insert_date`, `update_date`, `update_uid`


#### object id `1769109393` (12 columns)

`cash_depot_id`, `cash_depot_code`, `cash_depot_name_ar`, `cash_depot_name_en`, `cash_depot_class`, `cash_depot_current_money`, `account_number`, `bank_id`, `insert_uid`, `insert_date`, `update_uid`, `update_date`


#### object id `249820002` (12 columns)

`PV_id`, `product_id`, `vendor_id`, `PV_code`, `buy_price`, `tax_price`, `sell_price`, `product_disc1`, `product_disc2`, `product_disc3`, `insert_date`, `insert_uid`


#### object id `190675777` (12 columns)

`details_id`, `from_branch_id`, `product_id`, `counter_id`, `amount`, `unit_id`, `sell_price`, `insert_uid`, `insert_date`, `vendor_id`, `tax_price`, `unit_change`


#### object id `1760777380` (12 columns)

`counter_id`, `product_id`, `store_id`, `vendor_id`, `amount`, `sell_price`, `tax_price`, `insert_uid`, `insert_date`, `update_uid`, `update_date`, `pa_id`


#### object id `94675435` (12 columns)

`company_edit_id`, `insert_type`, `company_id`, `company_code`, `co_name_ar`, `co_name_en`, `tel`, `address`, `deleted`, `active`, `insert_date`, `insert_uid`


#### object id `1622348894` (12 columns)

`start_end`, `Saturday`, `Sunday`, `Monday`, `Tuesday`, `Wednesday`, `Thursday`, `Friday`, `insert_uid`, `insert_date`, `update_date`, `update_uid`


#### object id `303392200` (11 columns)

`id`, `in_type`, `counter_id`, `product_id`, `store_id`, `amount`, `sell_price`, `tax_price`, `vendor_id`, `insert_uid`, `insert_date`


#### object id `1245299546` (11 columns)

`from_branch_id`, `from_store_id`, `to_branch_id`, `to_store_id`, `class`, `total_sell_price`, `total_buy_price`, `product_number`, `notes`, `insert_uid`, `insert_date`


#### object id `1954158057` (11 columns)

`details_id`, `back_purchase_id`, `product_id`, `counter_id`, `amount`, `sell_price`, `tax_price`, `insert_uid`, `insert_date`, `unit_id`, `unit_ch`


#### object id `1341299888` (10 columns)

`from_branch_id`, `to_branch_id`, `from_store_id`, `to_store_id`, `total_sell_price`, `total_buy_price`, `product_number`, `notes`, `insert_uid`, `insert_date`


#### object id `2082158513` (10 columns)

`back_purchase_id`, `store_id`, `vendor_id`, `total`, `class`, `gf_id`, `product_number`, `notes`, `insert_uid`, `insert_date`


#### object id `606677259` (9 columns)

`pd_edit_id`, `insert_type`, `pd_id`, `pd_code`, `pd_name_ar`, `pd_name_en`, `deleted`, `insert_date`, `insert_uid`


#### object id `59199311` (9 columns)

`store_id`, `store_code`, `store_name_ar`, `store_name_en`, `active`, `insert_date`, `insert_uid`, `update_uid`, `update_date`


#### object id `123199539` (9 columns)

`unit_edit_id`, `insert_type`, `unit_id`, `unit_code`, `unit_name_ar`, `unit_name_en`, `deleted`, `insert_date`, `insert_uid`


#### object id `686677544` (9 columns)

`group_edit_id`, `insert_type`, `group_id`, `group_code`, `group_name_ar`, `group_name_en`, `deleted`, `insert_date`, `insert_uid`


#### object id `2080726465` (7 columns)

`job_id`, `job_name`, `job_bath`, `every_hour`, `del_backup`, `insert_date`, `insert_uid`


#### object id `1253631559` (7 columns)

`@chObjectType`, `@vchObjectName`, `@vchComment`, `@vchLoginName`, `@vchPassword`, `@iVCSFlags`, `@iActionFlag`


#### object id `1494348438` (6 columns)

`emp_id`, `emp_absence_money`, `month_salary`, `notes`, `insert_uid`, `insert_date`


#### object id `1654349008` (6 columns)

`emp_id`, `emp_deduction`, `month_salary`, `notes`, `insert_date`, `insert_uid`


#### object id `1718349236` (6 columns)

`emp_id`, `emp_over_commission`, `month_salary`, `notes`, `insert_uid`, `insert_date`


#### object id `1404584092` (4 columns)

`ver_id`, `ver_code`, `insert_date`, `insert_uid`


#### object id `1333631844` (4 columns)

`@chObjectType`, `@vchObjectName`, `@vchLoginName`, `@vchPassword`


#### object id `1349631901` (3 columns)

`@id`, `@property`, `@value`


#### object id `1269631616` (3 columns)

`@vchLoginName`, `@vchPassword`, `@iWhoToo`


#### object id `1301631730` (2 columns)

`@vchLoginName`, `@vchPassword`


#### object id `30675207` (2 columns)

`insert_uid`, `insert_date`


#### object id `2359296` (1 columns)

`tes`


#### object id `2097152` (1 columns)

`sert_date`


#### object id `1672444928` (1 columns)

`birth_date`

## 12. Gaps

What I could not establish, so nobody treats this document as complete:

1. **Exact column types, lengths, precision and nullability.** The catalog record layout that carries them did
   not decode reliably offline (section 4). Everything in this document about types is inferred. One
   `INFORMATION_SCHEMA.COLUMNS` query against a restored copy closes this gap completely.
2. **Row counts per table.** Page counts in the file cannot be attributed to tables reliably (pages are tagged
   with the allocation unit, not the table object id), so no row counts are given. `Products` alone accounts
   for 2,255 of the 3,344 pages, so the file is essentially one product table plus a thin transaction layer.
3. **The application's formulas.** How `total_after_disc` is computed, in what order `total_disc_per`,
   `total_disc_money`, `total_product_disc` and `customer_disc_per` are applied, and the rounding rule
   (which `co_inf.no_decimal` appears to switch) are all in the obfuscated assembly. They cannot be read from
   the database. Any rebuild has to define these rules explicitly rather than copy them.
4. **Constraint types.** I can see that 59 `PK_` and 457 `DF_` constraints exist. I could not read which
   physical index backs each `PK_`, nor whether any table has a unique constraint under another name.
5. **38 object names** were not recovered (section 11). Their columns are listed.
6. **Whether `rep_last_*_id` or `rep_*_date` actually drives branch sync.** Both sets exist; the database does
   not say which one the program uses.
7. **`e-Stock-MS.dll`** is 445 KB and carries no readable .NET metadata, so its role is unknown. It may be a
   native helper rather than a managed assembly.

## 13. What this means for the rebuild

Not part of the assigned chunk, but it follows directly from the schema and is worth one paragraph: the
failure modes above are all the same failure. E-Stock stores the answer (totals, balances, stock) next to the
evidence (documents and lines) instead of deriving the answer from the evidence. That is why it needs
`Tuning_accounts` to repair balances, `item_purchasing` to answer a purchase question, and a full copy of
every product in `Products_online` to serve a branch.

A schema that keeps documents immutable, stores only lines and their prices, derives every total by
aggregation, and records each balance change as a journal row does not need any of that machinery, and a
delete or a backdated edit becomes a correct operation instead of a repair job.
