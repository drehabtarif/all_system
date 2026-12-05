# PharmaCare Trial, chunk rep2: accounts, cash, balances, profit, and the rest

Program folder: `PharmaCare Trial/` in `drehabtarif/all_system`.
This file covers the money side of PharmaCare: customer and supplier (delegate) accounts, the treasury (cash drawers), cheques, store settlement (stock count), the two summary dashboards, profit reports, and the remaining reports that do not belong to sales, purchasing or stock.

Sibling files in this folder: `schema.md` (database), `main.md` (sales, purchase, stock screens), `master.md` (master data, admin, settings), `rep1.md` (transaction reports).

## How this was verified

| Tag | Meaning |
|---|---|
| **[V]** | Read straight from the shipped files. |
| **[I]** | Inferred from those files. Layout, control type, what a Crystal footer holds. |

Files used (all read from a scratch clone, nothing in the repo was executed or changed):

- `PharmaCareDB/DB/PharmaCareDB.sql` (620,748 bytes). 117 tables, 46 views, 140 stored procedures, demo rows. **The procedure bodies are complete**, so the SQL behind every report in this chunk is quoted verbatim below.
- `Pharmacare.exe` (77,511,824 bytes). 144 embedded Crystal Reports files under the resource name `Pharmacy.Reports.<name>.rpt`, plus the UI string table.
- `En/Pharmacare.resources.dll` and `Ar/Pharmacare.resources.dll`. These are plain .NET resource sets. I parsed the `.resources` streams directly (2,376 keys in English, 2,350 in Arabic) and recovered every control caption as `Form_Control_Property = English text | Arabic text`. So, unlike `master.md`, the field captions in this file are **read, not guessed**.
- `Pharmacare.pdb`, `Pharmacare.exe.config`, `LogFile.txt`, `SendingReports_LogFile.txt`, `err.log`.

Two limits worth stating up front:

1. **The report layouts themselves cannot be read.** The 144 `.rpt` files are embedded as OLE compound documents, but their `Contents` stream is compressed (entropy 7.9 bits/byte) and the `QESession` stream is compressed too. Column captions printed *inside* a Crystal report, and the exact position of a printed total, therefore cannot be extracted. What is verified below is the **data each report is fed** (from the stored procedure or view), the **parameter screen** in front of it, and the labels the app shows for that data on screen. Printed-footer totals are marked [I].
2. **`Languages/*.lang` are encrypted** (no readable Arabic or English inside), which is why the Arabic captions here come from the `Ar` satellite resource set, not from the `.lang` files.

## 1. The money tables

Everything in this chunk hangs off these tables. Column types are copied from the DDL [V].

### 1.1 Parties

| Table | Key columns (type) |
|---|---|
| `customers` | `Cust_ID` int(11), `CustomerName` varchar(45), `Parcode` varchar(45), `Phone`/`Mobile`/`Mobile2`/`Mobile3` varchar(20), `Email` varchar(45), `Address` varchar(500), `Notes` varchar(5000), `Fax` varchar(45), `Home` bit(1), `customers_visible` bit(1), `Stopdefer` bit(1), `customers_Recycle` int(11), `C_Discount` double, `CustomerGroup_ID` int(11), `LimitedCredit` double |
| `delegate` | `D_ID` int(11), `Name` varchar(45), `CID` int(11), `Address` varchar(500), `CompanyPhone`/`DelegatePhone`/`DelegateMobile`/`Mobile2`/`Mobile3` varchar(20), `Fax` varchar(45), `Notes` varchar(5000), `delegate_visible` bit(1), `delegate_Recycle` int(11), `D_Discount` double |
| `company` | `C_ID` int(11), `Name` varchar(50), `Type` varchar(20), `Case1` varchar(20), `Notes` varchar(5000), `Phone`, `Mobile`, `Mobile2`, `Mobile3` varchar(45), `Address` varchar(100), `company_visible` bit(1), `company_Recycle` varchar(45) |

Note the naming collision that bites every join in this program: `customers.Cust_ID` vs `company.C_ID` vs `customeraccounts.C_ID`. In `customeraccounts`, `C_ID` means the **customer** id, not the company id [V].

### 1.2 Customer and supplier ledgers

| Table | Columns (type) |
|---|---|
| `customeraccounts` | `Customer_Accounts_ID` int(11) PK, `C_ID` int(11), `Debit` decimal(30,3) default 0.000, `Credit` decimal(30,3) default 0.000, `Date` datetime, `U_ID` int(11), `Details` varchar(100), `C_Time` datetime, `bill_ID` int(11) |
| `delegateaccount` | `Delegate_Account_ID` int(11) PK, `D_ID` int(11), `Debit` decimal(30,3), `Credit` decimal(30,3), `Date` datetime, `Details` varchar(100), `U_ID` int(11), `bill_ID` int(11) |

Both are single-entry style: one row per movement, `Debit` and `Credit` are independent columns, and the balance is never stored. `Details` carries the Arabic word of the movement (`قبض` = receipt, otherwise payment) and it is also the switch the save procedure uses [V].

### 1.3 Treasury (cash)

| Table | Columns (type) |
|---|---|
| `treasury` | `Tr_ID` int(11) PK, `Tr_Name` varchar(200), `Tr_U_ID` int(11), `Tr_Amount` double default 0, `Tr_BeginningBalance` double default 0 |
| `treasury_transaction` | `tr_ID` int(11) PK, `tr_treasury` int(11), `tr_userID` int(11), `tr_Operation` varchar(200), `tr_Operation_ID` int(11), `tr_Amount` double, `tr_Amount_before` double, `tr_Amount_After` double, `tr_Date` datetime |
| `treasuryconversions` | `TC_ID` int(11) PK, `TC_FromTreasury` int(11), `TC_ToTreasury` int(11), `TC_Amount` double, `TC_Notes` varchar(500), `TC_Date` datetime, `TC_UID` int(11) |

This is the single most important design fact in the program for the user's stated goal (no stored totals that break): `treasury.Tr_Amount` **is** a stored running balance, and every movement also writes a snapshot row into `treasury_transaction` with `tr_Amount_before` and `tr_Amount_After`. Two sources of truth for the same number [V].

### 1.4 Cheques

| Table | Columns (type) |
|---|---|
| `cheques` | `Ch_ID` int(11) PK, `Ch_Num` varchar(20), `Ch_Delegate` varchar(200), `Ch_Date` datetime, `Ch_due_date` date, `Ch_Amount` double, `Ch_User` int(11), `Ch_Confirmed` bit(1), `Ch_Visible` bit(1), `Ch_Recycle` int(11), `Ch_AccountValue` double, `Ch_Date_Confirm` datetime, `Ch_User_Confirm` int(11) |
| `chequelimit` | `CL_ID` int(11) PK, `CL_Month` date, `CL_Amount` double, `CL_User` int(11) |

`Ch_Delegate` is free text, not a foreign key to `delegate`. The cheque month limit is a separate table keyed by month, so a month can hold one limit row only [V].

### 1.5 Invoices and returns (the money columns only)

| Table | Money columns (type) |
|---|---|
| `bill` | `B_ID` int(11), `Bill_Cust_ID` int(11), `BaidType` varchar(20), `TYPE` varchar(30), `Cash_Chk`/`Defer_Chk`/`Visa_Chk` bit(1), `Cash_Amount`/`Visa_Amount`/`Defer_Amount` double, `AmountValue` decimal(30,3), `PaidValue`/`RemainValue` decimal(12,3), `BillDate`/`BillfullDateTime` datetime, `AllowedPeriod` varchar(45), `Bill_D_ID` int(11), `Bill_Num` int(11), `Dis`/`Tax`/`Total` decimal(30,3), `User_ID` int(11), `cus_paid`/`cus_remain` decimal(12,3), `POS` int(11), **`Invoice_Profit` double** |
| `returned` | `ID` int(11), `Bill_Cust_ID` int(11), `BaidType` varchar(20), `TYPE` varchar(30), `Return_Cash_Amount`/`Return_Visa_Amount` double, `AmountValue` decimal(30,3), `PaidValue`/`RemainValue` decimal(12,3), `BillDate` date, `Bill_D_ID` int(11), `Num` int(11), `BuyBillNum` int(11), `Main_Bill` int(11), `cus_paid`/`cus_remain` decimal(12,3), `POS` int(11), `BillfullDateTime` datetime |
| `billmedical` | `PurshasePriceWZDiscount`/`PurshasePriceWZOUTDiscount` decimal(30,3), `Discount_Cash`/`Tax_Cash` decimal(30,3), `TaxPer`/`DisPer` decimal(12,3), `PharWithouttax`/`PharmaciestPrice`/`Total` decimal(12,3), `Average_Pur` double |

`bill.Invoice_Profit` is a stored profit per invoice, and the profit report subtracts return profits from it at query time [V, see 4.3].

### 1.6 Store settlement (stock count)

| Table | Columns (type) |
|---|---|
| `settlement` | `Set_ID` int(11), `Set_Num` int(11), `Set_SerialNum` int(11), `Set_Date` datetime, `Set_Description` varchar(500), `Set_UserID` int(11) |
| `settlement_details` | `SetDet_ID` int(11), `SetDet_Set_ID`, `SetDet_MSE_ID`, `SetDet_Store_ID`, `SetDet_M_ID` int(11), `SetDet_Expirydate` date, `SetDet_PackageQty`/`SetDet_UnitQty`/`SetDet_AllQty_With_Unit` double, `SetDet_Settlement_PackageQty`/`SetDet_Settlement_UnitQty`/`SetDet_Settlement_AllQty_With_Unit` double |

Only three foreign keys in the whole dump are declared, and two of them are here (`SetDet_MSE_ID_FK`, `SetDet_M_ID_FK`, `SetDet_Set_ID_FK`, `SetDet_Store_ID_FK`, all `ON DELETE CASCADE`) [V].

### 1.7 Points of sale, sessions, exports, notices, logs

| Table | Columns (type) |
|---|---|
| `pointofsale` | `pointofsale_id` int(11), `pointofsale_Name` varchar(100), `pointofsale_Status` bit(1), `pointofsale_Main` bit(1), **`pointofsale_Account` double**, `pointofsale_Beginning_Balance` double, `pointofsale_StoreID` int(11) |
| `sessions` | `session_id` int(11), `session_user_id` int(11), `session_open` bit(1), `session_close` bit(1), `session_date` datetime |
| `sessions_bill` | a full copy of the `bill` money columns with an `sb_` prefix, plus `sb_sessiontab_id` int(11) |
| `export` | `Ex_ID` int(11), `Export_E_ID` int(11), `Type` varchar(45), `Amount` decimal(12,3), `Date` datetime, `Description` varchar(100), `Notes` varchar(5000), `U_ID` int(11), `Export_visible` int(11) |
| `ash3ar` | `Ash3ar_ID` int(11), `Type` varchar(45), `Price` decimal(15,3), `Date` datetime, `Company_ID` int(11), `U_ID` int(11) |
| `user_logs` | `UL_ID` int(11), `UL_U_ID` int(11), `UL_Activity` varchar(45), `UL_Date` datetime |

`pointofsale_Account` is a third stored running balance, updated by the same procedures that move the treasury [V].

### 1.8 Report mailing

| Table | Columns (type) |
|---|---|
| `sending_reports_master` | `SRM_ID`, `SRM_FromEmail`, `SRM_ToEmail`, `SRM_Password`, `SRM_Subject`, `SRM_Body`, `SRM_UserName`, `SRM_ReportLanguage` (all varchar) |
| `sending_reports_details` | `SRD_ID`, `SRD_FormID` int(11), `SRD_ReportName` varchar(300), `SRD_SendCheck` bit(1), `SRD_DateToSend` datetime, `SRD_Period` varchar(150), `SRD_FirstDateTimeSend` datetime |
| `sending_reports_schedule` | `SRS_ID`, `SRS_SRDetails` int(11) FK, `SRS_LastSendingDate`, `SRS_SendingDate` datetime, `SRS_IS_Sent` bit(1) |

The SMTP password is stored in clear text in `SRM_Password` [V]. `SRD_FormID` points back at `forms.Forms_ID`, so a mailed report is identified by screen id plus a free-text report name.

## 2. How money actually moves (verified procedure logic)

These four procedures are the whole cash engine. They are worth reading as the specification of what the new program has to replace.

**Customer receipt or payment, `insert_customeraccounts`** [V]:

1. Insert the row into `customeraccounts (C_ID, Credit, Date, Debit, U_ID, Details, C_Time)`. `Date` is always `NOW()`; the user's chosen `C_Time` is kept in a second column.
2. If `Details = 'قبض'` (receipt): `pointofsale.pointofsale_Account += Credit`, then a `treasury_transaction` row with `tr_Operation='Customer_Account'`, `tr_Operation_ID = MAX(Customer_Accounts_ID)`, `tr_Amount = Credit`, `tr_Amount_before` = current `treasury.Tr_Amount`, `tr_Amount_After` = current + Credit, then `treasury.Tr_Amount += Credit`.
3. Otherwise (payment): the same with `Debit` subtracted from both balances.
4. Treasury row is found by `treasury.Tr_U_ID = U_ID`, that is **one treasury per user**, not per cash drawer.
5. `bill_ID` on `customeraccounts` is never filled by this procedure.

**Supplier (delegate) receipt or payment, `insert_delegateaccount`** [V]: identical shape, `tr_Operation='Delegate_Account'`, `tr_Operation_ID = MAX(Delegate_Account_ID)`, and the same treasury-by-user lookup.

**Treasury to treasury, `insert_treasuryconversions`** [V]: reads the source `Tr_Amount`, and if `Tr_Amount - TC_Amount <= 0` it silently sets `TC_Amount = Tr_Amount` (moves everything). Then writes `treasuryconversions` plus two `treasury_transaction` rows (`tr_Operation='treasuryconversions'`).

**Cash sales total, `GetCashSum(fromDate, ToDate, OUT SumTotal, SumDis, AmountValue)`** [V]:

```sql
select ifnull(sum(Total),0), ifnull(sum(Total*Dis/100),0), ifnull(sum(AmountValue),0)
INTO SumTotal, SumDis, AmountValue
from bill where BaidType='نقدى' and TYPE='فاتوره بيع' and BillDate between fromDate and ToDate;
```

Two things to flag for the redesign: the discount is recomputed as `Total*Dis/100` rather than summed from a stored discount, and the filter uses `BillDate` (date) while the dashboards use `BillfullDateTime` (timestamp), so a cash figure and a dashboard figure for the same day can disagree.

**Settlement save, `settlement_insert` / `settlement_details_insert`** [V]: header (`Set_Num`, `Set_SerialNum`, `Set_Description`, `Set_UserID`, returns the new `Set_ID`) then one row per counted item holding both the system quantity (`SetDet_PackageQty`, `SetDet_UnitQty`, `SetDet_AllQty_With_Unit`) and the counted quantity (`SetDet_Settlement_*`). The difference is computed at report time, never stored.

## 3. Screens in this chunk

Menu names are the Arabic and English titles registered in the `forms` table [V]. Field captions are the actual resource strings, shown as English | Arabic [V]. "Type" is [I] from the control inventory: a screen with a `GroupPanel`, labelled combos and Save/Update/Delete is a data-entry window, one with From/To plus Show is a report launcher, one with only labels is a dashboard, `MsgV_*` keys are message boxes.

### 3.1 حساب العملاء / Customer Accounts, `FormCustomerAccount` (forms id 31)

- **Type**: data-entry window, small. Buttons from `formbuttons`: `CustomersAccounts` (Open), `btnShow` (Save). Toolbar: `ItmSave` = حفظ | Save, `ItmSearch` = البحث باسم العميل | Searching by customer name, `ItmExit` = خروج | Exit.
- **Fields**:

| Caption (EN \| AR) | Control | Writes to (type) |
|---|---|---|
| اسم العميل \| Customer (`lblCustomer`) | `cmbCustomer`, searchable by name | `customeraccounts.C_ID` int(11) |
| المبلغ \| Amount (`lblAmount`) | `txtAmount` | `customeraccounts.Debit` or `.Credit` decimal(30,3), chosen by the type combo |
| النوع \| Type (`lblType`) | `cmbDaf3` = دفع \| Pay, `cmbKabd` = قبض \| Catch (receipt) | decides `Debit` vs `Credit`, and drives the `Details` value `'قبض'` that the save procedure tests |
| (date) | the second date column `C_Time` datetime | `customeraccounts.C_Time`; `Date` is forced to `NOW()` by the procedure |

- **Hidden fields**: `U_ID` (session user, from `users.U_ID`), `POS` (`pointofsale.pointofsale_id`), both passed to `insert_customeraccounts` [V].
- **Messages** [V]: "من فضلك أختار العميل \| Please select Customer", "من فضلك أدخل المبلغ بطريقة صحيحة \| Please insert amount correctly", "من فضلك أختار النوع \| Please Select Type", "تم الحفظ بنجاح \| Saved Successfully".
- **Side effects** [V]: a saved row also moves `treasury.Tr_Amount` and `pointofsale.pointofsale_Account` and writes a `treasury_transaction` row. The screen itself shows nothing of that.

### 3.2 حسابات المتعامل معهم / Delegates Account, `CusAndDeleAccounts` (forms id 37)

Same shape as 3.1 against the supplier ledger. Buttons: `DelegatesAccounts` (Open), `BtnOK` (Save), toolbar `labelItemSave`, `labelItemSearch` (بحث باسم المتعامل معة | Searching by delegate name), `labelItemExit`.

| Caption (EN \| AR) | Writes to |
|---|---|
| المتعامل معه \| Delegate (`lblDelegate`) | `delegateaccount.D_ID` int(11) |
| المبلغ \| Amount (`lblAmount`) | `delegateaccount.Debit` / `.Credit` decimal(30,3) |
| النوع \| Type (`lblType`) | same Pay/Catch switch as above |

Messages [V]: "من فضلك أختار المتعامل معة \| Please select Delegate", "من فضلك أدخل المبلغ بطريقة صحيحة", "تم الحفظ بنجاح".

### 3.3 مديونيه عن / Credit, `credit` (forms id 33)

- **Type**: report launcher with a filter panel (`GroupPanel` = البيانات الأساسية | Main Data). Buttons: `buttonItemCreditRpt` (Open), `BtnShow` = عرض | Show, `BtnExit`.
- **Fields**: أسم العميل \| Customer Name (`lblCustomerName`, combo), من \| From (`lblFromDate`), إلى \| To (`lblToDate`), a switch `SWBPeriod` with خلاف ذلك \| All Periods / خلال فترة \| In Period, and a checkbox `chkHome` = عميل منازل \| Home Customer.
- **Column labels shown for the result** [V]: التاريخ \| Date, مدين \| Debit, دائن \| Credit. So the result set is a three-column running statement per customer.
- **Messages** [V]: "من فضلك أختار العميل", "من فضلك أدخل التاريخ بطريقة صحيحة", "هذا العميل ليس له حساب \| This Customer doesn't have Account".
- **Data**: `customeraccounts` filtered by `C_ID` and date; the balance is computed, never read from a stored column.

### 3.4 مديونيه إلى / Debit, `Debt` (forms id 40)

Supplier mirror of 3.3. Button `buttonItemDebitRpt` (Open), `BtnShow`, `BtnExit`. Fields: إسم المتعامل معه \| Delegate Name (`lblDelegate`), من \| From, إلى \| To, switch الكل \| All / خلال فتره \| During Period. Window title inside the screen: `Debt_title` = حساب المتعامل معه \| Delegate Account.
- **Result columns** [V]: المتعامل معه \| Delegate Name, التاريخ \| Date, مدين \| Debit, دائن \| Credit, الوصف \| Details.
- **Messages** [V]: "هذا المتعامل معة ليس له حساب", "من فضلك أختار المتعامل معة".

### 3.5 التحويل بين الخزائن / Treasury Conversion, `TreasuryConversions`

- **Type**: data-entry window, `GroupPanel` = البيانات الأساسية.
- **Fields**:

| Caption (EN \| AR) | Control | Writes to (type) |
|---|---|---|
| من خزينه \| From Treasury (`lblFromTre`) | `Cmb_fromtreasury` | `treasuryconversions.TC_FromTreasury` int(11) |
| إلى خزينه \| To Treasury (`lblToTre`) | `Cmb_totreasury` | `treasuryconversions.TC_ToTreasury` int(11) |
| المبلغ \| Amount (`lblAmount`) | `DIAmount` (numeric input) | `treasuryconversions.TC_Amount` double |
| (notes) | text box | `treasuryconversions.TC_Notes` varchar(500) |
| (date, user) | automatic | `TC_Date` datetime = NOW(), `TC_UID` int(11) = session user |

- **Messages** [V]: "من فضلك أختار من خزينه بطريقة صحيحة", "من فضلك أختار إلى خزينه بطريقة صحيحة", "من فضلك أدخل المبلغ بطريقة صحيحة".
- **Note** [V]: the procedure silently caps the amount at the source balance, so a user who types more than the drawer holds moves the whole drawer with no warning.

### 3.6 إصدار الشيكات / Issuing Cheques, `IssuingCheques`

- **Type**: data-entry window, `GroupPanel` = بيانات الشيكات | Cheques Data.
- **Fields**:

| Caption (EN \| AR) | Control | Writes to (type) |
|---|---|---|
| رقم الشيك \| Cheque No (`lblNo`) | text | `cheques.Ch_Num` varchar(20) |
| المستفيد \| Beneficiary (`lblBenf`) | text | `cheques.Ch_Delegate` varchar(200), free text |
| تاريخ الأستحقاق \| Due Date (`lblDate`) | date picker | `cheques.Ch_due_date` date |
| المبلغ \| Amount (`lblAmount`) | numeric | `cheques.Ch_Amount` double |
| (issue date, user) | automatic | `Ch_Date` datetime, `Ch_User` int(11) |

- **Messages** [V]: "من فضلك أدخل المستفيد بطريقة صحيحة", "من فضلك أدخل تاريخ الأستحقاق بطريقة صحيحة", "لا يمكنك حذف هذا الشيك", "لا يمكنك تعديل هذا الشيك", "حذف هذا الشيك سيؤدى إلى حذف جميع العمليات الخاصة بة. هل تريد الحذف؟" with header "تأكيد الحذف \| Confirm Delete".
- **Delete behaviour** [V]: `recycle_Cheques` sets `Ch_Recycle` and the current user, so deletion is a soft flag, not a row delete.

### 3.7 جدوله الشيكات / Cheques Scheduling, `ChequesScheduling`

- **Type**: data-entry window, `GroupPanel` = البيانات الأساسية. Fields: days-to-shift and account value (messages "من فضلك أدخل الأيام بطريقة صحيحة", "من فضلك أدخل قيمة الحساب بطريقة صحيحة", "من أفضل أدخل الشيكات"). Writes `cheques.Ch_AccountValue` double and re-dates the cheque through `Insert_ChequeSchedule(Ch_Delegate, Ch_Num, Ch_due_date, Ch_Amount, Ch_AccountValue, Ch_User, Ch_ID)` [V].

### 3.8 الحد الأقصى للشيكات / Maximum Cheques, `ChequesLimits`

- **Type**: small data-entry window, `GroupPanel` = بيانات الحدود | Limits Data. Field: عن شهر \| About Month (`lblMonth`, month picker) and a limit amount. Writes `chequelimit.CL_Month` date, `CL_Amount` double, `CL_User` int(11) [V].
- **Messages** [V]: "تم تسجيل المبلغ المحدد لهذا الشهر من قبل \| This Month already has limit amount", "من فضلك أختار الشهر بطريقة صحيحة".

### 3.9 إنذار الشيكات / Cheques Alert, `ChequeConfirmation`

- **Type**: popup reminder window with one input. Message [V]: "من فضلك اختر الشيك المراد تأكيد وأدخل رقم الشيك". Confirm action calls `Update_ChequeConfirmation(Ch_ID, Ch_Num, Ch_User_Confirm)` which sets `Ch_Confirmed`, `Ch_Date_Confirm`, `Ch_User_Confirm` [V].

### 3.10 الجرد / Store Settlement, `Settlement`

- **Type**: large entry grid (SuperGrid) with a header strip, `ItmNew` = جديد | New, `ItmSave` = حفظ | Save, `ItmPrint` = طباعة | Print, `ItmExit` = خروج | Exit.
- **Header fields**:

| Caption (EN \| AR) | Writes to |
|---|---|
| رقم الجرد \| Settlement No (`lblSettlementNo`) | `settlement.Set_Num` int(11), `Set_SerialNum` int(11) |
| التاريخ \| Date (`lblDate`) | `settlement.Set_Date` datetime |
| البيان \| Description (`Description`) | `settlement.Set_Description` varchar(500) |

- **Line fields**:

| Caption (EN \| AR) | Writes to (type) |
|---|---|
| أسم الدواء / الباركود \| Drug Name / Drug Barcode (`SWBDrug`, two-mode switch) | `settlement_details.SetDet_M_ID` int(11) |
| المخزن والصلاحية \| Store and Expiry (`lblStoreExpirt`) | `SetDet_Store_ID` int(11), `SetDet_MSE_ID` int(11), `SetDet_Expirydate` date |
| الكمية الحالية بالعلبة \| Current Package Qty (`CurQuantity`) | `SetDet_PackageQty` double, read-only |
| الكمية الحالية بالوحدة \| Current Unit Qty (`CurUnit`) | `SetDet_UnitQty` double, read-only |
| علبة \| Package (`lblPackage`) | `SetDet_Settlement_PackageQty` double |
| وحدة \| Unit (`lblUnit`) | `SetDet_Settlement_UnitQty` double |

- **Messages** [V]: "من فضلك ادخل البيان", "من فضلك ادخل الاصناف", "هذا الدواء لا يتعامل بالوحدات", "كمية الوحدات اكبر من كمية الوحدات الموجودة بعلبة هذا الدواء", "تم الحفظ بنجاح".
- **Note** [V]: the system quantity is copied into the detail row at save time, so a settlement is a snapshot. Nothing recalculates it later.

### 3.11 شاشة إجماليات الفواتير / Invoices Totals Screen, `ScreenTotals` (forms id 99, `btn_Totals`)

- **Type**: dashboard window, no entry. Two date fields (من \| From, إلى \| To) and twenty read-only labels.
- **Labels, in the order they appear in the resource set** [V], fed by `TotalScreen(s, e)`:

| Label caption (EN \| AR) | Source in `TotalScreen` |
|---|---|
| إجمالي مبيعات فيزا \| Total Visa Sales | `SUM(bill.Visa_Amount)` where `TYPE='فاتوره بيع'` |
| إجمالي مبيعات آجل \| Total Deffer Sales | `SUM(bill.Defer_Amount)` sales |
| إجمالي المبيعات النقدية \| Total Cash Sales | `SUM(bill.Cash_Amount)` sales |
| إجمالي المشتريات الفيزا \| Total Visa Purchase | `SUM(bill.Visa_Amount)` purchase |
| إجمالي المشتريات الآجل \| Total Defer Purchase | `SUM(bill.Defer_Amount)` purchase |
| إجمالي المشتريات النقدية \| Total Cash Purchase | `SUM(bill.Cash_Amount)` purchase |
| إجمالي مرتجعات المبيعات الفيزا \| Total Visa Returned Sales | `SUM(returned.Return_Visa_Amount)` return-sales |
| إجمالي مرتجعات المبيعات الآجل \| Total Defer Return Sales | `SUM(returned.RemainValue)` return-sales |
| إجمالي مرتجعات المبيعات النقدية \| Total Cash Returned Sales | `SUM(returned.Return_Cash_Amount)` return-sales |
| إجمالي مرتجعات الشراء الفيزا \| Total Returned Visa Purchases | `SUM(returned.Return_Visa_Amount)` return-purchase |
| إجمالي مرتجعات الشراء الآجل \| Total Returned Defer Purchases | `SUM(returned.RemainValue)` return-purchase |
| إجمالي مرتجعات الشراء النقدية \| Total Return Cash Purchase | `SUM(returned.Return_Cash_Amount)` return-purchase |
| إجمالي المبيعات \| Total Sales | sales total |
| صافى المبيعات \| Total Sales | net sales |
| إجمالى الأرباح المباشرة لهذه الفترة \| Total Direct Profits for this period | `SUM(profit_returnedprofit_frombills.Profit)` between the two dates |
| صافى مرتجعات المبيعات \| Returned Sales Amount | returns net |
| إجمالي المشتريات \| Total Purchases | purchase total |
| صافى المشتريات \| Purchases Amount | net purchases |
| إجمالي مرتجعات الشراء \| Total Returned Purchases | return total |
| صافى مرتجعات المشتريات \| Returned Purchases Amount | net return purchases |

- **Note** [V]: the deferred-return figures are taken from `returned.RemainValue`, which is the *unpaid remainder* of the return, not its amount. That is a real accounting inconsistency in the shipped procedure, and it is why "defer returns" and "defer sales" never net to zero in this program.

### 3.12 شاشة إجمالى النقدية / Total Cash, `ScreenValues` (forms id 100, `btn_ScreenValues`)

- **Type**: dashboard, one label set, fed by `ScreenValues(UserID)`, so the numbers are **per logged-in user's treasury** [V].
- **Labels** [V]: إجمالى رأس المال \| Total Capital, إجمالى الخزينه \| Total Treasury (`SUM(treasury.Tr_Amount)` for that user), اجمالي الصادرات \| Total Exports (`SUM(export.Amount)`), اجمالي الواردات \| Total Revenues, القيمة المدينة للعملاء \| Customer Debit Values, حساب المتعامل معه \| Delegate Account, مدفوعات العملاء والموردين \| Customers and Vendors Payments, مقبوضات العملاء والموردين \| Customers and Vendors Receipts, قيمة النقدية \| Cash Value, أجمالي المبيعات النقدي \| Total Cash Sales, أجمالي المشتريات النقدي \| Total Cash Purchases, أجمالي مرتجع البيع النقدي \| Total Return Cash Sales, أجمالي مرتجع الشراء النقدي \| Total Return Cash Purchase.
- **Type caveat** [V]: the procedure returns receipts as `-1*(customer+delegate receipts)` and payments as `+(...)`, so the signs are inverted relative to what the Arabic label suggests.

### 3.13 إحصائيات العملاء والمتعامل معهم / Customers and Delegates Statistics, `Screen_statistics_customer_delegate` (forms id 96)

- **Type**: dashboard with two group panels, إحصائيات العملاء | Customers Statistics and إحصائيات المتعامل معهم | Delegates Statistics.
- **Labels** [V]: عدد العملاء المسجلين \| All Registered Customers, عدد العملاء النشطاء \| Active Customers, القيمة المدينه للعملاء \| Customers Credit Value, القيمة الدائنه للعملاء \| Customers Debit Value, and the same four for delegates.
- **Data** [V], from `statistics_customer_delegate()`: `count(customers)` and `count(customers where customers_Recycle=0 and customers_visible=true)`; credit = `case when SUM(Credit)-SUM(Debit) > 0 then SUM(Credit)-SUM(Debit) else 0 end` over the whole `customeraccounts` table. There is no date filter anywhere in this procedure, so the screen always shows all-time figures.

### 3.14 إرسال التقارير / Sending Reports, `SendingReports` (forms id 98)

- **Type**: two-panel configuration window, `Sending Data` (بيانات الإرسال) plus a report checklist grid.
- **Fields** [V]:

| Caption (EN \| AR) | Writes to |
|---|---|
| ايميل الراسل \| Sender Email (`SenderMail`) | `sending_reports_master.SRM_FromEmail` |
| ايميل المُستلم \| Receiver Email (`ReceiverMail`) | `SRM_ToEmail` |
| كلمة المرور \| Password (`Password`) | `SRM_Password` (clear text) |
| اللغة \| Language (`Language`) | `SRM_ReportLanguage` |
| الفترة \| Period (`Period`) | `sending_reports_details.SRD_Period`, with values يوميا \| Daily, إسبوعيا \| Weakly, شهريا \| Monthly |
| وقت الإرسال \| Sending Time (`SendingTime`) | `SRD_DateToSend` datetime |
| إسم الشاشة \| Form Name (`FormName`) | `sending_reports_details.SRD_FormID` int(11), FK by convention to `forms.Forms_ID` |
| (report name, from the grid) | `SRD_ReportName` varchar(300) |

- **Report groups in the picker** [V]: الأدوية \| Drugs, الفواتير \| Invoices, الصادرات و الواردات \| Exports and Revenues, plus pharmacy.
- **Buttons** [V]: `btnSave` = حفظ, `btnTestEmail` = إختبار الإيميل \| Test Email, `btnClearTemp` = حذف الملفات المؤقتة \| Clear Temp, and `Send` = إرسال.
- **Messages** [V]: "من فضلك ادخل الايميل بشكل صحيح", "من فضلك ادخل كلمة المرور بشكل صحيح", "من فضلك اختار تقارير", "من فضلك ادخل وقت الارسال", "من فضلك اختار الفترة", "تم الارسال بنجاح", "لا يوجد تقارير".
- **Evidence it ran** [V]: `SendingReports_LogFile.txt` shows the scheduler ticking every 20 seconds with "Reports Num .......... 0" and sending "تقرير التحويل بين المخازن" when the count is 1. `LogFile.txt` lists eleven reports that were mailed on 5/11/2017, including حساب الخزينة, تقرير الأرباح خلال فتره, تقرير المعاملات, تقرير ربحية الفواتير خلال فترة, تقرير مبيعات إجمالى فى الساعة.

### 3.15 الصادرات والواردات / Exports and Revenues, `Export` (forms id 59)

- **Type**: data-entry grid. Buttons `AddExport` (Open), `btnSave`, `btnUpdate`, `btnDelete`.
- **Fields** [V] (captions `ExRev` = صادر/وارد | Export/Revenue, `TransactionType` = نوع المعامله | Transaction Type, `TransactionValue` = قيمة المعاملة | Transaction Value): employee (`Export_E_ID` int(11)), type (`export.Type` varchar(45)), amount (`export.Amount` decimal(12,3)), date (`export.Date` datetime), description (`export.Description` varchar(100)), notes (`export.Notes` varchar(5000)), user (`export.U_ID`), visibility (`export.Export_visible`).

### 3.16 Report launcher windows

Every report in this program is a small window with a filter panel, a Show button, and (for some) a "Show Full Screen" button that opens the Crystal viewer `FullScreenReport` (title التقـرير \| Report). The launch buttons are the `buttonItem*` / `btn_*` rows in `formbuttons`. Verified launchers in this chunk:

| Screen (AR \| EN) | Form | Filter fields [V] | Launch button |
|---|---|---|---|
| حساب الخزينة \| Treasury Account | `FormReportTreasury_Account` (55) | treasury combo, From, To | `buttonItemTreasuryAccount`, `btnShow` |
| تعاملات الخزينه خلال فتره \| Treasury Transition Report Within Period | `FormReportTreasuryTransition` (108) | الخزينه (treasury) | `btn_TreasuryTransition` |
| التحويل بين الخزائن خلال فتره | `FormReportConvertTransition` (107) | From, To | `btn_ConvertTransition` |
| الشيكات خلال شهر \| Cheques in month report | `Cheques_Report` | month (About Month) | `btnCheques_Rpt` |
| تقرير معاملات العملاء \| Customers Deals Report | `FormReportCustomerOperations` (86) | customer, From, To | `FormReportCustomerOperations` |
| تقرير أدوية العملاء \| Customers Drugs Reports | `FormReportCustomerDrugs` (87) | customer, From, To | `FormReportCustomerDrugs` |
| تقرير أدوية الشركات \| Company Drugs Reports | `FormReporAllCompany` (88) | company, From, To | `FormReporAllCompany` |
| تقرير المعاملات \| Transactions Report | `FormReportTransactions` (89) | From, To, POS/user | `btnTransaction` |
| تقرير سجل المستخدمين خلال فتره \| Users Logs Report | `FormReportUserLogs` (109) | From, To, user, status | `btn_UserLogs` |
| تقرير حركات العملاء خلال فتره \| Customers Movement Report | `FormReportCustomerOrder` (95) | From, To, من حيث \| Where (sort mode) | `btn_CustomerOrder` |
| تقرير حركات المتعامل معهم خلال فتره \| Delegates Movement Report | `FormReportDelegateOrder` (97) | From, To, Where | `btn_Delegates_Order` |
| تقرير الأرباح خلال فتره \| Medicine Profits within period | `FormReportProfit` (57) | From, To | `btntotalProfitInPeriod` |
| تقرير الأدوية الأكثر ربيحة خلال فتره \| Most Profit Drugs Report | `FormReportdrugs_statistics` (94) | From, To | `btn_drug_statistics` |
| تقرير قيمة المرتجعات \| Value Of Returns Report | `Returns_Value` (93) | عن شهر \| About a month | `btnReturnValue` |
| تقرير نقاط البيع \| POS Report | `FormReportPOS` (68, 84) | From, To, POS / بدون نقطة بيع switch | `btnPOSReport`, `btnShow` |
| تقرير فواتير المبيعات \| All Sales Invoices | `AllSalesInvoicesReport` (91) | From, To | `btnAllInvoices` |
| إجمالى المبيعات باليوم \| Daily Sales Report | `SellDetailsReport` (92) | date, user | `btnDailySales` |
| تقرير أسعار المتعامل معهم خلال فترة | `FormReportCustomerWithinPeriodcs` (34) | delegate, From, To | `btnCustomerwithinPeriod` |

Two label bugs worth recording [V]: `FormReportCustomerWithinPeriodcs_FrmName` reads "Delegates prices within period" while the registry says حسابات العملاء خلال فتره (customers account within period), and `SellDetailsReport` (إجمالى المبيعات باليوم) shares its English title "Daily Sales Report" with `FormReportDailySales` (تقرير المبيعات اليومية), so two different reports answer to the same name.

## 4. Reports in this chunk

Naming: each report ships twice, `X.rpt` for English and `X_Ar.rpt` for Arabic (`_En` on a few). The `.rpt` names below are the literal embedded resource names from `Pharmacare.exe` [V]. "Source" is the stored procedure or view the app calls, quoted from the dump [V]. "Columns" is the column list that source returns, which is what the report prints [V]. "Totals row" is [I] unless a procedure or a screen label proves otherwise, because the printed footer lives inside the compressed `.rpt`.

Display type for every report here: **preview window** (`FullScreenReport`, title التقـرير \| Report) with a printer, and a **Show Full Screen** button where the launcher has `btnAnotherOpen`; several report windows also expose `btnExportExcel` / `btnExportPDF` [V].

### 4.1 Treasury and cash

| Report (AR \| EN) | `.rpt` | Source | Columns (verified) | Totals row |
|---|---|---|---|---|
| حساب الخزينة \| Treasury Account | `CrystalReportTreasury_Account.rpt` / `_Ar` | `get_treasury_transaction(FromDate, ToDate, TreasuryID, Header)` | treasury name, user name, `tr_Amount`, `tr_Amount_before`, `tr_Amount_After`, `tr_Date`, document number resolved from `tr_Operation` + `tr_Operation_ID` (bill number for sales/purchase, return number for returns, delegate name for delegate accounts) | [I] footer sum of `tr_Amount`; running-balance columns are per row, not summed |
| تعاملات الخزينه خلال فتره \| Treasury Transition Report Within Period | `CR_treasury_transaction.rpt` / `_En` / `_Ar` | same procedure, launched from `FormReportTreasuryTransition` | same column set | [I] |
| التحويل بين الخزائن خلال فتره \| Treasury Conversion Report | `CR_ConvertTransition.rpt` / `_En` / `_Ar` | `T_Conversion(FromDate, ToDate, Header)` | من \| `T_From`, إلى \| `T_To`, `TC_Amount`, `TC_Notes`, `TC_Date`, `User` | [I] footer sum of `TC_Amount` |
| الشيكات خلال شهر \| Cheques in month report | `Cheques_Rpt.rpt` / `_Ar` | `Cheques_Rpt(Chq_Due date)` | `Ch_ID`, `Ch_Num`, `Ch_Delegate`, `Ch_Date`, `Ch_due_date`, `Ch_Amount`, `UserName`, `Ch_Confirmed`, `Ch_AccountValue`, `Ch_Date_Confirm`, `UserNameConfirm` | [I] footer sum of `Ch_Amount` |
| حساب الخزينة (شاشة النقدية) \| Total Cash | none, screen only | `ScreenValues(UserID)` | 13 figures, listed in 3.12 | screen labels, no total row |

Two supporting queries sit behind the cheque screens and are worth carrying into the new design [V]: `Month_Cheques(Due_Date)` returns the month limit next to the sum of cheques due in that month, and `ChequeSchedule(Month)` lists cheques with `Ch_AccountValue > 0`, not confirmed, due in that month.

### 4.2 Customer and supplier balances

| Report (AR \| EN) | `.rpt` | Source | Columns (verified) | Totals row |
|---|---|---|---|---|
| تقرير حسابات العميل \| Report Accounts for customer | `CustomerAccountCrystalReport.rpt` / `_Ar` | `customeraccounts` by `C_ID` and date, plus `customers.CustomerName` | التاريخ \| Date, مدين \| Debit, دائن \| Credit, الوصف \| Details (screen labels, 3.3) | [I] closing balance in the footer; the balance itself is a running sum, nothing stored |
| حسابات المتعامل معهم \| Delegates Accounts | `DelegateAccountCrystalReport.rpt` / `_Ar` | `delegateaccount` by `D_ID` | Date, Debit, Credit, Details (screen labels, 3.4) | [I] same |
| تقرير مديونية عن \| Credit Report | no dedicated `.rpt` ships; launcher opens the customer period report [I] | `customeraccounts` aggregated per customer | customer, debit, credit, net | [I] grand total |
| تقرير مديونية إلى \| Debit Report | no dedicated `.rpt` ships; launcher opens the delegate period report [I] | `delegateaccount` aggregated per delegate | delegate, debit, credit, net | [I] |
| حسابات العملاء خلال فتره \| Customers account within period | `CrystalReportCustomerWithinPeriodPeriod.rpt` / `_Ar` | `view_customerinvoices` + `customeraccounts` between two dates | per invoice row: `Bill_Num`, `BaidType`, `BillType`, `BillFullDate`, `InvoicesCount`, `ReturnInvoiceCount`, `TotalBill`; plus the period credit from `customeraccounts` | [I] |
| تقرير معاملات العملاء \| Customers Deals Report | `CrystalReportCustomerOperations.rpt` / `_Ar` | bill + returned per customer | التاريخ \| Date, النوع \| Type, المبلغ \| Amount, طريقة دفع الفاتورة \| Paid Type, المبلغ المتبقى \| Remain Value, اجمالى مرتجعات الفاتورة \| Total Returned Invoice, صافى الربح \| Net Profit, أسم المستخدم \| User Name | [I] footer totals on Amount, Remain Value, Net Profit |
| تقرير حركات العملاء خلال فتره \| Customers Movement Report | `CR_CustomerOrder.rpt` / `_Ar`, also `CrystalCustomerMovementReport.rpt` | `Customer_Order(Cond, Header, FromDate, ToDate)` | `CustomerName`, `InvoicesCount`, `ReturnInvoiceCount`, `Total`, `Credit` | [I] footer totals on counts, `Total`, `Credit` |
| تقرير حركات المتعامل معهم \| Delegates Movement Report | `Delegate_Order` procedure, same family | `Delegate_Order(Cond, Header, FromDate, ToDate)` | same five columns against `view_delegateinvoices` | [I] |
| تقرير أدوية العملاء \| Customers Drugs Reports | `CrystalReportCustomerDrugs.rpt` / `_Ar` | bill + billmedical per customer | التاريخ \| Date, الباركود \| Barcode, أسم الدواء \| Medicine Name, تاريخ الصلاحية \| Expire Date, الكمية بالعلبة \| Package QTY, الكمية بالوحدة \| Unit QTY, سعر الجمهور \| Public Price | [I] |
| تقرير أدوية الشركات \| Company Drugs Reports | `CrystalReportCompanyDrugs.rpt` / `_Ar` | purchase bills per producing company | تاريخ الفاتورة \| Invoice Date, رقم الفاتورة \| Invoice No., أسم الشركة \| Company Name, المتعامل معه \| Delegate Name, الباركود \| Barcode, أسم الدواء \| Medicine Name, تاريخ الصلاحية \| Expire Date, الكمية \| QTY, سعر الصيدلى \| Pharmacy Price, سعر الجمهور \| Public Price, الإجمالى \| Total | [I] footer total on Total |

The "Where" combo on the movement reports is a sort mode, not a filter [V]: `Cond` accepts `InvoiceCount_Asc`, `InvoiceCount_DESC`, `Credit_Asc`, and the same set again for the delegate version.

### 4.3 Profit

| Report (AR \| EN) | `.rpt` | Source | Columns (verified) | Totals row |
|---|---|---|---|---|
| تقرير الأرباح خلال فتره \| Medicine Profits within period | `CrystalReportProfit.rpt` / `_Ar` | `drugs_profits(FromDate, ToDate, Header)` | `MedicineName`, `Type`, `PacketsNum`, `AvgPurchase` (`medicine.PriceWZdiscount`), `Public_Price` (`PriceWZOUTdiscount`), `sold` = sales qty minus returned qty, `Profit`, `Avg_Sales_Price`, `Avg_Elmonsrf_Price` | [I] footer sum on `sold` and `Profit` |
| تقرير الأدوية الأكثر ربيحة خلال فتره \| Most Profit Drugs Report | `CR_drugs_statistics.rpt` / `_En` / `_Ar` | same `drugs_profits` procedure | same columns, sorted by profit | [I] |
| تقرير ربحية الفواتير خلال فترة \| Invoice Profit | `CR_InvoiceProfit.rpt` / `_Ar` | `get_InvoicesProfit(Header, FromDate, ToDate, U_ID, users_visible)` | `Bill_Num`, `BillfullDateTime`, `BaidType`, `Invoice_Profit`, `AmountValue`, `TotalReturn`, `Profit` = `Invoice_Profit - SUM(view_returnedbillsprofits.Profit)`, `UName` | [I] footer sums on `AmountValue`, `TotalReturn`, `Profit` |
| أرباح المشتريات \| Purchase profit | `CrystalReportProfitBuy.rpt` / `_Ar` | purchase side of the same profit logic | per-invoice purchase and margin | [I] |
| أرباح المبيعات \| Sales profit | `CrystalReportProfitSale.rpt` / `_Ar` | sales side | per-invoice sales and margin | [I] |
| إجمالى الأرباح المباشرة (شاشة) | none, `ScreenTotals` label | `TotalScreen(s, e)`, sub-select on `profit_returnedprofit_frombills` | `Profit`, `InvoiceDate` | screen label |

The profit formula inside `drugs_profits` is worth quoting because the new program has to reproduce or replace it [V]:

```
profit per line = case when bm.medicine_Type='Package'
  then (bm.PurshasePriceWZDiscount - (bm.PurshasePriceWZDiscount*0.01*Dis) - ifnull(bm.Average_Pur,0)) * bm.QTY
  else (unit-price variant) end
```

So profit is derived from the **purchase price stored on the bill line**, minus a discount percentage taken from the invoice header `Dis`, minus `billmedical.Average_Pur`, times quantity. `bill.Invoice_Profit` is a second, separately stored profit number used by the invoice-profit report. Two profit definitions coexist and they do not have to agree [V].

### 4.4 Settlement, returns value, POS and visa

| Report (AR \| EN) | `.rpt` | Source | Columns (verified) | Totals row |
|---|---|---|---|---|
| تقرير جرد المخازن \| Report Store Settlement | `CrystalReportstockSett.rpt` / `_En`, `CrystalReportsSettlement_Ar.rpt` | `ReportSettlementDetails(FDate, TDate)` | `SetNumber`, `SetDate`, `Description`, `StoreName`, `DepartmentNamne`, `MedicineName`, `Expirydate`, and a computed difference per unit/package: `SetDet_AllQty_With_Unit - SetDet_Settlement_AllQty_With_Unit` (sign flipped when the counted qty is positive) | [I] footer per settlement number |
| تقرير قيمة المرتجعات \| Value Of Returns Report | `CR_Returns_Value.rpt` / `_Ar` | `returned` grouped by month | عن شهر \| month, قيمة مرتجعات الشراء \| Value Of Purchases Returns, قيمة مرتجعات البيع \| Value Of Sales Returns | [I] |
| تقرير نقاط البيع \| POS Report | `CrystalReportPOS` not shipped; runs through the totals reports [I] | `bill.POS`, `pointofsale` | إجمالى المبيعات \| Total Sales, إجمالى المرتجعات \| Total Return, اجمالى المبيعات بعد المرتجعات \| Total Sales After Returns, الصــافى \| Net Amount | [I] |
| تقرير معاملات الفيزا \| Visa Transactions Report | `VisaTransactionCrystalReport_En.rpt` / `_Ar` | `report_visatransactions(FromDate, ToDate, Cond)` over `view_allinvoiceswithvisa` | `InvNum`, `InvType`, `CustomerName`, `InvDate`, `TransactionValue` | [I] footer sum of `TransactionValue` |
| تقرير معاملات الفيزا خلال الفترة | same | `report_visatransactions_purchase` over `view_allinvoiceswithvisa_purchase` | same | [I] |

### 4.5 Logs, mailing and the rest

| Report (AR \| EN) | `.rpt` | Source | Columns (verified) | Totals row |
|---|---|---|---|---|
| تقرير سجل المستخدمين خلال فتره \| Users Logs Report | `CR_UserLogs.rpt` / `_En` | `Get_userLogs(Header, FromDate, ToDate, User_ID, Status)` | `UserName`, `GroupName`, `Activity`, `Date` | none, it is a log |
| تقرير المعاملات \| Transactions Report | `TransactionsCrystalReport.rpt` / `_Ar` | view `transaction` | `POS`, `pointofsale_Name`, `U_ID`, `Name`, `BillDate`, `Type`, `AmountValue`, `Debit`, `Credit`, `B_ID` | [I] footer sums on AmountValue, Debit, Credit |
| الصادرات والواردات خلال فتره \| Exports and Revenues in Period | `ImportAndExportReport.rpt` / `_Ar`, plus `ImportAndExportReportNoEmployee` | `export` joined to `employee` | `Type`, employee `Name`, `Amount`, `Date`, `Description`, `Notes` | [I] footer sums split by type |
| مصروفات موظف خلال فتره \| Employee Expenses in Period | `ExportEmployeeReport.rpt` / `_Ar` | view `select_export_employee` | `Ex_ID`, `Type`, `Name`, `Amount`, `Date`, `E_ID`, `Description`, `Notes` | [I] footer sum of `Amount` |
| كل المبيعات خلال فترة \| All Sales in period | `AllSaleReportCrystalReport.rpt` / `_Ar` | `bill` + `billmedical` | invoice lines with qty, price, discount, total | [I] |
| كل المشتريات خلال فترة \| All Purchases in period | `PurchaseCrystalReport.rpt` / `CrystalPurchaseReport.rpt` | purchase `bill` + `billmedical` | invoice lines | [I] |
| تقرير مبيعات إجمالى فى الساعة \| Total Sales in hour report | `CrystalReportTotal_Daily_Sales.rpt` family [I] | `bill` grouped by hour | hour, amount | [I] |
| إجمالى المبيعات باليوم \| Daily Sales Report | `CrystalSellDetailsReport.rpt` / `_Ar`, `CrystalReportTotal_Daily_Sales.rpt` / `_Ar`, `..._Companys` | `bill`/`returned` per day | day, cash, defer, visa, returns, net | [I] |
| تقرير مرتجعات البيع \| Returned Sales Invoices Report | `CrystalReturnedReport.rpt` / `_Ar`, `ReturnedSaleCrystalReport.rpt` | `returned` + `returned_item` | return invoice lines | [I] |
| مرتجعات الموردين \| Delegates Returns | `CR_Delegate_Returns.rpt` / `_Ar` | purchase `returned` | return invoice lines | [I] |
| طباعة الإيصال \| Receipt print | `CrystalReportRecipt_Print.rpt` / `_Ar` | one `bill` row | header, lines, totals | print only, no viewer |

## 5. Master list for this chunk

Thirty reports, grouped, with the one thing that matters most for the rebuild: where its numbers come from.

| # | Report (AR) | `.rpt` base | Data source | Group |
|---|---|---|---|---|
| 1 | حساب الخزينة | CrystalReportTreasury_Account | `get_treasury_transaction` | cash |
| 2 | تعاملات الخزينة | CR_treasury_transaction | `get_treasury_transaction` | cash |
| 3 | التحويل بين الخزائن | CR_ConvertTransition | `T_Conversion` | cash |
| 4 | الشيكات خلال شهر | Cheques_Rpt | `Cheques_Rpt` | cash |
| 5 | تقرير حسابات العميل | CustomerAccountCrystalReport | `customeraccounts` | accounts |
| 6 | حسابات المتعامل معهم | DelegateAccountCrystalReport | `delegateaccount` | accounts |
| 7 | مديونية عن | not identified | `customeraccounts` | accounts |
| 8 | مديونية إلى | not identified | `delegateaccount` | accounts |
| 9 | حسابات العملاء خلال فتره | CrystalReportCustomerWithinPeriodPeriod | `view_customerinvoices` + `customeraccounts` | accounts |
| 10 | معاملات العملاء | CrystalReportCustomerOperations | bill + returned | accounts |
| 11 | حركات العملاء | CR_CustomerOrder, CrystalCustomerMovementReport | `Customer_Order` | accounts |
| 12 | حركات المتعامل معهم | (Delegate_Order) | `Delegate_Order` | accounts |
| 13 | أدوية العملاء | CrystalReportCustomerDrugs | bill + billmedical | accounts |
| 14 | أدوية الشركات | CrystalReportCompanyDrugs | purchase bills | accounts |
| 15 | الأرباح خلال فتره | CrystalReportProfit | `drugs_profits` | profit |
| 16 | الأدوية الأكثر ربحية | CR_drugs_statistics | `drugs_profits` | profit |
| 17 | ربحية الفواتير | CR_InvoiceProfit | `get_InvoicesProfit` | profit |
| 18 | أرباح المشتريات | CrystalReportProfitBuy | purchase profit | profit |
| 19 | أرباح المبيعات | CrystalReportProfitSale | sales profit | profit |
| 20 | جرد المخازن | CrystalReportstockSett | `ReportSettlementDetails` | stock count |
| 21 | قيمة المرتجعات | CR_Returns_Value | `returned` | returns |
| 22 | نقاط البيع | (totals reports) | `bill.POS` | POS |
| 23 | معاملات الفيزا | VisaTransactionCrystalReport | `report_visatransactions` | POS |
| 24 | معاملات الفيزا خلال الفترة | VisaTransactionCrystalReport | `report_visatransactions_purchase` | POS |
| 25 | سجل المستخدمين | CR_UserLogs | `Get_userLogs` | audit |
| 26 | المعاملات | TransactionsCrystalReport | view `transaction` | audit |
| 27 | الصادرات والواردات | ImportAndExportReport | `export` | misc |
| 28 | مصروفات موظف | ExportEmployeeReport | `select_export_employee` | misc |
| 29 | كل المبيعات / كل المشتريات خلال فترة | AllSaleReportCrystalReport / PurchaseCrystalReport | bill + billmedical | misc |
| 30 | مبيعات بالساعة / باليوم | CrystalReportTotal_Daily_Sales family, CrystalSellDetailsReport | bill, returned | misc |

Reports 1 to 5 and 15 to 19 are the ones the mailed-reports log proves were used in anger [V].

## 6. What this means for the new program

Five findings from this chunk that should shape the target database, all [V] unless marked:

1. **Four stored running balances must go.** `treasury.Tr_Amount`, `treasury_transaction.tr_Amount_before/After`, `pointofsale.pointofsale_Account` and `bill.Invoice_Profit` are all derived numbers kept in columns. Each is updated by application procedures, so a deleted or backdated document leaves them wrong. The treasury journal (`treasury_transaction`) already holds every movement with its amount and date, which is enough to recompute any balance on demand.
2. **The customer and supplier ledgers are already event based** (`customeraccounts`, `delegateaccount` with Debit and Credit per row) and are the cleanest part of the model. They only need a real foreign key to `customers`/`delegate`, a document reference (`bill_ID` exists and is never filled [V]), and a stored or computed `Details` type instead of matching the Arabic word `'قبض'`.
3. **Cash receipt and payment are keyed to a treasury by user** (`treasury.Tr_U_ID = U_ID`), not by drawer, while `treasuryconversions` moves money between drawers. One user therefore has exactly one drawer, and a user with no `treasury` row gets no cash movement at all, silently.
4. **Profit has two definitions.** Per-line profit computed from the purchase price on the bill line, and `bill.Invoice_Profit` computed at save time. The invoice-profit report mixes them (`Invoice_Profit` minus returned profit from `view_returnedbillsprofits`). A single derived definition, over invoice lines and return lines, removes the conflict.
5. **Money type is stored as Arabic text.** `bill.BaidType = 'نقدى'` (cash), `bill.TYPE = 'فاتوره بيع'` (sales invoice), and the settlement sign logic reads `m.Type='Unit'`. Every report filters on these literals, so a locale change or a typo in a dropdown breaks the numbers. The new schema wants small integer codes with a lookup table.

## 7. Gaps in this chunk

| Gap | Why | What would close it |
|---|---|---|
| Printed column captions and footer positions inside each report | `.rpt` `Contents` stream is compressed (entropy 7.9), `QESession` too | a Crystal Reports reader (RptToXml class tooling) run against the extracted `.rpt` files, or one screenshot of each report preview |
| Which `.rpt` belongs to which form, for the four reports where names differ (rows 7, 8, 22, 29, 30 of section 5) | the `forms.CrystalAr` / `CrystalEn` columns exist but the shipped dump carries only four of the seven columns per row | the live `pharmacy.forms` table, or one run of the app per report |
| Report 22 (POS) `.rpt` | no `*POS*.rpt` ships in the exe; the POS figures are produced by the totals reports | as above |
| `forms` rows 96 to 109 (the cheque, treasury and log reports) | the dump's `forms` INSERT stops at id 95, though `formbuttons` and the resource set prove ids 96 to 109 exist | the live `forms` table |
| Arabic captions for 26 keys that returned NULL in the `Ar` resource set | those keys exist only in English (`account`, `cuscredit`, `cusdebit`, `delegatecredit`, `delegatedebit`) | the encrypted `العربية-RTL.lang`, or the running UI |
| Real demo data for accounts, treasury, cheques | the dump carries demo rows only for `country`, `currency`, `drugformula`, `employee`, `medicine`, `medicinedepartments`, `pointofsale`, `store`, `treasury` (4 rows), `users`, `user_group`, `usergroup2`, `forms`, `formbuttons`, `group_permission` | a customer-supplied data backup |
