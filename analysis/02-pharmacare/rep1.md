# PharmaCare Trial — report layer: sales, purchases, stock & expiry (rep1)

Chunk owner: rep1 (reports on sales, purchases, stock/expiry).
Program folder in repo: `PharmaCare Trial/`.
Legend: **[V]** = read directly from the shipped files (assembly metadata, PDB symbol/source list, embedded SQL string literals, `PharmaCareDB.sql` dump, or the DB's own `forms`/`formbuttons` data). **[I]** = inferred from structure or from the surrounding pattern; treat as a lead, not a fact.

Evidence base (all read-only copies under /tmp, nothing in the repo was modified):
- `PharmaCare/Pharmacare.exe` (77 MB .NET assembly) — CLR metadata (990 types, 11 874 string literals), per-method `ldstr` extraction gave the SQL and the control/label resource keys.
- `PharmaCare/Pharmacare.pdb` (8 MB) — 1 860 source-file names, e.g. `...\windowsformsapplication1\reportsforms\sellreport.cs`.
- `PharmaCareDB/DB/PharmaCareDB.sql` (620 KB) — 117 tables, 46 views, 139 procedures, data for `forms`/`formbuttons`.
- `PharmaCareDB/data/pharmacy/*.frm` — live table/view dictionary of the shipped database.
- `PharmaCare/SendingReports_LogFile.txt` — report e-mailing log.
- `PharmaCare/Languages/*.lang` — encrypted, not readable (see §7.3).

---

## 1. What the program is (verified)

| Item | Fact | Source |
|---|---|---|
| Type | Windows desktop pharmacy ERP, Arabic-first (RTL) with EN/FR packs | `Languages/العربية-RTL.lang`, `forms` data |
| Language / stack | .NET WinForms, C# (source files `*.cs`, designers `*.designer.cs`) | PDB source list |
| Namespaces in the EXE | `Pharmacy` (88 types), `Pharmacy.UserInterface` (67), `Pharmacy.Reports` (288 Crystal wrappers + `Cached*` variants), `Pharmacy.ReportsForms` (1), `Excel`, `Blowfish_NET`, `Twofish_NET`, `XCrypt` | assembly metadata |
| UI widgets | DevComponents DotNetBar 2 (`SuperGrid`, `DateTimeInput`, `PanelEx`, `MdiTabStrip`, `GroupPanel`), Crystal Reports for .NET, BarcodeLib / DSBarCode, `MySQLBackupRecovery` | DLLs in folder + form field names |
| DB engine | MySQL 5.6.20 (server bundled in `PharmaCareDB/`), schema `pharmacy`, `utf8` | dump header, `data/` dir |
| Schema size | 117 tables, 46 views, 139 stored procedures, 0 triggers, 0 foreign keys | dump |
| Build path | `d:\all programs\pharmacare\pharmacare_2018-01-10_trial\windowsformsapplication1\` | PDB |
| Menu model | `forms` table = 109 screens (`Forms_ID`, `Form_Name`, `FormArabicName`, `FormEnglishName`); `formbuttons` = 203 rows granting `Open/Save/Update/Delete/Print/Show/ExportExcel/Transfer` per user group | dump data |
| Report e-mailing | `SendingReports` screen + `sending_reports_master/_details/_schedule`; log shows "تم ارسال تقرير: تقرير التحويل بين المخازن" (report sent) | dump + `SendingReports_LogFile.txt` |

### 1.1 The report-screen pattern (applies to every screen in this chunk)

Every report screen is the same shape: an MDI child window with a DevComponents panel, a from/to date pair, optional filters, a **Show** button that runs inline parameterised SQL (`?param` = MySql.Data named parameters), and a **CrystalReportViewer** bound to an embedded `.rpt`. **[V]** from the field lists + `ldstr` SQL of each form.

Shared chrome fields present on nearly every report form (control → role):

| Control | Type | Role | Evidence |
|---|---|---|---|
| `dateTimeInputFrom` / `dateTimeInputTo` | DevComponents `DateTimeInput` | period filter → SQL `?Fdate`/`?Tdate` or `?s`/`?e` against `bill.BillDate` (datetime) | [V] |
| `dateTimeInputDay` | DateTimeInput | single-day mode → `?m` (`DATE(BillDate)=?m`) | [V] |
| `checkBoxXDay` / `checkBoxXPeriod` | CheckBoxX | switches day vs period mode | [V] |
| `cmbUser` + `SWBUser` | ComboBox + SwitchButton | filter by `users.U_ID` (int 11), optional ("all users" when switch off) | [V] |
| `btnShow` / `btnSave` | Button | run report (both names used for the same action across forms) | [V] |
| `crystalReportViewer1` | CrystalDecisions viewer | renders the `.rpt` | [V] |
| `btnExport`, `btnExportExcel`, `btnPDF` | Buttons | save as `.xls` / `.PDF` via `saveFileDialog1`, `folderBrowserDialog1` | [V] |
| `btnAnotherOpen` | Button | opens the same report in `FullScreenReport` (separate popup window, 4 fields) | [V] |
| `myReport_Ar` / `myReport_En` (+`1..4` on `BillReport`) | embedded report resources | picks `Pharmacy.Reports.<Name>.rpt` / `<Name>_Ar.rpt` | [V] resource names |
| `GPMainData`, `panelEx1`, `btnExit` | panel/button | window chrome | [V] |
| `pharmacyData` dataset query | `select PharmacyName,Phone,Mobile,Address,Logo,LogoBLOB from pharmacy` | report header (name/logo) | [V] |
| `UserPer` (every form) | `select Button_Name,get_buttons_permissions.Check from get_buttons_permissions where U_ID=?id and Form_Name=?Form_Name` | per-button permission gate | [V] |

Display types therefore are: **large window** (MDI child with embedded viewer) for all reports, **popup** (`FullScreenReport`) as an alternate view, **message box** for validation (`*_MsgV_*` resource keys), and **grid** only where a `DataGridView`/`SuperGrid` is present (`ItemMovement` uses `DGVData` + `dsGrid`; `FormReportPOS` shows totals in labels, no grid).

---

## 2. Sales reports

### 2.1 `SellReport` — إجمالى المبيعات خلال فترة / Total Sales in Period

| | |
|---|---|
| Screen id / menu | `Forms_ID` 79, menu button `SellReport` [V] |
| Class / source | `Pharmacy.SellReport`, `reportsforms\sellreport.cs` + `.designer.cs` [V] |
| Type | large window, Crystal viewer, 27 fields [V] |
| Report resource | `Pharmacy.Reports.CrystalSellReport.rpt` / `..._Ar.rpt` [V] |
| Display | Crystal viewer; Print, Export Excel (`.xls`), Export PDF [V] |

Fields (screen → DB):

| Field | Meaning | DB column / type |
|---|---|---|
| `dateTimeInputFrom` | from date | `bill.BillDate` datetime (also `returned.BillDate` date) |
| `dateTimeInputTo` | to date | same |
| `lblFrom`/`lblTo` | labels (`SellReport_lblFrom/lblTo`) | — |
| `btnShow` | run | — |
| `btnExportExcel`/`btnPDF`/`btnExport` | exports | — |
| `crystalReportViewer1` | report | — |
| `btnAnotherOpen` | open in separate window | — |

Query (one row per day, sales minus returns) [V]:

```sql
select q.date, q.TotalA, SUM(q.Disc), q.taxx, q.amount, q.re
from (
  select DATE(bill.BillDate) date,
         SUM(ifnull(bill.Total,0))                     TotalA,
         SUM(ifnull(bill.Dis,0)*0.01*ifnull(bill.Total,0)) Disc,
         SUM(ifnull(bill.Tax,0)*0.01*ifnull(bill.Total,0)) taxx,
         SUM(bill.AmountValue)                         amount,
         (select SUM(ifnull(AmountValue,0)) from returned
           where returned.TYPE='فاتوره مرتجع بيع'
             and DATE(returned.BillDate)=DATE(bill.BillDate)) re
  from bill where bill.TYPE='فاتوره بيع'
    and DATE(bill.BillDate) between ?Fdate and ?Tdate
  group by DATE(BillDate)
  union
  select DATE(returned.BillDate),0,0,0,0,SUM(ifnull(AmountValue,0))
  from returned where returned.TYPE='فاتوره مرتجع بيع'
    and DATE(returned.BillDate) between ?Fdate and ?Tdate
  group by DATE(returned.BillDate)
) q group by q.date
```

Report columns (dataset `SellReportDataTable`, 19 fields) [V]: `qdate`, `TotalA`, `Disc`, `taxx`, `qamount`, `qreturn`, plus the title/format strings `titlestring`, `datestring`, `totalstring`, `discstring`, `taxstring`, `amountstring`, `returnstring`, `tostring`, `Netactualpurchases`.
Arabic header keys shipped in the EXE: `SellReport_qdate`, `SellReport_TotalA`, `SellReport_Disc`, `SellReport_qamount`, `SellReport_qreturn`, `NetactualSales`, `FormReportPOS_lblTotalSales` [V].
Totals row: grand-total row over `TotalA / Disc / taxx / qamount / qreturn` at report footer, plus a "net actual sales" line (`TotalA - qreturn`) [I — derived from the `Netactualpurchases` field and the `NetactualSales` key; the `.rpt` layout itself is an embedded binary and was not opened].

### 2.2 `SellDetailsReport` — تقرير إجمالى المبيعات باليوم / Daily Sales Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 92, menu button `btnDailySales` [V] |
| Class / source | `Pharmacy.SellDetailsReport`, `reportsforms\selldetailsreport.cs` [V] |
| Type | large window + Crystal viewer, 27 fields (identical chrome to 2.1) [V] |
| Report resource | `Pharmacy.Reports.CrystalSellDetailsReport.rpt` / `_Ar.rpt` [V] |

Filters: from/to date only [V]. Query computes, per day, sales **minus** returns for `NetAmount`, `Paid`, `RemainValue`; it left-joins a sales sub-query with a returns sub-query on the date and then `UNION`s the mirror case (days that exist only in returns) [V].
Columns (dataset `SellDetailsReportDataTable`, 15): `Bdate`, `NetAmount`, `Paid`, `RemainValue` + header/format strings [V].
Totals: one line per day; report footer total over the three money columns [I].

### 2.3 `AllSalesInvoicesReport` — تقرير فواتير المبيعات / All Sales Invoices

| | |
|---|---|
| Screen id / menu | `Forms_ID` 91, menu button `btnAllInvoices` [V] |
| Class / source | `Pharmacy.UserInterface.AllSalesInvoicesReport` [V] |
| Type | large window + Crystal viewer, 29 fields [V] |
| Filters | from/to date (`?FDate`,`?TDate`), `cmbUser`→`users.U_ID`, `cmbCustomer`→`customers.Cust_ID` [V] |

Query = `UNION ALL` of four item-level blocks: returned lines, non-returned lines, each again with/without customer; joined `billmedical bm` → `bill b` → `medicine m` → `users`, `TYPE='فاتوره بيع'`, `group by bm.BM_ID` [V].
Columns (dataset `AllSalesInvoicesDataTable`, 56 fields) [V]:
`CustomerName, UName, BillNum, AmountValue, BaidType, PaidValue, RemainValue, BillDate, AllowedPeriod, MedicineName, QTY, Price, PurshasePriceWZOUTDiscount, PType, Returned, Dis, Total, Packets, unit, TotalPrice, Cash_Chk, Defer_Chk, Visa_Chk, Cash_Amount, Defer_Amount, Visa_Amount` + string/format variants.
`Packets`/`unit` are computed on the fly: `QTY DIV medicine_Units`, `QTY % medicine_Units` when `medicine_Type='Unit'` [V].
Totals row: per-invoice subtotal plus report-footer sums on `AmountValue / Dis / Total / TotalPrice` [I].

### 2.4 `FormReportTotalSales` — تقرير أجمالى مبيعات / Total Sales Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 51, menu button `buttonItemTotalSalesRpt` [V] |
| Class | `Pharmacy.UserInterface.FormReportTotalSales`, 32 fields [V] |
| Type | large window + Crystal viewer [V] |
| Filters | `checkBoxXDay` + `dateTimeInputDay` (`?m`), `checkBoxXPeriod` + `dateTimeInputFrom/To` (`?s`,`?e`), `cmbUser`/`SWBUser`, `ChkStatus` [V] |
| Messages | `FormReportTotalSales_MsgV_selectDateCorrectly`, `_MsgV_selectuser` [V keys] |

Two modes verified in the SQL: single day (`DATE(b.BillDate)=?m`) and period (`between ?s and ?e`); each is a two-branch `UNION` — invoices with customer (`customers.CustomerName`) and without (`'' as CustomerName`); a `?txt` parameter is injected as the first column (report title/header row) and `?Cus_Name`/`Header` as the header caption [V].
Columns: `txt, Bill_Num, BillDate, AmountValue, Dis, Tax, BaidType, CustomerName, Name, Total, Header` [V]; dataset `Total_Daily_Sales_DTDataTable` (43 fields) adds `CName`, payment split (`Cash/Defer/Visa_Chk`, `*_Amount`), `PaidValue`, `RemainValue`, `TYPE` [V].
Totals row: the outer `select * from ( … ) q1 order by q1.Bill_Num` wrapper exists specifically so the viewer can print a total row over `AmountValue/Dis/Tax/Total` at the end of the list [I].

### 2.5 `FormReportTotalSalesTime` (button `buttonItemTotalSalesTime`) — تقرير مبيعات إجمالى فى الساعة / Total sales per hour

| | |
|---|---|
| Screen id / menu | `Forms_ID` 56, menu button `buttonItemTotalSalesTime` [V] |
| Class | `Pharmacy.UserInterface.FormReportTotalSalesTime`, 30 fields [V] |
| Filters | from/to datetime, user, `ChkStatus`; **uses the time part**: `ifnull(b.BillfullDateTime, BillDate) between ?s and ?e` [V] |

Four `UNION ALL` blocks: customer sales, cash sales, customer returns, cash returns — grouped by `Bill_Num` / `rt.ID`; carries `Invoice_Profit`, `?typeS`/`?typeRS` invoice-type labels and the full payment split [V].
Columns: `txt, Bill_Num, BillDate, AmountValue, Dis, Tax, BaidType, CustomerName, Name, Total, Header, flag, Invoice_Profit, TYPE, Cash_Chk, Defer_Chk, Visa_Chk, Cash_Amount, Visa_Amount, Defer_Amount` [V].
The Excel export of the same screen uses a separate 9-column English/Arabic pair: `Invoice No., Invoice Date, Amount, Discount, Tax, Payment Method, Customer Name, User Name, Total` [V].

### 2.6 `FormReportDailySales` — تقرير المبيعات اليومية / Daily sales report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 50, menu button `buttonItemDailySalesRpt` [V] |
| Class | `Pharmacy.UserInterface.FormReportDailySales`, 33 fields [V] |
| Filters | `dateTimeInputDay` (`?y`), period from/to (`?s`,`?e`), `cmbUser`, `checkBoxXDay/Period` [V] |
| Dataset | `Daily_Sales_DT` (20 fields) [V] |

Item-level: quantity sold minus quantity returned per medicine per user, split into packages/units via `medicine_Type`/`medicine_Units`, `HAVING Qty>0`, three `UNION` branches (sales-only, returns-only, mixed) [V].
Columns: `txt, MedicineName, M_ID, medicine_Type, medicine_Units, All Quantity, Unit, Price, Name (user), Qty` + format strings [V].
`Price` is the purchase-price value of the moved quantity (net of tax computation per line) [V]. Totals: footer total on quantity/price [I].

### 2.7 `ReturnedReport` — تقرير مرتجعات البيع / Returned Sales Invoices Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 82, menu button `ReturnedReport` [V] |
| Class | `Pharmacy.UserInterface.ReturnedReport`, 30 fields [V] |
| Filters | from/to (`?FDate`,`?TDate`), user (`?User_ID`, optional branch `and User_ID=?User_ID`) [V] |
| Dataset | `ReturnedReportDataTable` (35 fields) [V] |

Query joins `returned` → `returned_item` → `billmedical` → `medicine` → `users` for `TYPE='فاتوره مرتجع بيع'`, with package/unit split [V].
Columns: `ID, BaidType, AmountValue, CustomerName, BDate, Name, MedicineName, Parcode, Pakacge, Unit, PurshasePriceWZOUTDiscount, PurshasePrice_unit, BuyBillNum, Num` [V].
Note: a second class `FormReportReturnedSales` also exists in the assembly (its SQL reads the view `returnedsales_report`) but it has **no row in `forms`** and no menu button → dead/legacy screen [V absence + I].

### 2.8 `FormReportPOS` — تقرير نقاط البيع / POS Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 68 (duplicated as 84), menu button `btnPOSReport` [V] |
| Class | `Pharmacy.UserInterface.FormReportPOS`, 24 fields [V] |
| Type | **large window with on-screen labels, no Crystal viewer, no print** [V] |
| Fields | `DTFrom`, `DTTo`, `ChkPOS`, `CmbPOs` (→ `pointofsale.pointofsale_id`), `ChkWithoutPOs`, `btnShow`, `lblTotalSales`, `lblTotalReturn`, `lblNetAmount`, `DISales`, `DIReturnSales`, `DINet` [V] |

Three aggregate queries, one per figure: sales `sum(case when BaidType='آجل' then PaidValue else AmountValue end)` for `POS=?POS`, the same for `returned`, and the same for `POS is null` (invoices with no POS) [V]. The report is three numbers on the form; `lblNetAmount = lblTotalSales - lblTotalReturn` [I].

### 2.9 `FormReportTransactions` — تقرير المعاملات / Transactions Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 89, menu button `btnTransaction` [V] |
| Class | `Pharmacy.UserInterface.FormReportTransactions`, 32 fields [V] |
| Filters | from/to (`?Fdate`,`?Tdate`), user, sale point (`chkSalePoint`, `cmbSalePoint`) [V] |
| Source | view `transaction` (union of `bill` + `returned`, with `pointofsale_Name`, `Name`, `Type`, `Debit`, `Credit`, `B_ID`) [V] |
| Opening balance | `select ifnull(SUM(ifnull(Debit,0)-ifnull(Credit,0)),0) as Balance from transaction where BillDate<?Fdate` → `BeginningBalance` label [V] |
| Dataset | `transactionDataTable` (12 fields): `pointofsale_Name, Name, BillDate, Type, AmountValue, Debit, Credit, B_ID` [V] |

`Debit` = cash+visa `AmountValue`, or `PaidValue` when `BaidType='آجل'` (credit) [V].

### 2.10 `FormReport_Profit` — كل المبيعات خلال فترة / All Sales in period

| | |
|---|---|
| Screen id / menu | `Forms_ID` 53, menu button `buttonItemAllSales` [V] |
| Class | `Pharmacy.UserInterface.FormReport_Profit`, 35 fields [V] |
| Filters | from/to (`?fromDate`,`?ToDate`), user, payment type: `ChkAll`, `ChkCash`, `ChkDebit`, `ChkVisa`, `lblPayType` (`?BaidType`) [V] |

Reads view `getbuyinvoices` (bill `فاتوره بيع` union `returned` `فاتوره مرتجع بيع`) joined to `users`, then appends a totals block built from views `CashSum`, `cashsum_returns`, `DebitSum`, `debitsum_returns`, subtracting returns from sales [V]:

```sql
select ?fromDate, ?ToDate,
       (q1.SumTotal - q2.SumTotal) SumTotal,
       (q1.SumDis   - q2.SumDis)   SumDis,
       (q1.AmountValue - q2.AmountValue) AmountValue
from (select sum(Cash_Amount+Visa_Amount) SumTotal,
             sum((Cash_Amount+Visa_Amount) - ((Cash_Amount+Visa_Amount)*Dis/100)) SumDis, …
      from CashSum where DATE(BillDate) between ?fromDate and ?ToDate) q1_Cash,
     (select … from cashsum_returns where DATE(BillDate) between ?fromDate and ?ToDate) q2_Cash
```

Note the discount math here is `Dis/100` while §2.1 uses `Dis*0.01` — same value, but §2.4's purchase query uses `Dis*0.01*Total` in one column and `Dis*0.01` inside the tax formula, and the tax base differs (§7.2).
Columns: `txt, BillNum, BillDate, TYPE (mapped from `?typeS`/`?typeRS`), BaidType, Total, Dis, AmountValue, CName, Cash_Amount, Visa_Amount, Defer_Amount, Cash_Chk, Defer_Chk, Visa_Chk` [V].
Totals row: the appended 5-column summary (`fromDate, ToDate, SumTotal, SumDis, AmountValue`) printed as the closing line [V query; position at footer I].

### 2.11 `FormReportProfit` — تقرير الأرباح خلال فتره / Profits within period

| | |
|---|---|
| Screen id / menu | `Forms_ID` 57, menu button `btntotalProfitInPeriod` [V] |
| Class | `Pharmacy.UserInterface.FormReportProfit`, 27 fields [V] |
| Filters | from/to only (`?s`,`?e`); message key `Notebookshortcomings_MsgV_SelectDataCorrectly` [V] |
| Type | large window + Crystal viewer [V] |

Profit per medicine = (selling price on the invoice line − average purchase price) × quantity, computed on `billmedical` for `bill.TYPE='فاتوره بيع'` [V]:

```sql
select m.MedicineName, sum(case when bm.medicine_Type='Package'
        then (bm.PurshasePriceWZDiscount - ifnull(bm.Average_Pur,0))*bm.QTY
        else ((bm.PurshasePriceWZDiscount/bm.medicine_Units) - ifnull(bm.Average_Pur,0))*bm.QTY end) profit
from bill b, billmedical bm, medicine m
where b.TYPE='فاتوره بيع' and b.B_ID=bm.BillMedical_B_ID and bm.BillMedical_M_ID=m.M_ID
  and DATE(b.BillfullDateTime) between ?s and ?e
group by bm.BillMedical_M_ID
```

Columns: `txt, MedicineName, Packets, unit, profit` [V]. Note it does **not** subtract returns (unlike §2.12) [V].

### 2.12 `FormReport_InvoiceProfit` — تقرير ربحية الفواتير خلال فترة / Invoices Profits Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 98, menu button `btnInvoiceProfit` [V] |
| Class | `Pharmacy.UserInterface.FormReport_InvoiceProfit`, 30 fields [V] |
| Filters | from/to (`?FromDate`,`?ToDate`), user (`?U_ID_V`, `?users_visible_V`) [V] |
| Source | stored procedure `get_InvoicesProfit(Header_V, FromDate, ToDate, U_ID_V, users_visible_V)` + view `view_returnedbillsprofits` [V] |

Per invoice: `Bill_Num, BillfullDateTime, BaidType, Invoice_Profit (stored on bill), AmountValue, TotalReturn (sum of returned value), Profit = Invoice_Profit − returned profit, UName` [V]. Dataset `InvoicesProfitDataTable` (21 fields) also carries the `S_*` duplicates (`S_Bill_Num`, `S_Invoice_Profit`, `S_NetProfit` …) which is the sub-report/detail pair used by the `.rpt` [I].
`Invoice_Profit` is a **stored column** on `bill` (`double`), written at save time; the procedure corrects it for returns at query time but not for back-dated edits to the invoice itself [V column + I risk].

### 2.13 `FormReportdrugs_statistics` — تقرير الأدوية الأكثر ربيحة خلال فتره / Most profitable drugs

| | |
|---|---|
| Screen id / menu | `Forms_ID` 94, menu button `btn_drug_statistics` [V] |
| Class | `Pharmacy.UserInterface.FormReportdrugs_statistics`, 27 fields [V] |
| Filters | `DTFrom`/`DTTo` (`?FromDate`,`?ToDate`) [V] |
| Source | stored procedure `drugs_profits(FromDate, ToDate, Header_V)` [V] |

Columns [V]: `MedicineName, Type, PacketsNum, AvgPurchase (medicine.PriceWZdiscount), Public_Price (medicine.PriceWZOUTdiscount), sold, Profit, Avg_Sales_Price, Avg_Elmonsrf_Price`; dataset `drugs_statisticsDataTable` (23) adds the `S_*` sub-report copies.
`sold` = Σ`billmedical.QTY`; `Profit` = Σ per line `(PurshasePriceWZDiscount − 0.01·Dis·PurshasePriceWZDiscount − Average_Pur) × QTY` (package) or the unit-equivalent; returns subtracted through a second aggregate (`q2`) [V].

### 2.14 `Returns_Value` — تقرير قيمة المرتجعات / Value of Returns

| | |
|---|---|
| Screen id / menu | `Forms_ID` 93, menu button `btnReturnValue` [V] |
| Class | `Pharmacy.Returns_Value`, 28 fields [V] |
| Filters | `DTIMonth` month picker (`?m`,`?y`), `cmbBillType` (`?type` = `فاتوره مرتجع بيع` or `فاتوره مرتجع شراء`) [V] |
| Message keys | `BillReport_MsgV_selectType`, `FormSales_lblDay` [V] |

Query groups returns of the month into `Cash` (`BaidType in ('نقدى','فيزا')`) and `Debit` (`BaidType='آجل'`) per day [V].
Columns: `type, Month, BillDate, Cash, Debit` (dataset `Returns_ValueDataTable`, 12) [V]. Totals: monthly footer sums [I].

### 2.15 `VisaTransactionsReport` — visa/card transactions

| | |
|---|---|
| Class | `Pharmacy.UserInterface.VisaTransactionsReport`, 27 fields [V] |
| Menu | **no `forms` row and no `formbuttons` row** → opened from another screen or unreachable [V absence + I] |
| Source | procedure `report_visatransactions(FromDate, ToDate, Cond)` → view `view_allinvoiceswithvisa` [V] |
| Columns | `InvNum, InvType, CustomerName, InvDate, TransactionValue` (`VisaTransactions_DTDataTable`, 9 fields) [V] |

### 2.16 `BillReport` — تقرير الفاتورة / Invoice Report (print of one invoice)

| | |
|---|---|
| Screen id / menu | `Forms_ID` 49, menu button `buttonItemInvRpt` (+ `BtnShow` permission) [V] |
| Class | `Pharmacy.BillReport`, 32 fields [V] |
| Type | large window + Crystal viewer + barcode control + picture box (logo) [V] |
| Fields | `txtBillNum` → `bill.Bill_Num` int(11) / `returned.Num` int(11); `cmbBillType` → `bill.TYPE` / `returned.TYPE` varchar(30) with values `فاتوره بيع`, `فاتوره مرتجع بيع`, `فاتوره شراء`, `فاتوره مرتجع شراء`, `فاتوره هالك`; `barCodeCtrl1`, `pictureBox1` [V] |
| Reports | five resource pairs `myReport_En..En4` / `_Ar..Ar4` → one `.rpt` per invoice type [V] |

Per type the SQL differs; for a sales invoice it selects customer, bill header, medicine lines, `Returned` quantity from `returned_item`, `Packets`/`unit`, `Expiredate`, `TotalPrice` [V]. The `فاتوره هالك` (depreciation/damage) branch has a hard-coded English label: `'Depreciation invoice' as TYPE` [V].

---

## 3. Purchase reports

### 3.1 `PurchaseReport` — إجمالى المشتريات خلال فترة / Total Purchases in Period

| | |
|---|---|
| Screen id / menu | `Forms_ID` 80, menu button `PurchaseReport` [V] |
| Class | `Pharmacy.PurchaseReport`, 27 fields (same chrome as §2.1) [V] |
| Report resource | `Pharmacy.Reports.CrystalPurchaseReport.rpt` / `_Ar.rpt` [V] |

Mirror of §2.1 with `bill.TYPE='فاتوره شراء'` and `returned.TYPE='فاتوره مرتجع شراء'`; columns `qdate, TotalA, Disc, taxx, qamount, qreturn` [V]. Difference in the tax formula: `SUM(Tax*0.01*(Total - Dis*0.01))` on the purchase side versus `SUM(Tax*0.01*Total)` on the sales side [V].
Item-level dataset `PurchaseReport_DataTableDataTable` (61 fields) adds `companyName, delegateName, StoreName, CustomerPrice, Discount_Cash, Tax_Cash, Returned, Returnedunit, rowtotal` + string variants [V].

### 3.2 `FormReportTotalPur` — تقرير إجمالى المشتريات / Total Purchases Report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 52, menu button `buttonItemTotalPurRpt` [V] |
| Class | `Pharmacy.UserInterface.FormReportTotalPur`, 35 fields [V] |
| Filters | day (`?m`) / period (`?s`,`?e`), `cmbUser`, **`cmbCompany` + `SBCompany`** → `company.C_ID` through the delegate (`and d.CID=?`), `?De_Name` header [V] |

Branches: invoice with delegate (`delegate.Name` as `CustomerName`, `company.Name` as `CName`) and without (`Bill_D_ID is null`) [V].
Columns: `txt, Bill_Num, BillDate, AmountValue, Dis, Tax, BaidType, CName, CustomerName, Name, Total, Header, PaidValue, RemainValue, Cash/Defer/Visa_Chk, *_Amount` [V].
`PaidValue` is derived at query time: cash/visa → `AmountValue`, credit → `PaidValue` [V]. Totals: footer sums over `AmountValue/Dis/Tax/Total/PaidValue/RemainValue` [I].

### 3.3 `FormReport_ProfitPurchase` — كل المشتريات خلال فترة / All Purchases in period

| | |
|---|---|
| Screen id / menu | `Forms_ID` 54, menu button `buttonItemAllPurchases` [V] |
| Class | `Pharmacy.UserInterface.FormReport_ProfitPurchase`, 35 fields [V] |
| Filters | from/to (`?fromDate`,`?ToDate`), user, `ChkAll/ChkCash/ChkDebit/ChkVisa` [V] |
| Source | view `GetPurchaseInvoice` + views `CashSumPurchase`, `DebitSumPurchase` [V] |

Columns: `txt, TYPE, BillNum, BaidType, AmountValue, BillDate, Dis, Total, Tax, Cash_Amount, Visa_Amount, Defer_Amount, Cash/Defer/Visa_Chk, CName (delegate)` [V].
Totals: cash block (`SumTotal = Σ(Cash+Visa)`, `SumDis = Σ((Cash+Visa)·Dis/100)`) and credit block (`Σ Defer_Amount`, `Σ PaidValue`, `Σ RemainValue`) [V].

### 3.4 `POrderReport` — طباعة أمر الشراء / Print Purchase Order

| | |
|---|---|
| Screen id / menu | `Forms_ID` 81, menu button `POrderReport` (+ `btnShow`) [V] |
| Class | `Pharmacy.POrderReport`, 20 fields [V] |
| Fields | `txtBillNum` → `purchase_bill_order.Purchase_Bill_Order_ID` int(11); `lblNumber` [V] |
| Report resource | `Pharmacy.Reports.CrystalPOrderReport.rpt` / `_Ar.rpt` [V] |

Joins `purchase_bill_order` → `purchase_bill_order_items` → `medicine` (and sub-selects `delegate.Name` by `D_ID`, `users.Name` by `U_ID`) [V].
Columns (dataset `POrderReportDataTable`, 41): `Purchase_Bill_Order_Num, BillDate, OrderTotal, DName, UName, MedicineName, Parcode, Qty, S_Place, Expiration_Date, PurshasePriceWZDiscount, PurshasePriceWZOUTDiscount, Discount_Cash, TaxPer, DisPer, PharWithouttax, PharmaciestPrice, Subtotal` [V].
Totals: order footer total (`OrderTotal`) + per-line `Subtotal` [V columns; row position I].

### 3.5 `FormReportAllcostInStores` — رصيد الصيدلية فى المخازن / Pharmacy balance in stores

| | |
|---|---|
| Screen id / menu | `Forms_ID` 11, menu button `buttonItemRaseedRpt` [V] |
| Class | `Pharmacy.FormReportAllcostInStores`, 29 fields [V] |
| Filters | `cmbStore` + `SWBStore` → `store.S_ID`; `?Cash` caption prefix [V] |
| Type | large window + Crystal viewer; messages `_MsgV_NoBalance`, `_MsgV_SelectStore` [V] |

Aggregates stock value per store from `medicinstoreqtyprice` × `medicine` [V]:

```sql
sum(case when m.Type='Unit' then ms.AllPacketswzQTY*(m.Pricewzoutdiscount/m.PacketsNum)
         else ms.QTY*m.Pricewzoutdiscount end)                    as sum          -- retail value
sum(case when m.Type='Unit' then ms.AllPacketswzQTY*(m.Pricewzdiscount/m.PacketsNum)
         else ms.QTY*m.Pricewzdiscount end)                       as sumPurchase  -- cost value
sum(case when m.Type='Unit' then ms.AllPacketswzQTY*(m.Avg_Elmonsrf_Price/m.PacketsNum)
         else ms.QTY*m.Avg_Elmonsrf_Price end)                    as sumElmonsrf  -- average expense price
```

Columns (dataset `AllCostInStore_DT`, 14): `StoreName, sum, sumPurchase, sumElmonsrf, expecprof, txt` [V]. Totals: one line per store plus a grand total row [I].

---

## 4. Stock & expiry reports

### 4.1 `CurrentMedicen` — مخزون الأدويه الحاليه / Current drugs in stores

| | |
|---|---|
| Screen id / menu | `Forms_ID` 22, menu button `buttonItemCurrentRpt` [V] |
| Class | `Pharmacy.CurrentMedicen`, 34 fields [V] |
| Filters | `cmbStore` → `store.S_ID`; `CmbFormula` → `drugformula.DrugFormula_ID`; `txtMedicine`/`SWBDrug` → `medicine.M_ID`; barcode search `select M_ID,QTY from medicine where Parcode=?Bcode` [V] |
| Dataset | `MedicineStore_DataTable` (28 fields) [V] |

Per `medicinstoreqtyprice` row (one medicine + store + expiry), quantity split by `medicine.Type`/`PacketsNum`, valued at `PriceWZdiscount` (cost) [V]:
Columns: `header, New_Barcode, MedicineName, StoreName, Expirydate, Quantity (packets), Unit, PriceWZOUTdiscount, PriceWZdiscount, TotalPrice (cost value), PacketsNum, CompanyName` [V].

### 4.2 `Expiredate` — الأدوية منتهية الصلاحيه / Expired drugs

| | |
|---|---|
| Screen id / menu | `Forms_ID` 24, menu button `buttonItemExpiredRpt` [V] |
| Class | `Pharmacy.Expiredate`, 25 fields [V] |
| Filter | `cmbStore` filled **only with the store flagged `store.Expired='True'`** (`select StoreName,S_ID from store where Expired='True' …`) [V] |
| Dataset | `ExpireDate_DataTable` (21 fields) [V] |

Lists stock sitting in the "expired" store: `StoreName, MedicineName, ex (DATE_FORMAT(Expirydate,'%m/%Y')), QTY (packets), Unit, Unit Price (medicine.PriceWZOUTdiscount), New_Barcode, Total (retail value of the on-hand quantity)` [V].
The barcode is resolved through `expiration_date` + `newbarcode` on (year, month, M_ID); medicines with no barcode row fall back to `null` [V].
Totals: footer total on `Total` [I]. Message key `Expiredate_MsgV_selectStore` [V].

### 4.3 `FormReportExpiredInPeriod` — الأدويه منتهية الصلاحية خلال فتره / Expired drugs in period

| | |
|---|---|
| Screen id / menu | `Forms_ID` 25, menu button `buttonItemExpiredPeriodRpt` [V] |
| Class | `Pharmacy.FormReportExpiredInPeriod`, 30 fields [V] |
| Filters | `dateTimeInputFrom/To` = **expiry window** (`?s`,`?e` against `medicinstoreqtyprice.Expirydate`), `CmbDelegate` → `delegate.D_ID` (`?D_ID`) [V] |
| Dataset | `ExpiredInPeriod_DT` (19 fields) [V] |

Finds the supplier by matching the stock row's `(M_ID, Expirydate)` back to the purchase line (`billmedical` where `BillMedical_M_ID=q1.M_ID and Expirydate=q1.Expirydate`), then `bill` → `delegate` → `company`; a second `UNION` branch fills the mother company when `medicine.Company_ID is null` [V].
Columns: `Start, End, Delegate Name, Medicine Name, Parcode, Expired Date, Delegate Company, Main Company` [V].

### 4.4 `FormReportStagnant` — الأصناف الراكدة والمتحركة / Items movement (stagnant vs moving)

| | |
|---|---|
| Screen id / menu | `Forms_ID` 26, menu button `buttonItemRakdaRpt` [V] |
| Class | `Pharmacy.FormReportStagnant`, 30 fields [V] |
| Filters | `DTFrom`/`DTTo` (`?s`,`?e`), `cmbDept` → `medicinedepartments.MD_ID` (`?MD_ID`) [V] |
| Dataset | `Stagnant_DT` (19 fields) [V] |

Computes `DATEDIFF(q2.Sell, q1.Purchase) as Days` from `MAX(bill.BillDate)` of the last purchase vs last sale per medicine, and labels the row with whichever invoice type came last (`فاتوره بيع` / `فاتوره شراء`) [V].
Columns: `Days, MedicineName, Parcode, PriceWZOUTdiscount, invoiceType, invoicedate, Total (stock value at retail)` [V]. Totals: footer total on `Total` [I].

### 4.5 `ProductNotMoved` — الأدوية الراكدة / Stagnant drugs

| | |
|---|---|
| Screen id / menu | `Forms_ID` 27, menu button `buttonItemNotMoved` [V] |
| Class | `Pharmacy.UserInterface.ProductNotMoved`, 26 fields [V] |
| Filters | from/to (`?s`,`?e`) [V] |
| Query | medicines with `QTY>0` whose `M_ID` is **not in** the set of `billmedical.BillMedical_M_ID` sold in the period (`bill.TYPE='فاتوره بيع'`) [V] |
| Columns | `txt, MedicineName, Parcode, PriceWZOUTdiscount, Package, Unit, Total` (`Product_NotMovedDataTable`, 17) [V] |

### 4.6 `ProductMovedWeak` — الأدويـه ذات حركة ضعيفة / Drugs with a weak movement

| | |
|---|---|
| Screen id / menu | `Forms_ID` 28, menu button `buttonItemMovedWeak` [V] |
| Class | `Pharmacy.UserInterface.ProductMovedWeak`, 26 fields [V] |
| Query | medicines joined to a per-medicine sales count in the period, `order by m.QTY ASC` [V] |
| Columns | `txt, MedicineName, Package (m.QTY), Unit, cnt (times sold), Parcode, PriceWZOUTdiscount, Total` [V] |

### 4.7 `ItemMovement` — حركة الأصناف / Item movement card

| | |
|---|---|
| Screen id / menu | `Forms_ID` 29, menu button `buttonItemMovement` (+ `btnPrint`) [V] |
| Class | `Pharmacy.UserInterface.ItemMovement`, 22 fields [V] |
| Type | **grid** (`DGVData` DataGridView + `dsGrid` SuperGrid) + `btnPrint` + `btnExportExcel`; no Crystal viewer [V] |
| Filters | `CmbDrug`/`btnSearchM` → `medicine.M_ID`; `DTFrom`/`DTTo` (`?s`,`?e`) [V] |
| Source | view `itemmovement` (medicine ⋈ store ⋈ billmedical ⋈ bill ⋈ customers/users), with `Inv_Type` translated in SQL via `?selllang` / `?purlang` / `?returnSelllang` / `?returnPurlang` / `?returnHaleklang` / `?Convertlang` / `?ConvertStoreslang` / `?settlement` [V] |
| Columns | `MedicineName, D_DName (supplier/customer), NUM (invoice no), Inv_Type, Qty, Unit, price, Date, Expiry, StoreName, UName` (`ItemMovementDataTable`, 15 fields with Arabic column names `أسم_الدواء`, `أسم_المورد / العميل`, `نوع_الفاتورة`, `الكميـة`, `السعر`, `تاريخ_الفاتورة`) [V] |

### 4.8 `MinimumNeeds` — كميات الأدويه المنتهيه / Finished (minimum-need) drugs

| | |
|---|---|
| Screen id / menu | `Forms_ID` 23, menu button `buttonItemFinishedRpt` [V] |
| Class | `Pharmacy.MinimumNeeds`, 37 fields [V] |
| Filters | medicine by name (`cmbMedicine` like `?s`), barcode (`buttonX1` → `?Bcode`), period from/to, `SWBStatus` (two calculation modes), `SWBPeriod` [V] |
| Dataset | `MinNeed_DataTable` (15 fields) [V] |

Two formulas verified in the SQL:
- mode A (sales-rate): `MinimumNeed = max(0, count(months_sold)/Months − QTY)`, with `Months = (YEAR(max)−YEAR(min))*12 + (MONTH(max)−MONTH(min)) + 1` over the sales history [V];
- mode B (static limit): `select QTY as Curr, MedicineName, (LimitDemand − QTY) as MinimumNeed from medicine where M_ID=?MedicineName and QTY<LimitDemand` [V].
Columns: `txt, MedicineName, Curr, MinimumNeed` [V]. This screen reads `medicine.QTY` / `medicine.AllPacketswzQTY`, i.e. the global per-medicine quantity, not the per-store quantity [V].

### 4.9 `ConvertBetweenReport` — تقرير التحويل بين المخازن / Convert between stores report

| | |
|---|---|
| Screen id / menu | `Forms_ID` 73, menu button `ConvertBetweenReport` [V] |
| Class | `Pharmacy.ConvertBetweenReport`, 27 fields [V] |
| Filters | from/to (`?FDate`,`?TDate`) [V] |
| Source | `convert_between_store` ⋈ `store` ⋈ `medicine`; target store name via sub-select on `CBS_To_Store` [V] |
| Columns | `StoreName (from), ST_Name (to), MedicineName, CBS_Exp_Date, CBS_Date, CBS_Pricewzdiscount, CBS_Pricewzoutdiscount, Qty` (`ConvertBetweenReportDataTable`, 25) [V] |

### 4.10 `ConvertStoreExpiredReport` — تقرير التحويل إلى مخزن منتهى الصلاحية / Transfer to expired store

| | |
|---|---|
| Screen id / menu | `Forms_ID` 74, menu button `ConvertStoreExpiredReport` [V] |
| Class | `Pharmacy.ConvertStoreExpiredReport`, 27 fields [V] |
| Source | `convert_store_expired` ⋈ `store` ⋈ `medicine`, `DATE(CSE_Date) between ?FDate and ?TDate` [V] |
| Columns | `StoreName, ST_Name (CSE_ToStore), MedicineName, CSE_ExDate, CSE_Date, CSE_Pricewzdiscount, CSE_Pricewzoutdiscount, CSE_Qty` (`ConvertStoreExpiredReportDataTable`, 23) [V] |

### 4.11 `ReportFormSettlement` — stock settlement (جرد / تسوية)

| | |
|---|---|
| Class | `Pharmacy.ReportsForms.ReportFormSettlement`, 26 fields [V] |
| Menu | no `forms` row found → reachable only from another screen [V absence + I] |
| Source | procedure `ReportSettlementDetails(FDate_V, TDate_V)` over `settlement`, `settlement_details`, `store`, `medicine`, `medicinedepartments` [V] |
| Columns | `SetNumber, SetDate, Description, StoreName, DepartmentNamne, MedicineName, Expirydate, CurrQty, SetQty, UserName, MedicineType` (`StoreSettlement_DTDataTable`, 15) [V] |

The procedure computes the adjustment sign from package vs unit quantities (`SetDet_AllQty_With_Unit − SetDet_Settlement_AllQty_With_Unit`, negated when only the settlement quantity is set) [V]. This is the only stock-count/settlement path in the report layer; the entry screen (`StoreSettlement`, 78 fields) is a data-entry screen, not a report [V].

### 4.12 `BeginingBalances` — الأرصدة الإفتتاحية للأدوية / Opening balances

`Forms_ID` 75, permissions `Open/Add/Save/Update/Delete` [V]. Data-entry grid over `beginig_balance` (`B_B_M_ID`, `B_B_QtyPackage`, `B_B_QtyUnit`, `B_B_Expiration` date, `B_B_StoreID`) [V]. It feeds stock valuation and expiry reports, so it belongs in this chunk as an input, not a report [I].

---

## 5. Report register for this chunk

"Display" is how the result reaches the user. All Crystal reports are shown in an embedded viewer inside an MDI child window, can be re-opened in the `FullScreenReport` popup, and can be printed or exported to `.xls`/`.PDF` **[V]**; the last column marks where the totals sit.

| # | Arabic name | English name | Screen (`Form_Name`) | Forms_ID | Source object | Columns | Totals | Display |
|---|---|---|---|---|---|---|---|---|
| 1 | إجمالى المبيعات خلال فترة | Total Sales in Period | `SellReport` | 79 | inline SQL on `bill`+`returned`, per day | 6 (+net) | footer grand total + net-actual line [I] | Crystal viewer / print / xls / pdf |
| 2 | تقرير إجمالى المبيعات باليوم | Daily Sales Report | `SellDetailsReport` | 92 | inline SQL, sales−returns per day | 4 | footer [I] | Crystal viewer |
| 3 | تقرير فواتير المبيعات | All Sales Invoices | `AllSalesInvoicesReport` | 91 | 4-way UNION on `billmedical` | 26 | per-invoice + footer [I] | Crystal viewer |
| 4 | تقرير أجمالى مبيعات | Total Sales Report | `FormReportTotalSales` | 51 | day / period UNION, `?txt` header | 11 | footer [I] | Crystal viewer |
| 5 | تقرير مبيعات إجمالى فى الساعة | Total sales per hour | `FormReportTotalSalesTime` | 56 | 4-way UNION on `BillfullDateTime` | 20 | footer [I] | Crystal viewer |
| 6 | تقرير المبيعات اليومية | Daily sales report | `FormReportDailySales` | 50 | per medicine qty − returns | 10 | footer [I] | Crystal viewer |
| 7 | تقرير مرتجعات البيع | Returned Sales Invoices Report | `ReturnedReport` | 82 | `returned`+`returned_item` | 14 | footer [I] | Crystal viewer |
| 8 | تقرير نقاط البيع | POS Report | `FormReportPOS` | 68 / 84 | 3 aggregate queries | 3 figures | on-screen labels, no print | labels (no grid) |
| 9 | تقرير المعاملات | Transactions Report | `FormReportTransactions` | 89 | view `transaction` | 7 + opening balance | opening balance + footer [I] | Crystal viewer |
| 10 | كل المبيعات خلال فترة | All Sales in period | `FormReport_Profit` | 53 | view `getbuyinvoices` + cash/debit sums | 15 | appended 5-column summary [V] | Crystal viewer |
| 11 | تقرير الأرباح خلال فتره | Profits within period | `FormReportProfit` | 57 | profit per medicine | 4 | footer [I] | Crystal viewer |
| 12 | تقرير ربحية الفواتير خلال فترة | Invoices Profits Report | `FormReport_InvoiceProfit` | 98 | proc `get_InvoicesProfit` | 8 (+sub) | footer [I] | Crystal viewer |
| 13 | تقرير الأدوية الأكثر ربيحة خلال فتره | Most profitable drugs | `FormReportdrugs_statistics` | 94 | proc `drugs_profits` | 9 (+sub) | footer [I] | Crystal viewer |
| 14 | تقرير قيمة المرتجعات | Value of Returns | `Returns_Value` | 93 | `returned` by month | 5 | monthly footer [I] | Crystal viewer |
| 15 | (card transactions) | Visa transactions | `VisaTransactionsReport` | — | proc `report_visatransactions` | 5 | footer [I] | Crystal viewer |
| 16 | تقرير الفاتورة | Invoice Report | `BillReport` | 49 | per-type inline SQL | 20+ per type | invoice footer [I] | viewer + barcode + logo |
| 17 | إجمالى المشتريات خلال فترة | Total Purchases in Period | `PurchaseReport` | 80 | inline SQL on `bill`+`returned` | 6 | footer [I] | Crystal viewer |
| 18 | تقرير إجمالى المشتريات | Total Purchases Report | `FormReportTotalPur` | 52 | day / period, company filter | 16 | footer [I] | Crystal viewer |
| 19 | كل المشتريات خلال فترة | All Purchases in period | `FormReport_ProfitPurchase` | 54 | view `GetPurchaseInvoice` + cash/debit | 16 | two summary blocks [V] | Crystal viewer |
| 20 | طباعة أمر الشراء | Print Purchase Order | `POrderReport` | 81 | `purchase_bill_order`(+items) | 18 | order total [V] | Crystal viewer |
| 21 | رصيد الصيدلية فى المخازن | Pharmacy balance in stores | `FormReportAllcostInStores` | 11 | `medicinstoreqtyprice`×`medicine` | 5 | grand total [I] | Crystal viewer |
| 22 | مخزون الأدويه الحاليه | Current drugs in stores | `CurrentMedicen` | 22 | `medicinstoreqtyprice`×`store`×`medicine` | 11 | footer [I] | Crystal viewer |
| 23 | الأدوية منتهية الصلاحيه | Expired drugs | `Expiredate` | 24 | expired store stock | 8 | footer total [I] | Crystal viewer |
| 24 | الأدويه منتهية الصلاحية خلال فتره | Expired drugs in period | `FormReportExpiredInPeriod` | 25 | expiry window + supplier trace | 8 | footer [I] | Crystal viewer |
| 25 | الأصناف الراكدة والمتحركة | Items Movement | `FormReportStagnant` | 26 | last buy vs last sell | 7 | footer total [I] | Crystal viewer |
| 26 | الأدوية الراكدة | Stagnant drugs | `ProductNotMoved` | 27 | no sales in period, `QTY>0` | 7 | footer [I] | Crystal viewer |
| 27 | الأدويـه ذات حركة ضعيفة | Drugs with a weak movement | `ProductMovedWeak` | 28 | sales count, `order by QTY` | 8 | footer [I] | Crystal viewer |
| 28 | حركة الأصناف | Item movement | `ItemMovement` | 29 | view `itemmovement` | 11 | none (grid) | grid + print + xls |
| 29 | كميات الأدويه المنتهيه | Finished Drugs | `MinimumNeeds` | 23 | sales-rate or `LimitDemand` | 4 | none [I] | Crystal viewer |
| 30 | تقرير التحويل بين المخازن | Convert between Stores Report | `ConvertBetweenReport` | 73 | `convert_between_store` | 8 | footer [I] | Crystal viewer |
| 31 | تقرير التحويل إلى مخزن منتهى الصلاحية | Convert to Expired Store Report | `ConvertStoreExpiredReport` | 74 | `convert_store_expired` | 8 | footer [I] | Crystal viewer |
| 32 | (stock settlement) | Settlement | `ReportFormSettlement` | — | proc `ReportSettlementDetails` | 11 | footer [I] | Crystal viewer |

Screens that exist in the assembly but are **not** in the menu registry: `FormReportReturnedSales`, `VisaTransactionsReport`, `ReportFormSettlement`, plus every `Cached*` wrapper (a second copy of each Crystal report class used for the full-screen viewer) **[V]**.

Report e-mailing: `SendingReports` (`Forms_ID` unlisted, 35 fields) writes `sending_reports_master` (SMTP from/to/subject/body/language), `sending_reports_details` (`SRD_ReportName`, `SRD_Period`, `SRD_DateToSend`, `SRD_FormID`) and `sending_reports_schedule` (`SRS_SendingDate`, `SRS_IS_Sent`); the shipped log confirms a report of type تقرير التحويل بين المخازن was e-mailed repeatedly in 2017 **[V]**. Any report in the register can therefore be delivered on a schedule by e-mail without the user opening the screen **[I from the three tables + `SendingReports` form]**.

---

## 6. Data model behind these reports (column → type)

Only the tables this chunk reads. All types copied from `PharmaCareDB.sql` **[V]**.

**`bill`** (29 columns) — one row per sales invoice, purchase invoice, or return-header of type `فاتوره هالك`:
`B_ID` int(11) AI · `Bill_Cust_ID` int(11) · `BaidType` varchar(20) (`نقدى` cash / `آجل` credit / `فيزا` card) · `TYPE` varchar(30) (`فاتوره بيع`, `فاتوره شراء`, `فاتوره مرتجع بيع`, `فاتوره مرتجع شراء`, `فاتوره هالك`) · `Cash_Chk` bit(1) · `Defer_Chk` bit(1) · `Visa_Chk` bit(1) · `Cash_Amount` double · `Visa_Amount` double · `Defer_Amount` double · `AmountValue` decimal(30,3) · `PaidValue` decimal(12,3) · `RemainValue` decimal(12,3) · `BillDate` datetime · `AllowedPeriod` varchar(45) · `Notes` varchar(5000) · `Bill_D_ID` int(11) (delegate) · `Bill_Num` int(11) · `Customer_Bill_Number` varchar(45) · `Dis` decimal(30,3) (**percent**) · `Tax` decimal(30,3) (**percent**) · `Total` decimal(30,3) · `User_ID` int(11) · `Order_ID` int(11) · `cus_paid` decimal(12,3) · `cus_remain` decimal(12,3) · `BillfullDateTime` datetime · `POS` int(11) · `Invoice_Profit` double.
Indexes: PK `B_ID`, `Bill_Cust_ID`, `Bill_D_ID`, `User_ID` — **no index on `BillDate`, `Bill_Num`, `TYPE` or `POS`**.

**`billmedical`** (23) — invoice lines: `BM_ID` int AI · `BillMedical_M_ID` int · `QTY` int (**base units**) · `BillMedical_B_ID` int · `S_ID` int · `S_Place` varchar(45) · `S_Shelf` varchar(45) · `Expiredate` date · `PurshasePriceWZDiscount` decimal(30,3) · `PurshasePriceWZOUTDiscount` decimal(30,3) · `Returned_B_ID` int · `AllOrPart` varchar(45) · `Returned_Count` int · `Discount_Cash` decimal(30,3) · `Tax_Cash` decimal(30,3) · `TaxPer` decimal(12,3) · `DisPer` decimal(12,3) · `PharWithouttax` decimal(12,3) · `PharmaciestPrice` decimal(12,3) · `Total` decimal(12,3) · `medicine_Type` varchar(15) · `medicine_Units` int(11) · `Average_Pur` double.

**`returned`** (21) / **`returned_item`** (6): return header `ID` int AI, `Bill_Cust_ID`, `BaidType` varchar(20), `TYPE` varchar(30), `Return_Cash_Amount` double, `Return_Visa_Amount` double, `AmountValue` decimal(30,3), `PaidValue`, `RemainValue`, `BillDate` **date**, `Bill_D_ID`, `Num` int, `BuyBillNum` int, `QTY` int, `Main_Bill` int, `Price` decimal(12,3), `U_ID`, `cus_paid`, `cus_remain`, `POS`, `BillfullDateTime` datetime; lines `Returned_Item_ID` int AI, `Returned_ID`, `BM_ID`, `QTY`, `medicine_Type` varchar(15), `medicine_Units` int.

**`medicine`** (37): `M_ID` int AI · `MedicineName` varchar(100) · `Parcode` varchar(45) · `Type` varchar(45) (`Package`/`Unit`) · `Medicine_MD_ID` int · `PacketsNum` int · `QTY` int (**global on-hand in units**) · `PriceWZdiscount` decimal(12,3) (cost) · `PriceWZOUTdiscount` decimal(12,3) (retail) · `AllPacketswzQTY` int · `AvgDis` · `Company_ID` int · `LimitDemand` int · `Avg_Sales_Price` decimal(12,3) · `Avg_Elmonsrf_Price` decimal(12,3) · `Sales_QTY` int · `tax_per` double.

**`medicinstoreqtyprice`** (8) — the real stock ledger: `MSE` int AI · `M_ID` int · `S_ID` int · `QTY` int (packets) · `Pricewzdiscount` decimal(12,3) · `Pricewzoutdiscount` decimal(12,3) · `Expirydate` date · `AllPacketswzQTY` int. PK `MSE`; keys on `M_ID`, `S_ID`; **no unique key on (M_ID, S_ID, Expirydate)** [V].

**`store`** (15): `S_ID` int AI · `StoreName` varchar(50) · `Type` varchar(20) · `Expired` varchar(5) (`'True'` marks the quarantine/expired store) · `SalePoint` bit(1) · `SDefault` bit(1) · `store_visible` bit(1) · `store_Recycle` int.
**`company`** (12): `C_ID`, `Name`, `Type`, `company_visible`, `company_Recycle`. **`delegate`** (14): `D_ID`, `Name`, `CID` (→ company), `D_Discount` double. **`customers`** (18): `Cust_ID`, `CustomerName`, `C_Discount`, `LimitedCredit`, `customers_visible`. **`users`** (9): `U_ID`, `Name`, `Password`, `UG_ID`, `users_visible`, `POS`. **`pointofsale`** (9): `pointofsale_id`, `pointofsale_Name`, `pointofsale_Status`, `pointofsale_StoreID`.
**`convert_between_store`** (9): `CBS_ID`, `CBS_From_Store`, `CBS_To_Store`, `CBS_To_Medicine`, `CBS_Exp_Date` date, `CBS_Date` datetime, `CBS_Pricewzdiscount` double, `CBS_Pricewzoutdiscount` double, `CBS_AllPacketswzQTY` int.
**`convert_store_expired`** (9): `CSE_ID`, `CSE_FromStore`, `CSE_ToStore`, `CSE_MedicienID`, `CSE_Qty`, `CSE_Date`, `CSE_ExDate`, `CSE_Pricewzdiscount`, `CSE_Pricewzoutdiscount`.
**`settlement`** (6) / **`settlement_details`** (12): `Set_ID`, `Set_Num`, `Set_SerialNum`, `Set_Date`, `Set_Description`, `Set_UserID`; `SetDet_*` with `PackageQty`, `UnitQty`, `AllQty_With_Unit` and their `_Settlement_` twins (all double).
**`expiration_date`** (3): `Expiration_Date_ID`, `E_Date` datetime, `Num` int (serial number of the expiry month) — used with `newbarcode` (`New_Barcode`, `M_ID`, `E_Date`) to print month-specific barcodes.
**`beginig_balance`** (6): `B_B_ID`, `B_B_M_ID`, `B_B_QtyPackage`, `B_B_QtyUnit`, `B_B_Expiration` date, `B_B_StoreID`.
**`purchase_bill_order`** / **`purchase_bill_order_items`**: order header `Purchase_Bill_Order_ID`, `Bill_Num`, `BillDate`, `D_ID`, `U_ID`, `Total`; items `Drug_ID`, `Qty`, `S_ID`, `S_Place`, `S_Shelf`, `Expiration_Date`, `PurshasePriceWZDiscount`, `PurshasePriceWZOUTDiscount`, `Discount_Cash`, `Tax_Cash`, `TaxPer`, `DisPer`, `PharWithouttax`, `PharmaciestPrice`, `Total`.
**`sales_bill_order`** / **`sales_bill_order_items`**: `Bill_Order_Num`, `Bill_Cust_ID`, `AmountValue`, `BillDate`, `Main_Bill_ID`, `User_ID`; items `BillMedical_M_ID`, `QTY`, `BillMedical_B_ID`, `Expiredate`, `S_ID`, prices.

### 6.1 Views used by these reports (46 views exist, these are the report ones) **[V]**

| View | Purpose | Definition shape |
|---|---|---|
| `cashsum` | cash+visa sales | `bill` where (`Cash_Chk=1` or `Visa_Chk=1`) and `TYPE='فاتوره بيع'` |
| `cashsumpurchase` | **cash+visa purchases** | `bill` where **`Defer_Chk=1`** and `TYPE='فاتوره شراء'` ← filter does not match the name |
| `debitsum` | credit sales | `bill` where `Defer_Chk=1` and `TYPE='فاتوره بيع'` |
| `debitsumpurchase` | credit purchases | `bill` where `Defer_Chk=1` and `TYPE='فاتوره شراء'` |
| `cashsum_returns` / `debitsum_returns` | the same for `returned` | |
| `getbuyinvoices` | sales + sales returns in one list | `bill` `فاتوره بيع` UNION ALL `returned` `فاتوره مرتجع بيع` |
| `getpurchaseinvoice` | purchases + purchase returns | `bill` `فاتوره شراء` (+ delegate name) |
| `itemmovement` | item card | `medicine`⋈`store`⋈`billmedical`⋈`bill`⋈`customers`⋈`users` |
| `returnedsales_report` | sales returns detail | `returned`⋈`returned_item`⋈`users`⋈`billmedical`⋈`medicine` |
| `totalsales_customer` / `totalsales_nocustomer` | sales list split by customer presence | |
| `select_expiredate` | expiry list with barcode | `store`⋈`medicinstoreqtyprice`⋈`medicine`⋈`select_newbarcode_all` |
| `select_expirationdrug` | expiry list in Arabic aliases (`المخــزن`, `تاريخ الصلاحية`, `الكميـه`) | `medicinstoreqtyprice` where `store.SalePoint=1`, `store.Expired<>'True'`, `QTY>0` |
| `select_purdetails` | purchase invoice detail with Arabic aliases | `bill`⋈`billmedical`⋈`delegate`⋈`medicine`⋈`store`⋈`newbarcode`⋈`expiration_date` |
| `profit_returnedprofit_frombills`, `view_returnedbillsprofits` | profit and returned profit per invoice | `bill.Invoice_Profit` and per-line `(PurshasePriceWZDiscount − 0.01·Dis·PurshasePriceWZDiscount − Average_Pur)·QTY` |
| `view_allinvoiceswithvisa` / `..._purchase` | card transactions | `bill` where `Visa_Chk=1` UNION `returned` where `BaidType='فيزا'` |
| `transaction` | ledger | `bill` UNION ALL `returned` with `Debit`/`Credit` |
| `select_missing` | next free expiry serial | `expiration_date` self-join |

---

## 7. Findings that matter for the new program

### 7.1 Accounting is partly derived, partly stored — and the two disagree
- `bill.Total`, `AmountValue`, `PaidValue`, `RemainValue` and `Invoice_Profit` are **stored** per invoice and written at save time **[V]**.
- The report layer recomputes on the fly: `SellReport` subtracts returns, `get_InvoicesProfit` corrects `Invoice_Profit` by returned profit, but `FormReportProfit` (profits within period) **ignores returns entirely** and `FormReport_ProfitPurchase` reads a stored-return view **[V]**. A back-dated return therefore changes one profit report and not the other.
- Net effect: the same business question ("profit in March") has different answers depending on which screen is opened. This is exactly the "stored totals that break on delete/backdated edit" problem the new design must remove.

### 7.2 Discount and tax maths are not consistent across reports
- `Dis` and `Tax` on `bill` are **percentages** stored in `decimal(30,3)` **[V from the SQL arithmetic]**.
- `SellReport`: `SUM(Dis*0.01*Total)`; `PurchaseReport`: `SUM(Dis*0.01*Total)` but tax on `SUM(Tax*0.01*(Total − Dis*0.01))`; `FormReport_Profit`: `(Cash+Visa)*Dis/100`; `FormReportTotalPur` derives `PaidValue` from `BaidType` instead of using `bill.PaidValue` **[V]**. Four different readings of the same two columns.

### 7.3 Every report is a full scan
- Not one of these tables has an index on a date column (`bill`, `returned`, `medicinstoreqtyprice`) and every query wraps the column: `DATE(bill.BillDate) between …`, `DATE(returned.BillDate)`, `DATE(b.BillfullDateTime)` **[V]**. On a multi-year pharmacy this is the main reason report screens are slow; the fix is a plain range predicate plus an index.
- The multi-branch filters (`users_visible`, `store_visible`, `company_visible`, `department_visible`, `delegate_visible`) are `bit(1)` soft-hide flags, not row-level security **[V]**.

### 7.4 No referential integrity at all
- 0 foreign keys in 117 tables; invoice type, payment type and store/drug references are free text or loose ints (`Bill_Cust_ID`, `Bill_D_ID`, `POS`, `M_ID`, `S_ID`) with no constraint **[V]**.
- The five invoice types are Arabic literals repeated in ~30 SQL statements and in the views **[V]**: `فاتوره بيع`, `فاتوره شراء`, `فاتوره مرتجع بيع`, `فاتوره مرتجع شراء`, `فاتوره هالك`.
- One branch even hard-codes an English label into a report row: `'Depreciation invoice' as TYPE` in `BillReport` **[V]**.

### 7.5 Package/unit arithmetic is denormalised into every line
- `billmedical.medicine_Type` + `medicine_Units` are copies of the medicine's `Type` + `PacketsNum` at invoice time; stock (`medicinstoreqtyprice`) uses the *current* `medicine.Type`/`PacketsNum` instead **[V]**. Reports then mix the two: `QTY DIV medicine_Units` (line copy) for sales, `AllPacketswzQTY DIV m.PacketsNum` (current) for stock.
- Consequence: changing a medicine from Unit to Package reinterprets old stock rows. `medicine_Units = 0` would raise a division error; nothing prevents it **[I]**.

### 7.6 Report scratch tables sit in the production schema, with wrong types
`halek`, `medicine_dep`, `purchasebillorder`, `minneed_count`, `minneed_month`, `qtycount_sales`, `qtycount_sales_result`, `ri_bm_id`, `credit_internalquery`, `debit_internalquery`, `tmp` are all declared with `tinyint(4) NOT NULL` columns (e.g. `halek.QTY` is `tinyint`) — placeholders created by a designer, unusable as real tables **[V]**. `purchasebillorder` even has Arabic column names (`رقم طلب فاتورة الشراء`, `أسم المتعامل معه`) **[V]**. They must not be carried into a new schema.

### 7.7 Known view bug worth fixing in the new design
`cashsumpurchase` filters `Defer_Chk = 1` (credit) although its name, its columns (`Cash_Amount`, `Visa_Amount`, `Defer_Amount`) and its consumer (`FormReport_ProfitPurchase`'s cash block) all mean cash/card purchases — a copy of `debitsumpurchase`. `cashsum` correctly filters `Cash_Chk=1 OR Visa_Chk=1` **[V]**. Any "cash purchases" figure produced today by that block is therefore a credit figure.

### 7.8 Three different expiry sources
1. `billmedical.Expiredate` — the expiry printed on the purchase line;
2. `medicinstoreqtyprice.Expirydate` — the expiry of the stock bucket;
3. `expiration_date.E_Date` + `newbarcode` — the month serial used for barcodes **[V]**.
They are reconciled only by `(M_ID, YEAR, MONTH)` (`ExpiredInPeriod`, `CurrentMedicen`, `Expiredate`) **[V]**, so a medicine with two batches expiring in the same month loses the distinction. A single `stock_batch` table (medicine, store, expiry, qty, cost) would replace all three.

### 7.9 Reports double as data-entry screens
`BeginingBalances` (opening stock) and `ConvertExpiredToStore` sit in the same report menu as read-only reports and hold Save/Update/Delete permissions **[V]**. For the new program, separating "reports" from "stock movements" would prevent a report screen from silently changing stock.

### 7.10 Legacy weight
- 288 types in `Pharmacy.Reports`, of which **half are `Cached*` duplicates** of the same Crystal wrappers, plus 46 embedded `.rpt` files shipped in both `Pharmacy.Reports.*` and `Reports.*` names **[V]**. Three screens (`FormReportReturnedSales`, `VisaTransactionsReport`, `ReportFormSettlement`) are unreachable from the menu **[V]**. None of this needs to be reproduced; one report engine with parameterised definitions is enough.

---

## 8. Coverage, method limits and gaps

**Covered (verified screen-by-screen above):** 16 sales-side reports/screens, 5 purchase-side, 11 stock/expiry screens plus opening balances and stock settlement — 32 report screens in total, each with its control list, its SQL (or the procedure/view it calls), its column list and its permission button.

**Not covered here (other chunks):** customer/delegate account reports (`FormReportCustomer*`, `CusAndDele*`, `Debt`, `credit`), treasury (`FormReportTreasury*`, `Cheques_Report`), user logs, employee/company/department/pharmacy-directory reports, the invoice entry screens (`FormSales`, `PurBill`, `ReturnedBuy2`, `Returnedsale`, `ReturnedHalek`) and the schema/master-data analysis.

**Method limits:**
1. `Languages/*.lang` (English-LTR, French-LTR, العربية-RTL) are **encrypted blobs** (256 distinct byte values, no readable strings, no zip/gzip header). Exact Arabic/English captions and message texts therefore come from the DB `forms` table and from the lang **key names** recovered out of the assembly (e.g. `SellReport_TotalA`, `FormReportPOS_lblNetAmount`), not from the language files themselves.
2. The 46 `.rpt` files are embedded binaries and were not opened, so column **order**, grouping levels, fonts and the exact position of each totals band are inferred from the dataset field order (`columnX`, then `columnXstring` = the formatted/printed twin) and from the trailing summary blocks in the SQL. Everything marked [I] in the totals columns falls here.
3. The application was not executed (Windows-only trial build); screen *type* is derived from the control inventory (viewer vs grid vs labels) and from the existence of `FullScreenReport` for the popup view.
4. `data/pharmacy/*.frm` in the shipped folder contain `select 1 AS …` placeholders for the views (the real definitions are in the `.sql` dump), so the dump was used as the schema source of truth.

**What a follow-up pass should check before the blueprint is frozen:** the actual totals-band layout of the six money reports (`SellReport`, `PurchaseReport`, `FormReportTotalSales`, `FormReportTotalPur`, `FormReport_Profit`, `FormReport_ProfitPurchase`) by opening the `.rpt` in Crystal or by running the trial against sample data, and whether `bill.Invoice_Profit` is recomputed when an invoice is edited (the save path lives in the invoice screens, outside this chunk).

