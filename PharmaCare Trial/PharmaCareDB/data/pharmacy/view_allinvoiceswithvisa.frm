TYPE=VIEW
query=select `pharmacy`.`bill`.`Bill_Num` AS `InvNum`,`pharmacy`.`bill`.`TYPE` AS `InvType`,`pharmacy`.`customers`.`CustomerName` AS `CustomerName`,`pharmacy`.`bill`.`BillfullDateTime` AS `InvDate`,`pharmacy`.`bill`.`Visa_Amount` AS `TransactionValue` from (`pharmacy`.`bill` left join `pharmacy`.`customers` on((`pharmacy`.`bill`.`Bill_Cust_ID` = `pharmacy`.`customers`.`Cust_ID`))) where (`pharmacy`.`bill`.`Visa_Chk` = 1) union select `pharmacy`.`returned`.`Num` AS `InvNum`,`pharmacy`.`returned`.`TYPE` AS `InvType`,`pharmacy`.`customers`.`CustomerName` AS `CustomerName`,`pharmacy`.`returned`.`BillfullDateTime` AS `InvDate`,`pharmacy`.`returned`.`AmountValue` AS `TransactionValue` from (`pharmacy`.`returned` left join `pharmacy`.`customers` on((`pharmacy`.`returned`.`Bill_Cust_ID` = `pharmacy`.`customers`.`Cust_ID`))) where (`pharmacy`.`returned`.`BaidType` = \'فيزا\')
md5=7002197c7ab460b3fe5fdd4c9e16c97e
updatable=0
algorithm=0
definer_user=root
definer_host=localhost
suid=1
with_check_option=0
timestamp=2026-12-04 20:00:54
create-version=1
source=select `bill`.`Bill_Num` AS `InvNum`,`bill`.`TYPE` AS `InvType`,`customers`.`CustomerName` AS `CustomerName`,`bill`.`BillfullDateTime` AS `InvDate`,`bill`.`Visa_Amount` AS `TransactionValue` from (`bill` left join `customers` on((`bill`.`Bill_Cust_ID` = `customers`.`Cust_ID`))) where (`bill`.`Visa_Chk` = 1) union select `returned`.`Num` AS `InvNum`,`returned`.`TYPE` AS `InvType`,`customers`.`CustomerName` AS `CustomerName`,`returned`.`BillfullDateTime` AS `InvDate`,`returned`.`AmountValue` AS `TransactionValue` from (`returned` left join `customers` on((`returned`.`Bill_Cust_ID` = `customers`.`Cust_ID`))) where (`returned`.`BaidType` = \'فيزا\')
client_cs_name=utf8
connection_cl_name=utf8_general_ci
view_body_utf8=select `pharmacy`.`bill`.`Bill_Num` AS `InvNum`,`pharmacy`.`bill`.`TYPE` AS `InvType`,`pharmacy`.`customers`.`CustomerName` AS `CustomerName`,`pharmacy`.`bill`.`BillfullDateTime` AS `InvDate`,`pharmacy`.`bill`.`Visa_Amount` AS `TransactionValue` from (`pharmacy`.`bill` left join `pharmacy`.`customers` on((`pharmacy`.`bill`.`Bill_Cust_ID` = `pharmacy`.`customers`.`Cust_ID`))) where (`pharmacy`.`bill`.`Visa_Chk` = 1) union select `pharmacy`.`returned`.`Num` AS `InvNum`,`pharmacy`.`returned`.`TYPE` AS `InvType`,`pharmacy`.`customers`.`CustomerName` AS `CustomerName`,`pharmacy`.`returned`.`BillfullDateTime` AS `InvDate`,`pharmacy`.`returned`.`AmountValue` AS `TransactionValue` from (`pharmacy`.`returned` left join `pharmacy`.`customers` on((`pharmacy`.`returned`.`Bill_Cust_ID` = `pharmacy`.`customers`.`Cust_ID`))) where (`pharmacy`.`returned`.`BaidType` = \'فيزا\')
