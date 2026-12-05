# TITAN.W1 data schema (DB / DBI files)

Method: read-only static inspection of scratch copies (sparse checkout of TITAN.W1), byte-level probing of the .phy files, strings from Phye.exe. Nothing modified. Tags: **[V]** verified from the bytes in the repo, **[I]** inferred.

## 1. Big finding: the repo holds a template/empty database, not live business data
- **[V]** `tar.phy` is byte-identical to `Files/DB/egypt.phar.phy` (cmp shows 0 differences). It is the shipped Egyptian drug master list, not a pharmacy's own stock.
- **[V]** `customers.w.phy` (4,710,000 B) is all zero bytes: 30,000 empty slots.
- **[V]** `salesfull.phy` (49,850,000 B): 50,000 slots x 997 B, only 1 slot has a few non-zero bytes (slot 0).
- **[V]** `pruchworld.phy` (26,170,000 B): 10,000 slots x 2617 B, only 5 non-zero bytes in total (all in slot 0).
- **[V]** `ShogUser.phy`: 98 records, only 2 named users (see 4).
- So there are **no real customers, sales, purchases or balances to extract** from this folder. Only the layouts can be recovered. The live DB is presumably on the client machine and the app backs up to `\Labirdo\Titan3-Backup\Daily\` **[I]** (path string in Phye.exe).

## 2. File inventory (Files/DBI, Files/DB)
| File | Size | Stride x slots | Status |
|---|---|---|---|
| DBI/tar.phy | 27,392,000 | 856 x 32,000 **[V]** | Item master. 18,099 slots have a name. |
| DB/egypt.phar.phy | 27,392,000 | same, identical to tar.phy **[V]** | Country master list |
| DB/egypt.cosmo.phy | 17,120,000 | 856 x 20,000 **[V]** | Cosmetics list, same layout **[I]** |
| DB/bahrein, oman, sudan .phar.phy | 25,680,000 | 856 x 30,000 **[V size]** | Same layout **[I]** |
| DB/saudia.phar.phy | 27,392,000 | 856 x 32,000 | **[V size]** |
| DB/iraq.phar, yaman.phar, drugsiraq, drugsyamen .phy | 17,120,000 | 856 x 20,000 | **[V size]** |
| DB/empty.tar.phy | 25,680,000 | 856 x 30,000 | Blank template for a new install **[I]** |
| DBI/customers.w.phy | 4,710,000 | 157 x 30,000 **[I]** | Customers ("Amil"/Names). Stride is a divisor guess (also 314/471/942 fit); all zero, cannot be verified. |
| DBI/salesfull.phy | 49,850,000 | 997 x 50,000 **[I]** (1994 also divides) | Sales lines |
| DBI/pruchworld.phy | 26,170,000 | 2617 x 10,000 **[I]** (other divisors fit) | Purchases. Renamed from `pruchfull.phy`: a migration removed the serial column and added a supplier invoice number ("tawreed number") as chars **[V]** (string in Phye.exe). |
| DBI/ShogUser.phy | 54,586 | 557 x 98 **[V]** | Users |
| DBI/MRDINFO.phy | 1,279,928 | 806 x 1,588 **[V size]**, 4 used | Record-info file, purpose unclear (name starts with a 1-byte length prefix + CP1256 text, doubles inside) |
| DBI/PI3.phy | 2,767 | n/a | Printer/setting text file ("No Printers", label "الاسم") **[V]** |
| DBI/titanver.phy | 4 | n/a | Contains `351\n` = version number. `db-date.txt` = `2026-09-02351` + LF **[V]** |
| DB/LocalHelp.phy | 41,642 | n/a | Help text **[I]** |
| DB/AvoidPreg.ebw, DisList.ebw, GN.ebw | 128 KB / 128 KB / 256 KB | 128 KB-page files | See 6. |

## 3. tar.phy item record, stride 856, CP1256
Occupied-byte map over all 32,000 slots **[V]**:
| Offset | Len | Content |
|---|---|---|
| 0-129 | 130 | **Name block**: English trade name + size/form (e.g. `AMOXYCILLIN 500MG 12CAPS.ADCO`) then Arabic name (e.g. `اموكسيسيللين ادكو 500مجم 12كبس`), space padded. Fixed-width text, no length byte **[V]** |
| 131-153 | 3x(7) | Three small binary blocks at 131-137, 139-145, 147-153 (look like 7-byte packed values/codes, e.g. `54 56 08 ...`) **[V present, I meaning]** |
| 196 | 1 | small code byte (value 1) **[V]** |
| 208-211, 224-227 | 4+4 | binary numbers (e.g. `10 41`, `e8 40`): look like Single/Double fragments of price fields: public price and a second price (both equal in sample) **[I]** |
| 234-236, 238, 244-247, 264-265 | | more numeric/flag bytes (e.g. 0x80 0x3f 0x01 = Single 1.0, unit counts, `0x0c`=12 pack size matching "12CAPS") **[I]** |
| 780-781, 786, 788 | | flag bytes (value 0x19 at 786) **[V present]** |
| 796-853 | 58 | **Class/ATC-like text** in English, e.g. `PENICILLINS.MONOCOMPONENT` **[V]** |
- **Conflict with sibling facts**: the sibling worker reported trade name +610, Arabic +650, company code +680, active ingredient +700, classification +550. In this repo's tar.phy (and its identical copy egypt.phar.phy) the name is at **+0** and the class text is at **+796**, with nothing populated near 550-780 except two flag bytes. Either the sibling read a different file/version (live DB from another source, a later schema) or mis-set the offsets. I could not reproduce +610/+650/+680/+700 on the repo files. Treat the sibling offsets as **unverified**.
- Deleted/empty: empty slots are all 0x00 (not 0xFF) in tar.phy, salesfull, pruchworld, customers **[V]**. 0xFF appears as padding in ShogUser (see 4). The "0xFF = deleted" claim was not seen in these files.
- Key: no key field found. Item id appears to be the **slot index** (in code `Drug(VVV(I).MaNo).TName`: MaNo is a number indexing the `Drug` array = tar.phy) **[V string / I mapping]**. Therefore **deleting or reordering a slot changes identity of the item** for all sales/purchase lines that store MaNo.

## 4. ShogUser.phy (users), stride 557, 98 records **[V]**
| Offset | Len | Content |
|---|---|---|
| 0-16.. | ~20? | User display name, CP1256, space padded (rec 0 `مندوب الدعم الفني` "support rep", rec 1 `مدير الصيدلية` "pharmacy manager") |
| 123-126 | 4 | **Password/PIN stored as plain text** (recs 0 and 1 show different short numeric strings; the other 96 hold the same 1-digit default). No hash. **[V]** |
| 153 | 1 | Role/permission byte (0x0A rec 0, 0x09 rec 1) **[V present, I meaning]** |
| rest | | 0x00, with 0xFF padding at the tail of unused slots **[V]** |
Do not copy the actual password values into any other doc. Security risk: plaintext credentials in a world-readable repo.

## 5. Record layouts recovered from the executable (Phye.exe is a Delphi-built app embedding a VB-style script engine) 
- Script text uses VB random-access I/O: `Open FN For Random As #1 ... Get #1, T, VVV(T)` for T=1..20 **[V]** (strings in Phye.exe). Hence the invoice/receipt file holds **20 fixed-size line records**.
- Line record fields (VB type `VVV(n)`): `MaNo` (item index), `Price`, `Disc1`, `Disc2`, `SUnit`, `Pak`, `Unit`, `Sum`, `Others` **[V names]**. Header values live in the same array: `VVV(1).Others` = saving flag, `(2)` date, `(3)` time, `(4)` customer number, `(6)` GomhorSum (public-price total), `(7)` SaidalSum (pharmacist/cost total), `(8)` which total applies **[V]**. VB Random fixed-length types => String*N and Double/Single, which matches the numbers seen in the .phy records **[I]**.
- Per-invoice files are in `Files\AmilDetails\<customerNo>` and `DBI\PurSales\` (`.Pursh`), plus older/other files: purchases.phy, salesout.phy, sales.phy, Inn3.phy, oot3.phy, rasd-oot.phye, DBS320.mdb, Last-uuid.txt, `Files\zatca-stand\Invoices` (ZATCA e-invoice chain, "CreateZatcaChainStateFromOldData") **[V names]**.
- Customer ("Amil") record: `Names(n)` array with `.Name` and `.Rasid` (balance, "rasid"); `TypeAmil(n).Rasid` appears too **[V names]**.
- Accessory ElevateDB SQL appears once: `select storename ,count(*) from storediscount where adress=... group by storename` **[V]** (a `storediscount` table with `storename`, `adress` columns).

## 6. ElevateDB .ebw
- DisList.ebw begins `19 00 'Pregnancy First TriMester'`: a length-prefixed (word) string, 128 KB page file. GN.ebw starts with `09 00 'ABATACEPTA'` (generic-name list). AvoidPreg.ebw same family **[V]**. These are lookup lists (drug-disease/pregnancy-avoid, generic names), not business data **[I]**. Full ElevateDB catalog/dictionary parsing not done.

## 7. Relations **[I]** (from code names, not from FK definitions)
- Sales/purchase line.MaNo -> tar.phy slot index. Sales header.customer no -> customers `Names(n)`. Purchase -> supplier ("tawreed") by number/char field. User -> ShogUser slot.
- No enforced FKs: all links are positional indexes in flat files.

## 8. Balances/totals: how computed **[V from code, I for effects]**
- Customer balance (`Rasid`) is **stored** per customer, and is updated incrementally when an invoice is saved. Code: if saving flag set, new balance = stored Rasid + invoice sum (Saidali or Gomhor total, per option) - amount paid; if not saving (view/undo) = stored Rasid - invoice sum + paid (`QQGetSevableRasid`). When "Transferred" is unchecked the balance shown is the stored value, otherwise stored + "FarkRasid" (difference, "Add to madionia" = added debt). Receipt text prints "Previous madionia" and "Up To Now".
- Invoice totals (`GomhorSum`, `SaidalSum`, `Sum` per line) are **stored in the invoice file** (`Others` fields), not recomputed from items on reopen.
- Consequences: (a) deleting or editing an old invoice does not auto-recompute later balances; it only reverses via the same +/- logic if the user goes through that path; (b) backdated edits leave stored balances and per-day/month reports (Agel details at month, daily records) out of step; (c) item price changes in tar.phy do not alter stored invoice sums but tar slot reuse changes the item name shown for old MaNo. Stock balance appears to be recalculated by tools like `FormDrugRasidCorrectCalc`, `LLLRasidCorrect` ("Rasid correct") which implies drift exists and is repaired by a correction routine **[I]**.

## 9. Gaps
- Exact byte offsets/types for salesfull, pruchworld, customers record fields (data absent, only guesses at stride). To fix: obtain a populated live copy or decompile Phye.exe forms/types.
- tar.phy numeric field types (Single vs Double vs Currency) only inferred.
- Sibling offsets (+610...) not reproducible, see 3.
- ElevateDB dictionary internals not decoded.
- Delete semantics (0xFF) not confirmed; 0x00 empty observed.
