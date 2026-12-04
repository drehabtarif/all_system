TYPE=VIEW
query=select distinct `rt`.`ID` AS `InvID`,`rt`.`BuyBillNum` AS `BuyBillNum`,`rt`.`BillfullDateTime` AS `BillfullDateTime`,ifnull((case when (`rt`.`BaidType` = \'آجل\') then `rt`.`PaidValue` else `rt`.`AmountValue` end),0) AS `TotalReturn`,(ifnull((case when (`rti`.`medicine_Type` = \'Package\') then ((`bm`.`PurshasePriceWZDiscount` - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) else (((`bm`.`PurshasePriceWZDiscount` / `rti`.`medicine_Units`) - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) end),0) * (1 - (`b`.`Dis` * 0.01))) AS `Profit` from (((`pharmacy`.`returned_item` `rti` join `pharmacy`.`returned` `rt` on((`rt`.`ID` = `rti`.`Returned_ID`))) join `pharmacy`.`bill` `b` on((`b`.`Bill_Num` = `rt`.`BuyBillNum`))) join `pharmacy`.`billmedical` `bm` on(((`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`rti`.`BM_ID` = `bm`.`BM_ID`)))) where ((`rt`.`TYPE` = \'فاتوره مرتجع بيع\') and (`b`.`TYPE` = \'فاتوره بيع\'))
md5=88bce1082a2f5426f949375eedb2dddd
updatable=0
algorithm=0
definer_user=root
definer_host=localhost
suid=1
with_check_option=0
timestamp=2026-12-04 20:00:54
create-version=1
source=select distinct `rt`.`ID` AS `InvID`,`rt`.`BuyBillNum` AS `BuyBillNum`,`rt`.`BillfullDateTime` AS `BillfullDateTime`,ifnull((case when (`rt`.`BaidType` = \'آجل\') then `rt`.`PaidValue` else `rt`.`AmountValue` end),0) AS `TotalReturn`,(ifnull((case when (`rti`.`medicine_Type` = \'Package\') then ((`bm`.`PurshasePriceWZDiscount` - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) else (((`bm`.`PurshasePriceWZDiscount` / `rti`.`medicine_Units`) - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) end),0) * (1 - (`b`.`Dis` * 0.01))) AS `Profit` from (((`returned_item` `rti` join `returned` `rt` on((`rt`.`ID` = `rti`.`Returned_ID`))) join `bill` `b` on((`b`.`Bill_Num` = `rt`.`BuyBillNum`))) join `billmedical` `bm` on(((`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`rti`.`BM_ID` = `bm`.`BM_ID`)))) where ((`rt`.`TYPE` = \'فاتوره مرتجع بيع\') and (`b`.`TYPE` = \'فاتوره بيع\'))
client_cs_name=utf8
connection_cl_name=utf8_general_ci
view_body_utf8=select distinct `rt`.`ID` AS `InvID`,`rt`.`BuyBillNum` AS `BuyBillNum`,`rt`.`BillfullDateTime` AS `BillfullDateTime`,ifnull((case when (`rt`.`BaidType` = \'آجل\') then `rt`.`PaidValue` else `rt`.`AmountValue` end),0) AS `TotalReturn`,(ifnull((case when (`rti`.`medicine_Type` = \'Package\') then ((`bm`.`PurshasePriceWZDiscount` - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) else (((`bm`.`PurshasePriceWZDiscount` / `rti`.`medicine_Units`) - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) end),0) * (1 - (`b`.`Dis` * 0.01))) AS `Profit` from (((`pharmacy`.`returned_item` `rti` join `pharmacy`.`returned` `rt` on((`rt`.`ID` = `rti`.`Returned_ID`))) join `pharmacy`.`bill` `b` on((`b`.`Bill_Num` = `rt`.`BuyBillNum`))) join `pharmacy`.`billmedical` `bm` on(((`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`rti`.`BM_ID` = `bm`.`BM_ID`)))) where ((`rt`.`TYPE` = \'فاتوره مرتجع بيع\') and (`b`.`TYPE` = \'فاتوره بيع\'))
