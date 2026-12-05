# PharmaCare Trial — Database schema analysis

**Chunk:** 02-pharmacare / database (tables, columns, types, keys, relations, how balances and totals are computed).
**Program folder:** `PharmaCare Trial` in `drehabtarif/all_system`.
**Prepared:** 5 Dec 2026.
**Sibling chunks in the same folder:** `master.md` (master data and admin), `main.md` (sales / purchase / stock screens), `rep1.md` and `rep2.md` (reports). This file owns the database layer only; where a screen or report is mentioned here it is for the sake of the column mapping, not to duplicate those chunks.

---

## 0. Sources, method, and how to read this file

| Source | What it is | Used for |
|---|---|---|
| `PharmaCare Trial/PharmaCareDB/DB/PharmaCareDB.sql` (620 KB, 20,196 lines) | Full mysqldump of database `pharmacy` | Every table, column, type, key, view stub, all 140 stored procedures, seed data |
| `PharmaCare Trial/PharmaCareDB/data/pharmacy/*.frm` / `*.ibd` (163 / 117 files) | Live MySQL data directory shipped with the program | Confirms the object list matches the dump, and that the shipped tables are empty |
| `PharmaCare Trial/PharmaCare/*.dll`, `Pharmacare.exe` (77 MB) | .NET WinForms app | Confirms the DB client (`MySql.Data.dll`), report engine (Crystal Reports), grid/menu controls |
| `PharmaCare Trial/PharmaCare/Languages/*.lang` | UI translation files (Arabic/French/English) | Checked: the files are encrypted/binary, so UI captions cannot be read statically |

**Verification legend** used throughout:

- **[V]** = verified by reading the shipped files (DDL, procedure bodies, data rows, file listing).
- **[I]** = inferred from code or structure, not observable from the files alone (for example runtime behaviour, what the .NET form actually sends).
- **[?]** = unknown / not determinable from this program folder.

Everything below is read-only analysis. No third-party database, file, or shipped binary was modified; all work was done on scratch copies.

**Object counts [V]**

| Object | Count |
|---|---|
| Base tables | 117 |
| Views | 46 |
| Stored procedures | 140 |
| Triggers | 0 |
| Foreign key clauses | 7, on 4 tables (listed in §3.1) |
| Tables whose every column is `tinyint(4)` (report/scratch shapes, not real data) | 46 |
| Tables with no primary key | 47 (the 46 above + `tmp`) |
| Real data tables | 70 |
| Columns in total | 1,266 |
| `double` columns (money/quantity) | 60 |
| `decimal(30,3)` / `decimal(12,3)` columns | 26 / 43 |
| `.frm` files in the shipped data dir | 163 = 117 tables + 46 views [V] |

**Server / storage [V]**

- Dump header: `MySQL dump 10.13 Distrib 5.7.17, for Win64 (x86_64)`, `Server version 5.6.20`.
- Database `pharmacy`, default charset `utf8`.
- Engine: InnoDB for every table, one `.ibd` per table (`innodb_file_per_table`).
- Charset is **not uniform**: `latin1` (`beginig_balance`, `convert_between_store`, `convert_store_expired`, `daily_sales`, `debit_internalquery`, `get_currentprice`, `halek`), `utf8_bin` (`dosages`, `sending_reports_*`, `settlement`, `settlement_details`), `utf8` for the rest. Collation mixing on Arabic text is a live risk for sorting and `LIKE` searches.
- The shipped `.ibd` files are essentially empty (e.g. `bill.ibd` is 147 KB with no row data; `medicine.ibd` 160 KB). **The trial database contains no patient or real dispensing data [V]** — only the seed rows listed in §10.

**How the program talks to the DB [I]**: `MySql.Data.dll` (classic MySQL connector, .NET Framework), Crystal Reports for printing, DevComponents DotNetBar/SuperGrid for the shell. All business logic lives in the stored procedures plus inline SQL in the .NET forms; the 46 views carry **no query logic in the dump** (see §9.2).

---

## 1. Domain model at a glance [V]

```
                    country ──< currency
   medicinedepartments ──< medicine >── drugformula
                              │  │  └──< alternativemedicine >── medicine
                              │  └──< companymedicine >── company
                              │
        medicine ──< medicinstoreqtyprice >── store
                              │                    │
                              │                    └──< pointofsale (store per POS)
                              └──< beginig_balance
                              └──< newbarcode >── expiration_date
                              └──< convert_between_store / convert_store_expired
                              └──< settlement_details >── settlement >── users

  bill (sales + purchase, one table, TYPE discriminator)
     └──< billmedical  ──> medicine, store, medicinstoreqtyprice(expiry batch)
            └──< returned_item >── returned (sales return / purchase return / halek)
  purchase_bill_order ──< purchase_bill_order_items
  sales_bill_order    ──< sales_bill_order_items
  salesorder          ──< salesorder_items

  customers ──< customeraccounts ──> bill (soft link via bill_ID)
  customersgroups ──< customers
  delegate (supplier/agent) ──< delegateaccount ──> bill (soft link)
  company (producer) ──< delegate.CID

  users ── treasury (one cash box per user) ──< treasury_transaction
                                            └──< treasuryconversions
  users ──< pointofsale (till) ── pointofsale_Account (running balance)
  users ──< export (expenses / revenues)
  cheques, chequelimit, cheques_month_amount   (cheque book, outside treasury)
  ash3ar (price-change notices)
  user_logs, last_operation, sessions/sessions_* (POS shift staging)

  forms ──< formbuttons ──< group_permission >── usergroup2 ──< users
```

Two things to hold onto:

1. **`bill` is a single table for both sales and purchase invoices**, discriminated by the Arabic string in `TYPE` (`'فاتوره بيع'` = sales invoice, `'فاتوره شراء'` = purchase invoice) and by `BaidType` (`'نقدى'` = cash, `'آجل'` = credit). The same is true of `returned` (sales return / purchase return / halek write-off).
2. **Stock exists twice**: a global figure on `medicine` (`QTY`, `AllPacketswzQTY`) and the real per-batch figure on `medicinstoreqtyprice` (`M_ID`, `S_ID`, `Expirydate`). Every stock procedure updates both, by hand.

---

## 2. Table inventory by domain

### 2.1 Drug catalogue [V]

| Table | PK | Rows in seed | Purpose |
|---|---|---|---|
| `medicine` | `M_ID` | 4 | Master drug card (prices, pack size, moving averages, global stock) |
| `medicinedepartments` | `MD_ID` | 10 | Department / category |
| `drugformula` | `DrugFormula_ID` | 114 | Dosage form (tablet, syrup…) |
| `dosages` | `DO_ID` | 0 | Dose text library |
| `company` | `C_ID` | 0 | Producer / distribution company |
| `companymedicine` | `CM_ID` | 0 | Company ↔ drug, with `TypeCom` |
| `alternativemedicine` | `AM_ID` | 0 | Drug ↔ alternative drug |
| `medicine_dep` | — | 0 | **Placeholder** (report shape) |
| `temp_medicine` | `asd_id` | 0 | Staging copy of `medicine` for import |
| `newbarcode` | `NewBarcode_ID` | 0 | Per-drug, per-expiry barcode |
| `expiration_date` | `Expiration_Date_ID` | 0 | Expiry-month registry + 2-digit sequence used in barcodes |

#### `medicine` — master drug card [V]

| Column | Type | Null | Key | Notes |
|---|---|---|---|---|
| `M_ID` | int(11) AI | NO | PK | |
| `MedicineName` | varchar(100) | YES | | Arabic trade name |
| `Parcode` | varchar(45) | YES | | Internal code; used as barcode prefix |
| `LatinName` | varchar(45) | YES | | |
| `ChemicalName` | varchar(45) | YES | | |
| `Type` | varchar(45) | YES | | `'Package'` or `'Unit'` — drives every stock formula |
| `ActiveMaterial` | varchar(70) | YES | | |
| `Medicine_MD_ID` | int(11) | YES | idx | → `medicinedepartments.MD_ID` |
| `ReasonForUsing`, `SideEffects`, `Contraindications` | varchar(150/200/150) | YES | | Patient-facing text |
| `MedicinePhoto` | varchar(200) | YES | | Path |
| `PacketsNum` | int(11) | YES | | Units per pack |
| `Description` | varchar(150) | YES | | |
| `Notes` | varchar(5000) | YES | | |
| `QTY` | int(11) | YES | | **Stored global stock** (packs) |
| `PriceWZdiscount` | decimal(12,3) | YES | | Purchase price net of discount (moving average) |
| `PriceWZOUTdiscount` | decimal(12,3) | YES | | Public / selling price |
| `AllPacketswzQTY` | int(11) | YES | | **Stored global stock in units** |
| `AvgDis` | decimal(12,3) | YES | | Moving-average supplier discount % |
| `DrugFormula` | int(11) | YES | idx | → `drugformula` |
| `Company_ID` | int(11) | YES | idx | → `company` |
| `Internatinal_Barcode` | varchar(40) | YES | | |
| `LimitDemand` | int(11) | YES | | Reorder point |
| `medicine_visible` | bit(1) | YES | | Soft delete flag |
| `ArabicName` | varchar(45) | YES | | |
| `ChkDrugsTable` | bit(1) | YES | | Price-table flag |
| `medicine_Recycle` | int(11) | YES | | Recycle-bin flag |
| `M_Discount` | double | YES | | |
| `Category` | varchar(20) | YES | | |
| `LimitInv` | int(11) | YES | | |
| `M_LastUpdate` | datetime | YES | | Only audit column on the table |
| `Avg_Sales_Price` | decimal(12,3) | YES | | **Stored moving average** of selling price |
| `Avg_Elmonsrf_Price` | decimal(12,3) | YES | | **Stored moving average** of purchase cost |
| `Sales_QTY` | int(11) | YES | | **Stored cumulative sold quantity** |
| `qr_code` | varchar(250) | YES | | |
| `tax_per` | double | YES | | Default tax % |

No unique key on `MedicineName`, `Parcode` or `Internatinal_Barcode` [V]. The procedures look drugs up **by name** (`where MedicineName = Name_V`), so duplicate names silently pick an arbitrary row [V in `add_return_sales_bill_items`, `add_return_purchase_bill_items`].

### 2.2 Stock and batches [V]

| Table | PK | Purpose |
|---|---|---|
| `store` | `S_ID` | Warehouse / store (1 seed row, `SDefault` flag, `SalePoint` flag) |
| `medicinstoreqtyprice` | `MSE` | **The real stock table**: qty per drug + store + expiry |
| `beginig_balance` | `B_B_ID` | Opening stock lines (typo is in the schema) |
| `expiration_date` | `Expiration_Date_ID` | Expiry registry (`E_Date`, `Num`) |
| `newbarcode` | `NewBarcode_ID` | Drug + expiry → printed barcode |
| `convert_between_store` | `CBS_ID` | Store-to-store transfer log |
| `convert_store_expired` | `CSE_ID` | Transfer of expired stock to the expired store |
| `settlement` | `Set_ID` | Stock-count header (جرد) |
| `settlement_details` | `SetDet_ID` | Stock-count lines (book qty vs counted qty) |
| `notebookshortcomings` | `Notebookshortcomings_ID` | Shortage notebook (auto-filled at sale) |
| `tmp` | none | Scratch copy of `medicinstoreqtyprice` |

#### `medicinstoreqtyprice` [V]

| Column | Type | Notes |
|---|---|---|
| `MSE` | int(11) AI PK | Batch id |
| `M_ID` | int(11) idx | → `medicine` |
| `S_ID` | int(11) idx | → `store` |
| `QTY` | int(11) default 0 | Quantity in **packs** (or units when `medicine.Type='Unit'`) |
| `Pricewzdiscount` | decimal(12,3) | Batch cost |
| `Pricewzoutdiscount` | decimal(12,3) | Batch selling price |
| `Expirydate` | date default `'0000-00-00'` | Batch expiry |
| `AllPacketswzQTY` | int(11) | Quantity in **units** |

**No unique key on (`M_ID`,`S_ID`,`Expirydate`)** [V]. Nothing at the DB level prevents two rows for the same drug/store/expiry. Procedures guard with `IF NOT EXISTS … THEN INSERT ELSE UPDATE`, but the match key is inconsistent: `add_purchase_bills_items` matches on **day** (`DAY(Expirydate)=DAY(Expiredate_V)`), while `add_return_sales_bill_items`, `add_return_purchase_bill_items`, `Merge_stores` and `insert_Begining_Balance` match on **year+month only** [V]. A return can therefore decrement a different batch than the one sold, and a purchase on the 3rd followed by one on the 20th of the same month/expiry can create two rows that returns cannot tell apart.

#### `store` [V]

| Column | Type | Notes |
|---|---|---|
| `S_ID` | int(11) AI PK | |
| `StoreName` | varchar(50) | |
| `ResponsibleName` | int(11) idx | Stores an **employee id** in a column named "name" |
| `Type` | varchar(20) | Free text |
| `Phone`, `Mobile`, `Mobile2`, `Mobile3`, `Fax` | varchar(20/45) | |
| `Notes` | varchar(5000) | |
| `Expired` | varchar(5) default `'False'` | **Boolean stored as text** |
| `SalePoint` | bit(1) | Is a POS till |
| `SDefault` | bit(1) | Default store |
| `store_visible` | bit(1) | Soft delete |
| `store_Recycle` | int(11) | Recycle flag |

#### `settlement` / `settlement_details` (stock count) [V]

`settlement`: `Set_ID` PK, `Set_Num`, `Set_SerialNum`, `Set_Date`, `Set_Description`, `Set_UserID` (FK → `users`, ON DELETE CASCADE).
`settlement_details`: `SetDet_ID` PK, `SetDet_Set_ID`, `SetDet_MSE_ID`, `SetDet_Store_ID`, `SetDet_M_ID`, `SetDet_Expirydate`, `SetDet_PackageQty`, `SetDet_UnitQty`, `SetDet_AllQty_With_Unit` (book quantity), `SetDet_Settlement_PackageQty`, `SetDet_Settlement_UnitQty`, `SetDet_Settlement_AllQty_With_Unit` (counted quantity). Four CASCADE FKs (`settlement`, `medicinstoreqtyprice`, `medicine`, `store`).

The count stores **both** the book quantity and the counted quantity per line, and `settlement_details_insert` immediately overwrites `medicinstoreqtyprice.QTY` with the counted figure and shifts `medicine.QTY` by the delta [V]. Deleting a settlement afterwards cascades the details away but **does not put the stock back** — the quantity correction is not reversible [V/I].

### 2.3 Parties [V]

| Table | PK | Rows | Purpose |
|---|---|---|---|
| `customers` | `Cust_ID` | 0 | Customer (patient / clinic) |
| `customersgroups` | `CG_ID` | 0 | Customer group (discount tier) |
| `delegate` | `D_ID` | 0 | Supplier / agent ("المتعامل معه") |
| `pharmacies` | `Pharmacies_id` | 0 | Neighbouring pharmacies directory |
| `pharmacy` | `P_ID` | 0 | **This** pharmacy's own identity + logos (BLOB) |
| `employee` | `E_ID` | 1 | Staff (salary, birth date) |

`customers`: `Cust_ID`, `CustomerName` varchar(45), `Parcode` varchar(45), `Phone`/`Mobile`/`Mobile2`/`Mobile3` varchar(20), `Email` varchar(45), `Address` varchar(500), `Notes` varchar(5000), `Fax` varchar(45), `Home` bit(1), `customers_visible` bit(1), `Stopdefer` bit(1) (blocks credit sales), `customers_Recycle` int(11), `C_Discount` double, `CustomerGroup_ID` int(11), `LimitedCredit` double (credit ceiling). **No balance column** — the customer balance is always derived from `customeraccounts` (see §6).

`delegate`: `D_ID`, `Name` varchar(45), `CID` int(11) idx (→ company), `Address` varchar(500), `CompanyPhone`, `DelegatePhone`, `DelegateMobile`, `Mobile2`, `Mobile3`, `Fax`, `Notes`, `delegate_visible` bit(1), `delegate_Recycle` int(11), `D_Discount` double. **No balance column.**

`pharmacy`: `P_ID`, `pharmacyName`, `OwnerName`, phones, `Address`, `Fax`, `EMail`, `Logo` varchar(200), `logoReciept` varchar(200), `Notes`, `Footer`, `ChkUser` bit(1), `ChkRecetPrint` bit(1), `logoRecieptBLOB` longblob, `LogoBLOB` longblob.

### 2.4 Documents [V]

| Table | PK | Purpose |
|---|---|---|
| `bill` | `B_ID` | Sales **and** purchase invoice header |
| `billmedical` | `BM_ID` | Invoice line (both directions) |
| `returned` | `ID` | Sales return / purchase return / halek header |
| `returned_item` | `Returned_Item_ID` | Return line (points at the original `billmedical` row) |
| `purchase_bill_order` / `_items` | | Purchase order (draft) and its lines |
| `sales_bill_order` / `_items` | | Sales order (held bill) and its lines |
| `salesorder` / `salesorder_items` | | Second, older order pair (unused by the procedures in the dump) |
| `sessions`, `sessions_tabs`, `sessions_bill`, `sessions_billmedical`, `sessions_returned`, `sessions_returned_item` | | POS shift staging — mirror of `bill`/`billmedical` with an `s_` prefix |

#### `bill` — invoice header [V]

| Column | Type | Notes |
|---|---|---|
| `B_ID` | int(11) AI PK | |
| `Bill_Cust_ID` | int(11) idx | Customer id — **also holds the delegate id for purchase invoices** |
| `BaidType` | varchar(20) | `'نقدى'` cash / `'آجل'` credit |
| `TYPE` | varchar(30) | `'فاتوره بيع'` / `'فاتوره شراء'` |
| `Cash_Chk`, `Defer_Chk`, `Visa_Chk` | bit(1) | Which tender boxes were ticked |
| `Cash_Amount`, `Visa_Amount`, `Defer_Amount` | double | Split of the paid amount by tender |
| `AmountValue` | decimal(30,3) | Invoice value (the figure the totals screens sum) |
| `PaidValue` | decimal(12,3) | Paid |
| `RemainValue` | decimal(12,3) | Unpaid |
| `BillDate` | datetime | Business date — **written as `NOW()` by `add_sales_bill` regardless of the date the form passes** |
| `AllowedPeriod` | varchar(45) | Credit period (text) |
| `Notes` | varchar(5000) | |
| `Bill_D_ID` | int(11) idx | Delegate id for purchase invoices |
| `Bill_Num` | int(11) | Visible invoice number (per type) |
| `Customer_Bill_Number` | varchar(45) | Supplier's own number |
| `Dis` | decimal(30,3) | Discount — **percent in some reports, cash in others** |
| `Tax` | decimal(30,3) | Tax amount |
| `Total` | decimal(30,3) | Net total after discount and tax |
| `User_ID` | int(11) idx | Cashier |
| `Order_ID` | int(11) | → `purchase_bill_order` when raised from an order |
| `cus_paid`, `cus_remain` | decimal(12,3) | **Duplicate pair** of `PaidValue`/`RemainValue` |
| `BillfullDateTime` | datetime | Timestamp used by some reports |
| `POS` | int(11) | Till |
| `Invoice_Profit` | double | **Stored profit per invoice** |

Indexes: PK, `Bill_Cust_ID`, `Bill_D_ID`, `User_ID`. **No index on `BillDate` or `BillfullDateTime`** [V] — every period report full-scans.

#### `billmedical` — invoice line [V]

| Column | Type | Notes |
|---|---|---|
| `BM_ID` | int(11) AI PK | |
| `BillMedical_M_ID` | int(11) idx | → `medicine` |
| `QTY` | int(11) | Quantity in the document's unit |
| `BillMedical_B_ID` | int(11) idx | → `bill.B_ID` |
| `S_ID` | int(11) idx | → `store` |
| `S_Place`, `S_Shelf` | varchar(45) | Physical location, copied per line |
| `Expiredate` | date | Batch expiry chosen at sale time |
| `PurshasePriceWZDiscount` | decimal(30,3) | Cost at the time of the document |
| `PurshasePriceWZOUTDiscount` | decimal(30,3) | Public price at the time of the document |
| `Returned_B_ID` | int(11) idx | Set to the return id when this line was returned |
| `AllOrPart` | varchar(45) | `'True'`/`'False'` text |
| `Returned_Count` | int(11) | |
| `Discount_Cash`, `Tax_Cash` | decimal(30,3) | Line discount / tax amounts |
| `TaxPer`, `DisPer` | decimal(12,3) | Line tax / discount percentages |
| `PharWithouttax`, `PharmaciestPrice` | decimal(12,3) | Cost and pharmacist price ex-tax |
| `Total` | decimal(12,3) | Line total |
| `medicine_Type`, `medicine_Units` | varchar(15), int(11) | **Snapshot** of the drug type and pack size |
| `Average_Pur` | double | Cost basis copied from `medicine.Avg_Elmonsrf_Price` at sale time — the profit calculation depends on it |

`billmedical` has **no FK to `bill`** [V]. Deleting an invoice header leaves its lines orphaned; nothing cascades.

#### `returned` / `returned_item` [V]

`returned`: `ID` PK, `Bill_Cust_ID` idx, `BaidType`, `TYPE` (`'فاتوره مرتجع بيع'`, `'فاتوره مرتجع شراء'`, `'فاتوره هالك'`), `Return_Cash_Amount` double, `Return_Visa_Amount` double, `AmountValue` decimal(30,3), `PaidValue`, `RemainValue` decimal(12,3), `BillDate` **date** (note: not datetime, unlike `bill`), `Bill_D_ID` idx, `Num`, `BuyBillNum` (number of the original invoice), `QTY`, `Main_Bill` int(11) idx, `Price` decimal(12,3), `U_ID`, `cus_paid`, `cus_remain`, `POS`, `BillfullDateTime` datetime.
`returned_item`: `Returned_Item_ID` PK, `Returned_ID` idx, `BM_ID` idx (→ original `billmedical` line), `QTY`, `medicine_Type`, `medicine_Units`.

A return line points at the **original invoice line** (`BM_ID`), so partial returns are traceable — this is one of the better design decisions in the schema [V].

#### Orders [V]

`purchase_bill_order`: `Purchase_Bill_Order_ID`, `Purchase_Bill_Order_Num`, `Total` decimal(30,3), `BillDate`, `Delegate_ID` idx, `User_ID` idx, `Customer_Bill_Number`.
`purchase_bill_order_items`: `Purchase_Bill_Order_Items_ID`, `Purchase_Bill_Order_ID` idx, `Drug_ID` idx, `Qty`, `S_ID` idx, `S_Place`, `S_Shelf`, `Expiration_Date`, `PurshasePriceWZDiscount`, `PurshasePriceWZOUTDiscount`, `Discount_Cash`, `Tax_Cash`, `TaxPer`, `DisPer`, `PharWithouttax`, `PharmaciestPrice`, `Total` decimal(12,3).
`sales_bill_order`: `Sales_bill_order_ID`, `Bill_Order_Num`, `Bill_Cust_ID` idx, `AmountValue` decimal(30,3), `BillDate`, `Main_Bill_ID` idx, `User_ID` idx.
`sales_bill_order_items`: `sales_bill_order_items_ID`, `BillMedical_M_ID` idx, `QTY`, `BillMedical_B_ID` idx, `Expiredate`, `S_ID` idx, `PurshasePriceWZDiscount`, `PurshasePriceWZOUTDiscount`.
`salesorder` / `salesorder_items`: `SalesOrder_ID`, `SalesOrder_Num`, `SalesOrder_Date`, `Customer_ID` idx, `Bill_ID` idx / `salesorder_items_ID`, `SalesOrder` idx, `Drug_ID` idx, `Expiration`, `Package_Count`, `unit_Count`, `DisPer`, `Pur_Price`, `Sales_Price` (all double). No procedure in the dump writes these two tables [V] — likely dead.

### 2.5 Money [V]

| Table | PK | Purpose |
|---|---|---|
| `customeraccounts` | `Customer_Accounts_ID` | Customer ledger (debit/credit lines) |
| `delegateaccount` | `Delegate_Account_ID` | Supplier ledger |
| `treasury` | `Tr_ID` | One cash box per user, with a **stored running balance** |
| `treasury_transaction` | `tr_ID` | Cash-box movement log with before/after snapshots |
| `treasuryconversions` | `TC_ID` | Cash transfer between cash boxes |
| `pointofsale` | `pointofsale_id` | Till, with a **stored running balance** |
| `export` | `Ex_ID` | Expenses / revenues (نثريات، وارد، مصروفات موظف) |
| `cheques` | `Ch_ID` | Issued cheques (outside the cash box) |
| `chequelimit` | `CL_ID` | Monthly cheque ceiling |
| `cheques_month_amount` | `ChM_ID` | Monthly cheque total (legacy, unused by the procs) |
| `ash3ar` | `Ash3ar_ID` | Discount / price-increase notices |

`customeraccounts`: `Customer_Accounts_ID` PK, `C_ID` idx, `Debit` decimal(30,3) default 0, `Credit` decimal(30,3) default 0, `Date` datetime, `U_ID`, `Details` varchar(100), `C_Time` datetime, `bill_ID` int(11).
`delegateaccount`: `Delegate_Account_ID` PK, `D_ID` idx, `Debit`, `Credit` decimal(30,3), `Date`, `Details`, `U_ID`, `bill_ID`.

`Details` is the **only type discriminator** on both ledgers, and it holds Arabic free text (`'فاتوره بيع'`, `'فاتوره مرتجع بيع'`, `'قبض'`) [V]. `bill_ID` is a soft pointer with no FK and no target table recorded — for a purchase invoice it points at `bill.B_ID`, for a return at `returned.ID`, and the app has to know which [V from `get_treasury_transaction`, which resolves `tr_Operation_ID` the same ambiguous way].

`treasury`: `Tr_ID` PK, `Tr_Name` varchar(200), `Tr_U_ID` idx (owner user), `Tr_Amount` **double** (live balance), `Tr_BeginningBalance` double.
`treasury_transaction`: `tr_ID` PK, `tr_treasury`, `tr_userID`, `tr_Operation` varchar(200), `tr_Operation_ID`, `tr_Amount` double, `tr_Amount_before` double, `tr_Amount_After` double, `tr_Date` datetime. **No indexes at all beyond the PK** [V] — the cash-box report scans the whole table.
`pointofsale`: `pointofsale_id` PK, `pointofsale_Name`, `pointofsale_Notes`, `pointofsale_Status` bit(1), `pointofsale_Recycle`, `pointofsale_Main` bit(1), `pointofsale_Account` **double** (running balance), `pointofsale_Beginning_Balance` double, `pointofsale_StoreID`.
`cheques`: `Ch_ID` PK, `Ch_Num` varchar(20), `Ch_Delegate` varchar(200) (**free-text name, not an id**), `Ch_Date`, `Ch_due_date` date, `Ch_Amount` double, `Ch_User`, `Ch_Confirmed` bit(1), `Ch_Visible` bit(1), `Ch_Recycle`, `Ch_AccountValue` double, `Ch_Date_Confirm`, `Ch_User_Confirm`.
`export`: `Ex_ID` PK, `Export_E_ID` idx (employee), `Type` varchar(45) (`'وارد'`, `'نثريات'`, `'مصروفات موظف'`), `Amount` decimal(12,3), `Date`, `Description` varchar(100), `Notes` varchar(5000), `U_ID` idx, `Export_visible`.
`ash3ar`: `Ash3ar_ID` PK, `Type` varchar(45), `Price` decimal(15,3), `Date`, `Company_ID` idx, `U_ID`.

### 2.6 Security, menu and settings [V]

| Table | PK | Rows | Purpose |
|---|---|---|---|
| `users` | `U_ID` | 1 | Login, group, POS |
| `usergroup2` | `User_Group_ID` | 1 | Current group definition (5 columns) |
| `user_group` | `User_Group_ID` | 1 | **Legacy** group definition (107 checkbox columns) |
| `forms` | `Forms_ID` | 117 | Menu registry: one row per screen/report |
| `formbuttons` | `FormButtons_ID` | 216 | Button registry per form |
| `group_permission` | `Group_Permission_ID` | 299 | group × button → allowed |
| `user_logs` | `UL_ID` | 0 | Activity log (user, activity, date) |
| `last_operation` | `LO_ID` | 0 | Last operation timestamp per user |
| `general_setting` | `SG_ID` | 0 | Per-user app settings (39 columns) |
| `generalsettings` | `GS_ID` | 0 | Device / printer / invoice-number settings |
| `printersetting`, `printersettings` | | 0 | Label and printer layout |
| `customer_display` | `customer_display_id` | 0 | Pole display port / baud |
| `sending_reports_*` | | 0 | Scheduled e-mail delivery of reports |
| `versions` | `v_id` | 0 | Version stamp |

`users`: `U_ID` PK, `Name` varchar(45), `Password` varchar(45), `Remember_User` bit(1), `UG_ID` idx, `users_visible` bit(1), `users_Recycle`, `POS`, `LastLogin` datetime. **45-character password column, no salt/hash column, no password-change timestamp** [V]; whether the app hashes before insert cannot be seen from the DB [I].

`group_permission`: `Group_Permission_ID` PK, `Formbutton` idx (→ `formbuttons.FormButtons_ID`), `Check` bit(1), `groupid` idx (→ `usergroup2.User_Group_ID`). `formbuttons`: `FormButtons_ID`, `FormID` idx, `Button_Name` varchar(50), `Button_Activity` varchar(45). Button names in the seed data are inconsistent between two naming generations (`'Save'`/`'btnSave'`, `'Delete'`/`'btnDelete'`, `'Print'`/`'btnPrint'`) [V] — the same button can exist twice for one form.

`sending_reports_master` stores `SRM_FromEmail`, `SRM_Password` (varchar(300)) and `SRM_ToEmail` in clear text [V] — an SMTP credential sits unencrypted in the database.

`general_setting` (39 columns) is the operational switchboard: printers (`SG_Printer`, `SG_PrinterReceipt`, `SG_PrinterMinistryCardReceipt`), language (`SG_lang`), default store/customer/vendor/group, barcode mode, default payment way for sales and purchases (`SG_DefaultPayWay`, `SG_DefaultPayWayPur`), default discount/tax (`SG_DisSale`, `SG_DisPur`, `SG_TaxPur`), print-after-save flags, QR / local / international invoice toggles for both directions, and `SG_DatabasePath`.

---

## 3. Keys and relations

### 3.1 The only four foreign keys [V]

| Child | Column | Parent | On delete / update |
|---|---|---|---|
| `currency` | `Country_ID` | `country.Country_ID` | NO ACTION |
| `sending_reports_schedule` | `SRS_SRDetails` | `sending_reports_details.SRD_ID` | CASCADE |
| `settlement` | `Set_UserID` | `users.U_ID` | CASCADE |
| `settlement_details` | `SetDet_MSE_ID` | `medicinstoreqtyprice.MSE` | CASCADE |
| `settlement_details` | `SetDet_M_ID` | `medicine.M_ID` | CASCADE |
| `settlement_details` | `SetDet_Set_ID` | `settlement.Set_ID` | CASCADE |
| `settlement_details` | `SetDet_Store_ID` | `store.S_ID` | CASCADE |

Everything else that looks like a relationship is an **index-only pointer with no constraint**. Deleting a parent leaves children behind, and no `ON DELETE` logic protects the books.

### 3.2 Logical relations the application relies on (all unenforced) [V]

| Child column | → Parent | Notes |
|---|---|---|
| `medicine.Medicine_MD_ID` | `medicinedepartments.MD_ID` | |
| `medicine.DrugFormula` | `drugformula.DrugFormula_ID` | |
| `medicine.Company_ID` | `company.C_ID` | |
| `companymedicine.CompanyMedicine_M_ID` | `medicine.M_ID` | |
| `companymedicine.CompanyMedicine_C_ID` | `company.C_ID` | |
| `alternativemedicine.Main_M_ID` / `.AlternativeMedicine_M_ID` | `medicine.M_ID` | |
| `medicinstoreqtyprice.M_ID` / `.S_ID` | `medicine` / `store` | **the batch key** |
| `beginig_balance.B_B_M_ID` / `.B_B_StoreID` | `medicine` / `store` | |
| `newbarcode.M_ID` | `medicine.M_ID` | |
| `newbarcode.E_Date` | `expiration_date.Expiration_Date_ID` | Misnamed int column |
| `convert_between_store.CBS_From_Store` / `.CBS_To_Store` / `.CBS_To_Medicine` | `store` / `store` / `medicine` | |
| `convert_store_expired.CSE_*` | same | |
| `notebookshortcomings.Drug_ID` | `medicine.M_ID` | |
| `bill.Bill_Cust_ID` | `customers.Cust_ID` (sales) / `delegate.D_ID` (purchases) | **one column, two meanings** |
| `bill.Bill_D_ID` | `delegate.D_ID` | |
| `bill.User_ID`, `bill.POS` | `users.U_ID`, `pointofsale.pointofsale_id` | |
| `bill.Order_ID` | `purchase_bill_order.Purchase_Bill_Order_ID` | |
| `billmedical.BillMedical_B_ID` | `bill.B_ID` | no FK, no cascade |
| `billmedical.BillMedical_M_ID`, `.S_ID` | `medicine`, `store` | |
| `billmedical.Returned_B_ID` | `returned.ID` | |
| `returned_item.Returned_ID` / `.BM_ID` | `returned.ID` / `billmedical.BM_ID` | |
| `returned.BuyBillNum` | `bill.Bill_Num` | by **number**, not id |
| `returned.Main_Bill` | `bill.B_ID` | |
| `customeraccounts.C_ID` / `.bill_ID` | `customers.Cust_ID` / `bill.B_ID` or `returned.ID` | polymorphic |
| `delegateaccount.D_ID` / `.bill_ID` | `delegate.D_ID` / `bill.B_ID` or `returned.ID` | polymorphic |
| `treasury.Tr_U_ID` | `users.U_ID` | one cash box per user |
| `treasury_transaction.tr_treasury` / `.tr_userID` | `treasury.Tr_ID` / `users.U_ID` | |
| `treasury_transaction.tr_Operation_ID` | `bill.B_ID`, `returned.ID`, `customeraccounts`, `delegateaccount`, `export.Ex_ID`, `treasuryconversions.TC_ID` | **polymorphic, discriminated by `tr_Operation`** |
| `treasuryconversions.TC_FromTreasury` / `.TC_ToTreasury` | `treasury.Tr_ID` | |
| `pointofsale.pointofsale_StoreID` | `store.S_ID` | |
| `export.U_ID` / `.Export_E_ID` | `users.U_ID` / `employee.E_ID` | |
| `store.ResponsibleName` | `employee.E_ID` | column name lies |
| `delegate.CID` | `company.C_ID` | |
| `customers.CustomerGroup_ID` | `customersgroups.CG_ID` | |
| `users.UG_ID` | `usergroup2.User_Group_ID` | |
| `group_permission.groupid` / `.Formbutton` | `usergroup2.User_Group_ID` / `formbuttons.FormButtons_ID` | |
| `formbuttons.FormID` | `forms.Forms_ID` | |
| `settlement_details.SetDet_*` | see FKs above | only enforced relations in the model |
| `sessions_bill.sb_session_id` / `.sb_sessiontab_id` | `sessions.session_id` / `sessions_tabs.st_id` | |
| `sessions_returned.sr_session_id` / `.sr_sessiontab_id` | same | |

---

## 4. How the program posts a document (the write path)

Every procedure below was read in full. **[V]** for the SQL, **[I]** for anything about what the .NET form sends.

### 4.1 Sales invoice header — `add_sales_bill` [V]

```
1. INSERT bill (Bill_Num, BaidType, TYPE, AmountValue, PaidValue, RemainValue,
                BillDate = NOW(), AllowedPeriod, Notes, Bill_Cust_ID, User_ID,
                Dis, Total, cus_paid, cus_remain, BillfullDateTime, POS,
                Invoice_Profit, Cash_Amount, Visa_Amount, Defer_Amount,
                Cash_Chk, Defer_Chk, Visa_Chk)
2. SELECT MAX(B_ID) INTO id            -- no LAST_INSERT_ID()
3. if BaidType = 'آجل' (credit):
       INSERT customeraccounts (C_ID, Debit=RemainValue, Date=NOW(), U_ID,
                                Details='فاتوره بيع', bill_ID=id)
       UPDATE pointofsale SET pointofsale_Account += PaidValue
       INSERT treasury_transaction ('SalesInvoice', id, PaidValue, before, after)
       UPDATE treasury SET Tr_Amount += PaidValue
   else (cash):
       UPDATE pointofsale SET pointofsale_Account += AmountValue
       INSERT treasury_transaction ('SalesInvoice', id, AmountValue, before, after)
       UPDATE treasury SET Tr_Amount += AmountValue
```

Notes: no `START TRANSACTION`, no rollback, up to five separate writes. A cash invoice posts `AmountValue` (not `PaidValue`) into the cash box, so a partially-paid "cash" invoice puts more cash in the drawer than was received. The date the form passes (`BillDate_V`) is **discarded**; only `BillfullDateTime_V` survives.

### 4.2 Sales invoice line — `add_sales_bill_items` [V]

```
INSERT billmedical (…, medicine_Type, medicine_Units, Average_Pur from medicine.Avg_Elmonsrf_Price, TaxPer)
if Type='Unit':
    medicine.AllPacketswzQTY -= QTY ; medicine.QTY = CEIL(AllPacketswzQTY / PacketsNum)
    medicine.Sales_QTY += QTY ; medicine.Avg_Sales_Price = moving average on the unit price
else:
    medicine.QTY -= QTY
    medicine.Sales_QTY += QTY ; medicine.Avg_Sales_Price = moving average less the line discount
same decrement on medicinstoreqtyprice for the chosen batch (MSE)
if medicine.QTY <= 1 and no shortage row exists:
    INSERT notebookshortcomings (Drug_ID, date, QTY)
```

### 4.3 Purchase invoice — `add_purchase_bills` + `add_purchase_bills_items` [V]

Header: `INSERT bill (BillDate = BillDate_V …)` (purchase keeps the business date, sales does not), then

```
credit: INSERT delegateaccount (Credit=RemainValue, Date=BillDate_V, Details=<free text>, bill_ID)
        pointofsale -= PaidValue ; treasury -= PaidValue
cash:   pointofsale -= AmountValue ; treasury -= AmountValue
```

Line: inserts `billmedical`, then updates `medicine` (QTY +, `Pricewzdiscount` weighted average, `AvgDis` weighted average, `Avg_Elmonsrf_Price` weighted average), upserts `medicinstoreqtyprice` (matched on day+month+year of expiry), deletes the drug's `notebookshortcomings` row, and maintains `expiration_date` + `newbarcode` (`barcode = Parcode + 2-digit expiry sequence`, zero-padded below 10).

### 4.4 Returns [V]

| Procedure | Header | Ledger | Cash box |
|---|---|---|---|
| `add_return_sales_bill` (credit) | `INSERT returned`, `BillDate = NOW()` | `customeraccounts` **Credit** = RemainValue, `'فاتوره مرتجع بيع'` | `pointofsale -= PaidValue`, `treasury -= PaidValue` |
| `add_return_sales_bill` (cash) | same | none | `pointofsale -= AmountValue`, `treasury -= AmountValue` |
| `add_return_purchase_bill` (credit) | `INSERT returned` with `Num = MAX(Num+1)` for that type | `delegateaccount` **Debit** = RemainValue, `'فاتوره مرتجع شراء'` | `pointofsale += PaidValue`, `treasury += PaidValue` |
| `add_return_purchase_bill` (cash) | same | none | `pointofsale += AmountValue`, `treasury += AmountValue` |

Line procedures mark the original line (`billmedical.Returned_B_ID = <return id>`), write `returned_item`, restore both stock figures, and subtract from `Sales_QTY` / `Avg_Sales_Price`. The purchase-return line sets `medicinstoreqtyprice.AllPacketswzQTY = -1` for `Type='Package'` drugs — a literal **-1** as a sentinel, not a computed quantity [V].

### 4.5 Halek (expired/damaged write-off) — `add_Returned_Halek` [V]

```
INSERT returned (TYPE='فاتوره هالك', BaidType='نقدى', AmountValue, BillDate, Bill_D_ID,
                 Num=MAX(Num+1), BuyBillNum, QTY, Price, BillfullDateTime=NOW(), POS, U_ID)
find the original line: bill.Bill_Num = BuyBillNum and bill.TYPE='فاتوره شراء'
                        and billmedical.BillMedical_M_ID = M_ID and same expiry year+month
INSERT returned_item ; UPDATE billmedical SET Returned_B_ID, AllOrPart='True'
decrement stock in medicine and medicinstoreqtyprice
```

**No ledger row and no cash-box movement.** A write-off reduces stock and reduces reportable profit, but the supplier payable is untouched — so the value of written-off stock is never recovered from the supplier in the books, only in the profit report.

### 4.6 Receipts and payments — `insert_customeraccounts` / `insert_delegateaccount` [V]

```
INSERT customeraccounts / delegateaccount (…, Date = NOW(), Details = <text>, C_Time = <datetime>)
if Details = 'قبض' (receipt):  pointofsale += Credit ; treasury += Credit ; treasury_transaction + 
else (payment):                pointofsale -= Debit  ; treasury -= Debit  ; treasury_transaction -
```

Both wrap `START TRANSACTION` / `COMMIT` — the only money paths that do. The date the form passes (`Date_V`) is ignored in favour of `NOW()`; the caller's date only reaches `C_Time` for customers, and is dropped entirely for delegates.

### 4.7 Expenses and revenues — `insert_export` [V]

`Type` is normalised to `Import` / `Export` / `EmployeeExpensess` for the treasury log, but the row keeps the Arabic original. Inflow (`'وارد'`/`Import`) adds to till and cash box; everything else subtracts. Transaction-wrapped.

### 4.8 Cash transfer between boxes — `insert_treasuryconversions` [V]

```
if (current_balance - requested_amount) <= 0  then  requested_amount := current_balance
INSERT treasuryconversions
INSERT treasury_transaction  (two rows: out of source, into destination)
UPDATE treasury  (destination += amount ; source -= amount)
```

A transfer larger than the source balance is **silently capped** instead of rejected. Rounding to 3 and 4 decimals is both tested in the same `if`, which is redundant but harmless.

### 4.9 Stock count — `settlement_insert` + `settlement_details_insert` [V]

```
INSERT settlement (Set_Num, Set_SerialNum, NOW(), description, user)
for each line:
    INSERT settlement_details (book qty and counted qty, both kept)
    medicinstoreqtyprice.QTY = counted package qty ; AllPacketswzQTY = counted units
    medicine.QTY = (old - old_batch) + counted ; AllPacketswzQTY likewise
    recompute medicine.Avg_Elmonsrf_Price from the remaining quantity
```

No ledger entry: a shortage found by counting never becomes an expense or a halek invoice — it just disappears from stock value.

### 4.10 Opening stock — `insert_Begining_Balance` [V]

Adds to `medicine` and `medicinstoreqtyprice` (creating the batch row if needed, with `AllPacketswzQTY = -1` when the drug is a package type). Writes `beginig_balance` as the audit trail. No accounting entry, so opening stock has no counterpart in the books.

### 4.11 Cheques — `Insert_Cheques`, `Update_Cheques`, `Update_ChequeConfirmation` [V]

Cheques are written and updated with **no treasury transaction and no ledger row**; the procedures only call `Insert_LastOperation`. `cheques.Ch_AccountValue` is the flag that says whether a cheque has been taken into account, and no procedure in the dump ever sets it — so cheque amounts stay outside the cash box, and the "cheques in month" report compares `chequelimit.CL_Amount` against the sum of cheques due in that month.

### 4.12 POS shift staging — `sessions*` [V]

`sessions` (open/close per user), `sessions_tabs` (tabs within a shift), `sessions_bill` / `sessions_billmedical` (mirror of `bill`/`billmedical` with an `sb_`/`sbm_` prefix, `double` amounts), `sessions_returned` / `sessions_returned_item`. These hold unsaved POS work. `delete_session_data` runs:

```
DELETE FROM sessions_tabs WHERE st_session_id = <session>
DELETE FROM sessions WHERE session_id = <session>
DELETE FROM sessions_billmedical          -- no WHERE
DELETE FROM sessions_bill                 -- no WHERE
```

**It wipes the bill staging of every open shift, not just the one closed** [V]. Any other cashier's in-progress bill disappears.

---

## 5. Stored vs derived: every balance and total in the system

This is the part that decides whether the books survive a delete or a backdated edit.

### 5.1 Stored running balances (the fragile ones)

| Figure | Where it lives | Who updates it | Recompute path |
|---|---|---|---|
| Cash-box balance | `treasury.Tr_Amount` (**double**) | `add_sales_bill`, `add_return_sales_bill`, `add_purchase_bills`, `add_return_purchase_bill`, `insert_customeraccounts`, `insert_delegateaccount`, `insert_export`, `insert_treasuryconversions` | **None.** No procedure rebuilds it. `repair_all` only runs `REPAIR TABLE`. |
| Till balance | `pointofsale.pointofsale_Account` (**double**) | the same eight procedures, in parallel with the cash box | **None.** |
| Cash-box movement log | `treasury_transaction.tr_Amount_before` / `tr_Amount_After` (**double**) | written at the same moment as the balance update | Snapshots are only correct if every prior update was correct; they are never recalculated. |
| Drug global stock | `medicine.QTY`, `medicine.AllPacketswzQTY` | every stock procedure | None; `settlement` overwrites it with a counted figure. |
| Batch stock | `medicinstoreqtyprice.QTY`, `.AllPacketswzQTY` | every stock procedure | Only a full stock count. |
| Purchase price average | `medicine.Pricewzdiscount` (weighted average) | `add_purchase_bills_items`, `add_return_purchase_bill_items` | None — a backdated purchase never re-averages later purchases. |
| Cost average | `medicine.Avg_Elmonsrf_Price` | purchase, purchase return, settlement | None. |
| Selling price average | `medicine.Avg_Sales_Price` | sales, sales return | None. |
| Discount average | `medicine.AvgDis` | purchases | None. |
| Cumulative sold qty | `medicine.Sales_QTY` | sales, sales return | None. |
| Invoice profit | `bill.Invoice_Profit` (double) | `add_sales_bill` | None; returns are subtracted at report time instead. |
| POS session state | `sessions.session_open` / `session_close` | `sessions_insert`, `update_session` | — |

### 5.2 Derived figures (the sound ones)

| Figure | Formula | Computed in |
|---|---|---|
| Customer balance | `SUM(Credit) - SUM(Debit)` over `customeraccounts` | `statistics_customer_delegate`; shape of view `sum_customeraccounts` |
| Supplier balance | `SUM(Debit) - SUM(Credit)` over `delegateaccount` | `statistics_customer_delegate`; view `sum_delegateaccount` |
| Active customer / supplier counts | `count(*) where *_Recycle=0 and *_visible=true` | `statistics_customer_delegate` |
| Daily cash / visa / credit totals | `SUM(bill.Cash_Amount)`, `SUM(bill.Visa_Amount)`, `SUM(bill.Defer_Amount)` filtered by `TYPE` and `BillfullDateTime` | `TotalScreen` |
| Purchase totals | same, `TYPE='فاتوره شراء'` | `TotalScreen` |
| Return totals | `SUM(returned.Return_Cash_Amount)`, `.RemainValue`, `.Return_Visa_Amount` | `TotalScreen` |
| Profit for the period | `SUM(profit_returnedprofit_frombills.Profit)` | `TotalScreen` (view is a stub — real SQL is in the app/Crystal) |
| Cash sales total | `SUM(Total)` where `BaidType='نقدى' and TYPE='فاتوره بيع'` and `BillDate between …` | `GetCashSum` |
| Cash discount | `SUM(Total * Dis / 100)` | `GetCashSum` — treats `Dis` as a percentage |
| Total cash screen | stored `SUM(treasury.Tr_Amount)` **plus** derived ledger sums for receipts, payments, sales, purchases, returns | `ScreenValues` |
| Invoice profit net of returns | `bill.Invoice_Profit - SUM(view_returnedbillsprofits.Profit)` | `get_InvoicesProfit` |
| Drug profit | `(cost - cost*Dis/100 - Average_Pur) * qty`, sales minus returns | `drugs_profits` |
| Cheque month total | `SUM(cheques.Ch_Amount)` where due date in month and not recycled | `Month_Cheques` |
| Stock value per store | shape of view `select_allcostsinstores` (`StoreName`, `sum`, `S_ID`) | app/Crystal |

**The split is the core finding.** Receivables and payables are derived from the ledgers, so they are self-healing. Cash, till, stock and every moving average are stored and maintained incrementally by hand, with no reconciliation procedure and no triggers. `ScreenValues` then mixes both: it prints the stored `SUM(treasury.Tr_Amount)` as the "total treasury" next to ledger-derived receipts and payments, so the screen can show two numbers that disagree and has no way to say which is right.

### 5.3 What breaks, case by case [V unless noted]

| Action | What happens | Consequence |
|---|---|---|
| **Delete a sales invoice** | No delete procedure exists; the app deletes inline. `bill` row goes, `billmedical` rows stay (no FK), `customeraccounts` debit stays, `treasury` stays, `pointofsale` stays, stock stays decremented, `medicine` averages stay. | Cash over-stated, receivable over-stated, stock under-stated, profit over-stated. Unfixable without manual SQL. |
| **Delete a payment / receipt row** | `customeraccounts` row goes; the `treasury` update it made does not. | Balance and cash box disagree permanently. |
| **Backdate a sales invoice** | `add_sales_bill` writes `BillDate = NOW()`; only `BillfullDateTime` keeps the typed date. | `GetCashSum` and `get_InvoicesProfit` filter on `BillDate`; `TotalScreen` filters on `BillfullDateTime`; `view_customerinvoices` uses `BillFullDate`. The same invoice can land in two different days depending on the report. |
| **Backdate a purchase invoice** | `bill.BillDate = BillDate_V` but `treasury_transaction.tr_Date = NOW()` and `delegateaccount.Date = BillDate_V`. | Ledger date and cash date diverge; the price averages of later purchases are never recomputed. |
| **Delete a return** | Ledger credit and cash refund stay; `billmedical.Returned_B_ID` stays pointing at a dead id. | Return counted twice in profit reports (the flag still says returned) or never reversed. |
| **Delete a drug** | `recycle_medicine` refuses when any `billmedical` row references it, otherwise sets `medicine_Recycle=1`. `medicinstoreqtyprice` and `beginig_balance` rows stay. | Hidden drug still holds stock value. |
| **Delete a store** | Only `store_visible=0`. | Batch rows and historical invoices still point at it. |
| **Merge stores** | `Merge_stores` moves or sums batch rows, then hides the source store. It does **not** write `convert_between_store`. | The transfer has no audit trail (only `convertToStore` logs). |
| **Delete a stock count** | CASCADE removes `settlement_details`; the quantity correction already applied to `medicine` and `medicinstoreqtyprice` is not reversed. | Stock silently stays at the counted figure. |
| **Reset database** | `reset_database` truncates every table except `medicine`, `medicinedepartments`, `drugformula`, zeroes stock, reseeds via `default_data`. | Every invoice, ledger and cash entry gone. Irreversible. The reseed also drops 8 screens from the menu (§9). |
| **Two cashiers save at once** | `SELECT MAX(B_ID)` / `MAX(ID)` / `MAX(Num+1)` used to fetch the new id after insert; no unique key on `Bill_Num`. | Ledger and treasury rows can be attached to the wrong invoice. |
| **Failure mid-save** | `add_sales_bill`, `add_purchase_bills`, `add_return_*` have no transaction. | Invoice saved with no cash entry, or cash entry with no invoice. |
| **UI language changed** | Every branch tests Arabic literals (`'آجل'`, `'نقدى'`, `'فاتوره بيع'`, `'قبض'`). | If a translated value ever reaches the procedure, the credit branch is skipped: the invoice saves and nothing posts to the ledger. Worth an explicit test on the running app [I]. |
| **Open the cash-box transaction report** | `get_treasury_transaction` selects `Tr_Name from treasury where tr_treasury = Tr_ID`; `treasury` has no `tr_treasury` column. | Procedure errors or returns empty [V from column lists; I runtime]. |

---

## 6. Data-typing and structural problems (the list a new schema must not repeat)

1. **Money is `double` in 60 columns** (`bill.Cash_Amount`, `treasury.Tr_Amount`, `pointofsale.pointofsale_Account`, `cheques.Ch_Amount`, `bill.Invoice_Profit`, all `sessions_bill` amounts) while other money columns on the same document are `decimal(30,3)` or `decimal(12,3)`. Totals built from `double` drift by fractions of a piastre and never reconcile to the decimal columns.
2. **Business enums are Arabic free text** — `bill.TYPE`, `bill.BaidType`, `returned.TYPE`, `customeraccounts.Details`, `delegateaccount.Details`, `export.Type`, `ash3ar.Type`, `store.Expired` (`varchar(5) 'False'`), `billmedical.AllOrPart` (`'True'`). No lookup tables, no constraints, no indexes usable for filtering.
3. **Boolean stored three ways**: `bit(1)` (`*_visible`, `*_Chk`, `Ch_Confirmed`), `int` (`*_Recycle`), and text (`store.Expired`, `AllOrPart`).
4. **Duplicate payment columns**: `bill.PaidValue`/`RemainValue` and `bill.cus_paid`/`cus_remain` carry the same thing; nothing keeps them in step.
5. **A single `Bill_Cust_ID` column holds a customer id for sales and a supplier id for purchases.** Any join must first filter `TYPE`.
6. **Polymorphic pointers with no target table recorded**: `customeraccounts.bill_ID`, `delegateaccount.bill_ID`, `treasury_transaction.tr_Operation_ID`.
7. **Dates are inconsistent**: `bill.BillDate` datetime vs `returned.BillDate` date; `BillDate` vs `BillfullDateTime` both used as the period key by different reports; `NOW()` (server local time) everywhere, no timezone; `medicinstoreqtyprice.Expirydate date DEFAULT '0000-00-00'` requires `NO_ZERO_DATE` off.
8. **No unique keys** on invoice number, drug name, barcode, or batch identity (`M_ID`+`S_ID`+`Expirydate`).
9. **No index on any reporting date** (`bill.BillDate`, `bill.BillfullDateTime`, `returned.BillDate`, `cheques.Ch_due_date`); `treasury_transaction` has no index beyond its PK.
10. **No `created_at` / `updated_at` / `updated_by` / row version** on any document. The only audit trail is `user_logs` (user, 45-char activity, date) and `last_operation` (timestamp per user). Nothing records *what* changed.
11. **No soft delete on documents**: only master data has `*_Recycle` / `*_visible`.
12. **Two parallel permission models**: the legacy `user_group` (107 checkbox columns, one per screen action) and the current `usergroup2` + `formbuttons` + `group_permission`. Both tables exist and are seeded.
13. **46 tables are `tinyint(4)` placeholders** whose column names are the report's field names (`select_customer`, `purchasebillorder`, `fill_gvafter30`, `daily_sales`, `halek`, …). They hold no data; they exist so Crystal Reports can bind a result shape. They are schema noise but they are also the only machine-readable statement of what each report returns.
14. **Arabic column names** inside those placeholder tables (`أسم الدواء`, `تاريخ أنتهاء الصلاحية`, `الكميـه`) — legal, but they break most tooling.
15. **Plaintext secrets**: `users.Password` varchar(45) with no salt/hash column; `sending_reports_master.SRM_Password` (SMTP) varchar(300).
16. **Duplicate/legacy tables**: `user_group` vs `usergroup2`; `pharmacy` (own identity) vs `pharmacies` (directory); `bill` vs `sessions_bill`; `medicinstoreqtyprice` vs `tmp`; `salesorder` vs `sales_bill_order`.
17. **Charset mix** `latin1` / `utf8` / `utf8_bin` across tables that join to each other.
18. **`AllPacketswzQTY = -1` used as a sentinel** in purchase-return and opening-balance paths, so unit stock can be negative by design.
19. **A stock table with no batch key** (§2.2) and **procedures that match batches on year+month in one place and day in another**.
20. **`medicine` lookups by name** in return procedures — duplicate names pick an arbitrary drug.

---

## 7. Screen → table/column map

Two facts shape this section:

- The menu is **data-driven**: `forms` (117 rows) is the screen/report registry, `formbuttons` (216 rows) the buttons, `group_permission` (299 rows) the grants. The shell reads them at login and builds the tree and the button state. **[V]**
- The UI text cannot be read from the shipped `.lang` files (they are encrypted binary) **[V]**, and no `.rpt` files ship in the folder, so field captions are not available statically. What follows is the **field set each screen must carry, derived from the procedure parameters and the columns they write** **[V]**, with window type and layout marked **[I]**.

Menu tabs recorded in `forms.TabName` **[V]**: `Pharmacy`, `Drugs`, `Invoices`, `Exports and Revenues`.

### 7.1 Sales invoice — `FormSales` / فاتوره مبيعات [I: large window, header + line grid]

| Field (as the screen shows it) | Column | Type |
|---|---|---|
| Invoice number | `bill.Bill_Num` | int(11) |
| Customer | `bill.Bill_Cust_ID` | int(11) → `customers.Cust_ID` |
| Customer bill number | `bill.Customer_Bill_Number` | varchar(45) |
| Date | `bill.BillfullDateTime` (the typed date; `BillDate` is overwritten with `NOW()`) | datetime |
| Payment type: cash / credit | `bill.BaidType` | varchar(20) `'نقدى'`/`'آجل'` |
| Invoice type (hidden) | `bill.TYPE` | varchar(30) `'فاتوره بيع'` |
| Cash box ticked + amount | `bill.Cash_Chk` bit(1), `bill.Cash_Amount` double |
| Visa ticked + amount | `bill.Visa_Chk` bit(1), `bill.Visa_Amount` double |
| Credit ticked + amount | `bill.Defer_Chk` bit(1), `bill.Defer_Amount` double |
| Invoice value | `bill.AmountValue` decimal(30,3) |
| Discount | `bill.Dis` decimal(30,3) |
| Tax | `bill.Tax` decimal(30,3) |
| Total | `bill.Total` decimal(30,3) |
| Paid | `bill.PaidValue` / `bill.cus_paid` decimal(12,3) |
| Remaining | `bill.RemainValue` / `bill.cus_remain` decimal(12,3) |
| Credit period | `bill.AllowedPeriod` varchar(45) |
| Notes | `bill.Notes` varchar(5000) |
| Cashier | `bill.User_ID` int(11) |
| Till | `bill.POS` int(11) |
| Invoice profit (hidden, computed) | `bill.Invoice_Profit` double |
| **Line grid** | `billmedical` | |
| Drug | `BillMedical_M_ID` int(11) |
| Barcode / search | `medicine.Parcode`, `medicine.Internatinal_Barcode` | varchar(45/40) |
| Quantity | `QTY` int(11) |
| Unit or pack | `medicine_Type` varchar(15) |
| Units per pack | `medicine_Units` int(11) |
| Expiry | `Expiredate` date |
| Store | `S_ID` int(11), plus `S_Place`, `S_Shelf` varchar(45) |
| Purchase price (cost basis) | `PurshasePriceWZDiscount` decimal(30,3), `Average_Pur` double |
| Public price | `PurshasePriceWZOUTDiscount` decimal(30,3) |
| Line discount % / cash | `DisPer` decimal(12,3), `Discount_Cash` decimal(30,3) |
| Line tax % / cash | `TaxPer` decimal(12,3), `Tax_Cash` decimal(30,3) |
| Line total | `Total` decimal(12,3) |
| Already returned | `Returned_B_ID` int(11), `Returned_Count` int(11) |

### 7.2 Sales return — `ReturnedBuy2` / فاتوره مرتجع بيع [I: large window, header + grid]

Header: `returned.Num`, `.Bill_Cust_ID`, `.BuyBillNum` (original invoice number), `.BillfullDateTime`, `.BaidType`, `.TYPE='فاتوره مرتجع بيع'`, `.AmountValue`, `.PaidValue`, `.RemainValue`, `.Return_Cash_Amount` double, `.Return_Visa_Amount` double, `.POS`, `.U_ID`.
Grid: `returned_item.QTY`, `.medicine_Type`, `.medicine_Units` plus the original line it came from (`BM_ID`), which is what lets the screen show what is still returnable (`billmedical.QTY - SUM(returned_item.QTY)`).

### 7.3 Purchase invoice — `PurBill` / فاتوره مشتريات [I: large window]

Header: `bill.Bill_Num`, `.Bill_D_ID` (supplier), `.Bill_Cust_ID` (also used as supplier id), `.Customer_Bill_Number`, `.BillDate` (here the typed date **is** kept), `.BillfullDateTime`, `.BaidType`, `.TYPE='فاتوره شراء'`, `.AmountValue`, `.Dis`, `.Tax`, `.Total`, `.PaidValue`, `.RemainValue`, `.AllowedPeriod`, `.Cash/Visa/Defer` amounts and flags, `.Order_ID`, `.POS`, `.Notes`.
Grid: same as the sales grid plus `PharWithouttax`, `PharmaciestPrice`, `TaxPer`, `DisPer` — the purchase line carries the full tax/discount breakdown.

### 7.4 Purchase return — `Returnedsale` / فاتوره مرتجع شراء [I: large window]

`returned` with `TYPE='فاتوره مرتجع شراء'`, `Bill_D_ID` (supplier), `BuyBillNum`, `AmountValue`, `PaidValue`, `RemainValue`, `Return_Cash_Amount`, `Return_Visa_Amount`, `POS`, `U_ID`; grid `returned_item` (`BM_ID`, `QTY`, `medicine_Type`, `medicine_Units`).

### 7.5 Halek invoice — `ReturnedHalek` / فاتوره هالك [I: popup over the purchase invoice]

Fields come straight from the procedure parameters: `M_ID` (drug), `Expiry_V` (batch), `S_ID` (store), `QTY_V`, `Price_V`, `AmountValue_V`, `BuyBillNum_V` (source purchase invoice), `Bill_D_ID_V` (supplier), `BillDate_V`, `U_ID_V`. Writes `returned` (`TYPE='فاتوره هالك'`, `BaidType='نقدى'`), `returned_item`, and marks the original line `Returned_B_ID` / `AllOrPart='True'`.

### 7.6 Purchase order — `PurInvoiceOrder` / أمر فاتورة شراء, and `PurInvoiceOrderDeliver` [I: large window; deliver = popup]

Order header: `purchase_bill_order.Purchase_Bill_Order_Num`, `.BillDate`, `.Delegate_ID`, `.Customer_Bill_Number`, `.Total`, `.User_ID`.
Order grid: `purchase_bill_order_items.Qty`, `.Drug_ID`, `.S_ID`, `.S_Place`, `.S_Shelf`, `.Expiration_Date`, `.PurshasePriceWZDiscount`, `.PurshasePriceWZOUTDiscount`, `.Discount_Cash`, `.Tax_Cash`, `.TaxPer`, `.DisPer`, `.PharWithouttax`, `.PharmaciestPrice`, `.Total`.
Deliver converts an order into a `bill` (`bill.Order_ID` keeps the link).

### 7.7 Customer account — `FormCustomerAccount` / حساب العملاء [I: large window, statement grid]

Columns: `customeraccounts.Date`, `.Details`, `.Debit`, `.Credit`, `.bill_ID`, `.U_ID`, `.C_Time`; header shows the running balance derived as `SUM(Credit)-SUM(Debit)`. The voucher popup has: customer, amount, in/out (`Details='قبض'` or payment), date, note, till — mapped to `insert_customeraccounts(C_ID, Credit, Date, Debit, U_ID, Details, C_Time, POS)`.

### 7.8 Supplier account — `CusAndDeleAccounts` / حسابات المتعامل معهم [I: same shape as 7.7]

`delegateaccount.D_ID`, `.Date`, `.Details`, `.Debit`, `.Credit`, `.bill_ID`, `.U_ID`; voucher via `insert_delegateaccount(D_ID, Debit, Credit, Date, U_ID, Details, POS)`.

### 7.9 Expenses / revenues — `Export` / الصادرات والواردات [I: grid + entry popup]

`export.Type` (`'وارد'`, `'نثريات'`, `'مصروفات موظف'`), `.Amount` decimal(12,3), `.Date`, `.Description` varchar(100), `.Notes`, `.U_ID`, `.Export_E_ID` (employee, for staff expenses), `.Export_visible`.

### 7.10 Treasury conversion — `TreasuryConversions` / التحويل بين الخزائن [I: popup]

`treasuryconversions.TC_FromTreasury`, `.TC_ToTreasury`, `.TC_Amount`, `.TC_Notes`, `.TC_Date`, `.TC_UID`.

### 7.11 Cheques — `IssuingCheques`, `ChequesLimits`, `ChequesScheduling`, `ChequeConfirmation` [I: grid screens]

`cheques.Ch_Num` varchar(20), `.Ch_Delegate` varchar(200) (payee name typed, not an id), `.Ch_Date`, `.Ch_due_date` date, `.Ch_Amount` double, `.Ch_Visible` bit(1), `.Ch_Confirmed` bit(1), `.Ch_Date_Confirm`, `.Ch_User_Confirm`, `.Ch_AccountValue` double, `.Ch_Recycle`.
Limits screen: `chequelimit.CL_Month` date, `.CL_Amount` double, `.CL_User`.

### 7.12 Store settlement (stock count) — `StoreSettlement` / جرد المخازن [I: large window, grid]

Header: `settlement.Set_Num`, `.Set_SerialNum`, `.Set_Date`, `.Set_Description`, `.Set_UserID`.
Grid per line: drug, store, expiry, **book** package/unit/all-unit quantities (`SetDet_PackageQty`, `SetDet_UnitQty`, `SetDet_AllQty_With_Unit`) and **counted** ones (`SetDet_Settlement_*`).

### 7.13 Opening balances — `BeginingBalances` / الأرصدة الإفتتاحية للأدوية [I: grid]

`beginig_balance.B_B_M_ID`, `.B_B_QtyPackage`, `.B_B_QtyUnit`, `.B_B_Expiration`, `.B_B_StoreID`.

### 7.14 Drug card — `Medicine` / الأدويه [I: large window with tabs]

`medicine` columns as listed in §2.1: name (Arabic + Latin + chemical), parcode, type, department, dosage form, company, active material, indications/side effects/contraindications, photo, pack size, prices (`PriceWZdiscount`, `PriceWZOUTdiscount`), stock (`QTY`, `AllPacketswzQTY`), averages (`AvgDis`, `Avg_Sales_Price`, `Avg_Elmonsrf_Price`, `Sales_QTY`), `LimitDemand`, `LimitInv`, `tax_per`, `qr_code`, `Internatinal_Barcode`, `M_Discount`, `Category`, `Notes`, `medicine_visible`, `M_LastUpdate`.

### 7.15 Master-data screens (grid + popup, one table each) [I]

| Screen (`forms.Form_Name`) | Table | Key fields |
|---|---|---|
| `Departments` | `medicinedepartments` | `DepartmentsName`, `Notes`, `department_visible`, `department_Recycle` |
| `DrugFormula` | `drugformula` | `DrugFormula`, `Notes`, `drugformula_visible`, `drugformula_Recycle` |
| `Dosages` | `dosages` | `DO_DosageName`, `DO_Notes`, `DO_State`, `DO_Recycle` |
| `AddAlternativeDrugsNew` | `alternativemedicine` | `Main_M_ID`, `AlternativeMedicine_M_ID` |
| `AddCompany` / `DistributionCompanies` | `company` | `Name`, `Type`, `Case1`, `Phone`, `Mobile`, `Mobile2`, `Mobile3`, `Address`, `Notes`, `company_visible`, `company_Recycle` |
| `Customers` | `customers` | §2.3 |
| `CustomersGroups` | `customersgroups` | `CG_Name`, `CG_Notes`, `CG_visible`, `CG_Recycle` |
| `Delegates` | `delegate` | §2.3 |
| `Stores` | `store` | §2.2 |
| `Employees` | `employee` | `Name`, `Phone`, `Mobile`, `Email`, `Salary`, `BirthDate`, `Qualification`, `Notes` |
| `Pharmacies` | `pharmacies` | `Pharmacies_Name`, three mobiles, phone, fax, address, notes, status, recycle |
| `AddPharmacyData` | `pharmacy` | own identity + two logos (BLOB) |
| `Users` | `users` | `Name`, `Password`, `UG_ID`, `POS`, `LastLogin`, `users_visible` |
| `UserGroup2` | `usergroup2` + `group_permission` | `Group_Name`, `Notes`, then one checkbox per `formbuttons` row |
| `Currency` | `currency` | `Currency`, `Country_ID`, `selected`, `custom` |
| `PointOfSales` | `pointofsale` | `pointofsale_Name`, `pointofsale_StoreID`, `pointofsale_Account`, `pointofsale_Beginning_Balance`, `pointofsale_Main` |
| `Ash3ar` | `ash3ar` | `Type`, `Price`, `Date`, `Company_ID`, `U_ID` |
| `Notebookshortcomings` | `notebookshortcomings` | `Drug_ID`, `Notebookshortcomings_Date`, `Quantity` |
| `MinimumPrice` (print barcode) | `newbarcode` + `expiration_date` | `New_Barcode`, `E_Date`, `M_ID` |
| `GeneralSettings` | `general_setting` | §2.6 |
| `Settings` (devices) | `generalsettings`, `printersetting`, `printersettings`, `customer_display` | printers, invoice size, pole display port |
| `SendingReports` | `sending_reports_master` / `_details` / `_schedule` | SMTP host/credentials, report, period, schedule |
| `RecycleBin` | `*_Recycle` flags | restore/purge master data |
| `MergeStores`, `ConvertToStore`, `ConvertExpiredToStore` | `medicinstoreqtyprice`, `convert_between_store`, `convert_store_expired` | from-store, to-store, drug, expiry, quantity, prices |

### 7.16 Dashboard screens (read-only aggregations) [V]

| Screen | Procedure | Returns |
|---|---|---|
| `ScreenTotals` / شاشة الإجماليات | `TotalScreen(from, to)` | sales cash/defer/visa, purchase cash/defer/visa, sales-return cash/defer/visa, purchase-return cash/defer/visa, profit |
| `ScreenValues` / شاشة إجمالى النقدية | `ScreenValues(user)` | total treasury, exports, revenues, customer+supplier receipts, customer+supplier payments, sales invoices, purchase invoices, return sales, return purchases |
| `Screen_statistics_customer_delegate` | `statistics_customer_delegate` | active customers, total customers, customer credit, customer debit, active delegates, delegate credit, delegate debit, total delegates |

---

## 8. Report registry

### 8.1 Reports declared in `forms` (FormType = `'Report'`) with their Crystal report names [V]

| # | Arabic name | English name | Tab | Crystal (AR) | Crystal (EN) |
|---|---|---|---|---|---|
| 11 | رصيد الصيدلية فى المخازن | The balance of the pharmacy in Stores | Pharmacy | `CrystalReportAllCostInStores_New_Ar` | `CrystalReportAllCostInStores_New` |
| 22 | مخزون الأدويه الحاليه | Current Drugs in stores | Drugs | `CrystalReportStoreMedicineForeAll_Ar` | `CrystalReportStoreMedicineForeAll` |
| 23 | كميات الأدويه المنتهيه | Finished Drugs | Drugs | `MinimumNeedReport_Ar` | `MinimumNeedReport` |
| 25 | الأدويه منتهية الصلاحية خلال فتره | Expired Drugs in Period | Drugs | `CrystalReportExpiredInPeriod_Ar` | `CrystalReportExpiredInPeriod` |
| 26 | الأصناف الراكدة والمتحركة | Items Movement | Drugs | `CrystalReportStagnant_Ar` | `CrystalReportStagnant` |
| 41 | أسعار مورد خلال فتره | Delegate Prices within period | Invoices | `CrystalReportDelegatePrices_Ar` | `CrystalReportDelegatePrices` |
| 50 | تقرير المبيعات اليومية | Daily sales report | Invoices | `CrystalReportDailySales_Ar` | `CrystalReportDailySales` |
| 52 | تقرير إجمالى المشتريات | Total Purchases Report | Invoices | `CrystalReportTotal_Daily_Sales_Companys_Ar` | `CrystalReportTotal_Daily_Sales_Companys` |
| 53 | كل المبيعات خلال فترة | All Sales in period | Invoices | `CrystalReportProfitSale_Ar` | `CrystalReportProfitSale` |
| 54 | كل المشتريات خلال فترة | All Purchases in period | Invoices | `CrystalReportProfitBuy_Ar` | `CrystalReportProfitBuy` |
| 55 | حساب الخزينة | Treasury Account | Invoices | `CrystalReportTreasury_Account_Ar` | `CrystalReportTreasury_Account` |
| 57 | تقرير الأرباح خلال فتره | Profits within period report | Invoices | `CrystalReportProfit_Ar` | `CrystalReportProfit` |
| 73 | تقرير التحويل بين المخازن | Convert between Stores Report | Pharmacy | `CrystalConvertBetweenReport_Ar` | `CrystalConvertBetweenReport` |
| 74 | تقرير التحويل إلى مخزن منتهى الصلاحية | Convert to Expired Store Report | Pharmacy | `CrystalConvertStoreExpiredReport_Ar` | `CrystalConvertStoreExpiredReport` |
| 76 | تقرير كشكول النواقص | Notebook Shortcomings Report | Drugs | `CrystalReportNoteBook_Ar` | (none) |
| 79 | إجمالى المبيعات خلال فترة | Total Sales in Period | Invoices | `CrystalSellReport_Ar` | `CrystalSellReport` |
| 80 | إجمالى المشتريات خلال فترة | Total Purchases in Period | Invoices | `CrystalPurchaseReport_Ar` | `CrystalPurchaseReport` |
| 82 | تقرير مرتجعات البيع | Returned Sales Invoices Report | Invoices | `CrystalReturnedReport_Ar` | `CrystalReturnedReport` |
| 89 | تقرير المعاملات | Transactions Report | Invoices | `TransactionsCrystalReport_Ar` | `TransactionsCrystalReport` |
| 92 | تقرير إجمالى المبيعات باليوم | Daily Sales Report | Invoices | `CrystalSellDetailsReport_Ar` | `CrystalSellDetailsReport` |
| 94 | تقرير الأدوية الأكثر ربيحة خلال فتره | Most Profit Drugs Report Within Period | Drugs | `CR_drugs_statistics_Ar` | `CR_drugs_statistics_En` |
| 98 | تقرير ربحية الفواتير خلال فترة | Invoices Profits Report Within Period | Invoices | `CR_InvoiceProfit_Ar` | `CR_InvoiceProfit` |
| 107 | تقرير التحويل بين الخزائن خلال فتره | Treasury Conversion Report Within Period | Exports and Revenues | `CR_ConvertTransition_Ar` | `CR_ConvertTransition_En` |
| 111 | تقرير مبيعات إجمالى فى الساعة | Total Sales in hour report | Invoices | `CrystalReportTotal_Daily_Sales_Ar2` | `CrystalReportTotal_Daily_Sales2` |

`PharmaCare Trial/PharmaCare/LogFile.txt` (11 lines, dated 11 May 2017) records this same set of reports being e-mailed — `كل المبيعات خلال فترة`, `كل المشتريات خلال فترة`, `حساب الخزينة`, `تقرير الأرباح خلال فتره`, `إجمالى المبيعات خلال فترة`, `إجمالى المشتريات خلال فترة`, `تقرير مرتجعات البيع`, `تقرير المعاملات`, `إجمالى المبيعات باليوم`, `تقرير ربحية الفواتير خلال فترة`, `تقرير مبيعات إجمالى فى الساعة` — so the registry is the live report list **[V]**.

### 8.2 Reports that are procedures, not Crystal files [V]

These return a result set to a grid (and print through the same grid or a second Crystal layout):

| Procedure | What it produces | Filter |
|---|---|---|
| `TotalScreen` | 15 aggregate columns (see §7.16) | date range |
| `ScreenValues` | 9 cash-box figures per user | user |
| `statistics_customer_delegate` | 8 counts/balances | none |
| `get_InvoicesProfit` | invoice number, date, payment type, stored profit, value, total returns, net profit, cashier | date range + optional user |
| `drugs_profits` | per drug: name, type, pack size, avg purchase, public price, sold qty, profit, avg sale price, avg cost | date range |
| `drugs_profits_old` | older version of the same | date range |
| `usersales_30days`, `SalesIn10Days`, `Sales_returns_30days`, `delegatepurchases_30days` | rolling sales/purchase summaries | fixed windows |
| `ReportSettlementDetails` | stock-count report: set number, date, description, store, department, drug, expiry, counted difference, current qty, type, user | date range |
| `get_treasury_transaction` | cash-box log with resolved operation text | date range + cash box |
| `Month_Cheques`, `Month_Cheques_AccountValue` | monthly cheque limit vs monthly cheque total | month |
| `ChequeSchedule` | unconfirmed cheques with an account value in a month | month |
| `Cheques_Rpt` | cheque list | month |
| `report_visatransactions`, `report_visatransactions_purchase` | visa invoice lists | date range |
| `Get_userLogs` | user activity log | date range |
| `GetCashSum` | three outputs: total, discount, amount value of cash sales | date range |
| `select_*` views | grid data for search screens (drugs, customers, suppliers, alternatives, shortages, barcodes, expired stock) | — |

### 8.3 Views — all 46 are **column-shape stubs** [V]

Every view in the dump is of the form `CREATE VIEW x AS SELECT 1 AS col1, 1 AS col2, …`. The dump carries **no view logic**, only the column list. Those lists are still the authoritative statement of what each report returns:

| View | Columns |
|---|---|
| `cashsum` | Total, Dis, AmountValue, BillDate, User_ID, POS, Cash_Chk, Defer_Chk, Visa_Chk, Cash_Amount, Visa_Amount, Defer_Amount |
| `cashsumpurchase` | same shape |
| `cashsum_returns` | Total, Dis, AmountValue, BillDate, User_ID, Return_Cash_Amount, Return_Visa_Amount |
| `debitsum`, `debitsumpurchase` | Total, Dis, PaidValue, RemainValue, BillDate, User_ID, POS, Cash/Defer/Visa_Chk, Cash/Visa/Defer_Amount |
| `debitsum_returns` | Total, Dis, PaidValue, RemainValue, BillDate, User_ID |
| `getbuyinvoices`, `getpurchaseinvoice` | TYPE, BillNum, BaidType, AmountValue, BillDate, Dis, Total, User_ID, CName, Tax, Cash/Visa/Defer amounts and flags |
| `get_allbuttons` | Forms_ID, FormArabicName, FormEnglishName, Open, Save, Update, Delete, Barcode, Deliver, ExportExcel, Print, Show, Transfer |
| `get_buttons_permissions` | Check, Button_Name, Form_Name, U_ID |
| `itemmovement`, `itemmovement_excel` | M_ID, MedicineName, StoreName/DelCus, Expiredate, D_DName, Inv_Type, Qty, Unit, price, Date, BillDate, NUM, Name, mQty, mUnit |
| `profit_returnedprofit_frombills` | Profit, InvoiceDate |
| `returnedsales_report` | BillDate, PackageQty, UnitQty, medicine_Units, PurshasePriceWZOUTDiscount, Name, Expiredate, MedicineName, Parcode, U_ID |
| `select_customer`, `select_customer_noreturn`, `select_customer_return` | customer + invoice + line columns incl. Returned, Dis, Total |
| `select_withcustomer`, `select_withoutcustomer` | BillDate, Bill_Num, CustomerName, BaidType, AmountValue, PaidValue, RemainValue, Dis, Total, Name, StoreName, MedicineName, Parcode |
| `select_nocustomer_noreturn`, `select_nocustomer_return` | as above + AllowedPeriod, PType, Returned |
| `select_purbill` | BillDate, bBillDate, Bill_Num, Customer_Bill_Number, dName, BaidType, AmountValue, PaidValue, RemainValue, Dis, Tax, uName, MedicineName, StoreName, Internatinal_Barcode |
| `select_purdetails` | Bill_Num + Arabic column names (drug, expiry, pharmacist price with/without tax, public price, discount value, sales-tax value and %, discount %) |
| `select_drug`, `search_drug_part1/2`, `medicine_dep` | drug card columns for the search grid |
| `select_allexpired`, `select_expirationdrug`, `select_expiredate` | store, drug, expiry, qty, unit, unit price, barcode, total |
| `select_allcostsinstores` | StoreName, sum, S_ID |
| `select_altermedicine`, `select_ashar`, `select_company`, `select_delegate_company`, `select_dept`, `select_drugformula`, `select_employee_en`, `select_export_employee` | master-data grids |
| `select_current_medicine` | New_Barcode, MedicineName, StoreName, Expirydate, Quantity, Unit, S_ID, msS_ID |
| `select_m_id`, `select_missing`, `select_newbarcode*`, `select_q1count`, `selectq2month`, `select_notebookshortcomings`, `select_purreturn_internalquery` | helper sets (ids, missing sequence numbers, per-drug sold counts) |
| `sum_customeraccounts`, `sum_delegateaccount` | sum, id — the **balance** views |
| `totalsales_customer`, `totalsales_nocustomer` | Bill_Num, BillDate, AmountValue, Dis, Tax, BaidType, CustomerName, Name, Total, User_ID |
| `transaction` | POS, pointofsale_Name, U_ID, Name, BillDate, Type, AmountValue, Debit, Credit, B_ID |
| `view_allinvoiceswithvisa`, `view_allinvoiceswithvisa_purchase` | InvNum, InvType, CustomerName, InvDate, TransactionValue |
| `view_customerinvoices`, `view_delegateinvoices` | CustomerID/DelegateID, Name, State, Recycle, Bill_Num, BaidType, BillType, BillFullDate, InvoicesCount, ReturnInvoiceCount, TotalBill |
| `view_returnedbillsprofits`, `view_returnedbillsprofits_old` | InvID, BuyBillNum, BillfullDateTime, TotalReturn_B_Dis, TotalReturn, Profit |

Because the view bodies are stubs, **the real SQL for every view-backed report lives in the app or in the Crystal `.rpt` files, which do not ship in this folder** [V]. Any statement about those reports' internal joins is therefore inference, not observation. The procedures in §8.2 are the only report logic that can be read end to end.

---

## 9. Seed data shipped in the dump [V]

| Table | Rows | Notes |
|---|---|---|
| `country` | 7 | |
| `currency` | 28 | One per country; `selected` flag |
| `drugformula` | 114 | Dosage forms |
| `medicinedepartments` | 10 | Departments |
| `medicine` | 4 | Sample drugs only |
| `forms` | 117 | The screen/report registry |
| `formbuttons` | 216 | Buttons per form (`default_data` re-seeds a different set of 203) |
| `group_permission` | 299 | Grants for the one seeded group |
| `user_group` (legacy) | 1 | 107 checkbox columns |
| `usergroup2` | 1 | Current group |
| `users` | 1 | One login |
| `store` | 1 | Default store |
| `pointofsale` | 1 | Default till |
| `treasury` | 2 | Two cash boxes |
| `treasury_transaction` | 2 | |
| `treasuryconversions` | 1 | |
| `cheques` / `chequelimit` | 1 / 1 | |
| `employee` | 1 | |
| `sessions*`, `sessions_bill*` | a handful | POS staging examples |

All other tables are empty in both the dump and the shipped `.ibd` files. `reset_database` truncates everything except `medicine`, `medicinedepartments`, `drugformula` and then calls `default_data`, which re-inserts a seed set (the second copy of these INSERTs inside the dump is the body of `default_data`) [V].

**The two seed sets are not the same.** `default_data` seeds 109 `forms` rows and 203 `formbuttons` rows, against 117 and 216 in the shipped dump. Eight screens exist in the shipped database and are **missing after a database reset** [V]:

| Forms_ID | Form_Name | Screen |
|---|---|---|
| 111 | `FormReportTotalSalesTime` | تقرير مبيعات إجمالى فى الساعة (Total Sales in hour report) |
| 114 | `SendingReports` | إرسال التقارير (Sending Reports — the report e-mailing module) |
| 115 | `StoreSettlement` | جرد المخازن (Store Settlement — stock count) |
| 116 | `Dosages` | الجرعات (Dosages) |
| 117 | `FormReportdrugs_statistics` | تقرير الأدوية الأكثر ربحية (Most Profit Drugs Report) |
| 118 | `MinistryOfHealthCard` | كارت وزارة الصحة (Ministry of Health Card) |
| 119 | `ReportFormSettlement` | تقرير جرد المخازن (Report Store Settlement) |
| 120 | `VisaTransactionsReport` | تقرير معاملات الفيزا (Visa Transactions Report) |

So a reset silently removes the stock-count module, the report-mailing module, the dosages library, the MOH card and two reports from the menu — while their tables and procedures stay behind.

---

## 10. What this schema means for the new program

Short list; the cross-program blueprint is a separate chunk.

**Keep the ideas that work**

1. **Party ledgers instead of a balance column.** `customeraccounts` / `delegateaccount` with debit/credit lines and a derived balance is the right shape, and it is the one thing here that survives deletions. Carry it over, with a real transaction type (foreign key to a type table, not Arabic text) and a typed pointer to the document.
2. **Return lines point at the original invoice line** (`returned_item.BM_ID`). That is what makes partial returns and per-line return tracking possible. Keep it, and add the constraint the original lacks.
3. **Data-driven menu and permissions** (`forms` → `formbuttons` → `group_permission`). A new program can keep the model and drop the 107-column legacy table.
4. **Per-batch stock** (`drug`, `store`, `expiry` → qty) is the correct grain for a pharmacy. Keep the grain, fix the key.

**Replace, do not port**

1. **One invoice table for both directions, discriminated by an Arabic string.** Split sales and purchase documents (or at least use a tinyint type column with a lookup table and a proper `party_type` + `party_id`).
2. **Stored running balances** (`treasury.Tr_Amount`, `pointofsale.pointofsale_Account`, `medicine.QTY`, the five moving averages, `bill.Invoice_Profit`). Make the balance a view over the ledger, and make stock a view over movements, so a delete or a backdate cannot leave a wrong total. If a cached balance is needed for speed, keep it as a materialised, rebuildable figure with a reconciliation routine.
3. **`double` money.** `decimal(15,3)` everywhere, one currency per document, and a currency column if multi-currency is ever needed (the `currency` table exists today but no document references it).
4. **Business logic keyed to Arabic UI strings.** Enum columns + lookup tables, so the language can change without changing the accounting.
5. **No-FK, no-unique, no-index design.** Real foreign keys, unique keys on invoice numbers and on (drug, store, expiry), and indexes on the reporting dates.
6. **46 `tinyint` placeholder tables.** Report result shapes belong in views, not in the data dictionary.
7. **`SELECT MAX(id)` after insert.** Use `LAST_INSERT_ID()`; wrap every multi-table posting in one transaction.
8. **Halek and stock-count differences with no accounting entry.** A write-off and a count shortage must produce an expense/stock-adjustment document so the value leaves the books somewhere.
9. **Cheques outside the cash box.** Either a cheque is a payment instrument (posts to the ledger when due) or it is a note; today it is neither.
10. **Plaintext passwords.** `users.Password` and the SMTP password in `sending_reports_master` both need hashing/encryption and a key outside the database.

---

## 11. Coverage and gaps

**Covered (verified by reading the files)**

- Every table, column, type, default, index and constraint (117 tables, full DDL).
- All 4 foreign keys and the full set of logical relations used by the procedures.
- All 140 stored procedures, including the complete write path for sales, purchases, both returns, halek, receipts/payments, expenses, cash transfers, stock counts, opening stock, cheques and POS staging.
- Every balance and total: which are stored, which are derived, and the exact formula for the derived ones.
- The screen/report registry, menu tabs, button set and permission model as data.
- The 46 view column shapes.
- Seed data volume, and the fact that the shipped database holds no real patient data.
- File-level confirmation that the dump matches the shipped data directory (163 `.frm` = 117 tables + 46 views).

**Not covered / open**

1. **UI captions and per-field labels.** The three `.lang` files are encrypted binary; the `.pdb` and the `.exe` are the only other sources and would need a decompiler. Field names in §7 come from column names and procedure parameters, not from the on-screen captions. **[?]**
2. **Window type and layout per screen.** No `.rpt` files and no readable form resources ship in the folder, so "popup / large window / grid" in §7 is inferred from the form names, the `FormType` column and the shape of the data. The `forms.FormType` column is only populated for reports; every input screen has `NULL` there, so the program does not record its own screen types. **[I]**
3. **Report internals for view-backed reports.** The view bodies are stubs, and the Crystal `.rpt` files are not in the folder, so column lists and totals-row positions for those 25 reports cannot be verified here. The procedures in §8.2 are fully readable. **[V for the gap]**
4. **Runtime behaviour of the broken/looping code paths** (`get_treasury_transaction`'s missing column, the language-dependent branches, the `MAX(id)` race). Verified as code; the failure mode is inference until the app is run against a scratch database. **[I]**
5. **Whether the .NET layer passes Arabic or translated values** into `BaidType`, `TYPE` and `Details`. The procedures only accept Arabic, so if the app is used in English or French the accounting branch may silently skip. Needs one test on the running program. **[I]**
6. **Row counts for live data** — the shipped tables are empty, so no volume or performance measurement is possible from this folder.
7. **The `Patient_Name` column** referenced by `add_sales_bill_Cure` (a variant procedure with `DEFINER root@%`) does not exist in the dumped `bill` table. Either the dump predates that variant or the procedure is dead. Flagged as schema drift; not resolvable from these files. **[V for the mismatch]**
