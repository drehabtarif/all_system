TYPE=VIEW
query=select `b`.`Bill_Num` AS `Bill_Num`,`b`.`BillDate` AS `BillDate`,`b`.`AmountValue` AS `AmountValue`,`b`.`Dis` AS `Dis`,`b`.`Tax` AS `Tax`,`b`.`BaidType` AS `BaidType`,`c`.`CustomerName` AS `CustomerName`,`u`.`Name` AS `Name`,`b`.`Total` AS `Total`,`b`.`User_ID` AS `User_ID` from ((`pharmacy`.`bill` `b` join `pharmacy`.`customers` `c`) join `pharmacy`.`users` `u`) where ((`b`.`TYPE` = _utf8\'فاتوره بيع\') and (`b`.`Bill_Cust_ID` is not null) and (`c`.`Cust_ID` = `b`.`Bill_Cust_ID`) and (`u`.`U_ID` = `b`.`User_ID`)) order by `b`.`Bill_Num`
md5=92a15cc5a2173479c769dcf13f976a46
updatable=1
algorithm=0
definer_user=root
definer_host=localhost
suid=1
with_check_option=0
timestamp=2026-12-04 20:00:54
create-version=1
source=select `b`.`Bill_Num` AS `Bill_Num`,`b`.`BillDate` AS `BillDate`,`b`.`AmountValue` AS `AmountValue`,`b`.`Dis` AS `Dis`,`b`.`Tax` AS `Tax`,`b`.`BaidType` AS `BaidType`,`c`.`CustomerName` AS `CustomerName`,`u`.`Name` AS `Name`,`b`.`Total` AS `Total`,`b`.`User_ID` AS `User_ID` from ((`bill` `b` join `customers` `c`) join `users` `u`) where ((`b`.`TYPE` = _utf8\'فاتوره بيع\') and (`b`.`Bill_Cust_ID` is not null) and (`c`.`Cust_ID` = `b`.`Bill_Cust_ID`) and (`u`.`U_ID` = `b`.`User_ID`)) order by `b`.`Bill_Num`
client_cs_name=utf8
connection_cl_name=utf8_general_ci
view_body_utf8=select `b`.`Bill_Num` AS `Bill_Num`,`b`.`BillDate` AS `BillDate`,`b`.`AmountValue` AS `AmountValue`,`b`.`Dis` AS `Dis`,`b`.`Tax` AS `Tax`,`b`.`BaidType` AS `BaidType`,`c`.`CustomerName` AS `CustomerName`,`u`.`Name` AS `Name`,`b`.`Total` AS `Total`,`b`.`User_ID` AS `User_ID` from ((`pharmacy`.`bill` `b` join `pharmacy`.`customers` `c`) join `pharmacy`.`users` `u`) where ((`b`.`TYPE` = \'فاتوره بيع\') and (`b`.`Bill_Cust_ID` is not null) and (`c`.`Cust_ID` = `b`.`Bill_Cust_ID`) and (`u`.`U_ID` = `b`.`User_ID`)) order by `b`.`Bill_Num`
