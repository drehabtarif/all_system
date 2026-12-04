CREATE DATABASE  IF NOT EXISTS `pharmacy` /*!40100 DEFAULT CHARACTER SET utf8 */;
USE `pharmacy`;
-- MySQL dump 10.13  Distrib 5.7.17, for Win64 (x86_64)
--
-- Host: localhost    Database: pharmacy
-- ------------------------------------------------------
-- Server version	5.6.20

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `alternativemedicine`
--

DROP TABLE IF EXISTS `alternativemedicine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `alternativemedicine` (
  `AM_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Main_M_ID` int(11) DEFAULT NULL,
  `AlternativeMedicine_M_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`AM_ID`),
  KEY `AlternativeMedicine_M_ID` (`AlternativeMedicine_M_ID`),
  KEY `Main_M_ID` (`Main_M_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `alternativemedicine`
--

LOCK TABLES `alternativemedicine` WRITE;
/*!40000 ALTER TABLE `alternativemedicine` DISABLE KEYS */;
/*!40000 ALTER TABLE `alternativemedicine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ash3ar`
--

DROP TABLE IF EXISTS `ash3ar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ash3ar` (
  `Ash3ar_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Type` varchar(45) DEFAULT NULL,
  `Price` decimal(15,3) DEFAULT NULL,
  `Date` datetime DEFAULT NULL,
  `Company_ID` int(11) DEFAULT NULL,
  `U_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`Ash3ar_ID`),
  KEY `Comp_ID` (`Company_ID`),
  KEY `C_IDD` (`Company_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ash3ar`
--

LOCK TABLES `ash3ar` WRITE;
/*!40000 ALTER TABLE `ash3ar` DISABLE KEYS */;
/*!40000 ALTER TABLE `ash3ar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `beginig_balance`
--

DROP TABLE IF EXISTS `beginig_balance`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `beginig_balance` (
  `B_B_ID` int(11) NOT NULL AUTO_INCREMENT,
  `B_B_M_ID` int(11) DEFAULT NULL,
  `B_B_QtyPackage` int(11) DEFAULT NULL,
  `B_B_QtyUnit` int(11) DEFAULT NULL,
  `B_B_Expiration` date DEFAULT NULL,
  `B_B_StoreID` int(11) DEFAULT NULL,
  PRIMARY KEY (`B_B_ID`),
  KEY `BBMID_idx` (`B_B_M_ID`),
  KEY `BBSID_idx` (`B_B_StoreID`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `beginig_balance`
--

LOCK TABLES `beginig_balance` WRITE;
/*!40000 ALTER TABLE `beginig_balance` DISABLE KEYS */;
/*!40000 ALTER TABLE `beginig_balance` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bill`
--

DROP TABLE IF EXISTS `bill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bill` (
  `B_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Bill_Cust_ID` int(11) DEFAULT NULL,
  `BaidType` varchar(20) DEFAULT NULL,
  `TYPE` varchar(30) DEFAULT NULL,
  `Cash_Chk` bit(1) DEFAULT b'0',
  `Defer_Chk` bit(1) DEFAULT b'0',
  `Visa_Chk` bit(1) DEFAULT b'0',
  `Cash_Amount` double DEFAULT '0',
  `Visa_Amount` double DEFAULT '0',
  `Defer_Amount` double DEFAULT '0',
  `AmountValue` decimal(30,3) DEFAULT NULL,
  `PaidValue` decimal(12,3) DEFAULT NULL,
  `RemainValue` decimal(12,3) DEFAULT NULL,
  `BillDate` datetime DEFAULT NULL,
  `AllowedPeriod` varchar(45) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Bill_D_ID` int(11) DEFAULT NULL,
  `Bill_Num` int(11) DEFAULT NULL,
  `Customer_Bill_Number` varchar(45) DEFAULT NULL,
  `Dis` decimal(30,3) DEFAULT NULL,
  `Tax` decimal(30,3) DEFAULT NULL,
  `Total` decimal(30,3) DEFAULT NULL,
  `User_ID` int(11) DEFAULT NULL,
  `Order_ID` int(11) DEFAULT NULL,
  `cus_paid` decimal(12,3) DEFAULT NULL,
  `cus_remain` decimal(12,3) DEFAULT NULL,
  `BillfullDateTime` datetime DEFAULT NULL,
  `POS` int(11) DEFAULT NULL,
  `Invoice_Profit` double DEFAULT NULL,
  PRIMARY KEY (`B_ID`),
  KEY `Bill_Cust_ID` (`Bill_Cust_ID`),
  KEY `Bill_D_ID` (`Bill_D_ID`),
  KEY `USs_ID` (`User_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=12461 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bill`
--

LOCK TABLES `bill` WRITE;
/*!40000 ALTER TABLE `bill` DISABLE KEYS */;
/*!40000 ALTER TABLE `bill` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `billmedical`
--

DROP TABLE IF EXISTS `billmedical`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `billmedical` (
  `BM_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BillMedical_M_ID` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT NULL,
  `BillMedical_B_ID` int(11) DEFAULT NULL,
  `S_ID` int(11) DEFAULT NULL,
  `S_Place` varchar(45) DEFAULT NULL,
  `S_Shelf` varchar(45) DEFAULT NULL,
  `Expiredate` date DEFAULT NULL,
  `PurshasePriceWZDiscount` decimal(30,3) DEFAULT NULL,
  `PurshasePriceWZOUTDiscount` decimal(30,3) DEFAULT NULL,
  `Returned_B_ID` int(11) DEFAULT NULL,
  `AllOrPart` varchar(45) DEFAULT NULL,
  `Returned_Count` int(11) DEFAULT NULL,
  `Discount_Cash` decimal(30,3) DEFAULT NULL,
  `Tax_Cash` decimal(30,3) DEFAULT NULL,
  `TaxPer` decimal(12,3) DEFAULT NULL,
  `DisPer` decimal(12,3) DEFAULT NULL,
  `PharWithouttax` decimal(12,3) DEFAULT NULL,
  `PharmaciestPrice` decimal(12,3) DEFAULT NULL,
  `Total` decimal(12,3) DEFAULT NULL,
  `medicine_Type` varchar(15) DEFAULT NULL,
  `medicine_Units` int(11) DEFAULT NULL,
  `Average_Pur` double DEFAULT '0',
  PRIMARY KEY (`BM_ID`),
  KEY `BillMedical_M_ID` (`BillMedical_M_ID`),
  KEY `BillMedical_B_ID` (`BillMedical_B_ID`),
  KEY `Store` (`S_ID`),
  KEY `Returned` (`Returned_B_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=49623 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `billmedical`
--

LOCK TABLES `billmedical` WRITE;
/*!40000 ALTER TABLE `billmedical` DISABLE KEYS */;
/*!40000 ALTER TABLE `billmedical` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `cashsum`
--

DROP TABLE IF EXISTS `cashsum`;
/*!50001 DROP VIEW IF EXISTS `cashsum`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `cashsum` AS SELECT 
 1 AS `Total`,
 1 AS `Dis`,
 1 AS `AmountValue`,
 1 AS `BillDate`,
 1 AS `User_ID`,
 1 AS `POS`,
 1 AS `Cash_Chk`,
 1 AS `Defer_Chk`,
 1 AS `Visa_Chk`,
 1 AS `Cash_Amount`,
 1 AS `Visa_Amount`,
 1 AS `Defer_Amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `cashsum_returns`
--

DROP TABLE IF EXISTS `cashsum_returns`;
/*!50001 DROP VIEW IF EXISTS `cashsum_returns`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `cashsum_returns` AS SELECT 
 1 AS `Total`,
 1 AS `Dis`,
 1 AS `AmountValue`,
 1 AS `BillDate`,
 1 AS `User_ID`,
 1 AS `Return_Cash_Amount`,
 1 AS `Return_Visa_Amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `cashsumpurchase`
--

DROP TABLE IF EXISTS `cashsumpurchase`;
/*!50001 DROP VIEW IF EXISTS `cashsumpurchase`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `cashsumpurchase` AS SELECT 
 1 AS `Total`,
 1 AS `Dis`,
 1 AS `AmountValue`,
 1 AS `BillDate`,
 1 AS `User_ID`,
 1 AS `POS`,
 1 AS `Cash_Chk`,
 1 AS `Defer_Chk`,
 1 AS `Visa_Chk`,
 1 AS `Cash_Amount`,
 1 AS `Visa_Amount`,
 1 AS `Defer_Amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `chequelimit`
--

DROP TABLE IF EXISTS `chequelimit`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chequelimit` (
  `CL_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CL_Month` date DEFAULT NULL,
  `CL_Amount` double DEFAULT '0',
  `CL_User` int(11) DEFAULT NULL,
  PRIMARY KEY (`CL_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chequelimit`
--

LOCK TABLES `chequelimit` WRITE;
/*!40000 ALTER TABLE `chequelimit` DISABLE KEYS */;
/*!40000 ALTER TABLE `chequelimit` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cheques`
--

DROP TABLE IF EXISTS `cheques`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cheques` (
  `Ch_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Ch_Num` varchar(20) DEFAULT NULL,
  `Ch_Delegate` varchar(200) DEFAULT NULL,
  `Ch_Date` datetime DEFAULT NULL,
  `Ch_due_date` date DEFAULT NULL,
  `Ch_Amount` double DEFAULT '0',
  `Ch_User` int(11) DEFAULT NULL,
  `Ch_Confirmed` bit(1) DEFAULT b'0',
  `Ch_Visible` bit(1) DEFAULT b'1',
  `Ch_Recycle` int(11) DEFAULT '0',
  `Ch_AccountValue` double DEFAULT '0',
  `Ch_Date_Confirm` datetime DEFAULT NULL,
  `Ch_User_Confirm` int(11) DEFAULT NULL,
  PRIMARY KEY (`Ch_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cheques`
--

LOCK TABLES `cheques` WRITE;
/*!40000 ALTER TABLE `cheques` DISABLE KEYS */;
/*!40000 ALTER TABLE `cheques` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `cheques_month_amount`
--

DROP TABLE IF EXISTS `cheques_month_amount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `cheques_month_amount` (
  `ChM_ID` int(11) NOT NULL AUTO_INCREMENT,
  `ChM_Month` date DEFAULT NULL,
  `ChM_Amount` double DEFAULT '0',
  `ChM_User` int(11) DEFAULT NULL,
  PRIMARY KEY (`ChM_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cheques_month_amount`
--

LOCK TABLES `cheques_month_amount` WRITE;
/*!40000 ALTER TABLE `cheques_month_amount` DISABLE KEYS */;
/*!40000 ALTER TABLE `cheques_month_amount` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `company`
--

DROP TABLE IF EXISTS `company`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `company` (
  `C_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(50) DEFAULT NULL,
  `Type` varchar(20) DEFAULT NULL,
  `Case1` varchar(20) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Phone` varchar(45) DEFAULT NULL,
  `Mobile` varchar(45) DEFAULT NULL,
  `Address` varchar(100) DEFAULT NULL,
  `Mobile2` varchar(45) DEFAULT NULL,
  `Mobile3` varchar(45) DEFAULT NULL,
  `company_visible` bit(1) DEFAULT b'1',
  `company_Recycle` varchar(45) DEFAULT '0',
  PRIMARY KEY (`C_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=91 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `company`
--

LOCK TABLES `company` WRITE;
/*!40000 ALTER TABLE `company` DISABLE KEYS */;
/*!40000 ALTER TABLE `company` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `companymedicine`
--

DROP TABLE IF EXISTS `companymedicine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `companymedicine` (
  `CM_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CompanyMedicine_C_ID` int(11) DEFAULT NULL,
  `CompanyMedicine_M_ID` int(11) DEFAULT NULL,
  `TypeCom` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`CM_ID`),
  KEY `CompanyMedicine_M_ID` (`CompanyMedicine_M_ID`),
  KEY `CompanyMedicine_C_ID` (`CompanyMedicine_C_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `companymedicine`
--

LOCK TABLES `companymedicine` WRITE;
/*!40000 ALTER TABLE `companymedicine` DISABLE KEYS */;
/*!40000 ALTER TABLE `companymedicine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `convert_between_store`
--

DROP TABLE IF EXISTS `convert_between_store`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `convert_between_store` (
  `CBS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CBS_From_Store` int(11) DEFAULT NULL,
  `CBS_To_Store` int(11) DEFAULT NULL,
  `CBS_To_Medicine` int(11) DEFAULT NULL,
  `CBS_Exp_Date` date DEFAULT NULL,
  `CBS_Date` datetime DEFAULT NULL,
  `CBS_Pricewzdiscount` double DEFAULT NULL,
  `CBS_Pricewzoutdiscount` double DEFAULT NULL,
  `CBS_AllPacketswzQTY` int(11) DEFAULT NULL,
  PRIMARY KEY (`CBS_ID`),
  KEY `CBS_From_Store_idx` (`CBS_From_Store`),
  KEY `CBS_FromStore_idx` (`CBS_From_Store`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `convert_between_store`
--

LOCK TABLES `convert_between_store` WRITE;
/*!40000 ALTER TABLE `convert_between_store` DISABLE KEYS */;
/*!40000 ALTER TABLE `convert_between_store` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `convert_store_expired`
--

DROP TABLE IF EXISTS `convert_store_expired`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `convert_store_expired` (
  `CSE_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CSE_FromStore` int(11) DEFAULT NULL,
  `CSE_ToStore` int(11) DEFAULT NULL,
  `CSE_MedicienID` int(11) DEFAULT NULL,
  `CSE_Qty` int(11) DEFAULT NULL,
  `CSE_Date` datetime DEFAULT NULL,
  `CSE_ExDate` date DEFAULT NULL,
  `CSE_Pricewzdiscount` double DEFAULT NULL,
  `CSE_Pricewzoutdiscount` double DEFAULT NULL,
  PRIMARY KEY (`CSE_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `convert_store_expired`
--

LOCK TABLES `convert_store_expired` WRITE;
/*!40000 ALTER TABLE `convert_store_expired` DISABLE KEYS */;
/*!40000 ALTER TABLE `convert_store_expired` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `country`
--

DROP TABLE IF EXISTS `country`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `country` (
  `Country_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Country_Name` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`Country_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `country`
--

LOCK TABLES `country` WRITE;
/*!40000 ALTER TABLE `country` DISABLE KEYS */;
INSERT INTO `country` (`Country_ID`, `Country_Name`) VALUES (1,'مصر'),(2,'ليبيا'),(3,'السعودية'),(4,'الإمارات'),(5,'السودان'),(6,'العراق'),(7,'سوريا');
/*!40000 ALTER TABLE `country` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `credit_internalquery`
--

DROP TABLE IF EXISTS `credit_internalquery`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `credit_internalquery` (
  `sum` tinyint(4) NOT NULL,
  `C_ID` tinyint(4) NOT NULL,
  `Date` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `credit_internalquery`
--

LOCK TABLES `credit_internalquery` WRITE;
/*!40000 ALTER TABLE `credit_internalquery` DISABLE KEYS */;
/*!40000 ALTER TABLE `credit_internalquery` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `currency`
--

DROP TABLE IF EXISTS `currency`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `currency` (
  `Currency_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Country_ID` int(11) DEFAULT NULL,
  `Currency` varchar(45) DEFAULT NULL,
  `selected` bit(1) DEFAULT NULL,
  `custom` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`Currency_ID`),
  KEY `Coun_ID_idx` (`Country_ID`),
  CONSTRAINT `Coun_ID` FOREIGN KEY (`Country_ID`) REFERENCES `country` (`Country_ID`) ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB AUTO_INCREMENT=29 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `currency`
--

LOCK TABLES `currency` WRITE;
/*!40000 ALTER TABLE `currency` DISABLE KEYS */;
INSERT INTO `currency` (`Currency_ID`, `Country_ID`, `Currency`, `selected`, `custom`) VALUES (1,1,'الجنية المصرى','\0',NULL),(2,1,'ج.م','\0',NULL),(3,1,'EGP','',NULL),(4,2,'دينار ليبى','\0',NULL),(5,2,'د.ل','\0',NULL),(6,2,'LYD','\0',NULL),(7,3,'ريال سعودى','\0',NULL),(8,3,'ر.س','\0',NULL),(9,3,'SAR','\0',NULL),(10,4,'درهم إماراتى','\0',NULL),(11,4,'د.إ','\0',NULL),(12,4,'AED','\0',NULL),(13,5,'جنية سودانى','\0',NULL),(14,5,'ج.س','\0',NULL),(15,5,'SDG','\0',NULL),(16,6,'دينار عراقى','\0',NULL),(17,6,'د.ع','\0',NULL),(18,6,'IQD','\0',NULL),(19,7,'ليرة سورية','\0',NULL),(20,7,'ل.س','\0',NULL),(21,7,'SYP','\0',NULL),(22,1,'Customized','\0',NULL),(23,2,'Customized','\0',NULL),(24,3,'Customized','\0',NULL),(25,4,'Customized','\0',NULL),(26,5,'Customized','\0',NULL),(27,6,'Customized','\0',NULL),(28,7,'Customized','\0',NULL);
/*!40000 ALTER TABLE `currency` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customer_display`
--

DROP TABLE IF EXISTS `customer_display`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customer_display` (
  `customer_display_id` int(11) NOT NULL AUTO_INCREMENT,
  `port_number` varchar(45) DEFAULT 'COM1',
  `baud_rate` varchar(45) DEFAULT '9600',
  `Chkcustomerdisplay` bit(1) DEFAULT b'0',
  `Chkdreawer` bit(1) DEFAULT b'0',
  PRIMARY KEY (`customer_display_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customer_display`
--

LOCK TABLES `customer_display` WRITE;
/*!40000 ALTER TABLE `customer_display` DISABLE KEYS */;
/*!40000 ALTER TABLE `customer_display` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customeraccounts`
--

DROP TABLE IF EXISTS `customeraccounts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customeraccounts` (
  `Customer_Accounts_ID` int(11) NOT NULL AUTO_INCREMENT,
  `C_ID` int(11) DEFAULT NULL,
  `Debit` decimal(30,3) DEFAULT '0.000',
  `Credit` decimal(30,3) DEFAULT '0.000',
  `Date` datetime DEFAULT NULL,
  `U_ID` int(11) DEFAULT NULL,
  `Details` varchar(100) DEFAULT NULL,
  `C_Time` datetime DEFAULT NULL,
  `bill_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`Customer_Accounts_ID`),
  KEY `Cus_ID` (`C_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=45 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customeraccounts`
--

LOCK TABLES `customeraccounts` WRITE;
/*!40000 ALTER TABLE `customeraccounts` DISABLE KEYS */;
/*!40000 ALTER TABLE `customeraccounts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customers` (
  `Cust_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CustomerName` varchar(45) DEFAULT NULL,
  `Parcode` varchar(45) DEFAULT NULL,
  `Phone` varchar(20) DEFAULT NULL,
  `Mobile` varchar(20) DEFAULT NULL,
  `Email` varchar(45) DEFAULT NULL,
  `Address` varchar(500) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Mobile2` varchar(20) DEFAULT NULL,
  `Mobile3` varchar(20) DEFAULT NULL,
  `Fax` varchar(45) DEFAULT NULL,
  `Home` bit(1) DEFAULT NULL,
  `customers_visible` bit(1) DEFAULT b'1',
  `Stopdefer` bit(1) DEFAULT b'0',
  `customers_Recycle` int(11) DEFAULT '0',
  `C_Discount` double DEFAULT '0',
  `CustomerGroup_ID` int(11) DEFAULT NULL,
  `LimitedCredit` double DEFAULT '0',
  PRIMARY KEY (`Cust_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customersgroups`
--

DROP TABLE IF EXISTS `customersgroups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `customersgroups` (
  `CG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `CG_Name` varchar(100) DEFAULT NULL,
  `CG_Notes` varchar(500) DEFAULT NULL,
  `CG_visible` bit(1) DEFAULT b'1',
  `CG_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`CG_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customersgroups`
--

LOCK TABLES `customersgroups` WRITE;
/*!40000 ALTER TABLE `customersgroups` DISABLE KEYS */;
/*!40000 ALTER TABLE `customersgroups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `daily_sales`
--

DROP TABLE IF EXISTS `daily_sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `daily_sales` (
  `BillDate` tinyint(4) NOT NULL,
  `All Quantity` tinyint(4) NOT NULL,
  `Unit` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `Name` tinyint(4) NOT NULL,
  `User_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `daily_sales`
--

LOCK TABLES `daily_sales` WRITE;
/*!40000 ALTER TABLE `daily_sales` DISABLE KEYS */;
/*!40000 ALTER TABLE `daily_sales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `debit_internalquery`
--

DROP TABLE IF EXISTS `debit_internalquery`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `debit_internalquery` (
  `sum` tinyint(4) NOT NULL,
  `D_ID` tinyint(4) NOT NULL,
  `Date` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `debit_internalquery`
--

LOCK TABLES `debit_internalquery` WRITE;
/*!40000 ALTER TABLE `debit_internalquery` DISABLE KEYS */;
/*!40000 ALTER TABLE `debit_internalquery` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `debitsum`
--

DROP TABLE IF EXISTS `debitsum`;
/*!50001 DROP VIEW IF EXISTS `debitsum`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `debitsum` AS SELECT 
 1 AS `Total`,
 1 AS `Dis`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `BillDate`,
 1 AS `User_ID`,
 1 AS `POS`,
 1 AS `Cash_Chk`,
 1 AS `Defer_Chk`,
 1 AS `Visa_Chk`,
 1 AS `Cash_Amount`,
 1 AS `Visa_Amount`,
 1 AS `Defer_Amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `debitsum_returns`
--

DROP TABLE IF EXISTS `debitsum_returns`;
/*!50001 DROP VIEW IF EXISTS `debitsum_returns`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `debitsum_returns` AS SELECT 
 1 AS `Total`,
 1 AS `Dis`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `BillDate`,
 1 AS `User_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `debitsumpurchase`
--

DROP TABLE IF EXISTS `debitsumpurchase`;
/*!50001 DROP VIEW IF EXISTS `debitsumpurchase`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `debitsumpurchase` AS SELECT 
 1 AS `Total`,
 1 AS `Dis`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `BillDate`,
 1 AS `User_ID`,
 1 AS `POS`,
 1 AS `Cash_Chk`,
 1 AS `Defer_Chk`,
 1 AS `Visa_Chk`,
 1 AS `Cash_Amount`,
 1 AS `Visa_Amount`,
 1 AS `Defer_Amount`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `delegate`
--

DROP TABLE IF EXISTS `delegate`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `delegate` (
  `D_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(45) DEFAULT NULL,
  `CID` int(11) DEFAULT NULL,
  `Address` varchar(500) DEFAULT NULL,
  `CompanyPhone` varchar(20) DEFAULT NULL,
  `DelegatePhone` varchar(20) DEFAULT NULL,
  `DelegateMobile` varchar(20) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Mobile2` varchar(20) DEFAULT NULL,
  `Mobile3` varchar(20) DEFAULT NULL,
  `Fax` varchar(45) DEFAULT NULL,
  `delegate_visible` bit(1) DEFAULT b'1',
  `delegate_Recycle` int(11) DEFAULT '0',
  `D_Discount` double DEFAULT NULL,
  PRIMARY KEY (`D_ID`),
  KEY `CID` (`CID`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `delegate`
--

LOCK TABLES `delegate` WRITE;
/*!40000 ALTER TABLE `delegate` DISABLE KEYS */;
/*!40000 ALTER TABLE `delegate` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `delegateaccount`
--

DROP TABLE IF EXISTS `delegateaccount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `delegateaccount` (
  `Delegate_Account_ID` int(11) NOT NULL AUTO_INCREMENT,
  `D_ID` int(11) DEFAULT NULL,
  `Debit` decimal(30,3) DEFAULT '0.000',
  `Credit` decimal(30,3) DEFAULT '0.000',
  `Date` datetime DEFAULT NULL,
  `Details` varchar(100) DEFAULT NULL,
  `U_ID` int(11) DEFAULT NULL,
  `bill_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`Delegate_Account_ID`),
  KEY `Del_ID` (`D_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=35 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `delegateaccount`
--

LOCK TABLES `delegateaccount` WRITE;
/*!40000 ALTER TABLE `delegateaccount` DISABLE KEYS */;
/*!40000 ALTER TABLE `delegateaccount` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dosages`
--

DROP TABLE IF EXISTS `dosages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dosages` (
  `DO_ID` int(11) NOT NULL AUTO_INCREMENT,
  `DO_DosageName` varchar(300) COLLATE utf8_bin DEFAULT NULL,
  `DO_Notes` varchar(500) COLLATE utf8_bin DEFAULT NULL,
  `DO_State` bit(1) DEFAULT b'1',
  `DO_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`DO_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_bin;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dosages`
--

LOCK TABLES `dosages` WRITE;
/*!40000 ALTER TABLE `dosages` DISABLE KEYS */;
/*!40000 ALTER TABLE `dosages` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `drugformula`
--

DROP TABLE IF EXISTS `drugformula`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `drugformula` (
  `DrugFormula_ID` int(11) NOT NULL AUTO_INCREMENT,
  `DrugFormula` varchar(100) DEFAULT NULL,
  `Notes` varchar(500) DEFAULT NULL,
  `drugformula_visible` bit(1) DEFAULT b'1',
  `drugformula_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`DrugFormula_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=115 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `drugformula`
--

LOCK TABLES `drugformula` WRITE;
/*!40000 ALTER TABLE `drugformula` DISABLE KEYS */;
INSERT INTO `drugformula` (`DrugFormula_ID`, `DrugFormula`, `Notes`, `drugformula_visible`, `drugformula_Recycle`) VALUES (1,'Package','','',0),(2,'OSPIN','','',0),(3,'CAPSULES','','',0),(4,'CHEMECALS-LIQUID','','',0),(5,'CHEMECALS-POWER','','',0),(6,'CHEMECALS-SEMILIQUID','','',0),(7,'COLLODIONS','','',0),(8,'CREAMS','','',0),(9,'DUSTING POWDER','','',0),(10,'EAR DROPS','','',0),(11,'EFFERVESCENT TABLETS','','',0),(12,'ELIXIRS','','',0),(13,'EMULSIONS','','',0),(14,'ENEMAS','','',0),(15,'EXT - SOL -  TABLETS','','',0),(16,'EXTERNAL SOLUTIONS','','',0),(17,'EXTRACTS','','',0),(18,'EYE DROPS','','',0),(19,'EYE LOTIONS','','',0),(20,'EYE OINMENTS','','',0),(21,'GARGLES','','',0),(22,'GELS','','',0),(23,'GRANULES','','',0),(24,'HAIR OIL','','',0),(25,'INJECTIONS','','',0),(26,'INTERIAL DROPS','','',0),(27,'INTERIAL POWDER','','',0),(28,'INTERNAL SOLUTION','','',0),(29,'LINIMENTS','','',0),(30,'LOTIONS','','',0),(31,'LOZENGES','','',0),(32,'MILK','','',0),(33,'Mouth-Washe EFF-T -','','',0),(34,'Mouth-Washes','','',0),(35,'Nasal Drops','','',0),(36,'Nasal Spray','','',0),(37,'Ointments','','',0),(38,'Other Material','','',0),(39,'Paints','','',0),(40,'Pastes','','',0),(41,'Pills','','',0),(42,'Poultices','','',0),(43,'Shampoo','','',0),(44,'Shaving Cream','','',0),(45,'Sprays','','',0),(46,'Suppositories','','',0),(47,'Suspensions','','',0),(48,'Syrups','','',0),(49,'Tablets','','',0),(50,'Tinctures','','',0),(51,'Tooth Paste','','',0),(52,'Vaginal Powder','','',0),(53,'Vaginal  T , SUPP,OVULE','','',0),(54,'General Items','','',0),(55,'Face Mask','','',0),(56,'Perfume','','',0),(57,'Roll on','','',0),(58,'Rollet','','',0),(59,'Shower Gel','','',0),(60,'Hair Mask','','',0),(61,'Foundation','','',0),(62,'Whitining Cream','','',0),(63,'Body Cream','','',0),(64,'Body Spray','','',0),(65,'Face Cleanser','','',0),(66,'Eye Cream','','',0),(67,'Eye Liner','','',0),(68,'امبول','','',0),(69,'ampoules','','',0),(70,'vail','','',0),(71,'Drops','','',0),(72,'VIAL','','',0),(73,'Sachets','','',0),(74,'SOAP','','',0),(75,'Nasel Spray','','',0),(76,'Vaginal Suppositories','','',0),(77,'Spray','','',0),(78,'Mouthwash','','',0),(79,'Gel','','',0),(80,'Vaginal Douche','','',0),(81,'PAINT','','',0),(82,'Powder','','',0),(83,'Inhalations','','',0),(84,'Disinfectant','','',0),(85,'Skin Cleanser','','',0),(86,'HIAR OIL','','',0),(87,'Tablets & Capsules','','',0),(88,'ampoul&vial','','',0),(89,'skin formula','','',0),(90,'vit tab&cap','','',0),(91,'antibiotic tab&cap','','',0),(92,'antibiotic amp&viall','','',0),(93,'vit amp&vial','','',0),(94,'مستلزمات','','',0),(95,'amp','','',0),(96,'amp7','','',0),(97,'amp&vial','','',0),(98,'COUGH SYR','','',0),(99,'G.I.T SYR','','',0),(100,'C.N.S SYR','','',0),(101,'DRUG UNDER COOL','','',0),(102,'ANTIBIOTIC SYR','','',0),(103,'vaginal supp','','',0),(104,'VAG SUPP TAB  CREAM','','',0),(105,'تركيبات','','',0),(106,'محاليل','','',0),(107,'VITAMINS','','',0),(108,'CREAMS,OINTMENT AND GELS','','',0),(109,'SERUM',NULL,'',0),(110,'OIL',NULL,'',0),(111,'adhesive tap',NULL,'',0),(112,'others',NULL,'',0),(113,'سرنجة',NULL,'',0),(114,'مناديل',NULL,'',0);
/*!40000 ALTER TABLE `drugformula` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `employee`
--

DROP TABLE IF EXISTS `employee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `employee` (
  `E_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(50) DEFAULT NULL,
  `Phone` varchar(20) DEFAULT NULL,
  `Mobile` varchar(20) DEFAULT NULL,
  `Email` varchar(30) DEFAULT NULL,
  `Salary` decimal(12,3) DEFAULT NULL,
  `BirthDate` date DEFAULT NULL,
  `Qualification` varchar(50) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Emp_visible` bit(1) DEFAULT b'1',
  `Emp_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`E_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `employee`
--

LOCK TABLES `employee` WRITE;
/*!40000 ALTER TABLE `employee` DISABLE KEYS */;
/*!40000 ALTER TABLE `employee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expiration_date`
--

DROP TABLE IF EXISTS `expiration_date`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `expiration_date` (
  `Expiration_Date_ID` int(11) NOT NULL AUTO_INCREMENT,
  `E_Date` datetime DEFAULT NULL,
  `Num` int(11) DEFAULT NULL,
  PRIMARY KEY (`Expiration_Date_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=98 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expiration_date`
--

LOCK TABLES `expiration_date` WRITE;
/*!40000 ALTER TABLE `expiration_date` DISABLE KEYS */;
/*!40000 ALTER TABLE `expiration_date` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `export`
--

DROP TABLE IF EXISTS `export`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `export` (
  `Ex_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Export_E_ID` int(11) DEFAULT NULL,
  `Type` varchar(45) DEFAULT NULL,
  `Amount` decimal(12,3) DEFAULT NULL,
  `Date` datetime DEFAULT NULL,
  `Description` varchar(100) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `U_ID` int(11) DEFAULT NULL,
  `Export_visible` int(11) DEFAULT '1',
  PRIMARY KEY (`Ex_ID`),
  KEY `Export_E_ID` (`Export_E_ID`),
  KEY `Us_ID` (`U_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `export`
--

LOCK TABLES `export` WRITE;
/*!40000 ALTER TABLE `export` DISABLE KEYS */;
/*!40000 ALTER TABLE `export` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fill_gvafter30`
--

DROP TABLE IF EXISTS `fill_gvafter30`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fill_gvafter30` (
  `أسم الدواء` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `عدد العلب` tinyint(4) NOT NULL,
  `عدد الوحدات` tinyint(4) NOT NULL,
  `أسم المخزن` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fill_gvafter30`
--

LOCK TABLES `fill_gvafter30` WRITE;
/*!40000 ALTER TABLE `fill_gvafter30` DISABLE KEYS */;
/*!40000 ALTER TABLE `fill_gvafter30` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fill_gvafter60`
--

DROP TABLE IF EXISTS `fill_gvafter60`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fill_gvafter60` (
  `أسم الدواء` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `عدد العلب` tinyint(4) NOT NULL,
  `عدد الوحدات` tinyint(4) NOT NULL,
  `أسم المخزن` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fill_gvafter60`
--

LOCK TABLES `fill_gvafter60` WRITE;
/*!40000 ALTER TABLE `fill_gvafter60` DISABLE KEYS */;
/*!40000 ALTER TABLE `fill_gvafter60` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fill_gvafter90`
--

DROP TABLE IF EXISTS `fill_gvafter90`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fill_gvafter90` (
  `أسم الدواء` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `عدد العلب` tinyint(4) NOT NULL,
  `عدد الوحدات` tinyint(4) NOT NULL,
  `أسم المخزن` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fill_gvafter90`
--

LOCK TABLES `fill_gvafter90` WRITE;
/*!40000 ALTER TABLE `fill_gvafter90` DISABLE KEYS */;
/*!40000 ALTER TABLE `fill_gvafter90` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fill_gvexpired`
--

DROP TABLE IF EXISTS `fill_gvexpired`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `fill_gvexpired` (
  `MSE` tinyint(4) NOT NULL,
  `أسم الدواء` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `عدد العلب` tinyint(4) NOT NULL,
  `عدد الوحدات` tinyint(4) NOT NULL,
  `أسم المخزن` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fill_gvexpired`
--

LOCK TABLES `fill_gvexpired` WRITE;
/*!40000 ALTER TABLE `fill_gvexpired` DISABLE KEYS */;
/*!40000 ALTER TABLE `fill_gvexpired` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `formbuttons`
--

DROP TABLE IF EXISTS `formbuttons`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `formbuttons` (
  `FormButtons_ID` int(11) NOT NULL AUTO_INCREMENT,
  `FormID` int(11) DEFAULT NULL,
  `Button_Name` varchar(50) DEFAULT NULL,
  `Button_Activity` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`FormButtons_ID`),
  KEY `frmid_idx` (`FormID`)
) ENGINE=InnoDB AUTO_INCREMENT=307 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `formbuttons`
--

LOCK TABLES `formbuttons` WRITE;
/*!40000 ALTER TABLE `formbuttons` DISABLE KEYS */;
INSERT INTO `formbuttons` (`FormButtons_ID`, `FormID`, `Button_Name`, `Button_Activity`) VALUES (1,1,'btnSave','Save'),(2,1,'PharmacyData','Open'),(3,2,'buttonItemPharmaciests','Open'),(4,2,'btnSave','Save'),(5,2,'btnUpdate','Update'),(6,2,'btnDelete','Delete'),(12,3,'Employee','Open'),(13,3,'btnSave','Save'),(14,3,'btnUpdate','Update'),(15,3,'btnDelete','Delete'),(16,4,'AddStore','Open'),(17,4,'btnSave','Save'),(18,4,'btnUpdate','Update'),(19,4,'btnDelete','Delete'),(20,5,'buttonItemConvert','Open'),(21,5,'btnSave','Save'),(22,6,'ConvertExpiredToStore','Open'),(23,6,'btnTransfer','Transfer'),(24,6,'btnPrint','Print'),(27,7,'buttonItemEmployeeReport','Open'),(28,8,'buttonItemStoreRpt','Open'),(33,9,'buttonItemResponsibleRpt','Open'),(34,10,'buttonItemEmpExpensesRpt','Open'),(37,11,'buttonItemRaseedRpt','Open'),(40,12,'AddDepartment','Open'),(41,12,'btnSave','Save'),(42,12,'btnUpdate','Update'),(43,12,'btnDelete','Delete'),(44,13,'AddMedicine','Open'),(45,13,'btnSave','Save'),(46,13,'btnUpdate','Update'),(47,13,'btnDelete','Delete'),(48,14,'AlterMedicen','Open'),(49,14,'btnSave','Save'),(50,15,'Notebookshortcomings','Open'),(51,15,'btnShow','Show'),(52,15,'btnPrint','Print'),(53,15,'btnSave','Save'),(54,15,'btnDelete','Delete'),(55,16,'drugFormula','Open'),(56,16,'btnSave','Save'),(57,16,'btnUpdate','Update'),(58,16,'btnDelete','Delete'),(59,17,'PrintBarcode','Open'),(60,17,'btnPrint','Print'),(61,18,'Search','Open'),(62,19,'buttonItemDepRpt','Open'),(65,20,'buttonItemMedicineRpt','Open'),(68,21,'buttonItemAlterRpt','Open'),(71,22,'buttonItemCurrentRpt','Open'),(74,23,'buttonItemFinishedRpt','Open'),(77,24,'buttonItemExpiredRpt','Open'),(80,25,'buttonItemExpiredPeriodRpt','Open'),(83,26,'buttonItemRakdaRpt','Open'),(86,27,'buttonItemNotMoved','Open'),(89,28,'buttonItemMovedWeak','Open'),(92,29,'buttonItemMovement','Open'),(95,29,'btnPrint','Print'),(96,30,'Customers','Open'),(97,30,'bnSave','Save'),(98,30,'btnUpdate','Update'),(99,30,'btnDelete','Delete'),(100,31,'CustomersAccounts','Open'),(101,31,'btnShow','Save'),(102,32,'buttonItemCustomersReport','Open'),(105,33,'buttonItemCreditRpt','Open'),(108,34,'btnCustomerwithinPeriod','Open'),(111,35,'Companies','Open'),(112,35,'btnSave','Save'),(113,35,'btnUpdate','Update'),(114,35,'btnDelete','Delete'),(115,36,'Delegates','Open'),(116,36,'btnSave','Save'),(117,36,'btnUpdate','Update'),(118,36,'btnDelete','Delete'),(119,37,'DelegatesAccounts','Open'),(120,37,'BtnOK','Save'),(121,38,'buttonItemComRpt','Open'),(124,39,'buttonItemDelegateRpt','Open'),(127,40,'buttonItemDebitRpt','Open'),(130,41,'buttonItemDelegatePrices','Open'),(133,42,'sellBill','Open'),(134,42,'btnSave','Save'),(135,42,'btnPrint','Print'),(136,43,'ReturnedsellBill','Open'),(137,43,'btnSave','Save'),(138,43,'btnPrint','Print'),(139,44,'PurOrder','Open'),(140,44,'btnSave','Save'),(141,45,'DeliverOrder','Open'),(142,45,'btnSave','Save'),(143,45,'btnDeliver','Deliver'),(144,46,'PurBill','Open'),(145,46,'btnSave','Save'),(146,46,'btnPrint','Print'),(147,46,'btnPrintCode','Barcode'),(148,47,'ReturnedPurBill','Open'),(149,47,'btnSave','Save'),(150,47,'btnPrint','Print'),(151,48,'HalekBill','Open'),(152,48,'btnSave','Save'),(153,48,'btnPrint','Print'),(154,49,'buttonItemInvRpt','Open'),(155,49,'BtnShow','Show'),(156,50,'buttonItemDailySalesRpt','Open'),(159,51,'buttonItemTotalSalesRpt','Open'),(162,52,'buttonItemTotalPurRpt','Open'),(165,53,'buttonItemAllSales','Open'),(168,54,'buttonItemAllPurchases','Open'),(171,55,'buttonItemTreasuryAccount','Open'),(172,55,'btnShow','Show'),(174,56,'buttonItemTotalSalesTime','Open'),(177,57,'btntotalProfitInPeriod','Open'),(180,58,'Notices','Open'),(181,58,'btnSave','Save'),(182,59,'AddExport','Open'),(183,59,'btnSave','Save'),(184,59,'btnUpdate','Update'),(185,59,'btnDelete','Delete'),(186,60,'buttonItemImpExRpt','Open'),(189,61,'buttonItemDBSetting','Open'),(190,61,'btnSave','Save'),(191,62,'buttonItemSettings','Open'),(192,62,'btnSave','Save'),(193,63,'buttonItemCurrency','Open'),(194,63,'btnSave','Save'),(195,64,'btnRecycleBin','Open'),(196,65,'Users','Open'),(197,65,'btnSave','Save'),(198,65,'btnUpdate','Update'),(199,65,'btnDelete','Delete'),(200,66,'btnItmUserGroup','Open'),(201,66,'btnSave','Save'),(202,66,'btnUpdate','Update'),(203,66,'btnDelete','Delete'),(204,67,'btnPOS','Open'),(205,67,'btnSave','Save'),(206,67,'btnUpdate','Update'),(207,67,'btnDelete','Delete'),(208,68,'btnPOSReport','Open'),(209,68,'btnShow','Show'),(210,69,'Backup','Open'),(211,70,'Restore','Open'),(212,71,'MergeStores','Open'),(213,71,'btnSave','Save'),(214,72,'PharmaciesReport','Open'),(217,73,'ConvertBetweenReport','Open'),(220,74,'ConvertStoreExpiredReport','Open'),(223,75,'BeginingBalances','Open'),(224,75,'btnAdd','Add'),(225,75,'labelItemSave','Save'),(226,75,'labelItemUpdate','Update'),(227,75,'labelItemDelete','Delete'),(228,76,'FormNotebookReport','Open'),(230,76,'btnPrint','Print'),(232,77,'CustomersGroups','Open'),(233,77,'btnSave','Save'),(234,77,'btnUpdate','Update'),(235,77,'btnDelete','Delete'),(236,78,'DistributionCompanies','Open'),(237,78,'btnSave','Save'),(238,78,'btnUpdate','Update'),(239,78,'btnDelete','Delete'),(240,79,'SellReport','Open'),(243,80,'PurchaseReport','Open'),(246,81,'POrderReport','Open'),(247,81,'btnShow','Show'),(248,82,'ReturnedReport','Open'),(251,83,'PointOfSales','Open'),(252,83,'btnSave','Save'),(253,83,'btnUpdate','Update'),(254,83,'btnDelete','Delete'),(255,84,'FormReportPOS','Open'),(256,84,'btnShow','Show'),(257,85,'GeneralSettings','Open'),(258,85,'btnSave','Save'),(261,86,'FormReportCustomerOperations','Open'),(262,87,'FormReportCustomerDrugs','Open'),(267,88,'FormReporAllCompany','Open'),(270,89,'btnTransaction','Open'),(271,90,'CompanyDis','Open'),(272,90,'btnSave','Save'),(273,90,'btnUpdate','Update'),(274,90,'btnDelete','Delete'),(275,91,'btnAllInvoices','Open'),(276,92,'btnDailySales','Open'),(277,93,'btnReturnValue','Open'),(278,85,'btnShowAllUsers','Show'),(279,94,'FormReportdrugs_statistics','Open'),(280,95,'btn_CustomerOrder','Open'),(281,96,'btn_statistics_customer_delegate','Open'),(282,97,'btn_Delegates_Order','Open'),(283,98,'btnInvoiceProfit','Open'),(284,99,'btn_Totals','Open'),(285,100,'btn_ScreenValues','Open'),(286,101,'btnIssuingCheques','Open'),(287,102,'btnChequesLimits','Open'),(288,103,'btnChequesScheduling','Open'),(289,104,'btnItm_warning','Open'),(290,105,'btnTreasuryConversions','Open'),(291,106,'btnCheques_Rpt','Open'),(292,107,'btn_ConvertTransition','Open'),(293,108,'btn_TreasuryTransition','Open'),(294,109,'btn_UserLogs','Open'),(295,111,'FormReportTotalSalesTime','Open'),(296,114,'btnItmSendingReports','Open'),(297,115,'btnSettelment','Open'),(298,116,'btnItmDosage','Open'),(299,116,'btnSave','Save'),(300,116,'btnUpdate','Update'),(301,116,'btnDelete','Delete'),(302,117,'btn_drug_statistics','Open'),(303,177,'btnShow','Show'),(304,118,'btnItmCard','Open'),(305,119,'btnSettlementStore','Open'),(306,120,'btn_VisaTransactions','Open');
/*!40000 ALTER TABLE `formbuttons` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `forms`
--

DROP TABLE IF EXISTS `forms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `forms` (
  `Forms_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Form_Name` varchar(100) DEFAULT NULL,
  `FormArabicName` varchar(100) DEFAULT NULL,
  `FormEnglishName` varchar(100) DEFAULT NULL,
  `FormType` varchar(45) DEFAULT NULL,
  `TabName` varchar(45) DEFAULT NULL,
  `CrystalAr` varchar(150) DEFAULT NULL,
  `CrystalEn` varchar(150) DEFAULT NULL,
  PRIMARY KEY (`Forms_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=121 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `forms`
--

LOCK TABLES `forms` WRITE;
/*!40000 ALTER TABLE `forms` DISABLE KEYS */;
INSERT INTO `forms` (`Forms_ID`, `Form_Name`, `FormArabicName`, `FormEnglishName`, `FormType`, `TabName`, `CrystalAr`, `CrystalEn`) VALUES (1,'AddPharmacyData','الصيدلية','Pharmacy',NULL,NULL,NULL,NULL),(2,'Pharmacies','الصيدليات المجاورة','Pharmacies nearby',NULL,NULL,NULL,NULL),(3,'Employees','الموظفين','Employees',NULL,NULL,NULL,NULL),(4,'Stores','المخازن','Stores',NULL,NULL,NULL,NULL),(5,'ConvertToStore','التحويل بين المخازن','Convert between stores',NULL,NULL,NULL,NULL),(6,'ConvertExpiredToStore','تحويل الأدوية المنتهية الصلاحية','Transfer Expired Drugs',NULL,NULL,NULL,NULL),(7,'FormReportEmployee','تقرير الموظفين','Employee Report',NULL,NULL,NULL,NULL),(8,'FormReportCompany','تقرير الشركات','Companies Report',NULL,NULL,NULL,NULL),(9,'FormReportEmployeeStore','تقرير المسئول عن المخازن','Responsilble for Stores report',NULL,NULL,NULL,NULL),(10,'ExportEmployee','مصروفات موظف خلال فتره','Employee Expenses in Period',NULL,NULL,NULL,NULL),(11,'FormReportAllcostInStores','رصيد الصيدلية فى المخازن','The balance of the pharmacy in Stores','Report','Pharmacy','CrystalReportAllCostInStores_New_Ar','CrystalReportAllCostInStores_New'),(12,'Departments','الأقسام','Departments',NULL,NULL,NULL,NULL),(13,'Medicine','الأدويه','Drugs',NULL,NULL,NULL,NULL),(14,'AddAlternativeDrugsNew','الإدوية البديلة','Alternative Drugs',NULL,NULL,NULL,NULL),(15,'Notebookshortcomings','كشكول النواقص','Notebook shortcomings',NULL,NULL,NULL,NULL),(16,'DrugFormula','الشكل الدوائى','Dosage Form',NULL,NULL,NULL,NULL),(17,'MinimumPrice','طباعة باركود','Print Barcode',NULL,NULL,NULL,NULL),(18,'DrugSearch','البحث','Searching',NULL,NULL,NULL,NULL),(19,'FormReportDept','تقرير الأقسام','Department Report',NULL,NULL,NULL,NULL),(20,'FormReportMedicine','تقرير الأدويه','Drug Report',NULL,NULL,NULL,NULL),(21,'AlterMedecinReport','الأدوية البديلة','Alternative Drugs',NULL,NULL,NULL,NULL),(22,'CurrentMedicen','مخزون الأدويه الحاليه','Current Drugs in stores','Report','Drugs','CrystalReportStoreMedicineForeAll_Ar','CrystalReportStoreMedicineForeAll'),(23,'MinimumNeeds','كميات الأدويه المنتهيه','Finished Drugs ','Report','Drugs','MinimumNeedReport_Ar','MinimumNeedReport'),(24,'Expiredate','الأدوية منتهية الصلاحيه','Expired Drugs','','','',''),(25,'FormReportExpiredInPeriod','الأدويه منتهية الصلاحية خلال فتره','Expired Drugs in Period','Report','Drugs','CrystalReportExpiredInPeriod_Ar','CrystalReportExpiredInPeriod'),(26,'FormReportStagnant','الأصناف الراكدة والمتحركة','Items Movement','Report','Drugs','CrystalReportStagnant_Ar','CrystalReportStagnant'),(27,'ProductNotMoved','الأدوية الراكدة','Stagnant drugs',NULL,NULL,NULL,NULL),(28,'ProductMovedWeak','الأدويـه ذات حركة ضعيفة','Drugs with a weak movement',NULL,NULL,NULL,NULL),(29,'ItemMovement','حركة الأصناف','Item movement',NULL,NULL,NULL,NULL),(30,'Customers','العملاء','Customers',NULL,NULL,NULL,NULL),(31,'FormCustomerAccount','حساب العملاء','Customer Accounts',NULL,NULL,NULL,NULL),(32,'FormReportCustomer','تقرير العملاء','Customer Report',NULL,NULL,NULL,NULL),(33,'credit','مديونيه عن','Credit','','','',''),(34,'FormReportCustomerWithinPeriodcs','حسابات العملاء خلال فتره','Customers account within period',NULL,NULL,NULL,NULL),(35,'AddCompany','الشركات المنتجة','Producer Companies',NULL,NULL,NULL,NULL),(36,'Delegates','المتعامل معهم','Delegates',NULL,NULL,NULL,NULL),(37,'CusAndDeleAccounts','حسابات المتعامل معهم','Delegates Account',NULL,NULL,NULL,NULL),(38,'FormReportMotherCompany','تقرير الشركات المنتجة','Producer Companies Report',NULL,NULL,NULL,NULL),(39,'FormReportDelegate','تقرير المتعامل معه','Delegate Report',NULL,NULL,NULL,NULL),(40,'Debt','مديونيه إلى','Debit',NULL,NULL,NULL,NULL),(41,'FormReportDelegatePrices','أسعار مورد خلال فتره','Delegate Prices within period','Report','Invoices','CrystalReportDelegatePrices_Ar','CrystalReportDelegatePrices'),(42,'FormSales','فاتوره مبيعات','Sales Invoice',NULL,NULL,NULL,NULL),(43,'ReturnedBuy2','فاتوره مرتجع بيع','Sales Returned Invoice',NULL,NULL,NULL,NULL),(44,'PurInvoiceOrder','أمر فاتورة شراء','Purchase Order',NULL,NULL,NULL,NULL),(45,'PurInvoiceOrderDeliver','تسليم أمر فاتوره شراء','Deliver Purchase order',NULL,NULL,NULL,NULL),(46,'PurBill','فاتوره مشتريات','Purchase Invoice',NULL,NULL,NULL,NULL),(47,'Returnedsale','فاتوره مرتجع شراء','Purchase Returned Invoice',NULL,NULL,NULL,NULL),(48,'ReturnedHalek','فاتوره هالك','Mortal Invoice',NULL,NULL,NULL,NULL),(49,'BillReport','تقرير الفاتورة','Invoice Report',NULL,NULL,NULL,NULL),(50,'FormReportDailySales','تقرير المبيعات اليومية','Daily sales report','Report','Invoices','CrystalReportDailySales_Ar','CrystalReportDailySales'),(51,'FormReportTotalSales','تقرير أجمالى مبيعات','Total Sales Report',NULL,NULL,NULL,NULL),(52,'FormReportTotalPur','تقرير إجمالى المشتريات','Total Purchases Report','Report','Invoices','CrystalReportTotal_Daily_Sales_Companys_Ar','CrystalReportTotal_Daily_Sales_Companys'),(53,'FormReport_Profit','كل المبيعات خلال فترة','All Sales in period','Report','Invoices','CrystalReportProfitSale_Ar','CrystalReportProfitSale'),(54,'FormReport_ProfitPurchase','كل المشتريات خلال فترة','All Purchases in period','Report','Invoices','CrystalReportProfitBuy_Ar','CrystalReportProfitBuy'),(55,'FormReportTreasury_Account','حساب الخزينة','Treasury Account','Report','Invoices','CrystalReportTreasury_Account_Ar','CrystalReportTreasury_Account'),(56,'buttonItemTotalSalesTime','تقرير مبيعات إجمالى فى الساعة','Total Sales in hour report',NULL,NULL,NULL,NULL),(57,'FormReportProfit','تقرير الأرباح خلال فتره','Profits within period report','Report','Invoices','CrystalReportProfit_Ar','CrystalReportProfit'),(58,'Ash3ar','أشعارات الخصم والإضافة','Discount and Added Notices',NULL,NULL,NULL,NULL),(59,'Export','الصادرات والواردات','Exports and Revenues',NULL,NULL,NULL,NULL),(60,'ExportReport','الصادرات والواردات خلال فتره','Exports and Revenues in Period',NULL,NULL,NULL,NULL),(61,'DataBase_Setting','إعداد قاعدة بيانات','Database Setting',NULL,NULL,NULL,NULL),(62,'Settings','إعدادات الأجهزة','Devices Settings',NULL,NULL,NULL,NULL),(63,'Currency','إعدادات العملات','Currency Settings',NULL,NULL,NULL,NULL),(64,'RecycleBin','سلة المحذوفات','Recycle Bin',NULL,NULL,NULL,NULL),(65,'Users','المستخدمين','Users',NULL,NULL,NULL,NULL),(66,'UserGroup2','مجموعات المستخدمين','User Group',NULL,NULL,NULL,NULL),(67,'PointOfSales','نقطة البيع','Point of Sales',NULL,NULL,NULL,NULL),(68,'FormReportPOS','تقرير نقاط البيع','POS Report',NULL,NULL,NULL,NULL),(69,'Backup','عمل نسخة إحتياطية','Backup',NULL,NULL,NULL,NULL),(70,'Restore','إسترجاع نسخة إحتياطية','Restore',NULL,NULL,NULL,NULL),(71,'MergeStores','دمج مخازن','Merge Stores',NULL,NULL,NULL,NULL),(72,'PharmaciesReport','تقرير الصيدليات المجاورة','Pharmacies Report',NULL,NULL,NULL,NULL),(73,'ConvertBetweenReport','تقرير التحويل بين المخازن','Convert between Stores Report','Report','Pharmacy','CrystalConvertBetweenReport_Ar','CrystalConvertBetweenReport'),(74,'ConvertStoreExpiredReport','تقرير التحويل إلى مخزن منتهى الصلاحية','Convert to Expired Store Report','Report','Pharmacy','CrystalConvertStoreExpiredReport_Ar','CrystalConvertStoreExpiredReport'),(75,'BeginingBalances','الأرصدة الإفتتاحية للأدوية','Drugs Begining Balances',NULL,NULL,NULL,NULL),(76,'FormNotebookReport','تقرير كشكول النواقص','Notebook Shortcomings Report','Report','Drugs','CrystalReportNoteBook_Ar',NULL),(77,'CustomersGroups','مجموعات العملاء','Customers Groups',NULL,NULL,NULL,NULL),(78,'DistributionCompanies','شركات التوزيع','Distribution Companies',NULL,NULL,NULL,NULL),(79,'SellReport','إجمالى المبيعات خلال فترة','Total Sales in Period','Report','Invoices','CrystalSellReport_Ar','CrystalSellReport'),(80,'PurchaseReport','إجمالى المشتريات خلال فترة','Total Purchases in Period','Report','Invoices','CrystalPurchaseReport_Ar','CrystalPurchaseReport'),(81,'POrderReport','طباعة أمر الشراء','Print Purchase Order',NULL,NULL,NULL,NULL),(82,'ReturnedReport','تقرير مرتجعات البيع','Returned Sales Invoices Report','Report','Invoices','CrystalReturnedReport_Ar','CrystalReturnedReport'),(83,'PointOfSales','نقطة البيع','Point of Sales',NULL,NULL,NULL,NULL),(84,'FormReportPOS','تقرير نقاط البيع','POS Report',NULL,NULL,NULL,NULL),(85,'GeneralSettings','إعدادات عامة','General Settings',NULL,NULL,NULL,NULL),(86,'FormReportCustomerOperations','تقرير معاملات العملاء','Customers Deals Report',NULL,NULL,NULL,NULL),(87,'FormReportCustomerDrugs','تقرير أدوية العملاء','Customers Drugs Reports',NULL,NULL,NULL,NULL),(88,'FormReporAllCompany','تقرير أدوية الشركات','Company Drugs Reports',NULL,NULL,NULL,NULL),(89,'FormReportTransactions','تقرير المعاملات','Transactions Report','Report','Invoices','TransactionsCrystalReport_Ar','TransactionsCrystalReport'),(90,'DistributionCompanies','شركات التوزيع','Distribution Companies',NULL,NULL,NULL,NULL),(91,'AllSalesInvoicesReport','تقرير فواتير المبيعات','All Sales Invoices','','','',''),(92,'SellDetailsReport','تقرير إجمالى المبيعات باليوم','Daily Sales Report','Report','Invoices','CrystalSellDetailsReport_Ar','CrystalSellDetailsReport'),(93,'Returns_Value','تقرير قيمة المرتجعات','Value Of Returns Report',NULL,NULL,NULL,NULL),(94,'FormReportdrugs_statistics','تقرير الأدوية الأكثر ربيحة خلال فتره','Most Profit Drugs Report Within Period','Report','Drugs','CR_drugs_statistics_Ar','CR_drugs_statistics_En'),(95,'FormReportCustomerOrder','تقرير حركات العملاء خلال فتره','Customers Movement Report Within Period',NULL,NULL,NULL,NULL),(96,'Screen_statistics_customer_delegate','إحصائيات العملاء والموردين','Customers and Delegates Statistics',NULL,NULL,NULL,NULL),(97,'FormReportDelegateOrder','تقرير حركات المتعامل معهم خلال فتره','Delegates Movement Report Within Period',NULL,NULL,NULL,NULL),(98,'FormReport_InvoiceProfit','تقرير ربحية الفواتير خلال فترة ','Invoices Profits Report Within Period','Report','Invoices','CR_InvoiceProfit_Ar','CR_InvoiceProfit'),(99,'ScreenTotals','شاشة الإجماليات','Totals Screen',NULL,NULL,NULL,NULL),(100,'ScreenValues','شاشة إجمالى النقدية','Total Cash Screen',NULL,NULL,NULL,NULL),(101,'IssuingCheques','إصدار الشيكات','Issuing Cheques',NULL,NULL,NULL,NULL),(102,'ChequesLimits','الحد الأقصى للشيكات','Maximum Cheques',NULL,NULL,NULL,NULL),(103,'ChequesScheduling','جدوله الشيكات','Cheques Scheduling',NULL,NULL,NULL,NULL),(104,'ChequeConfirmation','إنذار الشيكات','Cheques Alert',NULL,NULL,NULL,NULL),(105,'TreasuryConversions','التحويل بين الخزائن','Treasury Conversion',NULL,NULL,NULL,NULL),(106,'Cheques_Report','تقرير الشيكات خلال شهر','Cheques in month report',NULL,NULL,NULL,NULL),(107,'FormReportConvertTransition','تقرير التحويل بين الخزائن خلال فتره ','Treasury Conversion Report Within Period','Report','Exports and Revenues','CR_ConvertTransition_Ar','CR_ConvertTransition_En'),(108,'FormReportTreasuryTransition','تقرير تعاملات الخزينه خلال فتره','Treasury Transition Report Within Period',NULL,NULL,NULL,NULL),(109,'FormReportUserLogs','تقرير سجل المستخدمين خلال فتره','Users Logs Report Within Period',NULL,NULL,NULL,NULL),(111,'FormReportTotalSalesTime','تقرير مبيعات إجمالى فى الساعة','Total Sales in hour report','Report','Invoices','CrystalReportTotal_Daily_Sales_Ar2','CrystalReportTotal_Daily_Sales2'),(114,'SendingReports','إرسال التقارير','Sending Reports',NULL,NULL,NULL,NULL),(115,'StoreSettlement','جرد المخازن','Store Settlement',NULL,NULL,NULL,NULL),(116,'Dosages','الجرعات','Dosages',NULL,NULL,NULL,NULL),(117,'FormReportdrugs_statistics','تقرير الأدوية الأكثر ربحية خلال فتره','Most Profit Drugs Report Within Period',NULL,NULL,NULL,NULL),(118,'MinistryOfHealthCard','كارت وزارة الصحة','Ministry of Health Card',NULL,NULL,NULL,NULL),(119,'ReportFormSettlement','تقرير جرد المخازن','Report Store Settlement',NULL,NULL,NULL,NULL),(120,'VisaTransactionsReport','تقرير معاملات الفيزا','Visa Transactions Report',NULL,NULL,NULL,NULL);
/*!40000 ALTER TABLE `forms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `general_setting`
--

DROP TABLE IF EXISTS `general_setting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `general_setting` (
  `SG_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SG_FontSize` int(11) DEFAULT NULL,
  `SG_Printer` varchar(200) DEFAULT NULL,
  `SG_PrinterReceipt` varchar(200) DEFAULT NULL,
  `SG_lang` varchar(15) DEFAULT NULL,
  `SG_Store_ID` int(11) DEFAULT NULL,
  `SG_Customer_ID` int(11) DEFAULT NULL,
  `SG_Vendor_ID` int(11) DEFAULT NULL,
  `SG_itemgroup_ID` int(11) DEFAULT NULL,
  `SG_BarcodeWay` varchar(45) DEFAULT NULL,
  `SG_DateSystem` varchar(45) DEFAULT NULL,
  `SG_DateReport` varchar(45) DEFAULT NULL,
  `SG_PrintInvAfterSavePur` bit(1) DEFAULT NULL,
  `SG_DefaultPayWayPur` varchar(45) DEFAULT NULL,
  `SG_PurQty` int(11) DEFAULT NULL,
  `SG_DisPur` double DEFAULT NULL,
  `SG_TaxPur` double DEFAULT NULL,
  `SG_PrintInvAfterSave` bit(1) DEFAULT NULL,
  `SG_DefaultPayWay` varchar(45) DEFAULT NULL,
  `SG_SWBPrintInv` bit(1) DEFAULT NULL,
  `SG_DisSale` double DEFAULT NULL,
  `SG_UID` int(11) DEFAULT NULL,
  `SG_DatabasePath` varchar(350) DEFAULT NULL,
  `SG_Dashboard` bit(1) DEFAULT b'1',
  `SG_ActivePurchaseDiscount` bit(1) DEFAULT b'1',
  `SG_ActiveSaleDiscount` bit(1) DEFAULT b'1',
  `SG_ShowMedicineData` bit(1) DEFAULT b'1',
  `SG_ShowSalePointData` bit(1) DEFAULT b'1',
  `SG_PrinterMinistryCardReceipt` varchar(200) DEFAULT NULL,
  `SG_OpenAccountScreen` bit(1) DEFAULT b'1',
  `SG_SaleUnitMedicinebyPack` bit(1) DEFAULT b'1',
  `SG_pur_international` bit(1) DEFAULT b'1',
  `SG_pur_qr` bit(1) DEFAULT b'1',
  `SG_sales_local` bit(1) DEFAULT b'1',
  `SG_sales_international` bit(1) DEFAULT b'1',
  `SG_sales_qr` bit(1) DEFAULT b'1',
  `SG_autosave_purOrder` bit(1) DEFAULT b'1',
  PRIMARY KEY (`SG_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `general_setting`
--

LOCK TABLES `general_setting` WRITE;
/*!40000 ALTER TABLE `general_setting` DISABLE KEYS */;
/*!40000 ALTER TABLE `general_setting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `generalsettings`
--

DROP TABLE IF EXISTS `generalsettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `generalsettings` (
  `GS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `GS_BarcodeType` varchar(45) DEFAULT NULL,
  `GS_BarcodePrinter` varchar(150) DEFAULT NULL,
  `GS_ReceiptPrinter` varchar(150) DEFAULT NULL,
  `GS_InvoiceSize` varchar(45) DEFAULT NULL,
  `GS_ReportPrinter` varchar(150) DEFAULT NULL,
  `GS_InvNo` varchar(45) DEFAULT NULL,
  `GS_DrugName` varchar(10) DEFAULT NULL,
  `GS_Invoice` varchar(45) DEFAULT NULL,
  `GS_POS` int(11) DEFAULT NULL,
  PRIMARY KEY (`GS_ID`),
  KEY `GS_POS_idx` (`GS_POS`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `generalsettings`
--

LOCK TABLES `generalsettings` WRITE;
/*!40000 ALTER TABLE `generalsettings` DISABLE KEYS */;
/*!40000 ALTER TABLE `generalsettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `get_allbuttons`
--

DROP TABLE IF EXISTS `get_allbuttons`;
/*!50001 DROP VIEW IF EXISTS `get_allbuttons`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `get_allbuttons` AS SELECT 
 1 AS `Forms_ID`,
 1 AS `FormArabicName`,
 1 AS `FormEnglishName`,
 1 AS `Open`,
 1 AS `Save`,
 1 AS `Update`,
 1 AS `Delete`,
 1 AS `Barcode`,
 1 AS `Deliver`,
 1 AS `ExportExcel`,
 1 AS `Print`,
 1 AS `Show`,
 1 AS `Transfer`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `get_buttons_permissions`
--

DROP TABLE IF EXISTS `get_buttons_permissions`;
/*!50001 DROP VIEW IF EXISTS `get_buttons_permissions`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `get_buttons_permissions` AS SELECT 
 1 AS `Check`,
 1 AS `Button_Name`,
 1 AS `Form_Name`,
 1 AS `U_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `get_currentprice`
--

DROP TABLE IF EXISTS `get_currentprice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `get_currentprice` (
  `PurshasePriceWZOUTDiscount` tinyint(4) NOT NULL,
  `M_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `get_currentprice`
--

LOCK TABLES `get_currentprice` WRITE;
/*!40000 ALTER TABLE `get_currentprice` DISABLE KEYS */;
/*!40000 ALTER TABLE `get_currentprice` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `getbuyinvoices`
--

DROP TABLE IF EXISTS `getbuyinvoices`;
/*!50001 DROP VIEW IF EXISTS `getbuyinvoices`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `getbuyinvoices` AS SELECT 
 1 AS `TYPE`,
 1 AS `BillNum`,
 1 AS `BaidType`,
 1 AS `AmountValue`,
 1 AS `BillDate`,
 1 AS `Dis`,
 1 AS `Total`,
 1 AS `User_ID`,
 1 AS `CName`,
 1 AS `Cash_Amount`,
 1 AS `Visa_Amount`,
 1 AS `Defer_Amount`,
 1 AS `Cash_Chk`,
 1 AS `Defer_Chk`,
 1 AS `Visa_Chk`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `getpurchaseinvoice`
--

DROP TABLE IF EXISTS `getpurchaseinvoice`;
/*!50001 DROP VIEW IF EXISTS `getpurchaseinvoice`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `getpurchaseinvoice` AS SELECT 
 1 AS `TYPE`,
 1 AS `BillNum`,
 1 AS `BaidType`,
 1 AS `AmountValue`,
 1 AS `BillDate`,
 1 AS `Dis`,
 1 AS `Total`,
 1 AS `User_ID`,
 1 AS `Tax`,
 1 AS `Cash_Chk`,
 1 AS `Defer_Chk`,
 1 AS `Visa_Chk`,
 1 AS `Cash_Amount`,
 1 AS `Visa_Amount`,
 1 AS `Defer_Amount`,
 1 AS `CName`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `group_permission`
--

DROP TABLE IF EXISTS `group_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `group_permission` (
  `Group_Permission_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Formbutton` int(11) DEFAULT NULL,
  `Check` bit(1) DEFAULT NULL,
  `groupid` int(11) DEFAULT NULL,
  PRIMARY KEY (`Group_Permission_ID`),
  KEY `fmr_idx` (`Formbutton`),
  KEY `grpid_idx` (`groupid`)
) ENGINE=InnoDB AUTO_INCREMENT=3190 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `group_permission`
--

LOCK TABLES `group_permission` WRITE;
/*!40000 ALTER TABLE `group_permission` DISABLE KEYS */;
INSERT INTO `group_permission` (`Group_Permission_ID`, `Formbutton`, `Check`, `groupid`) VALUES (669,2,'',4),(670,1,'',4),(671,3,'',4),(672,4,'',4),(673,5,'',4),(674,6,'',4),(675,12,'',4),(676,13,'',4),(677,14,'',4),(678,15,'',4),(679,16,'',4),(680,17,'',4),(681,18,'',4),(682,19,'',4),(683,20,'',4),(684,21,'',4),(685,22,'',4),(686,24,'',4),(687,23,'',4),(688,27,'',4),(689,25,'',4),(690,26,'',4),(691,28,'',4),(692,29,'',4),(693,30,'',4),(694,33,'',4),(695,31,'',4),(696,32,'',4),(697,34,'',4),(698,35,'',4),(699,36,'',4),(700,37,'',4),(701,38,'',4),(702,39,'',4),(703,40,'',4),(704,41,'',4),(705,42,'',4),(706,43,'',4),(707,44,'',4),(708,45,'',4),(709,46,'',4),(710,47,'',4),(711,48,'',4),(712,49,'',4),(713,50,'',4),(714,53,'',4),(715,54,'',4),(716,52,'',4),(717,51,'',4),(718,55,'',4),(719,56,'',4),(720,57,'',4),(721,58,'',4),(722,59,'',4),(723,60,'',4),(724,61,'',4),(725,62,'',4),(726,63,'',4),(727,64,'',4),(728,65,'',4),(729,66,'',4),(730,67,'',4),(731,68,'',4),(732,69,'',4),(733,70,'',4),(734,71,'',4),(735,72,'',4),(736,73,'',4),(737,74,'',4),(738,75,'',4),(739,76,'',4),(740,77,'',4),(741,78,'',4),(742,79,'',4),(743,80,'',4),(744,81,'',4),(745,82,'',4),(746,83,'',4),(747,84,'',4),(748,85,'',4),(749,86,'',4),(750,87,'',4),(751,88,'',4),(752,89,'',4),(753,90,'',4),(754,91,'',4),(755,92,'',4),(756,93,'',4),(757,95,'',4),(758,94,'',4),(759,96,'',4),(760,97,'',4),(761,98,'',4),(762,99,'',4),(763,100,'',4),(764,101,'',4),(765,102,'',4),(766,103,'',4),(767,104,'',4),(768,105,'',4),(769,106,'',4),(770,107,'',4),(771,108,'',4),(772,109,'',4),(773,110,'',4),(774,111,'',4),(775,112,'',4),(776,113,'',4),(777,114,'',4),(778,115,'',4),(779,116,'',4),(780,117,'',4),(781,118,'',4),(782,119,'',4),(783,120,'',4),(784,121,'',4),(785,122,'',4),(786,123,'',4),(787,124,'',4),(788,125,'',4),(789,126,'',4),(790,127,'',4),(791,128,'',4),(792,129,'',4),(793,130,'',4),(794,131,'',4),(795,132,'',4),(796,133,'',4),(797,134,'',4),(798,135,'',4),(799,136,'',4),(800,137,'',4),(801,138,'',4),(802,139,'',4),(803,140,'',4),(804,141,'',4),(805,142,'',4),(806,143,'',4),(807,144,'',4),(808,145,'',4),(809,147,'',4),(810,146,'',4),(811,148,'',4),(812,149,'',4),(813,150,'',4),(814,151,'',4),(815,152,'',4),(816,153,'',4),(817,154,'',4),(818,155,'',4),(819,156,'',4),(820,157,'',4),(821,158,'',4),(822,159,'',4),(823,160,'',4),(824,161,'',4),(825,162,'',4),(826,163,'',4),(827,164,'',4),(828,165,'',4),(829,166,'',4),(830,167,'',4),(831,168,'',4),(832,169,'',4),(833,170,'',4),(834,171,'',4),(835,172,'',4),(836,174,'',4),(837,175,'',4),(838,176,'',4),(839,177,'',4),(840,178,'',4),(841,179,'',4),(842,180,'',4),(843,181,'',4),(844,182,'',4),(845,183,'',4),(846,184,'',4),(847,185,'',4),(848,186,'',4),(849,187,'',4),(850,188,'',4),(851,189,'',4),(852,190,'',4),(853,191,'',4),(854,192,'',4),(855,193,'',4),(856,194,'',4),(857,195,'',4),(858,196,'',4),(859,197,'',4),(860,198,'',4),(861,199,'',4),(862,200,'',4),(863,201,'',4),(864,202,'',4),(865,203,'',4),(866,204,'',4),(867,205,'',4),(868,206,'',4),(869,207,'',4),(870,208,'',4),(871,209,'',4),(872,210,'',4),(873,211,'',4),(874,212,'',4),(875,213,'',4),(876,214,'',4),(877,216,'',4),(878,215,'',4),(879,217,'',4),(880,219,'',4),(881,218,'',4),(882,220,'',4),(883,222,'',4),(884,221,'',4),(885,223,'',4),(886,225,'',4),(887,226,'',4),(888,227,'',4),(889,228,'',4),(890,231,'',4),(891,230,'',4),(892,229,'',4),(893,232,'',4),(894,233,'',4),(895,234,'',4),(896,235,'',4),(897,236,'',4),(898,237,'',4),(899,238,'',4),(900,239,'',4),(901,240,'',4),(902,242,'',4),(903,241,'',4),(904,243,'',4),(905,245,'',4),(906,244,'',4),(907,246,'',4),(908,247,'',4),(909,248,'',4),(910,250,'',4),(911,249,'',4),(912,251,'',4),(913,252,'',4),(914,253,'',4),(915,254,'',4),(916,255,'',4),(917,256,'',4),(918,257,'',4),(919,258,'',4),(1180,259,'',4),(1181,260,'',4),(1182,261,'',4),(1183,262,'',4),(1184,263,'',4),(1185,264,'',4),(1186,265,'',4),(1187,266,'',4),(1188,267,'',4),(1709,268,'',4),(1710,269,'',4),(1711,270,'',4),(1718,271,'',4),(1719,272,'',4),(1720,273,'',4),(1721,274,'',4),(1730,275,'',4),(1731,276,'',4),(1732,277,'',4),(1920,278,'',4),(1921,279,'',4),(1923,280,'',4),(1925,281,'',4),(1927,282,'',4),(1929,283,'',4),(1931,284,'',4),(1933,285,'',4),(1935,286,'',4),(1937,287,'',4),(1939,288,'',4),(1941,289,'',4),(1943,290,'',4),(1945,291,'',4),(1947,292,'',4),(1949,293,'',4),(1951,294,'',4),(1953,295,'',4),(3179,296,'',4),(3180,297,'',4),(3181,298,'',4),(3182,299,'',4),(3183,300,'',4),(3184,301,'',4),(3185,302,'',4),(3186,303,'',4),(3187,304,'',4),(3188,305,'',4),(3189,306,'',4);
/*!40000 ALTER TABLE `group_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `halek`
--

DROP TABLE IF EXISTS `halek`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `halek` (
  `Name` tinyint(4) NOT NULL,
  `Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AllOrPart` tinyint(4) NOT NULL,
  `BuyBillNum` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `halek`
--

LOCK TABLES `halek` WRITE;
/*!40000 ALTER TABLE `halek` DISABLE KEYS */;
/*!40000 ALTER TABLE `halek` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `itemmovement`
--

DROP TABLE IF EXISTS `itemmovement`;
/*!50001 DROP VIEW IF EXISTS `itemmovement`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `itemmovement` AS SELECT 
 1 AS `M_ID`,
 1 AS `MedicineName`,
 1 AS `StoreName`,
 1 AS `Expiredate`,
 1 AS `D_DName`,
 1 AS `Inv_Type`,
 1 AS `Qty`,
 1 AS `Unit`,
 1 AS `price`,
 1 AS `Date`,
 1 AS `BillDate`,
 1 AS `NUM`,
 1 AS `Name`,
 1 AS `mQty`,
 1 AS `mUnit`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `itemmovement_excel`
--

DROP TABLE IF EXISTS `itemmovement_excel`;
/*!50001 DROP VIEW IF EXISTS `itemmovement_excel`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `itemmovement_excel` AS SELECT 
 1 AS `M_ID`,
 1 AS `MedicineName`,
 1 AS `DelCus`,
 1 AS `TYPE`,
 1 AS `QTY`,
 1 AS `PurshasePriceWZDiscount`,
 1 AS `BillDate`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `last_operation`
--

DROP TABLE IF EXISTS `last_operation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `last_operation` (
  `LO_ID` int(11) NOT NULL AUTO_INCREMENT,
  `LO_DateTime` datetime DEFAULT NULL,
  `LO_User` int(11) DEFAULT NULL,
  PRIMARY KEY (`LO_ID`),
  KEY `u_IDU_idx` (`LO_User`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `last_operation`
--

LOCK TABLES `last_operation` WRITE;
/*!40000 ALTER TABLE `last_operation` DISABLE KEYS */;
/*!40000 ALTER TABLE `last_operation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine`
--

DROP TABLE IF EXISTS `medicine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicine` (
  `M_ID` int(11) NOT NULL AUTO_INCREMENT,
  `MedicineName` varchar(100) DEFAULT NULL,
  `Parcode` varchar(45) DEFAULT NULL,
  `LatinName` varchar(45) DEFAULT NULL,
  `ChemicalName` varchar(45) DEFAULT NULL,
  `Type` varchar(45) DEFAULT NULL,
  `ActiveMaterial` varchar(70) DEFAULT NULL,
  `Medicine_MD_ID` int(11) DEFAULT NULL,
  `ReasonForUsing` varchar(150) DEFAULT NULL,
  `SideEffects` varchar(200) DEFAULT NULL,
  `MedicinePhoto` varchar(200) DEFAULT NULL,
  `Contraindications` varchar(150) DEFAULT NULL,
  `PacketsNum` int(11) DEFAULT NULL,
  `Description` varchar(150) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `QTY` int(11) DEFAULT '0',
  `PriceWZdiscount` decimal(12,3) DEFAULT '0.000',
  `PriceWZOUTdiscount` decimal(12,3) DEFAULT '0.000',
  `AllPacketswzQTY` int(11) DEFAULT '0',
  `AvgDis` decimal(12,3) DEFAULT '0.000',
  `DrugFormula` int(11) DEFAULT NULL,
  `Company_ID` int(11) DEFAULT NULL,
  `Internatinal_Barcode` varchar(40) DEFAULT NULL,
  `LimitDemand` int(11) DEFAULT '1',
  `medicine_visible` bit(1) DEFAULT b'1',
  `ArabicName` varchar(45) DEFAULT NULL,
  `ChkDrugsTable` bit(1) DEFAULT b'0',
  `medicine_Recycle` int(11) DEFAULT '0',
  `M_Discount` double DEFAULT '0',
  `Category` varchar(20) DEFAULT NULL,
  `LimitInv` int(11) DEFAULT '0',
  `M_LastUpdate` datetime DEFAULT NULL,
  `Avg_Sales_Price` decimal(12,3) DEFAULT '0.000',
  `Avg_Elmonsrf_Price` decimal(12,3) DEFAULT '0.000',
  `Sales_QTY` int(11) DEFAULT '0',
  `qr_code` varchar(250) DEFAULT NULL,
  `tax_per` double DEFAULT '0',
  PRIMARY KEY (`M_ID`),
  KEY `MD_ID` (`Medicine_MD_ID`),
  KEY `Medicine_MD_ID` (`Medicine_MD_ID`),
  KEY `DrugFormula_ID` (`DrugFormula`),
  KEY `CO_ID` (`Company_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=51 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine`
--

LOCK TABLES `medicine` WRITE;
/*!40000 ALTER TABLE `medicine` DISABLE KEYS */;
INSERT INTO `medicine` (`M_ID`, `MedicineName`, `Parcode`, `LatinName`, `ChemicalName`, `Type`, `ActiveMaterial`, `Medicine_MD_ID`, `ReasonForUsing`, `SideEffects`, `MedicinePhoto`, `Contraindications`, `PacketsNum`, `Description`, `Notes`, `QTY`, `PriceWZdiscount`, `PriceWZOUTdiscount`, `AllPacketswzQTY`, `AvgDis`, `DrugFormula`, `Company_ID`, `Internatinal_Barcode`, `LimitDemand`, `medicine_visible`, `ArabicName`, `ChkDrugsTable`, `medicine_Recycle`, `M_Discount`, `Category`, `LimitInv`, `M_LastUpdate`, `Avg_Sales_Price`, `Avg_Elmonsrf_Price`, `Sales_QTY`, `qr_code`, `tax_per`) VALUES (1,'SPECIAL','100002',NULL,NULL,'Unit',NULL,10,NULL,NULL,NULL,NULL,2,NULL,NULL,0,32.272,14.500,0,18.228,54,NULL,'100002',1,'','SPECIAL','\0',0,0,'دواء',0,NULL,0.000,0.000,0,NULL,0),(2,'A-VITON CAP','100006','','','Package','',10,'','','','',1,'','',0,3.800,5.000,0,1.200,4,NULL,'6221068101001',1,'','A-VITON CAP','\0',0,0,'دواء',0,NULL,0.000,0.000,0,NULL,0),(3,'INSULIN NPH','100007',NULL,NULL,'Unit',NULL,10,NULL,NULL,NULL,NULL,1,NULL,NULL,0,0.000,0.000,0,0.000,54,NULL,'100007',1,'','INSULIN NPH','\0',0,0,'دواء',0,NULL,0.000,0.000,0,NULL,0),(4,'NOVALGIN TAB','100008','','','Unit','',10,'','','','',10,'','',0,2.065,3.500,0,1.435,49,NULL,'',1,'','NOVALGIN TAB','\0',0,0,'دواء',0,NULL,0.000,0.000,0,NULL,0);
/*!40000 ALTER TABLE `medicine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine_dep`
--

DROP TABLE IF EXISTS `medicine_dep`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicine_dep` (
  `MedicineName` tinyint(4) NOT NULL,
  `Parcode` tinyint(4) NOT NULL,
  `LatinName` tinyint(4) NOT NULL,
  `ChemicalName` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `ActiveMaterial` tinyint(4) NOT NULL,
  `ReasonForUsing` tinyint(4) NOT NULL,
  `SideEffects` tinyint(4) NOT NULL,
  `Contraindications` tinyint(4) NOT NULL,
  `PacketsNum` tinyint(4) NOT NULL,
  `Description` tinyint(4) NOT NULL,
  `Notes` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `PriceWZdiscount` tinyint(4) NOT NULL,
  `PriceWZOUTdiscount` tinyint(4) NOT NULL,
  `DepartmentsName` tinyint(4) NOT NULL,
  `MD_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine_dep`
--

LOCK TABLES `medicine_dep` WRITE;
/*!40000 ALTER TABLE `medicine_dep` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicine_dep` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicinedepartments`
--

DROP TABLE IF EXISTS `medicinedepartments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicinedepartments` (
  `MD_ID` int(11) NOT NULL AUTO_INCREMENT,
  `DepartmentsName` varchar(50) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `department_visible` bit(1) DEFAULT b'1',
  `department_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`MD_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicinedepartments`
--

LOCK TABLES `medicinedepartments` WRITE;
/*!40000 ALTER TABLE `medicinedepartments` DISABLE KEYS */;
INSERT INTO `medicinedepartments` (`MD_ID`, `DepartmentsName`, `Notes`, `department_visible`, `department_Recycle`) VALUES (1,'أدوية محلي','','',0),(2,'أدوية مصنعه','','',0),(3,'أدوية أستثماري','','',0),(4,'أدوية مستورد فرع وشركات','','',0),(5,'أدوية مستورد من الخارج','','',0),(6,'تجميل مستورد من الخارج','','',0),(7,'مستحضرات تجميل محلي','','',0),(8,'مستلزمات طبية وتركيبات','','',0),(10,'عام',NULL,'',0),(14,'cosmatox','','',0);
/*!40000 ALTER TABLE `medicinedepartments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicinstoreqtyprice`
--

DROP TABLE IF EXISTS `medicinstoreqtyprice`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `medicinstoreqtyprice` (
  `MSE` int(11) NOT NULL AUTO_INCREMENT,
  `M_ID` int(11) DEFAULT NULL,
  `S_ID` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT '0',
  `Pricewzdiscount` decimal(12,3) DEFAULT '0.000',
  `Pricewzoutdiscount` decimal(12,3) DEFAULT NULL,
  `Expirydate` date DEFAULT '0000-00-00',
  `AllPacketswzQTY` int(11) DEFAULT NULL,
  PRIMARY KEY (`MSE`),
  KEY `Me_id` (`M_ID`),
  KEY `St_id` (`S_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=8812 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicinstoreqtyprice`
--

LOCK TABLES `medicinstoreqtyprice` WRITE;
/*!40000 ALTER TABLE `medicinstoreqtyprice` DISABLE KEYS */;
/*!40000 ALTER TABLE `medicinstoreqtyprice` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `minneed_count`
--

DROP TABLE IF EXISTS `minneed_count`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `minneed_count` (
  `M_ID` tinyint(4) NOT NULL,
  `count` tinyint(4) NOT NULL,
  `x` tinyint(4) NOT NULL,
  `Quantity` tinyint(4) NOT NULL,
  `Company_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `minneed_count`
--

LOCK TABLES `minneed_count` WRITE;
/*!40000 ALTER TABLE `minneed_count` DISABLE KEYS */;
/*!40000 ALTER TABLE `minneed_count` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `minneed_month`
--

DROP TABLE IF EXISTS `minneed_month`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `minneed_month` (
  `M_ID` tinyint(4) NOT NULL,
  `Months` tinyint(4) NOT NULL,
  `x` tinyint(4) NOT NULL,
  `Quantity` tinyint(4) NOT NULL,
  `Company_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `minneed_month`
--

LOCK TABLES `minneed_month` WRITE;
/*!40000 ALTER TABLE `minneed_month` DISABLE KEYS */;
/*!40000 ALTER TABLE `minneed_month` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `mothercompany`
--

DROP TABLE IF EXISTS `mothercompany`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `mothercompany` (
  `MinimumNeed` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `Curr` tinyint(4) NOT NULL,
  `q1Company_ID` tinyint(4) NOT NULL,
  `q2Company_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `mothercompany`
--

LOCK TABLES `mothercompany` WRITE;
/*!40000 ALTER TABLE `mothercompany` DISABLE KEYS */;
/*!40000 ALTER TABLE `mothercompany` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `newbarcode`
--

DROP TABLE IF EXISTS `newbarcode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `newbarcode` (
  `NewBarcode_ID` int(11) NOT NULL AUTO_INCREMENT,
  `M_ID` int(11) DEFAULT NULL,
  `New_Barcode` varchar(45) DEFAULT NULL,
  `E_Date` int(11) DEFAULT NULL,
  PRIMARY KEY (`NewBarcode_ID`),
  KEY `M_ID` (`M_ID`),
  KEY `E_Date` (`E_Date`)
) ENGINE=InnoDB AUTO_INCREMENT=8811 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `newbarcode`
--

LOCK TABLES `newbarcode` WRITE;
/*!40000 ALTER TABLE `newbarcode` DISABLE KEYS */;
/*!40000 ALTER TABLE `newbarcode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notebookshortcomings`
--

DROP TABLE IF EXISTS `notebookshortcomings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `notebookshortcomings` (
  `Notebookshortcomings_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Drug_ID` int(11) DEFAULT NULL,
  `Notebookshortcomings_Date` datetime DEFAULT NULL,
  `Quantity` int(11) DEFAULT NULL,
  PRIMARY KEY (`Notebookshortcomings_ID`),
  KEY `Dg_ID` (`Drug_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=7719 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notebookshortcomings`
--

LOCK TABLES `notebookshortcomings` WRITE;
/*!40000 ALTER TABLE `notebookshortcomings` DISABLE KEYS */;
/*!40000 ALTER TABLE `notebookshortcomings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pharmacies`
--

DROP TABLE IF EXISTS `pharmacies`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pharmacies` (
  `Pharmacies_id` int(11) NOT NULL AUTO_INCREMENT,
  `Pharmacies_Name` varchar(100) DEFAULT NULL,
  `Pharmacies_Mobile1` varchar(20) DEFAULT NULL,
  `Pharmacies_Mobile2` varchar(20) DEFAULT NULL,
  `Pharmacies_Mobile3` varchar(20) DEFAULT NULL,
  `Pharmacies_Phone` varchar(20) DEFAULT NULL,
  `Pharmacies_Fax` varchar(30) DEFAULT NULL,
  `Pharmacies_Address` varchar(500) DEFAULT NULL,
  `Pharmacies_Notes` varchar(500) DEFAULT NULL,
  `Pharmacies_Status` bit(1) DEFAULT b'1',
  `Pharmacies_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`Pharmacies_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pharmacies`
--

LOCK TABLES `pharmacies` WRITE;
/*!40000 ALTER TABLE `pharmacies` DISABLE KEYS */;
/*!40000 ALTER TABLE `pharmacies` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pharmacy`
--

DROP TABLE IF EXISTS `pharmacy`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pharmacy` (
  `P_ID` int(11) NOT NULL AUTO_INCREMENT,
  `pharmacyName` varchar(45) DEFAULT NULL,
  `OwnerName` varchar(45) DEFAULT NULL,
  `Phone` varchar(20) DEFAULT NULL,
  `Mobile` varchar(20) DEFAULT NULL,
  `Address` varchar(500) DEFAULT NULL,
  `Fax` varchar(60) DEFAULT NULL,
  `EMail` varchar(45) DEFAULT NULL,
  `Logo` varchar(200) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Mobile2` varchar(20) DEFAULT NULL,
  `Mobile3` varchar(20) DEFAULT NULL,
  `Footer` varchar(50) DEFAULT NULL,
  `logoReciept` varchar(200) DEFAULT NULL,
  `ChkUser` bit(1) DEFAULT b'1',
  `ChkRecetPrint` bit(1) DEFAULT b'1',
  `logoRecieptBLOB` longblob,
  `LogoBLOB` longblob,
  PRIMARY KEY (`P_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pharmacy`
--

LOCK TABLES `pharmacy` WRITE;
/*!40000 ALTER TABLE `pharmacy` DISABLE KEYS */;
/*!40000 ALTER TABLE `pharmacy` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pointofsale`
--

DROP TABLE IF EXISTS `pointofsale`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pointofsale` (
  `pointofsale_id` int(11) NOT NULL AUTO_INCREMENT,
  `pointofsale_Name` varchar(100) DEFAULT NULL,
  `pointofsale_Notes` varchar(500) DEFAULT NULL,
  `pointofsale_Status` bit(1) DEFAULT b'1',
  `pointofsale_Recycle` int(11) DEFAULT '0',
  `pointofsale_Main` bit(1) DEFAULT b'0',
  `pointofsale_Account` double DEFAULT '0',
  `pointofsale_Beginning_Balance` double DEFAULT '0',
  `pointofsale_StoreID` int(11) DEFAULT NULL,
  PRIMARY KEY (`pointofsale_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pointofsale`
--

LOCK TABLES `pointofsale` WRITE;
/*!40000 ALTER TABLE `pointofsale` DISABLE KEYS */;
INSERT INTO `pointofsale` (`pointofsale_id`, `pointofsale_Name`, `pointofsale_Notes`, `pointofsale_Status`, `pointofsale_Recycle`, `pointofsale_Main`, `pointofsale_Account`, `pointofsale_Beginning_Balance`, `pointofsale_StoreID`) VALUES (1,'POS','[\';[','',0,'\0',0,0,1);
/*!40000 ALTER TABLE `pointofsale` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `print_barcode`
--

DROP TABLE IF EXISTS `print_barcode`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `print_barcode` (
  `MedicineName` tinyint(4) NOT NULL,
  `New_Barcode` tinyint(4) NOT NULL,
  `أســم الدواء` tinyint(4) NOT NULL,
  `سعـــر الشــراء` tinyint(4) NOT NULL,
  `سعـــر البيــع` tinyint(4) NOT NULL,
  `الكميــه` tinyint(4) NOT NULL,
  `متــوسط سعر الشراء` tinyint(4) NOT NULL,
  `رقـــم الفاتورة` tinyint(4) NOT NULL,
  `تاريخ الفاتورة` tinyint(4) NOT NULL,
  `المتعامل معة` tinyint(4) NOT NULL,
  `تاريخ الصلاحية` tinyint(4) NOT NULL,
  `البـــاركود` tinyint(4) NOT NULL,
  `الرقم المسلسل` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `print_barcode`
--

LOCK TABLES `print_barcode` WRITE;
/*!40000 ALTER TABLE `print_barcode` DISABLE KEYS */;
/*!40000 ALTER TABLE `print_barcode` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `printersetting`
--

DROP TABLE IF EXISTS `printersetting`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `printersetting` (
  `printersettingID` int(11) NOT NULL AUTO_INCREMENT,
  `Rows` int(11) DEFAULT NULL,
  `Columns` int(11) DEFAULT NULL,
  `Width` double DEFAULT NULL,
  `Height` double DEFAULT NULL,
  PRIMARY KEY (`printersettingID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `printersetting`
--

LOCK TABLES `printersetting` WRITE;
/*!40000 ALTER TABLE `printersetting` DISABLE KEYS */;
/*!40000 ALTER TABLE `printersetting` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `printersettings`
--

DROP TABLE IF EXISTS `printersettings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `printersettings` (
  `PS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BarcodePrinter` varchar(200) DEFAULT NULL,
  `BarcodePrinterPaper` varchar(200) DEFAULT NULL,
  `ReceiptPrinter` varchar(200) DEFAULT NULL,
  `Printer` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`PS_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `printersettings`
--

LOCK TABLES `printersettings` WRITE;
/*!40000 ALTER TABLE `printersettings` DISABLE KEYS */;
/*!40000 ALTER TABLE `printersettings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `profit_returnedprofit_frombills`
--

DROP TABLE IF EXISTS `profit_returnedprofit_frombills`;
/*!50001 DROP VIEW IF EXISTS `profit_returnedprofit_frombills`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `profit_returnedprofit_frombills` AS SELECT 
 1 AS `Profit`,
 1 AS `InvoiceDate`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `pur_invoice_noreturn`
--

DROP TABLE IF EXISTS `pur_invoice_noreturn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pur_invoice_noreturn` (
  `companyName` tinyint(4) NOT NULL,
  `delegateName` tinyint(4) NOT NULL,
  `BillNum` tinyint(4) NOT NULL,
  `BaidTypee` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AllowedPeriod` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `CustomerPrice` tinyint(4) NOT NULL,
  `Returned` tinyint(4) NOT NULL,
  `Discount_Cash` tinyint(4) NOT NULL,
  `Tax_Cash` tinyint(4) NOT NULL,
  `Expiredate` tinyint(4) NOT NULL,
  `Dis` tinyint(4) NOT NULL,
  `Tax` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pur_invoice_noreturn`
--

LOCK TABLES `pur_invoice_noreturn` WRITE;
/*!40000 ALTER TABLE `pur_invoice_noreturn` DISABLE KEYS */;
/*!40000 ALTER TABLE `pur_invoice_noreturn` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pur_invoice_return`
--

DROP TABLE IF EXISTS `pur_invoice_return`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `pur_invoice_return` (
  `companyName` tinyint(4) NOT NULL,
  `delegateName` tinyint(4) NOT NULL,
  `BillNum` tinyint(4) NOT NULL,
  `BaidTypee` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AllowedPeriod` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `CustomerPrice` tinyint(4) NOT NULL,
  `Returned` tinyint(4) NOT NULL,
  `Discount_Cash` tinyint(4) NOT NULL,
  `Tax_Cash` tinyint(4) NOT NULL,
  `Expiredate` tinyint(4) NOT NULL,
  `Dis` tinyint(4) NOT NULL,
  `Tax` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pur_invoice_return`
--

LOCK TABLES `pur_invoice_return` WRITE;
/*!40000 ALTER TABLE `pur_invoice_return` DISABLE KEYS */;
/*!40000 ALTER TABLE `pur_invoice_return` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_bill_order`
--

DROP TABLE IF EXISTS `purchase_bill_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchase_bill_order` (
  `Purchase_Bill_Order_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Purchase_Bill_Order_Num` int(11) DEFAULT NULL,
  `Total` decimal(30,3) DEFAULT NULL,
  `BillDate` datetime DEFAULT NULL,
  `Delegate_ID` int(11) DEFAULT NULL,
  `User_ID` int(11) DEFAULT NULL,
  `Customer_Bill_Number` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`Purchase_Bill_Order_ID`),
  KEY `Dgt_ID` (`Delegate_ID`),
  KEY `Usr_ID` (`User_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_bill_order`
--

LOCK TABLES `purchase_bill_order` WRITE;
/*!40000 ALTER TABLE `purchase_bill_order` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchase_bill_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchase_bill_order_items`
--

DROP TABLE IF EXISTS `purchase_bill_order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchase_bill_order_items` (
  `Purchase_Bill_Order_Items_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Purchase_Bill_Order_ID` int(11) DEFAULT NULL,
  `Drug_ID` int(11) DEFAULT NULL,
  `Qty` int(11) DEFAULT NULL,
  `S_ID` int(11) DEFAULT NULL,
  `S_Place` varchar(45) DEFAULT NULL,
  `S_Shelf` varchar(45) DEFAULT NULL,
  `Expiration_Date` date DEFAULT NULL,
  `PurshasePriceWZDiscount` decimal(30,3) DEFAULT NULL,
  `PurshasePriceWZOUTDiscount` decimal(30,3) DEFAULT NULL,
  `Discount_Cash` decimal(30,3) DEFAULT NULL,
  `Tax_Cash` decimal(30,3) DEFAULT NULL,
  `TaxPer` decimal(12,3) DEFAULT NULL,
  `DisPer` decimal(12,3) DEFAULT NULL,
  `PharWithouttax` decimal(12,3) DEFAULT NULL,
  `PharmaciestPrice` decimal(12,3) DEFAULT NULL,
  `Total` decimal(12,3) DEFAULT NULL,
  PRIMARY KEY (`Purchase_Bill_Order_Items_ID`),
  KEY `P_B_Order_ID` (`Purchase_Bill_Order_ID`),
  KEY `Drg_ID` (`Drug_ID`),
  KEY `StoreID_ID` (`S_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchase_bill_order_items`
--

LOCK TABLES `purchase_bill_order_items` WRITE;
/*!40000 ALTER TABLE `purchase_bill_order_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchase_bill_order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchasebillorder`
--

DROP TABLE IF EXISTS `purchasebillorder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchasebillorder` (
  `Purchase_Bill_Order_ID` tinyint(4) NOT NULL,
  `رقم طلب فاتورة الشراء` tinyint(4) NOT NULL,
  `تاريخ الطلب` tinyint(4) NOT NULL,
  `أسم المتعامل معه` tinyint(4) NOT NULL,
  `الإجمـالى` tinyint(4) NOT NULL,
  `Purchase_Bill_Order_Items_ID` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `M_ID` tinyint(4) NOT NULL,
  `Parcode` tinyint(4) NOT NULL,
  `Qty` tinyint(4) NOT NULL,
  `S_ID` tinyint(4) NOT NULL,
  `S_Place` tinyint(4) NOT NULL,
  `S_Shelf` tinyint(4) NOT NULL,
  `Exp` tinyint(4) NOT NULL,
  `PurshasePriceWZDiscount` tinyint(4) NOT NULL,
  `PurshasePriceWZOUTDiscount` tinyint(4) NOT NULL,
  `Customer_Bill_Number` tinyint(4) NOT NULL,
  `D_ID` tinyint(4) NOT NULL,
  `Discount_Cash` tinyint(4) NOT NULL,
  `Tax_Cash` tinyint(4) NOT NULL,
  `TaxPer` tinyint(4) NOT NULL,
  `DisPer` tinyint(4) NOT NULL,
  `PharWithouttax` tinyint(4) NOT NULL,
  `PharmaciestPrice` tinyint(4) NOT NULL,
  `Total` tinyint(4) NOT NULL,
  `StoreName` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchasebillorder`
--

LOCK TABLES `purchasebillorder` WRITE;
/*!40000 ALTER TABLE `purchasebillorder` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchasebillorder` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purchaseordersearch`
--

DROP TABLE IF EXISTS `purchaseordersearch`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purchaseordersearch` (
  `Purchase_Bill_Order_ID` tinyint(4) NOT NULL,
  `Purchase_Bill_Order_Num` tinyint(4) NOT NULL,
  `Customer_Bill_Number` tinyint(4) NOT NULL,
  `bBillDate` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `delegatename` tinyint(4) NOT NULL,
  `username` tinyint(4) NOT NULL,
  `Total` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purchaseordersearch`
--

LOCK TABLES `purchaseordersearch` WRITE;
/*!40000 ALTER TABLE `purchaseordersearch` DISABLE KEYS */;
/*!40000 ALTER TABLE `purchaseordersearch` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purinvoice_customer`
--

DROP TABLE IF EXISTS `purinvoice_customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purinvoice_customer` (
  `User_ID` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `Dis` tinyint(4) NOT NULL,
  `Tax` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `Name` tinyint(4) NOT NULL,
  `Total` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purinvoice_customer`
--

LOCK TABLES `purinvoice_customer` WRITE;
/*!40000 ALTER TABLE `purinvoice_customer` DISABLE KEYS */;
/*!40000 ALTER TABLE `purinvoice_customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `purinvoice_nocustomer`
--

DROP TABLE IF EXISTS `purinvoice_nocustomer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `purinvoice_nocustomer` (
  `User_ID` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `Dis` tinyint(4) NOT NULL,
  `Tax` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `Name` tinyint(4) NOT NULL,
  `Total` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `purinvoice_nocustomer`
--

LOCK TABLES `purinvoice_nocustomer` WRITE;
/*!40000 ALTER TABLE `purinvoice_nocustomer` DISABLE KEYS */;
/*!40000 ALTER TABLE `purinvoice_nocustomer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qtycount_sales`
--

DROP TABLE IF EXISTS `qtycount_sales`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `qtycount_sales` (
  `BillMedical_M_ID` tinyint(4) NOT NULL,
  `cnt` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qtycount_sales`
--

LOCK TABLES `qtycount_sales` WRITE;
/*!40000 ALTER TABLE `qtycount_sales` DISABLE KEYS */;
/*!40000 ALTER TABLE `qtycount_sales` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `qtycount_sales_result`
--

DROP TABLE IF EXISTS `qtycount_sales_result`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `qtycount_sales_result` (
  `MedicineName` tinyint(4) NOT NULL,
  `Package` tinyint(4) NOT NULL,
  `Unit` tinyint(4) NOT NULL,
  `cnt` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `qtycount_sales_result`
--

LOCK TABLES `qtycount_sales_result` WRITE;
/*!40000 ALTER TABLE `qtycount_sales_result` DISABLE KEYS */;
/*!40000 ALTER TABLE `qtycount_sales_result` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `return_buy_search_customer_noreturn`
--

DROP TABLE IF EXISTS `return_buy_search_customer_noreturn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `return_buy_search_customer_noreturn` (
  `رقــم الفاتوره` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `رقم المتسلسل` tinyint(4) NOT NULL,
  `أسم الدواء` tinyint(4) NOT NULL,
  `أسم العميل` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `سعر البيع` tinyint(4) NOT NULL,
  `المخزن` tinyint(4) NOT NULL,
  `تــاريخ الفاتوره` tinyint(4) NOT NULL,
  `الكمية` tinyint(4) NOT NULL,
  `النوع` tinyint(4) NOT NULL,
  `Bill_Cust_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `return_buy_search_customer_noreturn`
--

LOCK TABLES `return_buy_search_customer_noreturn` WRITE;
/*!40000 ALTER TABLE `return_buy_search_customer_noreturn` DISABLE KEYS */;
/*!40000 ALTER TABLE `return_buy_search_customer_noreturn` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `return_buy_search_customer_return`
--

DROP TABLE IF EXISTS `return_buy_search_customer_return`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `return_buy_search_customer_return` (
  `رقــم الفاتوره` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `رقم المتسلسل` tinyint(4) NOT NULL,
  `أسم الدواء` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `أسم العميل` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `سعر البيع` tinyint(4) NOT NULL,
  `المخزن` tinyint(4) NOT NULL,
  `تــاريخ الفاتوره` tinyint(4) NOT NULL,
  `الكمية` tinyint(4) NOT NULL,
  `النوع` tinyint(4) NOT NULL,
  `Bill_Cust_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `return_buy_search_customer_return`
--

LOCK TABLES `return_buy_search_customer_return` WRITE;
/*!40000 ALTER TABLE `return_buy_search_customer_return` DISABLE KEYS */;
/*!40000 ALTER TABLE `return_buy_search_customer_return` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `return_buy_search_nocustomer_noreturn`
--

DROP TABLE IF EXISTS `return_buy_search_nocustomer_noreturn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `return_buy_search_nocustomer_noreturn` (
  `رقــم الفاتوره` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `رقم المتسلسل` tinyint(4) NOT NULL,
  `أسم الدواء` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `أسم العميل` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `سعر البيع` tinyint(4) NOT NULL,
  `المخزن` tinyint(4) NOT NULL,
  `تــاريخ الفاتوره` tinyint(4) NOT NULL,
  `الكمية` tinyint(4) NOT NULL,
  `النوع` tinyint(4) NOT NULL,
  `Bill_Cust_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `return_buy_search_nocustomer_noreturn`
--

LOCK TABLES `return_buy_search_nocustomer_noreturn` WRITE;
/*!40000 ALTER TABLE `return_buy_search_nocustomer_noreturn` DISABLE KEYS */;
/*!40000 ALTER TABLE `return_buy_search_nocustomer_noreturn` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `return_buy_search_nocustomer_return`
--

DROP TABLE IF EXISTS `return_buy_search_nocustomer_return`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `return_buy_search_nocustomer_return` (
  `رقــم الفاتوره` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `رقم المتسلسل` tinyint(4) NOT NULL,
  `أسم الدواء` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `أسم العميل` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `تاريخ أنتهاء الصلاحية` tinyint(4) NOT NULL,
  `سعر البيع` tinyint(4) NOT NULL,
  `المخزن` tinyint(4) NOT NULL,
  `تــاريخ الفاتوره` tinyint(4) NOT NULL,
  `الكمية` tinyint(4) NOT NULL,
  `النوع` tinyint(4) NOT NULL,
  `Bill_Cust_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `return_buy_search_nocustomer_return`
--

LOCK TABLES `return_buy_search_nocustomer_return` WRITE;
/*!40000 ALTER TABLE `return_buy_search_nocustomer_return` DISABLE KEYS */;
/*!40000 ALTER TABLE `return_buy_search_nocustomer_return` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `returned`
--

DROP TABLE IF EXISTS `returned`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `returned` (
  `ID` int(11) NOT NULL AUTO_INCREMENT,
  `Bill_Cust_ID` int(11) DEFAULT NULL,
  `BaidType` varchar(20) DEFAULT NULL,
  `TYPE` varchar(30) DEFAULT NULL,
  `Return_Cash_Amount` double DEFAULT '0',
  `Return_Visa_Amount` double DEFAULT '0',
  `AmountValue` decimal(30,3) DEFAULT NULL,
  `PaidValue` decimal(12,3) DEFAULT NULL,
  `RemainValue` decimal(12,3) DEFAULT NULL,
  `BillDate` date DEFAULT NULL,
  `Bill_D_ID` int(11) DEFAULT NULL,
  `Num` int(11) DEFAULT NULL,
  `BuyBillNum` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT NULL,
  `Main_Bill` int(11) DEFAULT NULL,
  `Price` decimal(12,3) DEFAULT NULL,
  `U_ID` int(11) DEFAULT NULL,
  `cus_paid` decimal(12,3) DEFAULT NULL,
  `cus_remain` decimal(12,3) DEFAULT NULL,
  `POS` int(11) DEFAULT NULL,
  `BillfullDateTime` datetime DEFAULT NULL,
  PRIMARY KEY (`ID`),
  KEY `D_ID` (`Bill_D_ID`),
  KEY `C_ID` (`Bill_Cust_ID`),
  KEY `Main_BIll_Id` (`Main_Bill`)
) ENGINE=InnoDB AUTO_INCREMENT=266 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `returned`
--

LOCK TABLES `returned` WRITE;
/*!40000 ALTER TABLE `returned` DISABLE KEYS */;
/*!40000 ALTER TABLE `returned` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `returned_item`
--

DROP TABLE IF EXISTS `returned_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `returned_item` (
  `Returned_Item_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Returned_ID` int(11) DEFAULT NULL,
  `BM_ID` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT NULL,
  `medicine_Type` varchar(15) DEFAULT NULL,
  `medicine_Units` int(11) DEFAULT NULL,
  PRIMARY KEY (`Returned_Item_ID`),
  KEY `BM_ID` (`BM_ID`),
  KEY `gfg_ID` (`Returned_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=278 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `returned_item`
--

LOCK TABLES `returned_item` WRITE;
/*!40000 ALTER TABLE `returned_item` DISABLE KEYS */;
/*!40000 ALTER TABLE `returned_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `returnedsales_report`
--

DROP TABLE IF EXISTS `returnedsales_report`;
/*!50001 DROP VIEW IF EXISTS `returnedsales_report`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `returnedsales_report` AS SELECT 
 1 AS `BillDate`,
 1 AS `PackageQty`,
 1 AS `UnitQty`,
 1 AS `medicine_Units`,
 1 AS `PurshasePriceWZOUTDiscount`,
 1 AS `Name`,
 1 AS `Expiredate`,
 1 AS `MedicineName`,
 1 AS `Parcode`,
 1 AS `U_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `returnpur`
--

DROP TABLE IF EXISTS `returnpur`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `returnpur` (
  `Num` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `Name` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `BuyBillNum` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `PurshasePriceWZDiscount` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `returnpur`
--

LOCK TABLES `returnpur` WRITE;
/*!40000 ALTER TABLE `returnpur` DISABLE KEYS */;
/*!40000 ALTER TABLE `returnpur` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ri_bm_id`
--

DROP TABLE IF EXISTS `ri_bm_id`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ri_bm_id` (
  `BM_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ri_bm_id`
--

LOCK TABLES `ri_bm_id` WRITE;
/*!40000 ALTER TABLE `ri_bm_id` DISABLE KEYS */;
/*!40000 ALTER TABLE `ri_bm_id` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_bill_order`
--

DROP TABLE IF EXISTS `sales_bill_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales_bill_order` (
  `Sales_bill_order_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Bill_Order_Num` int(11) DEFAULT NULL,
  `Bill_Cust_ID` int(11) DEFAULT NULL,
  `AmountValue` decimal(30,3) DEFAULT NULL,
  `BillDate` datetime DEFAULT NULL,
  `Main_Bill_ID` int(11) DEFAULT NULL,
  `User_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`Sales_bill_order_ID`),
  KEY `CID_idx` (`Bill_Cust_ID`),
  KEY `UrID_idx` (`User_ID`),
  KEY `BILLID_idx` (`Main_Bill_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_bill_order`
--

LOCK TABLES `sales_bill_order` WRITE;
/*!40000 ALTER TABLE `sales_bill_order` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_bill_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_bill_order_items`
--

DROP TABLE IF EXISTS `sales_bill_order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales_bill_order_items` (
  `sales_bill_order_items_ID` int(11) NOT NULL AUTO_INCREMENT,
  `BillMedical_M_ID` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT NULL,
  `BillMedical_B_ID` int(11) DEFAULT NULL,
  `Expiredate` date DEFAULT NULL,
  `S_ID` int(11) DEFAULT NULL,
  `PurshasePriceWZDiscount` decimal(30,3) DEFAULT NULL,
  `PurshasePriceWZOUTDiscount` decimal(30,3) DEFAULT NULL,
  PRIMARY KEY (`sales_bill_order_items_ID`),
  KEY `Sales_Item_ID_idx` (`BillMedical_M_ID`),
  KEY `Sro_ID_idx` (`S_ID`),
  KEY `SalesBID_idx` (`BillMedical_B_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_bill_order_items`
--

LOCK TABLES `sales_bill_order_items` WRITE;
/*!40000 ALTER TABLE `sales_bill_order_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_bill_order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_return_customer`
--

DROP TABLE IF EXISTS `sales_return_customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales_return_customer` (
  `CustomerName` tinyint(4) NOT NULL,
  `Num` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL,
  `BuyBillNum` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `PurshasePriceWZDiscount` tinyint(4) NOT NULL,
  `Returned` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_return_customer`
--

LOCK TABLES `sales_return_customer` WRITE;
/*!40000 ALTER TABLE `sales_return_customer` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_return_customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sales_return_nocustomer`
--

DROP TABLE IF EXISTS `sales_return_nocustomer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sales_return_nocustomer` (
  `CustomerName` tinyint(4) NOT NULL,
  `Num` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL,
  `BuyBillNum` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `PurshasePriceWZDiscount` tinyint(4) NOT NULL,
  `Returned` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sales_return_nocustomer`
--

LOCK TABLES `sales_return_nocustomer` WRITE;
/*!40000 ALTER TABLE `sales_return_nocustomer` DISABLE KEYS */;
/*!40000 ALTER TABLE `sales_return_nocustomer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `salesorder`
--

DROP TABLE IF EXISTS `salesorder`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `salesorder` (
  `SalesOrder_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SalesOrder_Num` int(11) DEFAULT NULL,
  `SalesOrder_Date` datetime DEFAULT NULL,
  `Customer_ID` int(11) DEFAULT NULL,
  `Bill_ID` int(11) DEFAULT NULL,
  PRIMARY KEY (`SalesOrder_ID`),
  KEY `ctomerID_idx` (`Customer_ID`),
  KEY `billID_idx` (`Bill_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `salesorder`
--

LOCK TABLES `salesorder` WRITE;
/*!40000 ALTER TABLE `salesorder` DISABLE KEYS */;
/*!40000 ALTER TABLE `salesorder` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `salesorder_items`
--

DROP TABLE IF EXISTS `salesorder_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `salesorder_items` (
  `salesorder_items_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SalesOrder` int(11) DEFAULT NULL,
  `Drug_ID` int(11) DEFAULT NULL,
  `Expiration` date DEFAULT NULL,
  `Package_Count` int(11) DEFAULT NULL,
  `unit_Count` int(11) DEFAULT NULL,
  `DisPer` double DEFAULT NULL,
  `Pur_Price` double DEFAULT NULL,
  `Sales_Price` double DEFAULT NULL,
  PRIMARY KEY (`salesorder_items_ID`),
  KEY `SalesOID_idx` (`SalesOrder`),
  KEY `DID_idx` (`Drug_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `salesorder_items`
--

LOCK TABLES `salesorder_items` WRITE;
/*!40000 ALTER TABLE `salesorder_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `salesorder_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `search_drug_part1`
--

DROP TABLE IF EXISTS `search_drug_part1`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `search_drug_part1` (
  `MedicineName` tinyint(4) NOT NULL,
  `Parcode` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `ActiveMaterial` tinyint(4) NOT NULL,
  `ReasonForUsing` tinyint(4) NOT NULL,
  `SideEffects` tinyint(4) NOT NULL,
  `Contraindications` tinyint(4) NOT NULL,
  `unit` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `PriceWZOUTdiscount` tinyint(4) NOT NULL,
  `DrugFormula` tinyint(4) NOT NULL,
  `DepartmentsName` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `search_drug_part1`
--

LOCK TABLES `search_drug_part1` WRITE;
/*!40000 ALTER TABLE `search_drug_part1` DISABLE KEYS */;
/*!40000 ALTER TABLE `search_drug_part1` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `search_drug_part2`
--

DROP TABLE IF EXISTS `search_drug_part2`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `search_drug_part2` (
  `MedicineName` tinyint(4) NOT NULL,
  `Parcode` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `ActiveMaterial` tinyint(4) NOT NULL,
  `ReasonForUsing` tinyint(4) NOT NULL,
  `SideEffects` tinyint(4) NOT NULL,
  `Contraindications` tinyint(4) NOT NULL,
  `unit` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `PriceWZOUTdiscount` tinyint(4) NOT NULL,
  `DrugFormula` tinyint(4) NOT NULL,
  `DepartmentsName` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `search_drug_part2`
--

LOCK TABLES `search_drug_part2` WRITE;
/*!40000 ALTER TABLE `search_drug_part2` DISABLE KEYS */;
/*!40000 ALTER TABLE `search_drug_part2` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_allcostsinstores`
--

DROP TABLE IF EXISTS `select_allcostsinstores`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_allcostsinstores` (
  `StoreName` tinyint(4) NOT NULL,
  `sum` tinyint(4) NOT NULL,
  `S_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_allcostsinstores`
--

LOCK TABLES `select_allcostsinstores` WRITE;
/*!40000 ALTER TABLE `select_allcostsinstores` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_allcostsinstores` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_allexpired`
--

DROP TABLE IF EXISTS `select_allexpired`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_allexpired` (
  `MedicineName` tinyint(4) NOT NULL,
  `M_ID` tinyint(4) NOT NULL,
  `Expirydate` tinyint(4) NOT NULL,
  `MSE` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_allexpired`
--

LOCK TABLES `select_allexpired` WRITE;
/*!40000 ALTER TABLE `select_allexpired` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_allexpired` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_allpur_inreturnhalek`
--

DROP TABLE IF EXISTS `select_allpur_inreturnhalek`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_allpur_inreturnhalek` (
  `B_ID` tinyint(4) NOT NULL,
  `PurshasePriceWZDiscount` tinyint(4) NOT NULL,
  `BM_ID` tinyint(4) NOT NULL,
  `Bill_Num` tinyint(4) NOT NULL,
  `y` tinyint(4) NOT NULL,
  `m` tinyint(4) NOT NULL,
  `BillMedical_M_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_allpur_inreturnhalek`
--

LOCK TABLES `select_allpur_inreturnhalek` WRITE;
/*!40000 ALTER TABLE `select_allpur_inreturnhalek` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_allpur_inreturnhalek` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_altermedicine`
--

DROP TABLE IF EXISTS `select_altermedicine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_altermedicine` (
  `MedicineName` tinyint(4) NOT NULL,
  `AlternativeMedicine_M_ID` tinyint(4) NOT NULL,
  `M_ID` tinyint(4) NOT NULL,
  `Main_M_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_altermedicine`
--

LOCK TABLES `select_altermedicine` WRITE;
/*!40000 ALTER TABLE `select_altermedicine` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_altermedicine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_ashar`
--

DROP TABLE IF EXISTS `select_ashar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_ashar` (
  `Name` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `Date` tinyint(4) NOT NULL,
  `D_ID` tinyint(4) NOT NULL,
  `Company_ID` tinyint(4) NOT NULL,
  `U_ID` tinyint(4) NOT NULL,
  `Ash3ar_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_ashar`
--

LOCK TABLES `select_ashar` WRITE;
/*!40000 ALTER TABLE `select_ashar` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_ashar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_company`
--

DROP TABLE IF EXISTS `select_company`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_company` (
  `C_ID` tinyint(4) NOT NULL,
  `Name` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `Case1` tinyint(4) NOT NULL,
  `Notes` tinyint(4) NOT NULL,
  `Phone` tinyint(4) NOT NULL,
  `Mobile` tinyint(4) NOT NULL,
  `Address` tinyint(4) NOT NULL,
  `Mobile2` tinyint(4) NOT NULL,
  `Mobile3` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_company`
--

LOCK TABLES `select_company` WRITE;
/*!40000 ALTER TABLE `select_company` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_company` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_current_medicine`
--

DROP TABLE IF EXISTS `select_current_medicine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_current_medicine` (
  `New_Barcode` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `StoreName` tinyint(4) NOT NULL,
  `Expirydate` tinyint(4) NOT NULL,
  `Quantity` tinyint(4) NOT NULL,
  `Unit` tinyint(4) NOT NULL,
  `S_ID` tinyint(4) NOT NULL,
  `msS_ID` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_current_medicine`
--

LOCK TABLES `select_current_medicine` WRITE;
/*!40000 ALTER TABLE `select_current_medicine` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_current_medicine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_customer`
--

DROP TABLE IF EXISTS `select_customer`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_customer` (
  `Cust_ID` tinyint(4) NOT NULL,
  `CustomerName` tinyint(4) NOT NULL,
  `Parcode` tinyint(4) NOT NULL,
  `Phone` tinyint(4) NOT NULL,
  `Mobile` tinyint(4) NOT NULL,
  `Email` tinyint(4) NOT NULL,
  `Address` tinyint(4) NOT NULL,
  `Notes` tinyint(4) NOT NULL,
  `Mobile2` tinyint(4) NOT NULL,
  `Mobile3` tinyint(4) NOT NULL,
  `Fax` tinyint(4) NOT NULL,
  `Home` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_customer`
--

LOCK TABLES `select_customer` WRITE;
/*!40000 ALTER TABLE `select_customer` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_customer` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_customer_noreturn`
--

DROP TABLE IF EXISTS `select_customer_noreturn`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_customer_noreturn` (
  `CustomerName` tinyint(4) NOT NULL,
  `BillNum` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `TYPE` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AllowedPeriod` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `PType` tinyint(4) NOT NULL,
  `Returned` tinyint(4) NOT NULL,
  `Dis` tinyint(4) NOT NULL,
  `Total` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_customer_noreturn`
--

LOCK TABLES `select_customer_noreturn` WRITE;
/*!40000 ALTER TABLE `select_customer_noreturn` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_customer_noreturn` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_customer_return`
--

DROP TABLE IF EXISTS `select_customer_return`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_customer_return` (
  `CustomerName` tinyint(4) NOT NULL,
  `BillNum` tinyint(4) NOT NULL,
  `AmountValue` tinyint(4) NOT NULL,
  `BaidType` tinyint(4) NOT NULL,
  `TYPE` tinyint(4) NOT NULL,
  `PaidValue` tinyint(4) NOT NULL,
  `RemainValue` tinyint(4) NOT NULL,
  `BillDate` tinyint(4) NOT NULL,
  `AllowedPeriod` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `Price` tinyint(4) NOT NULL,
  `PType` tinyint(4) NOT NULL,
  `Returned` tinyint(4) NOT NULL,
  `Dis` tinyint(4) NOT NULL,
  `Total` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_customer_return`
--

LOCK TABLES `select_customer_return` WRITE;
/*!40000 ALTER TABLE `select_customer_return` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_customer_return` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_delegate_company`
--

DROP TABLE IF EXISTS `select_delegate_company`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_delegate_company` (
  `D_ID` tinyint(4) NOT NULL,
  `delegateName` tinyint(4) NOT NULL,
  `CID` tinyint(4) NOT NULL,
  `delegateAddress` tinyint(4) NOT NULL,
  `CompanyPhone` tinyint(4) NOT NULL,
  `DelegatePhone` tinyint(4) NOT NULL,
  `DelegateMobile` tinyint(4) NOT NULL,
  `delegateNotes` tinyint(4) NOT NULL,
  `Mobile2` tinyint(4) NOT NULL,
  `Mobile3` tinyint(4) NOT NULL,
  `Fax` tinyint(4) NOT NULL,
  `C_ID` tinyint(4) NOT NULL,
  `companyName` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `Case1` tinyint(4) NOT NULL,
  `companyNotes` tinyint(4) NOT NULL,
  `Phone` tinyint(4) NOT NULL,
  `Mobile` tinyint(4) NOT NULL,
  `companyAddress` tinyint(4) NOT NULL,
  `companyMobile2` tinyint(4) NOT NULL,
  `companyMobile3` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_delegate_company`
--

LOCK TABLES `select_delegate_company` WRITE;
/*!40000 ALTER TABLE `select_delegate_company` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_delegate_company` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_dept`
--

DROP TABLE IF EXISTS `select_dept`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_dept` (
  `MD_ID` tinyint(4) NOT NULL,
  `DepartmentsName` tinyint(4) NOT NULL,
  `Notes` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_dept`
--

LOCK TABLES `select_dept` WRITE;
/*!40000 ALTER TABLE `select_dept` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_dept` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_drug`
--

DROP TABLE IF EXISTS `select_drug`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_drug` (
  `M_ID` tinyint(4) NOT NULL,
  `MedicineName` tinyint(4) NOT NULL,
  `Parcode` tinyint(4) NOT NULL,
  `LatinName` tinyint(4) NOT NULL,
  `ChemicalName` tinyint(4) NOT NULL,
  `Type` tinyint(4) NOT NULL,
  `ActiveMaterial` tinyint(4) NOT NULL,
  `Medicine_MD_ID` tinyint(4) NOT NULL,
  `ReasonForUsing` tinyint(4) NOT NULL,
  `SideEffects` tinyint(4) NOT NULL,
  `MedicinePhoto` tinyint(4) NOT NULL,
  `Contraindications` tinyint(4) NOT NULL,
  `PacketsNum` tinyint(4) NOT NULL,
  `Description` tinyint(4) NOT NULL,
  `Notes` tinyint(4) NOT NULL,
  `QTY` tinyint(4) NOT NULL,
  `PriceWZdiscount` tinyint(4) NOT NULL,
  `PriceWZOUTdiscount` tinyint(4) NOT NULL,
  `AllPacketswzQTY` tinyint(4) NOT NULL,
  `AvgDis` tinyint(4) NOT NULL,
  `DrugFormula` tinyint(4) NOT NULL,
  `Company_ID` tinyint(4) NOT NULL,
  `Internatinal_Barcode` tinyint(4) NOT NULL,
  `LimitDemand` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_drug`
--

LOCK TABLES `select_drug` WRITE;
/*!40000 ALTER TABLE `select_drug` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_drug` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `select_drugformula`
--

DROP TABLE IF EXISTS `select_drugformula`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `select_drugformula` (
  `DrugFormula_ID` tinyint(4) NOT NULL,
  `DrugFormula` tinyint(4) NOT NULL,
  `Notes` tinyint(4) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `select_drugformula`
--

LOCK TABLES `select_drugformula` WRITE;
/*!40000 ALTER TABLE `select_drugformula` DISABLE KEYS */;
/*!40000 ALTER TABLE `select_drugformula` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `select_employee_en`
--

DROP TABLE IF EXISTS `select_employee_en`;
/*!50001 DROP VIEW IF EXISTS `select_employee_en`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_employee_en` AS SELECT 
 1 AS `E_ID`,
 1 AS `Name`,
 1 AS `Phone`,
 1 AS `Mobile`,
 1 AS `Email`,
 1 AS `Salary`,
 1 AS `BirthDate`,
 1 AS `Qualification`,
 1 AS `Notes`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_expirationdrug`
--

DROP TABLE IF EXISTS `select_expirationdrug`;
/*!50001 DROP VIEW IF EXISTS `select_expirationdrug`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_expirationdrug` AS SELECT 
 1 AS `MSE`,
 1 AS `المخــزن`,
 1 AS `S_ID`,
 1 AS `ms_M_ID`,
 1 AS `تاريخ الصلاحية`,
 1 AS `الكميـه`,
 1 AS `الوحدة`,
 1 AS `Expirydate`,
 1 AS `M_ID`,
 1 AS `msS_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_expiredate`
--

DROP TABLE IF EXISTS `select_expiredate`;
/*!50001 DROP VIEW IF EXISTS `select_expiredate`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_expiredate` AS SELECT 
 1 AS `StoreName`,
 1 AS `MedicineName`,
 1 AS `ex`,
 1 AS `QTY`,
 1 AS `Unit`,
 1 AS `Unit Price`,
 1 AS `New_Barcode`,
 1 AS `Total`,
 1 AS `msS_ID`,
 1 AS `S_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_export_employee`
--

DROP TABLE IF EXISTS `select_export_employee`;
/*!50001 DROP VIEW IF EXISTS `select_export_employee`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_export_employee` AS SELECT 
 1 AS `Ex_ID`,
 1 AS `Type`,
 1 AS `Name`,
 1 AS `Amount`,
 1 AS `Date`,
 1 AS `E_ID`,
 1 AS `Description`,
 1 AS `Notes`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_m_id`
--

DROP TABLE IF EXISTS `select_m_id`;
/*!50001 DROP VIEW IF EXISTS `select_m_id`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_m_id` AS SELECT 
 1 AS `M_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_missing`
--

DROP TABLE IF EXISTS `select_missing`;
/*!50001 DROP VIEW IF EXISTS `select_missing`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_missing` AS SELECT 
 1 AS `Missing`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_newbarcode`
--

DROP TABLE IF EXISTS `select_newbarcode`;
/*!50001 DROP VIEW IF EXISTS `select_newbarcode`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_newbarcode` AS SELECT 
 1 AS `NewBarcode_ID`,
 1 AS `M_ID`,
 1 AS `New_Barcode`,
 1 AS `E_Date`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_newbarcode_all`
--

DROP TABLE IF EXISTS `select_newbarcode_all`;
/*!50001 DROP VIEW IF EXISTS `select_newbarcode_all`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_newbarcode_all` AS SELECT 
 1 AS `New_Barcode`,
 1 AS `y`,
 1 AS `m`,
 1 AS `M_ID`,
 1 AS `S_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_newbarcode_part1`
--

DROP TABLE IF EXISTS `select_newbarcode_part1`;
/*!50001 DROP VIEW IF EXISTS `select_newbarcode_part1`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_newbarcode_part1` AS SELECT 
 1 AS `New_Barcode`,
 1 AS `y`,
 1 AS `m`,
 1 AS `M_ID`,
 1 AS `S_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_newbarcode_part2`
--

DROP TABLE IF EXISTS `select_newbarcode_part2`;
/*!50001 DROP VIEW IF EXISTS `select_newbarcode_part2`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_newbarcode_part2` AS SELECT 
 1 AS `NULL`,
 1 AS `y`,
 1 AS `m`,
 1 AS `M_ID`,
 1 AS `S_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_nocustomer_noreturn`
--

DROP TABLE IF EXISTS `select_nocustomer_noreturn`;
/*!50001 DROP VIEW IF EXISTS `select_nocustomer_noreturn`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_nocustomer_noreturn` AS SELECT 
 1 AS `CustomerName`,
 1 AS `BillNum`,
 1 AS `AmountValue`,
 1 AS `BaidType`,
 1 AS `TYPE`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `BillDate`,
 1 AS `AllowedPeriod`,
 1 AS `MedicineName`,
 1 AS `QTY`,
 1 AS `Price`,
 1 AS `PType`,
 1 AS `Returned`,
 1 AS `Dis`,
 1 AS `Total`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_nocustomer_return`
--

DROP TABLE IF EXISTS `select_nocustomer_return`;
/*!50001 DROP VIEW IF EXISTS `select_nocustomer_return`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_nocustomer_return` AS SELECT 
 1 AS `CustomerName`,
 1 AS `BillNum`,
 1 AS `AmountValue`,
 1 AS `BaidType`,
 1 AS `TYPE`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `BillDate`,
 1 AS `AllowedPeriod`,
 1 AS `MedicineName`,
 1 AS `QTY`,
 1 AS `Price`,
 1 AS `PType`,
 1 AS `Returned`,
 1 AS `Dis`,
 1 AS `Total`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_notebookshortcomings`
--

DROP TABLE IF EXISTS `select_notebookshortcomings`;
/*!50001 DROP VIEW IF EXISTS `select_notebookshortcomings`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_notebookshortcomings` AS SELECT 
 1 AS `Notebookshortcomings_ID`,
 1 AS `Drug_ID`,
 1 AS `Notebookshortcomings_Date`,
 1 AS `Quantity`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_purbill`
--

DROP TABLE IF EXISTS `select_purbill`;
/*!50001 DROP VIEW IF EXISTS `select_purbill`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_purbill` AS SELECT 
 1 AS `BillDate`,
 1 AS `bBillDate`,
 1 AS `Bill_Num`,
 1 AS `Customer_Bill_Number`,
 1 AS `dName`,
 1 AS `BaidType`,
 1 AS `AmountValue`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `Dis`,
 1 AS `Tax`,
 1 AS `uName`,
 1 AS `MedicineName`,
 1 AS `StoreName`,
 1 AS `Internatinal_Barcode`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_purdetails`
--

DROP TABLE IF EXISTS `select_purdetails`;
/*!50001 DROP VIEW IF EXISTS `select_purdetails`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_purdetails` AS SELECT 
 1 AS `Bill_Num`,
 1 AS `رقم الفاتوره`,
 1 AS `أسم الدواء`,
 1 AS `تاريخ أنتهاء الصلاحية`,
 1 AS `سعـر الصيدلى شامل الضريبه`,
 1 AS `الكمية`,
 1 AS `المخــزن`,
 1 AS `سعر الجمهور`,
 1 AS `قيمه الخصم`,
 1 AS `قيمه ضريبه المبيعات`,
 1 AS `نسبة ضريبه المبيعات`,
 1 AS `نسبه الخصم`,
 1 AS `سعر الصيدلى غير شامل الضريبه`,
 1 AS `سعر الجمهور غير شامل الضريبه`,
 1 AS `الإجمالى`,
 1 AS `الباركـود`,
 1 AS `الرقم المسلسل`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_purreturn_internalquery`
--

DROP TABLE IF EXISTS `select_purreturn_internalquery`;
/*!50001 DROP VIEW IF EXISTS `select_purreturn_internalquery`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_purreturn_internalquery` AS SELECT 
 1 AS `sum`,
 1 AS `AllPacketswzQTY`,
 1 AS `MSE`,
 1 AS `Parcode`,
 1 AS `MedicineName`,
 1 AS `Bill_D_ID`,
 1 AS `y`,
 1 AS `m`,
 1 AS `d`,
 1 AS `Bill_Num`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_q1count`
--

DROP TABLE IF EXISTS `select_q1count`;
/*!50001 DROP VIEW IF EXISTS `select_q1count`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_q1count` AS SELECT 
 1 AS `count`,
 1 AS `BillMedical_M_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_withcustomer`
--

DROP TABLE IF EXISTS `select_withcustomer`;
/*!50001 DROP VIEW IF EXISTS `select_withcustomer`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_withcustomer` AS SELECT 
 1 AS `BillDate`,
 1 AS `Bill_Num`,
 1 AS `CustomerName`,
 1 AS `BaidType`,
 1 AS `AmountValue`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `Dis`,
 1 AS `Total`,
 1 AS `Name`,
 1 AS `StoreName`,
 1 AS `MedicineName`,
 1 AS `Parcode`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `select_withoutcustomer`
--

DROP TABLE IF EXISTS `select_withoutcustomer`;
/*!50001 DROP VIEW IF EXISTS `select_withoutcustomer`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `select_withoutcustomer` AS SELECT 
 1 AS `BillDate`,
 1 AS `Bill_Num`,
 1 AS `CustomerName`,
 1 AS `BaidType`,
 1 AS `AmountValue`,
 1 AS `PaidValue`,
 1 AS `RemainValue`,
 1 AS `Dis`,
 1 AS `Total`,
 1 AS `Name`,
 1 AS `StoreName`,
 1 AS `MedicineName`,
 1 AS `Parcode`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `selectpharmacy_data`
--

DROP TABLE IF EXISTS `selectpharmacy_data`;
/*!50001 DROP VIEW IF EXISTS `selectpharmacy_data`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `selectpharmacy_data` AS SELECT 
 1 AS `ChkRecetPrint`,
 1 AS `Footer`,
 1 AS `logoReciept`,
 1 AS `ChkUser`,
 1 AS `P_ID`,
 1 AS `PharmacyName`,
 1 AS `OwnerName`,
 1 AS `Phone`,
 1 AS `Mobile`,
 1 AS `Address`,
 1 AS `Fax`,
 1 AS `EMail`,
 1 AS `Logo`,
 1 AS `Notes`,
 1 AS `Mobile2`,
 1 AS `Mobile3`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `selectq2month`
--

DROP TABLE IF EXISTS `selectq2month`;
/*!50001 DROP VIEW IF EXISTS `selectq2month`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `selectq2month` AS SELECT 
 1 AS `Months`,
 1 AS `BillMedical_M_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `sending_reports_details`
--

DROP TABLE IF EXISTS `sending_reports_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sending_reports_details` (
  `SRD_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SRD_FormID` int(11) DEFAULT NULL,
  `SRD_ReportName` varchar(300) COLLATE utf8_bin DEFAULT NULL,
  `SRD_SendCheck` bit(1) DEFAULT b'1',
  `SRD_DateToSend` datetime DEFAULT NULL,
  `SRD_Period` varchar(150) COLLATE utf8_bin DEFAULT NULL,
  `SRD_FirstDateTimeSend` datetime DEFAULT NULL,
  PRIMARY KEY (`SRD_ID`),
  KEY `SRD_FormID_FK_idx` (`SRD_FormID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_bin;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sending_reports_details`
--

LOCK TABLES `sending_reports_details` WRITE;
/*!40000 ALTER TABLE `sending_reports_details` DISABLE KEYS */;
/*!40000 ALTER TABLE `sending_reports_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sending_reports_master`
--

DROP TABLE IF EXISTS `sending_reports_master`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sending_reports_master` (
  `SRM_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SRM_FromEmail` varchar(300) CHARACTER SET utf8 DEFAULT NULL,
  `SRM_ToEmail` varchar(300) CHARACTER SET utf8 DEFAULT NULL,
  `SRM_Password` varchar(300) CHARACTER SET utf8 DEFAULT NULL,
  `SRM_Subject` varchar(300) CHARACTER SET utf8 DEFAULT NULL,
  `SRM_Body` varchar(1000) CHARACTER SET utf8 DEFAULT NULL,
  `SRM_UserName` varchar(300) COLLATE utf8_bin DEFAULT NULL,
  `SRM_ReportLanguage` varchar(150) COLLATE utf8_bin DEFAULT NULL,
  PRIMARY KEY (`SRM_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_bin;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sending_reports_master`
--

LOCK TABLES `sending_reports_master` WRITE;
/*!40000 ALTER TABLE `sending_reports_master` DISABLE KEYS */;
/*!40000 ALTER TABLE `sending_reports_master` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sending_reports_schedule`
--

DROP TABLE IF EXISTS `sending_reports_schedule`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sending_reports_schedule` (
  `SRS_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SRS_SRDetails` int(11) DEFAULT NULL,
  `SRS_LastSendingDate` datetime DEFAULT NULL,
  `SRS_SendingDate` datetime DEFAULT NULL,
  `SRS_IS_Sent` bit(1) DEFAULT b'0',
  PRIMARY KEY (`SRS_ID`),
  KEY `SRS_SRDetails_FK_idx` (`SRS_SRDetails`),
  CONSTRAINT `SRS_SRDetails_FK` FOREIGN KEY (`SRS_SRDetails`) REFERENCES `sending_reports_details` (`SRD_ID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_bin;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sending_reports_schedule`
--

LOCK TABLES `sending_reports_schedule` WRITE;
/*!40000 ALTER TABLE `sending_reports_schedule` DISABLE KEYS */;
/*!40000 ALTER TABLE `sending_reports_schedule` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions`
--

DROP TABLE IF EXISTS `sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions` (
  `session_id` int(11) NOT NULL AUTO_INCREMENT,
  `session_user_id` int(11) DEFAULT NULL,
  `session_open` bit(1) DEFAULT b'1',
  `session_close` bit(1) DEFAULT b'0',
  `session_date` datetime DEFAULT NULL,
  PRIMARY KEY (`session_id`)
) ENGINE=InnoDB AUTO_INCREMENT=170 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions`
--

LOCK TABLES `sessions` WRITE;
/*!40000 ALTER TABLE `sessions` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions_bill`
--

DROP TABLE IF EXISTS `sessions_bill`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions_bill` (
  `sb_id` int(11) NOT NULL AUTO_INCREMENT,
  `sb_session_id` int(11) DEFAULT NULL,
  `sb_Bill_Cust_ID` int(11) DEFAULT NULL,
  `sb_BaidType` varchar(20) DEFAULT NULL,
  `sb_TYPE` varchar(30) DEFAULT NULL,
  `sb_Cash_Chk` bit(1) DEFAULT b'0',
  `sb_Defer_Chk` bit(1) DEFAULT b'0',
  `sb_Visa_Chk` bit(1) DEFAULT b'0',
  `sb_Cash_Amount` double DEFAULT '0',
  `sb_Visa_Amount` double DEFAULT '0',
  `sb_Defer_Amount` double DEFAULT '0',
  `sb_AmountValue` double DEFAULT '0',
  `sb_PaidValue` double DEFAULT '0',
  `sb_RemainValue` double DEFAULT '0',
  `sb_BillDate` datetime DEFAULT NULL,
  `sb_AllowedPeriod` varchar(45) DEFAULT NULL,
  `sb_Notes` varchar(500) DEFAULT NULL,
  `sb_Bill_D_ID` int(11) DEFAULT NULL,
  `sb_Bill_Num` int(11) DEFAULT NULL,
  `sb_Customer_Bill_Number` varchar(45) DEFAULT NULL,
  `sb_Dis` double DEFAULT '0',
  `sb_Tax` double DEFAULT '0',
  `sb_Total` double DEFAULT '0',
  `sb_User_ID` int(11) DEFAULT NULL,
  `sb_Order_ID` int(11) DEFAULT NULL,
  `sb_cus_paid` double DEFAULT '0',
  `sb_cus_remain` double DEFAULT '0',
  `sb_POS` int(11) DEFAULT NULL,
  `sb_Invoice_Profit` double DEFAULT '0',
  `sb_sessiontab_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`sb_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions_bill`
--

LOCK TABLES `sessions_bill` WRITE;
/*!40000 ALTER TABLE `sessions_bill` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions_bill` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions_billmedical`
--

DROP TABLE IF EXISTS `sessions_billmedical`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions_billmedical` (
  `sbm_id` int(11) NOT NULL AUTO_INCREMENT,
  `sbm_BillMedical_M_ID` int(11) DEFAULT NULL,
  `sbm_QTY` int(11) DEFAULT NULL,
  `sbm_BillMedical_B_ID` int(11) DEFAULT NULL,
  `sbm_S_ID` int(11) DEFAULT NULL,
  `sbm_S_Place` varchar(45) DEFAULT NULL,
  `sbm_S_Shelf` varchar(45) DEFAULT NULL,
  `sbm_Expiredate` date DEFAULT NULL,
  `sbm_PurshasePriceWZDiscount` decimal(30,3) DEFAULT NULL,
  `sbm_PurshasePriceWZOUTDiscount` decimal(30,3) DEFAULT NULL,
  `sbm_Returned_B_ID` int(11) DEFAULT NULL,
  `sbm_AllOrPart` varchar(45) DEFAULT NULL,
  `sbm_Returned_Count` int(11) DEFAULT NULL,
  `sbm_Discount_Cash` decimal(30,3) DEFAULT NULL,
  `sbm_Tax_Cash` decimal(30,3) DEFAULT NULL,
  `sbm_TaxPer` decimal(12,3) DEFAULT NULL,
  `sbm_DisPer` decimal(12,3) DEFAULT NULL,
  `sbm_PharWithouttax` decimal(12,3) DEFAULT NULL,
  `sbm_PharmaciestPrice` decimal(12,3) DEFAULT NULL,
  `sbm_Total` decimal(12,3) DEFAULT NULL,
  `sbm_medicine_Type` varchar(15) DEFAULT NULL,
  `sbm_medicine_Units` int(11) DEFAULT NULL,
  `sbm_Average_Pur` double DEFAULT '0',
  `sbm_MSE` int(11) DEFAULT NULL,
  `sbm_package` int(11) DEFAULT '0',
  `sbm_unit` int(11) DEFAULT '0',
  `sbm_UnitPrice` double DEFAULT '0',
  `sbm_newbarcode` varchar(45) DEFAULT NULL,
  PRIMARY KEY (`sbm_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions_billmedical`
--

LOCK TABLES `sessions_billmedical` WRITE;
/*!40000 ALTER TABLE `sessions_billmedical` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions_billmedical` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions_returned`
--

DROP TABLE IF EXISTS `sessions_returned`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions_returned` (
  `sr_id` int(11) NOT NULL AUTO_INCREMENT,
  `sr_Bill_Cust_ID` int(11) DEFAULT NULL,
  `sr_BaidType` varchar(20) DEFAULT NULL,
  `sr_TYPE` varchar(30) DEFAULT NULL,
  `sr_Return_Cash_Amount` double DEFAULT '0',
  `sr_Return_Visa_Amount` double DEFAULT '0',
  `sr_AmountValue` decimal(30,3) DEFAULT NULL,
  `sr_PaidValue` decimal(12,3) DEFAULT NULL,
  `sr_RemainValue` decimal(12,3) DEFAULT NULL,
  `sr_Bill_D_ID` int(11) DEFAULT NULL,
  `sr_Main_Bill` int(11) DEFAULT NULL,
  `sr_BuyBillNum` int(11) DEFAULT NULL,
  `sr_QTY` int(11) DEFAULT NULL,
  `sr_Price` decimal(12,3) DEFAULT NULL,
  `sr_U_ID` int(11) DEFAULT NULL,
  `sr_cus_paid` decimal(12,3) DEFAULT NULL,
  `sr_cus_remain` decimal(12,3) DEFAULT NULL,
  `sr_POS` int(11) DEFAULT NULL,
  `sr_BillfullDateTime` datetime DEFAULT NULL,
  `sr_session_id` int(11) DEFAULT NULL,
  `sr_sessiontab_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`sr_id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions_returned`
--

LOCK TABLES `sessions_returned` WRITE;
/*!40000 ALTER TABLE `sessions_returned` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions_returned` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions_returned_item`
--

DROP TABLE IF EXISTS `sessions_returned_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions_returned_item` (
  `sri_id` int(11) NOT NULL AUTO_INCREMENT,
  `sri_Returned_ID` int(11) DEFAULT NULL,
  `sri_BM_ID` int(11) DEFAULT NULL,
  `sri_QTY` int(11) DEFAULT NULL,
  `sri_medicine_Type` varchar(15) DEFAULT NULL,
  `sri_medicine_Units` int(11) DEFAULT NULL,
  `sri_currQTY` int(11) DEFAULT '0',
  `sri_unitPrie` double DEFAULT '0',
  `sri_dis` double DEFAULT '0',
  PRIMARY KEY (`sri_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions_returned_item`
--

LOCK TABLES `sessions_returned_item` WRITE;
/*!40000 ALTER TABLE `sessions_returned_item` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions_returned_item` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sessions_tabs`
--

DROP TABLE IF EXISTS `sessions_tabs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `sessions_tabs` (
  `st_id` int(11) NOT NULL AUTO_INCREMENT,
  `st_session_id` int(11) DEFAULT NULL,
  `st_name` varchar(300) DEFAULT NULL,
  PRIMARY KEY (`st_id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sessions_tabs`
--

LOCK TABLES `sessions_tabs` WRITE;
/*!40000 ALTER TABLE `sessions_tabs` DISABLE KEYS */;
/*!40000 ALTER TABLE `sessions_tabs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `settlement`
--

DROP TABLE IF EXISTS `settlement`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `settlement` (
  `Set_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Set_Num` int(11) DEFAULT NULL,
  `Set_SerialNum` int(11) DEFAULT NULL,
  `Set_Date` datetime DEFAULT NULL,
  `Set_Description` varchar(500) COLLATE utf8_bin DEFAULT NULL,
  `Set_UserID` int(11) DEFAULT NULL,
  PRIMARY KEY (`Set_ID`),
  KEY `Set_UserID_FK_idx` (`Set_UserID`),
  CONSTRAINT `Set_UserID_FK` FOREIGN KEY (`Set_UserID`) REFERENCES `users` (`U_ID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_bin;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `settlement`
--

LOCK TABLES `settlement` WRITE;
/*!40000 ALTER TABLE `settlement` DISABLE KEYS */;
/*!40000 ALTER TABLE `settlement` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `settlement_details`
--

DROP TABLE IF EXISTS `settlement_details`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `settlement_details` (
  `SetDet_ID` int(11) NOT NULL AUTO_INCREMENT,
  `SetDet_Set_ID` int(11) DEFAULT NULL,
  `SetDet_MSE_ID` int(11) DEFAULT NULL,
  `SetDet_Store_ID` int(11) DEFAULT NULL,
  `SetDet_M_ID` int(11) DEFAULT NULL,
  `SetDet_Expirydate` date DEFAULT NULL,
  `SetDet_PackageQty` double DEFAULT '0',
  `SetDet_UnitQty` double DEFAULT '0',
  `SetDet_AllQty_With_Unit` double DEFAULT '0',
  `SetDet_Settlement_PackageQty` double DEFAULT '0',
  `SetDet_Settlement_UnitQty` double DEFAULT '0',
  `SetDet_Settlement_AllQty_With_Unit` double DEFAULT '0',
  PRIMARY KEY (`SetDet_ID`),
  KEY `SetDet_Set_ID_FK_idx` (`SetDet_Set_ID`),
  KEY `SetDet_Store_ID_FK_idx` (`SetDet_Store_ID`),
  KEY `SetDet_MSE_ID_FK_idx` (`SetDet_MSE_ID`),
  KEY `SetDet_M_ID_FK_idx` (`SetDet_M_ID`),
  CONSTRAINT `SetDet_MSE_ID_FK` FOREIGN KEY (`SetDet_MSE_ID`) REFERENCES `medicinstoreqtyprice` (`MSE`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `SetDet_M_ID_FK` FOREIGN KEY (`SetDet_M_ID`) REFERENCES `medicine` (`M_ID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `SetDet_Set_ID_FK` FOREIGN KEY (`SetDet_Set_ID`) REFERENCES `settlement` (`Set_ID`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `SetDet_Store_ID_FK` FOREIGN KEY (`SetDet_Store_ID`) REFERENCES `store` (`S_ID`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COLLATE=utf8_bin;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `settlement_details`
--

LOCK TABLES `settlement_details` WRITE;
/*!40000 ALTER TABLE `settlement_details` DISABLE KEYS */;
/*!40000 ALTER TABLE `settlement_details` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store`
--

DROP TABLE IF EXISTS `store`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `store` (
  `S_ID` int(11) NOT NULL AUTO_INCREMENT,
  `StoreName` varchar(50) DEFAULT NULL,
  `ResponsibleName` int(11) DEFAULT NULL,
  `Type` varchar(20) DEFAULT NULL,
  `Phone` varchar(20) DEFAULT NULL,
  `Mobile` varchar(20) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `Expired` varchar(5) DEFAULT 'False',
  `Mobile2` varchar(20) DEFAULT NULL,
  `Mobile3` varchar(20) DEFAULT NULL,
  `Fax` varchar(45) DEFAULT NULL,
  `SalePoint` bit(1) DEFAULT NULL,
  `SDefault` bit(1) DEFAULT b'0',
  `store_visible` bit(1) DEFAULT b'1',
  `store_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`S_ID`),
  KEY `R_ID` (`ResponsibleName`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store`
--

LOCK TABLES `store` WRITE;
/*!40000 ALTER TABLE `store` DISABLE KEYS */;
INSERT INTO `store` (`S_ID`, `StoreName`, `ResponsibleName`, `Type`, `Phone`, `Mobile`, `Notes`, `Expired`, `Mobile2`, `Mobile3`, `Fax`, `SalePoint`, `SDefault`, `store_visible`, `store_Recycle`) VALUES (1,'مخزن أفتراضى',1,'عام','','','','False','','','','','','',0);
/*!40000 ALTER TABLE `store` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `sum_customeraccounts`
--

DROP TABLE IF EXISTS `sum_customeraccounts`;
/*!50001 DROP VIEW IF EXISTS `sum_customeraccounts`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `sum_customeraccounts` AS SELECT 
 1 AS `sum`,
 1 AS `C_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `sum_delegateaccount`
--

DROP TABLE IF EXISTS `sum_delegateaccount`;
/*!50001 DROP VIEW IF EXISTS `sum_delegateaccount`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `sum_delegateaccount` AS SELECT 
 1 AS `sum`,
 1 AS `D_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `temp_medicine`
--

DROP TABLE IF EXISTS `temp_medicine`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `temp_medicine` (
  `asd_id` int(11) NOT NULL,
  `MedicineName` varchar(100) DEFAULT NULL,
  `Parcode` varchar(45) DEFAULT NULL,
  `LatinName` varchar(45) DEFAULT NULL,
  `ChemicalName` varchar(45) DEFAULT NULL,
  `Type` varchar(45) DEFAULT NULL,
  `ActiveMaterial` varchar(70) DEFAULT NULL,
  `Medicine_MD_ID` int(11) DEFAULT NULL,
  `ReasonForUsing` varchar(150) DEFAULT NULL,
  `SideEffects` varchar(200) DEFAULT NULL,
  `MedicinePhoto` varchar(200) DEFAULT NULL,
  `Contraindications` varchar(150) DEFAULT NULL,
  `PacketsNum` int(11) DEFAULT NULL,
  `Description` varchar(150) DEFAULT NULL,
  `Notes` varchar(5000) DEFAULT NULL,
  `QTY` int(11) DEFAULT '0',
  `PriceWZdiscount` decimal(12,3) DEFAULT '0.000',
  `PriceWZOUTdiscount` decimal(12,3) DEFAULT '0.000',
  `AllPacketswzQTY` int(11) DEFAULT '0',
  `AvgDis` decimal(12,3) DEFAULT '0.000',
  `DrugFormula` int(11) DEFAULT NULL,
  `Company_ID` int(11) DEFAULT NULL,
  `Internatinal_Barcode` varchar(40) DEFAULT NULL,
  `LimitDemand` int(11) DEFAULT '1',
  PRIMARY KEY (`asd_id`),
  KEY `MD_ID` (`Medicine_MD_ID`),
  KEY `Medicine_MD_ID` (`Medicine_MD_ID`),
  KEY `DrugFormula_ID` (`DrugFormula`),
  KEY `CO_ID` (`Company_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `temp_medicine`
--

LOCK TABLES `temp_medicine` WRITE;
/*!40000 ALTER TABLE `temp_medicine` DISABLE KEYS */;
/*!40000 ALTER TABLE `temp_medicine` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tmp`
--

DROP TABLE IF EXISTS `tmp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tmp` (
  `MSE` int(11) NOT NULL DEFAULT '0',
  `M_ID` int(11) DEFAULT NULL,
  `S_ID` int(11) DEFAULT NULL,
  `QTY` int(11) DEFAULT '0',
  `Pricewzdiscount` decimal(12,3) DEFAULT '0.000',
  `Pricewzoutdiscount` decimal(12,3) DEFAULT NULL,
  `Expirydate` date DEFAULT '0000-00-00',
  `AllPacketswzQTY` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tmp`
--

LOCK TABLES `tmp` WRITE;
/*!40000 ALTER TABLE `tmp` DISABLE KEYS */;
/*!40000 ALTER TABLE `tmp` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `totalsales_customer`
--

DROP TABLE IF EXISTS `totalsales_customer`;
/*!50001 DROP VIEW IF EXISTS `totalsales_customer`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `totalsales_customer` AS SELECT 
 1 AS `Bill_Num`,
 1 AS `BillDate`,
 1 AS `AmountValue`,
 1 AS `Dis`,
 1 AS `Tax`,
 1 AS `BaidType`,
 1 AS `CustomerName`,
 1 AS `Name`,
 1 AS `Total`,
 1 AS `User_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `totalsales_nocustomer`
--

DROP TABLE IF EXISTS `totalsales_nocustomer`;
/*!50001 DROP VIEW IF EXISTS `totalsales_nocustomer`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `totalsales_nocustomer` AS SELECT 
 1 AS `Bill_Num`,
 1 AS `BillDate`,
 1 AS `AmountValue`,
 1 AS `Dis`,
 1 AS `Tax`,
 1 AS `BaidType`,
 1 AS `CustomerName`,
 1 AS `Name`,
 1 AS `Total`,
 1 AS `User_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `transaction`
--

DROP TABLE IF EXISTS `transaction`;
/*!50001 DROP VIEW IF EXISTS `transaction`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `transaction` AS SELECT 
 1 AS `POS`,
 1 AS `pointofsale_Name`,
 1 AS `U_ID`,
 1 AS `Name`,
 1 AS `BillDate`,
 1 AS `Type`,
 1 AS `AmountValue`,
 1 AS `Debit`,
 1 AS `Credit`,
 1 AS `B_ID`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `treasury`
--

DROP TABLE IF EXISTS `treasury`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `treasury` (
  `Tr_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Tr_Name` varchar(200) DEFAULT NULL,
  `Tr_U_ID` int(11) DEFAULT NULL,
  `Tr_Amount` double DEFAULT '0',
  `Tr_BeginningBalance` double DEFAULT '0',
  PRIMARY KEY (`Tr_ID`),
  KEY `TrID_idx` (`Tr_U_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `treasury`
--

LOCK TABLES `treasury` WRITE;
/*!40000 ALTER TABLE `treasury` DISABLE KEYS */;
INSERT INTO `treasury` (`Tr_ID`, `Tr_Name`, `Tr_U_ID`, `Tr_Amount`, `Tr_BeginningBalance`) VALUES (1,'Main Treasury',NULL,0,0),(2,'Admin Treasury',1,0,0);
/*!40000 ALTER TABLE `treasury` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `treasury_transaction`
--

DROP TABLE IF EXISTS `treasury_transaction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `treasury_transaction` (
  `tr_ID` int(11) NOT NULL AUTO_INCREMENT,
  `tr_treasury` int(11) DEFAULT NULL,
  `tr_userID` int(11) DEFAULT NULL,
  `tr_Operation` varchar(200) DEFAULT NULL,
  `tr_Operation_ID` int(11) DEFAULT NULL,
  `tr_Amount` double DEFAULT NULL,
  `tr_Amount_before` double DEFAULT NULL,
  `tr_Amount_After` double DEFAULT NULL,
  `tr_Date` datetime DEFAULT NULL,
  PRIMARY KEY (`tr_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=741 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `treasury_transaction`
--

LOCK TABLES `treasury_transaction` WRITE;
/*!40000 ALTER TABLE `treasury_transaction` DISABLE KEYS */;
/*!40000 ALTER TABLE `treasury_transaction` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `treasuryconversions`
--

DROP TABLE IF EXISTS `treasuryconversions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `treasuryconversions` (
  `TC_ID` int(11) NOT NULL AUTO_INCREMENT,
  `TC_FromTreasury` int(11) DEFAULT NULL,
  `TC_ToTreasury` int(11) DEFAULT NULL,
  `TC_Amount` double DEFAULT '0',
  `TC_Notes` varchar(500) DEFAULT NULL,
  `TC_Date` datetime DEFAULT NULL,
  `TC_UID` int(11) DEFAULT NULL,
  PRIMARY KEY (`TC_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `treasuryconversions`
--

LOCK TABLES `treasuryconversions` WRITE;
/*!40000 ALTER TABLE `treasuryconversions` DISABLE KEYS */;
/*!40000 ALTER TABLE `treasuryconversions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_group`
--

DROP TABLE IF EXISTS `user_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_group` (
  `User_Group_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Group_Name` varchar(100) DEFAULT NULL,
  `Notes` varchar(500) DEFAULT NULL,
  `checkBoxXPharmrcyData` bit(1) DEFAULT b'0',
  `checkBoxXPharmrcyDataAdd` bit(1) DEFAULT b'0',
  `checkBoxXPharmrcyDataUpdate` bit(1) DEFAULT b'0',
  `checkBoxXEmployee` bit(1) DEFAULT b'0',
  `checkBoxXEmployeeAdd` bit(1) DEFAULT b'0',
  `checkBoxXEmployeeUpdate` bit(1) DEFAULT b'0',
  `checkBoxXUsers` bit(1) DEFAULT b'0',
  `checkBoxXUsersAdd` bit(1) DEFAULT b'0',
  `checkBoxXUsersUpdate` bit(1) DEFAULT b'0',
  `checkBoxXReopen` bit(1) DEFAULT b'0',
  `checkBoxXBackup` bit(1) DEFAULT b'0',
  `checkBoxXRestore` bit(1) DEFAULT b'0',
  `checkBoxXNotes` bit(1) DEFAULT b'0',
  `checkBoxXExit` bit(1) DEFAULT b'0',
  `checkBoxXStore` bit(1) DEFAULT b'0',
  `checkBoxXStoreAdd` bit(1) DEFAULT b'0',
  `checkBoxXStoreUpdate` bit(1) DEFAULT b'0',
  `checkBoxXDept` bit(1) DEFAULT b'0',
  `checkBoxXDeptAdd` bit(1) DEFAULT b'0',
  `checkBoxXDeptUpdate` bit(1) DEFAULT b'0',
  `checkBoxXMedicine` bit(1) DEFAULT b'0',
  `checkBoxXMedicineAdd` bit(1) DEFAULT b'0',
  `checkBoxXMedicineUpdate` bit(1) DEFAULT b'0',
  `checkBoxXExpiredReport` bit(1) DEFAULT b'0',
  `checkBoxXExportandEmportReport` bit(1) DEFAULT b'0',
  `checkBoxXAlternativesReport` bit(1) DEFAULT b'0',
  `checkBoxXExportEmployeeReport` bit(1) DEFAULT b'0',
  `checkBoxXCurrentMedicineReport` bit(1) DEFAULT b'0',
  `checkBoxXExpiredMedicineReport` bit(1) DEFAULT b'0',
  `checkBoxXCreditReport` bit(1) DEFAULT b'0',
  `checkBoxXDebitReport` bit(1) DEFAULT b'0',
  `checkBoxXBillReport` bit(1) DEFAULT b'0',
  `checkBoxXCustomers` bit(1) DEFAULT b'0',
  `checkBoxXCustomersAdd` bit(1) DEFAULT b'0',
  `checkBoxXCustomersUpdate` bit(1) DEFAULT b'0',
  `checkBoxXCompany` bit(1) DEFAULT b'0',
  `checkBoxXCompanyAdd` bit(1) DEFAULT b'0',
  `checkBoxXCompanyUpdate` bit(1) DEFAULT b'0',
  `checkBoxXDelegate` bit(1) DEFAULT b'0',
  `checkBoxXDelegateAdd` bit(1) DEFAULT b'0',
  `checkBoxXDelegateUpdate` bit(1) DEFAULT b'0',
  `checkBoxXAlternatives` bit(1) DEFAULT b'0',
  `checkBoxXAlternativesAdd` bit(1) DEFAULT b'0',
  `checkBoxXAccounts` bit(1) DEFAULT b'0',
  `checkBoxXAccountsSave` bit(1) DEFAULT b'0',
  `checkBoxXBuyBill` bit(1) DEFAULT b'0',
  `checkBoxXBuyBillAdd` bit(1) DEFAULT b'0',
  `checkBoxXBuyBillPrint` bit(1) DEFAULT b'0',
  `checkBoxXSaleBill` bit(1) DEFAULT b'0',
  `checkBoxXSaleBillAdd` bit(1) DEFAULT b'0',
  `checkBoxXSaleBillPrint` bit(1) DEFAULT b'0',
  `checkBoxXBuyReturnedBill` bit(1) DEFAULT b'0',
  `checkBoxXBuyReturnedBillAdd` bit(1) DEFAULT b'0',
  `checkBoxXBuyReturnedBillPrint` bit(1) DEFAULT b'0',
  `checkBoxXSaleReturnedBill` bit(1) DEFAULT b'0',
  `checkBoxXSaleReturnedBillAdd` bit(1) DEFAULT b'0',
  `checkBoxXSaleReturnedBillPrint` bit(1) DEFAULT b'0',
  `checkBoxXExportImport` bit(1) DEFAULT b'0',
  `checkBoxXExportImportSave` bit(1) DEFAULT b'0',
  `checkBoxXExportImportUpdate` bit(1) DEFAULT b'0',
  `checkBoxXEmployeeReport` bit(1) DEFAULT b'0',
  `checkBoxXStoreResponsibleReport` bit(1) DEFAULT b'0',
  `checkBoxXDeptReport` bit(1) DEFAULT b'0',
  `checkBoxXCompanyReport` bit(1) DEFAULT b'0',
  `checkBoxXDelegateReport` bit(1) DEFAULT b'0',
  `checkBoxXCustomerReport` bit(1) DEFAULT b'0',
  `checkBoxXMedicineReport` bit(1) DEFAULT b'0',
  `checkBoxXHalekBill` bit(1) DEFAULT b'0',
  `checkBoxXHalekBillSave` bit(1) DEFAULT b'0',
  `checkBoxXMinimumPrice` bit(1) DEFAULT b'0',
  `checkBoxXMinimumPricePrint` bit(1) DEFAULT b'0',
  `checkBoxXMovementReport` bit(1) DEFAULT b'0',
  `checkBoxXMoneyReport` bit(1) DEFAULT b'0',
  `checkBoxXBuyBillPrice` bit(1) DEFAULT b'0',
  `checkBoxXBuyBillDiscount` bit(1) DEFAULT b'0',
  `checkBoxXAsh3arat` bit(1) DEFAULT b'0',
  `checkBoxXAsh3aratSave` bit(1) DEFAULT b'0',
  `checkBoxXDosageForm` bit(1) DEFAULT b'0',
  `checkBoxXDosageFormAdd` bit(1) DEFAULT b'0',
  `checkBoxXDosageFormUpdate` bit(1) DEFAULT b'0',
  `checkBoxXSearching` bit(1) DEFAULT b'0',
  `checkBoxXParentReport` bit(1) DEFAULT b'0',
  `checkBoxXExpiredPeriodReport` bit(1) DEFAULT b'0',
  `checkBoxXEmployeeDelete` bit(1) DEFAULT b'0',
  `checkBoxXUsersDelete` bit(1) DEFAULT b'0',
  `checkBoxXStoreDelete` bit(1) DEFAULT b'0',
  `checkBoxXDosageFormDelete` bit(1) DEFAULT b'0',
  `checkBoxXDeptDelete` bit(1) DEFAULT b'0',
  `checkBoxXCustomersDelete` bit(1) DEFAULT b'0',
  `checkBoxXCompanyDelete` bit(1) DEFAULT b'0',
  `checkBoxXDelegateDelete` bit(1) DEFAULT b'0',
  `checkBoxXExportImportDelete` bit(1) DEFAULT b'0',
  `checkBoxXDelegateAccount` bit(1) DEFAULT b'0',
  `checkBoxXDelegateAccountSave` bit(1) DEFAULT b'0',
  `checkBoxXDailySales` bit(1) DEFAULT b'0',
  `checkBoxXTotalSales` bit(1) DEFAULT b'0',
  `checkBoxXTotalPur` bit(1) DEFAULT b'0',
  `checkBoxXFiles` bit(1) DEFAULT b'0',
  `checkBoxXVideo` bit(1) DEFAULT b'0',
  `checkBoxXContactUs` bit(1) DEFAULT b'0',
  `checkBoxXSupport` bit(1) DEFAULT b'0',
  `checkBoxXConvertExpiredToStore` bit(1) DEFAULT b'0',
  `checkBoxXPurOrder` bit(1) DEFAULT b'0',
  `checkBoxXPurOrderSave` bit(1) DEFAULT b'0',
  `checkBoxXDeliverOrder` bit(1) DEFAULT b'0',
  `checkBoxXDeliverOrderSave` bit(1) DEFAULT b'0',
  `checkBoxXUserGroup` bit(1) DEFAULT b'0',
  `checkBoxXUserGroupSave` bit(1) DEFAULT b'0',
  `checkBoxXUserGroupUpdate` bit(1) DEFAULT b'0',
  `checkBoxXUserGroupDelete` bit(1) DEFAULT b'0',
  `checkBoxXDatabaseSetting` bit(1) DEFAULT b'0',
  `checkBoxXAllPurReport` bit(1) DEFAULT b'1',
  `checkBoxXAllSalesReport` bit(1) DEFAULT b'1',
  `checkBoxXTreasury` bit(1) DEFAULT b'1',
  `checkBoxXStagnant` bit(1) DEFAULT b'1',
  `checkBoxXWeak` bit(1) DEFAULT b'1',
  `checkBoxXDevicesSetting` bit(1) DEFAULT b'1',
  `checkBoxXCurrencySettings` bit(1) DEFAULT b'1',
  PRIMARY KEY (`User_Group_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_group`
--

LOCK TABLES `user_group` WRITE;
/*!40000 ALTER TABLE `user_group` DISABLE KEYS */;
INSERT INTO `user_group` (`User_Group_ID`, `Group_Name`, `Notes`, `checkBoxXPharmrcyData`, `checkBoxXPharmrcyDataAdd`, `checkBoxXPharmrcyDataUpdate`, `checkBoxXEmployee`, `checkBoxXEmployeeAdd`, `checkBoxXEmployeeUpdate`, `checkBoxXUsers`, `checkBoxXUsersAdd`, `checkBoxXUsersUpdate`, `checkBoxXReopen`, `checkBoxXBackup`, `checkBoxXRestore`, `checkBoxXNotes`, `checkBoxXExit`, `checkBoxXStore`, `checkBoxXStoreAdd`, `checkBoxXStoreUpdate`, `checkBoxXDept`, `checkBoxXDeptAdd`, `checkBoxXDeptUpdate`, `checkBoxXMedicine`, `checkBoxXMedicineAdd`, `checkBoxXMedicineUpdate`, `checkBoxXExpiredReport`, `checkBoxXExportandEmportReport`, `checkBoxXAlternativesReport`, `checkBoxXExportEmployeeReport`, `checkBoxXCurrentMedicineReport`, `checkBoxXExpiredMedicineReport`, `checkBoxXCreditReport`, `checkBoxXDebitReport`, `checkBoxXBillReport`, `checkBoxXCustomers`, `checkBoxXCustomersAdd`, `checkBoxXCustomersUpdate`, `checkBoxXCompany`, `checkBoxXCompanyAdd`, `checkBoxXCompanyUpdate`, `checkBoxXDelegate`, `checkBoxXDelegateAdd`, `checkBoxXDelegateUpdate`, `checkBoxXAlternatives`, `checkBoxXAlternativesAdd`, `checkBoxXAccounts`, `checkBoxXAccountsSave`, `checkBoxXBuyBill`, `checkBoxXBuyBillAdd`, `checkBoxXBuyBillPrint`, `checkBoxXSaleBill`, `checkBoxXSaleBillAdd`, `checkBoxXSaleBillPrint`, `checkBoxXBuyReturnedBill`, `checkBoxXBuyReturnedBillAdd`, `checkBoxXBuyReturnedBillPrint`, `checkBoxXSaleReturnedBill`, `checkBoxXSaleReturnedBillAdd`, `checkBoxXSaleReturnedBillPrint`, `checkBoxXExportImport`, `checkBoxXExportImportSave`, `checkBoxXExportImportUpdate`, `checkBoxXEmployeeReport`, `checkBoxXStoreResponsibleReport`, `checkBoxXDeptReport`, `checkBoxXCompanyReport`, `checkBoxXDelegateReport`, `checkBoxXCustomerReport`, `checkBoxXMedicineReport`, `checkBoxXHalekBill`, `checkBoxXHalekBillSave`, `checkBoxXMinimumPrice`, `checkBoxXMinimumPricePrint`, `checkBoxXMovementReport`, `checkBoxXMoneyReport`, `checkBoxXBuyBillPrice`, `checkBoxXBuyBillDiscount`, `checkBoxXAsh3arat`, `checkBoxXAsh3aratSave`, `checkBoxXDosageForm`, `checkBoxXDosageFormAdd`, `checkBoxXDosageFormUpdate`, `checkBoxXSearching`, `checkBoxXParentReport`, `checkBoxXExpiredPeriodReport`, `checkBoxXEmployeeDelete`, `checkBoxXUsersDelete`, `checkBoxXStoreDelete`, `checkBoxXDosageFormDelete`, `checkBoxXDeptDelete`, `checkBoxXCustomersDelete`, `checkBoxXCompanyDelete`, `checkBoxXDelegateDelete`, `checkBoxXExportImportDelete`, `checkBoxXDelegateAccount`, `checkBoxXDelegateAccountSave`, `checkBoxXDailySales`, `checkBoxXTotalSales`, `checkBoxXTotalPur`, `checkBoxXFiles`, `checkBoxXVideo`, `checkBoxXContactUs`, `checkBoxXSupport`, `checkBoxXConvertExpiredToStore`, `checkBoxXPurOrder`, `checkBoxXPurOrderSave`, `checkBoxXDeliverOrder`, `checkBoxXDeliverOrderSave`, `checkBoxXUserGroup`, `checkBoxXUserGroupSave`, `checkBoxXUserGroupUpdate`, `checkBoxXUserGroupDelete`, `checkBoxXDatabaseSetting`, `checkBoxXAllPurReport`, `checkBoxXAllSalesReport`, `checkBoxXTreasury`, `checkBoxXStagnant`, `checkBoxXWeak`, `checkBoxXDevicesSetting`, `checkBoxXCurrencySettings`) VALUES (1,'Administrator',NULL,'','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','','');
/*!40000 ALTER TABLE `user_group` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_logs`
--

DROP TABLE IF EXISTS `user_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `user_logs` (
  `UL_ID` int(11) NOT NULL AUTO_INCREMENT,
  `UL_U_ID` int(11) DEFAULT NULL,
  `UL_Activity` varchar(45) DEFAULT NULL,
  `UL_Date` datetime DEFAULT NULL,
  PRIMARY KEY (`UL_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=3088 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_logs`
--

LOCK TABLES `user_logs` WRITE;
/*!40000 ALTER TABLE `user_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usergroup2`
--

DROP TABLE IF EXISTS `usergroup2`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `usergroup2` (
  `User_Group_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Group_Name` varchar(100) DEFAULT NULL,
  `Notes` varchar(500) DEFAULT NULL,
  `user_group_visible` bit(1) DEFAULT b'1',
  `ChkDrugsTableWarning` bit(1) DEFAULT b'0',
  `user_group_Recycle` int(11) DEFAULT '0',
  PRIMARY KEY (`User_Group_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usergroup2`
--

LOCK TABLES `usergroup2` WRITE;
/*!40000 ALTER TABLE `usergroup2` DISABLE KEYS */;
INSERT INTO `usergroup2` (`User_Group_ID`, `Group_Name`, `Notes`, `user_group_visible`, `ChkDrugsTableWarning`, `user_group_Recycle`) VALUES (4,'Group 1','','','\0',0);
/*!40000 ALTER TABLE `usergroup2` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `users` (
  `U_ID` int(11) NOT NULL AUTO_INCREMENT,
  `Name` varchar(45) DEFAULT NULL,
  `Password` varchar(45) DEFAULT NULL,
  `Remember_User` bit(1) NOT NULL DEFAULT b'0',
  `UG_ID` int(11) DEFAULT NULL,
  `users_visible` bit(1) DEFAULT b'1',
  `users_Recycle` int(11) DEFAULT '0',
  `POS` int(11) DEFAULT NULL,
  `LastLogin` datetime DEFAULT NULL,
  PRIMARY KEY (`U_ID`),
  KEY `UG_ID` (`UG_ID`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` (`U_ID`, `Name`, `Password`, `Remember_User`, `UG_ID`, `users_visible`, `users_Recycle`, `POS`, `LastLogin`) VALUES (1,'admin','admin','',4,'',0,1,'2016-08-17 10:57:09');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `versions`
--

DROP TABLE IF EXISTS `versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `versions` (
  `v_id` int(11) NOT NULL AUTO_INCREMENT,
  `v_name` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`v_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `versions`
--

LOCK TABLES `versions` WRITE;
/*!40000 ALTER TABLE `versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `view_allinvoiceswithvisa`
--

DROP TABLE IF EXISTS `view_allinvoiceswithvisa`;
/*!50001 DROP VIEW IF EXISTS `view_allinvoiceswithvisa`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_allinvoiceswithvisa` AS SELECT 
 1 AS `InvNum`,
 1 AS `InvType`,
 1 AS `CustomerName`,
 1 AS `InvDate`,
 1 AS `TransactionValue`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `view_allinvoiceswithvisa_purchase`
--

DROP TABLE IF EXISTS `view_allinvoiceswithvisa_purchase`;
/*!50001 DROP VIEW IF EXISTS `view_allinvoiceswithvisa_purchase`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_allinvoiceswithvisa_purchase` AS SELECT 
 1 AS `InvNum`,
 1 AS `InvType`,
 1 AS `CustomerName`,
 1 AS `InvDate`,
 1 AS `TransactionValue`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `view_customerinvoices`
--

DROP TABLE IF EXISTS `view_customerinvoices`;
/*!50001 DROP VIEW IF EXISTS `view_customerinvoices`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_customerinvoices` AS SELECT 
 1 AS `CustomerID`,
 1 AS `CustomerName`,
 1 AS `CustomerState`,
 1 AS `CustomerRecycle`,
 1 AS `Bill_Num`,
 1 AS `BaidType`,
 1 AS `BillType`,
 1 AS `BillFullDate`,
 1 AS `InvoicesCount`,
 1 AS `ReturnInvoiceCount`,
 1 AS `TotalBill`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `view_delegateinvoices`
--

DROP TABLE IF EXISTS `view_delegateinvoices`;
/*!50001 DROP VIEW IF EXISTS `view_delegateinvoices`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_delegateinvoices` AS SELECT 
 1 AS `DelegateID`,
 1 AS `DelegateName`,
 1 AS `DelegateState`,
 1 AS `DelegateRecycle`,
 1 AS `Bill_Num`,
 1 AS `BaidType`,
 1 AS `BillType`,
 1 AS `BillFullDate`,
 1 AS `InvoicesCount`,
 1 AS `ReturnInvoiceCount`,
 1 AS `TotalBill`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `view_returnedbillsprofits`
--

DROP TABLE IF EXISTS `view_returnedbillsprofits`;
/*!50001 DROP VIEW IF EXISTS `view_returnedbillsprofits`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_returnedbillsprofits` AS SELECT 
 1 AS `InvID`,
 1 AS `BuyBillNum`,
 1 AS `BillfullDateTime`,
 1 AS `TotalReturn_B_Dis`,
 1 AS `TotalReturn`,
 1 AS `Profit`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `view_returnedbillsprofits_old`
--

DROP TABLE IF EXISTS `view_returnedbillsprofits_old`;
/*!50001 DROP VIEW IF EXISTS `view_returnedbillsprofits_old`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `view_returnedbillsprofits_old` AS SELECT 
 1 AS `InvID`,
 1 AS `BuyBillNum`,
 1 AS `BillfullDateTime`,
 1 AS `TotalReturn`,
 1 AS `Profit`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'pharmacy'
--

--
-- Dumping routines for database 'pharmacy'
--
/*!50003 DROP PROCEDURE IF EXISTS `add_alternatives` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_alternatives`(in MID_V int,in name_V Varchar(100),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into alternativemedicine (Main_M_ID,AlternativeMedicine_M_ID) 



values



(MID_V,(select M_ID from medicine where MedicineName=name_V));







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_currency` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_currency`(in Country_ID_V int,in Currency_V VARCHAR(45),in custom_V VARCHAR(50) ,out flag Varchar(10))
BEGIN



declare Currency_ID_V int default 0;



START TRANSACTION;



set flag :='false';







select Currency_ID into Currency_ID_V from currency where Country_ID=Country_ID_V and Currency=Currency_V;



update currency set selected=false, custom='';







update currency set selected=true, custom=custom_V



where Currency_ID=Currency_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_customer_display` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_customer_display`(in port_number_V VARCHAR(45),in baud_rate_V VARCHAR(45)



,in Chkcustomerdisplay_V BIT(1),in Chkdreawer_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if exists (select * from customer_display)



then



update customer_display set port_number=port_number_V , baud_rate=baud_rate_V,Chkcustomerdisplay=Chkcustomerdisplay_V,Chkdreawer=Chkdreawer_V;



else



insert into customer_display (port_number,baud_rate,Chkcustomerdisplay,Chkdreawer) 



values 



(port_number_V,baud_rate_V,Chkcustomerdisplay_V,Chkdreawer_V);



end if;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_general_setting` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_general_setting`(in SG_FontSize_V INT(11),in SG_Printer_V VARCHAR(200),in SG_PrinterReceipt_V VARCHAR(200)



,in SG_lang_V VARCHAR(15),in SG_Store_ID_V INT(11),in SG_Customer_ID_V INT(11),in SG_Vendor_ID_V INT(11),in SG_itemgroup_ID_V INT(11),



in SG_BarcodeWay_V VARCHAR(45),in SG_DateSystem_V VARCHAR(45),in SG_DateReport_V VARCHAR(45),in SG_PrintInvAfterSavePur_V BIT(1),



in SG_DefaultPayWayPur_V VARCHAR(45),in SG_PurQty_V INT(11),in SG_DisPur_V DOUBLE,in SG_TaxPur_V DOUBLE,in SG_PrintInvAfterSave_V BIT(1)



,in SG_DefaultPayWay_V VARCHAR(45),in SG_SWBPrintInv_V BIT(1),in SG_DisSale_V DOUBLE,in SG_UID_V INT(11),in SG_DatabasePath_V VARCHAR(350)



,in SG_Dashboard_V BIT(1),in SG_MainTeasury_BB_V DOUBLE,in SG_ActivePurchaseDiscount_V bit(1),in SG_ActiveSaleDiscount_V bit(1),



in SG_ShowMedicineData_V bit(1),in SG_ShowSalePointData_V bit(1),in SG_PrinterMinistryCardReceipt_V VARCHAR(200),in SG_OpenAccountScreen_V BIT(1),



in SG_SaleUnitMedicinebyPack_V BIT(1),

in SG_pur_international_V BIT(1),in SG_pur_qr_V BIT(1),in SG_sales_local_V BIT(1), in SG_sales_international_V BIT(1),in SG_sales_qr_V BIT(1),

IN SG_autosave_purOrder_V BIT(1)

,out flag VARCHAR(10))
BEGIN



set flag :='false';



START TRANSACTION;







if not Exists (select * from general_setting where SG_UID=SG_UID_V) then







INSERT INTO general_setting (SG_FontSize,SG_Printer,SG_PrinterReceipt,SG_lang,SG_Store_ID,SG_Customer_ID,SG_Vendor_ID,SG_itemgroup_ID,SG_BarcodeWay,



SG_DateSystem,SG_DateReport,SG_PrintInvAfterSavePur,SG_DefaultPayWayPur,SG_PurQty,SG_DisPur,SG_TaxPur,SG_PrintInvAfterSave,SG_DefaultPayWay,



SG_SWBPrintInv,SG_DisSale,SG_UID,SG_DatabasePath,SG_Dashboard,SG_ActivePurchaseDiscount,SG_ActiveSaleDiscount,



SG_ShowMedicineData,SG_ShowSalePointData,SG_PrinterMinistryCardReceipt,SG_OpenAccountScreen,SG_SaleUnitMedicinebyPack,

SG_pur_international,SG_pur_qr,SG_sales_local,SG_sales_international,SG_sales_qr,SG_autosave_purOrder)



values



(SG_FontSize_V,SG_Printer_V,SG_PrinterReceipt_V,SG_lang_V,SG_Store_ID_V,SG_Customer_ID_V,SG_Vendor_ID_V,SG_itemgroup_ID_V,SG_BarcodeWay_V,



SG_DateSystem_V,SG_DateReport_V,SG_PrintInvAfterSavePur_V,SG_DefaultPayWayPur_V,SG_PurQty_V,SG_DisPur_V,SG_TaxPur_V,SG_PrintInvAfterSave_V,



SG_DefaultPayWay_V,SG_SWBPrintInv_V,SG_DisSale_V,SG_UID_V,SG_DatabasePath_V,SG_Dashboard_V,SG_ActivePurchaseDiscount_V,SG_ActiveSaleDiscount_V,



SG_ShowMedicineData_V,SG_ShowSalePointData_V,SG_PrinterMinistryCardReceipt_V,SG_OpenAccountScreen_V,SG_SaleUnitMedicinebyPack_V,

SG_pur_international_V,SG_pur_qr_V,SG_sales_local_V,SG_sales_international_V,SG_sales_qr_V,SG_autosave_purOrder_V);







else







update general_setting set 



SG_FontSize=SG_FontSize_V,SG_Printer=SG_Printer_V,SG_PrinterReceipt=SG_PrinterReceipt_V,SG_lang=SG_lang_V,SG_Store_ID=SG_Store_ID_V,



SG_Customer_ID=SG_Customer_ID_V,SG_Vendor_ID=SG_Vendor_ID_V,SG_itemgroup_ID=SG_itemgroup_ID_V,SG_BarcodeWay=SG_BarcodeWay_V,SG_DateSystem=SG_DateSystem_V,



SG_DateReport=SG_DateReport_V,SG_PrintInvAfterSavePur=SG_PrintInvAfterSavePur_V,SG_DefaultPayWayPur=SG_DefaultPayWayPur_V,SG_PurQty=SG_PurQty_V,



SG_DisPur=SG_DisPur_V,SG_TaxPur=SG_TaxPur_V,SG_PrintInvAfterSave=SG_PrintInvAfterSave_V,SG_DefaultPayWay=SG_DefaultPayWay_V,SG_SWBPrintInv=SG_SWBPrintInv_V,



SG_DisSale=SG_DisSale_V,SG_DatabasePath=SG_DatabasePath_V,SG_Dashboard=SG_Dashboard_V,SG_ActivePurchaseDiscount=SG_ActivePurchaseDiscount_V,



 SG_ActiveSaleDiscount=SG_ActiveSaleDiscount_V,SG_ShowMedicineData=SG_ShowMedicineData_V,



 SG_ShowSalePointData=SG_ShowSalePointData_V,SG_PrinterMinistryCardReceipt=SG_PrinterMinistryCardReceipt_V,SG_OpenAccountScreen=SG_OpenAccountScreen_V,



 SG_SaleUnitMedicinebyPack=SG_SaleUnitMedicinebyPack_V,

 SG_pur_international=SG_pur_international_V,SG_pur_qr=SG_pur_qr_V,SG_sales_local=SG_sales_local_V

 ,SG_sales_international=SG_sales_international_V,SG_sales_qr=SG_sales_qr_V,SG_autosave_purOrder=SG_autosave_purOrder_V where SG_UID=SG_UID_V;

 







end if;







if exists (select * from treasury where Tr_BeginningBalance=0 and Tr_Name='Main Treasury' and Tr_U_ID is NULL)



then



	INSERT INTO treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



values



	(1,NULL,'BeginigBalance',NULL,SG_MainTeasury_BB_V,(select Tr_Amount from treasury where Tr_U_ID IS NULL and Tr_ID=1),



	(select Tr_Amount+SG_MainTeasury_BB_V from treasury where Tr_U_ID IS NULL and Tr_ID=1),NOW());







	UPDATE treasury SET Tr_BeginningBalance=SG_MainTeasury_BB_V,Tr_Amount=Tr_Amount+SG_MainTeasury_BB_V where Tr_BeginningBalance=0 and Tr_Name='Main Treasury' and Tr_U_ID is NULL;







end if;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_purchase_bills` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_purchase_bills`(in Bill_Num_V int,in BaidType_V varchar(20),in TYPE_V varchar(30),in AmountValue_V DECIMAL(30,3),in BillDate_V DATETIME ,in Notes_V VARCHAR(5000) ,in  Bill_D_ID_V int,



in Customer_Bill_Number_V VARCHAR(45),in Dis_V DECIMAL(30,3), in Tax_V DECIMAL(30,3), in User_ID_V int ,in Total_V DECIMAL(30,3),in Order_ID_V int,in PaidValue_V DECIMAL(30,3),



in  RemainValue_V DECIMAL(30,3), in AllowedPeriod_V VARCHAR(45),in Credit_V DECIMAL(30,3),in Details_V varchar(100),out max int,in POS_V INT(11),



in Cash_Amount_V DOUBLE,in Visa_Amount_V DOUBLE,in Defer_Amount_V double,in Cash_Chk_V bit(1),in Defer_Chk_V bit(1),in Visa_Chk_V bit(1),out flag varchar(10))
BEGIN



set flag :='false';



insert into bill (Bill_Num,BaidType,TYPE,AmountValue,BillDate,Notes,Bill_D_ID,Customer_Bill_Number,Dis,Tax,User_ID,Total,Order_ID,PaidValue,RemainValue,AllowedPeriod,

BillfullDateTime,POS,Cash_Amount,Visa_Amount,Defer_Amount,Cash_Chk,Defer_Chk,Visa_Chk) 

values
(Bill_Num_V,BaidType_V,TYPE_V,AmountValue_V,BillDate_V,Notes_V,Bill_D_ID_V,Customer_Bill_Number_V,Dis_V,Tax_V,User_ID_V,Total_V,Order_ID_V,PaidValue_V,RemainValue_V,AllowedPeriod_V,

now(),(select POS from users where U_ID=User_ID_V),Cash_Amount_V,Visa_Amount_V,Defer_Amount_V,

Cash_Chk_V ,Defer_Chk_V ,Visa_Chk_V);



select max(B_ID) into max from bill;



if(BaidType_V='آجل')

then

	insert into delegateaccount (D_ID,Credit,Date,U_ID,Details,bill_ID) values (Bill_D_ID_V,RemainValue_V,BillDate_V,User_ID_V,Details_V,max);
    

	update pointofsale set pointofsale_Account=pointofsale_Account-PaidValue_V where pointofsale_id=POS_V;



	insert into treasury_transaction 

	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)

	values

	((select Tr_ID from treasury where Tr_U_ID=User_ID_V),User_ID_V,'PurchaseInvoice',max,PaidValue_V,

	(select Tr_Amount from treasury where Tr_U_ID=User_ID_V),

	(select Tr_Amount-PaidValue_V from treasury where Tr_U_ID=User_ID_V),NOW());

	update treasury set Tr_Amount=Tr_Amount-PaidValue_V where Tr_U_ID=User_ID_V;



else

	update pointofsale set pointofsale_Account=pointofsale_Account-AmountValue_V where pointofsale_id=POS_V;

	insert into treasury_transaction 

	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)

	values

	((select Tr_ID from treasury where Tr_U_ID=User_ID_V),User_ID_V,'PurchaseInvoice',max,AmountValue_V,

	(select Tr_Amount from treasury where Tr_U_ID=User_ID_V),

	(select Tr_Amount-AmountValue_V from treasury where Tr_U_ID=User_ID_V),NOW());

	update treasury set Tr_Amount=Tr_Amount-AmountValue_V where Tr_U_ID=User_ID_V;



end if;

set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_purchase_bills_items` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_purchase_bills_items`(in Discount_Cash_V DECIMAL(30,3),in Tax_Cash_V DECIMAL(30,3) , in BillMedical_M_ID_V int ,in  QTY_V int,in BillMedical_B_ID_V int



,in S_ID_V int ,in S_Place_V VARCHAR(45),in S_Shelf_V VARCHAR(45),in Expiredate_V DATE,in PurshasePriceWZDiscount_V DECIMAL(30,3)



,in PurshasePriceWZOUTDiscount_V DECIMAL(30,3),in TaxPer_V DECIMAL(12,3),in DisPer_V DECIMAL(12,3),in PharWithouttax_V DECIMAL(12,3),



in PharmaciestPrice_V DECIMAL(12,3),in Total_V DECIMAL(12,3) ,in Discount_V DECIMAL(12,3),out newBarcode varchar(20) ,out flag varchar(10))
BEGIN



declare oldQTY int default 0;



declare OldPricewzdiscount DECIMAL(12,3) default 0;



declare OldPricewzoutdiscount DECIMAL(12,3) default 0;



declare currPacketsNum int default 0;



declare currAllPacketswzQTY int default 0;



declare m_type varchar(45) default ' ';



declare currAvgDis DECIMAL(12,3) default 0;



declare Missing int default 1;



declare Num_curr int default 1;



declare Expiration_Date_ID_curr int default 0;



declare E_Date_curr datetime ;



declare Expiration_Date_ID_Max int default 0;



declare Barcode_V int default 0;



declare newBarcode Varchar(20) default '0';







-- Albair



 declare OldElmonserfAvgPrice DECIMAL(12,3) default 0;



 --



set flag :='false';



insert into billmedical (BillMedical_M_ID,QTY,BillMedical_B_ID,S_ID,S_Place,S_Shelf,Expiredate,PurshasePriceWZDiscount,PurshasePriceWZOUTDiscount,Discount_Cash,Tax_Cash,TaxPer,DisPer,PharWithouttax,PharmaciestPrice,Total,medicine_Type,medicine_Units) 



values (BillMedical_M_ID_V,QTY_V,BillMedical_B_ID_V,S_ID_V,S_Place_V,S_Shelf_V,Expiredate_V,PurshasePriceWZDiscount_V,



PurshasePriceWZOUTDiscount_V,Discount_Cash_V,Tax_Cash_V,TaxPer_V,DisPer_v,PharWithouttax_v,PharmaciestPrice_V,Total_V,



(select mdd.Type from medicine mdd where mdd.M_ID=BillMedical_M_ID_V),(select mm.PacketsNum from medicine mm where mm.M_ID=BillMedical_M_ID_V));







select QTY,ifnull(Pricewzdiscount,0),Pricewzoutdiscount,PacketsNum,AllPacketswzQTY,Type,AvgDis,Parcode ,ifnull(Avg_Elmonsrf_Price ,0)



into oldQTY,OldPricewzdiscount,OldPricewzoutdiscount,currPacketsNum,currAllPacketswzQTY,m_type,currAvgDis,Barcode_V ,OldElmonserfAvgPrice



from medicine where M_ID=BillMedical_M_ID_V;







if(m_type='Unit') then 







update medicine set QTY=  oldQTY +QTY_V ,Pricewzdiscount= ((OldPricewzdiscount* oldQTY ) +( QTY_V*PurshasePriceWZDiscount_V ))/(oldQTY+QTY_V)



,Pricewzoutdiscount=PurshasePriceWZOUTDiscount_V,AllPacketswzQTY=AllPacketswzQTY+(QTY_V*currPacketsNum) ,AvgDis=((currAvgDis *oldQTY )+(Discount_V* QTY_V))/(oldQTY+QTY_V) where M_ID=BillMedical_M_ID_V;







-- Albair



update medicine set  Avg_Elmonsrf_Price= (( oldQTY * OldElmonserfAvgPrice ) +( QTY_V*PurshasePriceWZDiscount_V )) / (oldQTY+QTY_V) where M_ID=BillMedical_M_ID_V;



--



else



update medicine set QTY=  oldQTY +QTY_V ,



Pricewzdiscount= ((OldPricewzdiscount* oldQTY ) +( QTY_V*PurshasePriceWZDiscount_V ))/(oldQTY+QTY_V)



,Pricewzoutdiscount=PurshasePriceWZOUTDiscount_V ,



AvgDis=((currAvgDis *oldQTY )+(Discount_V* QTY_V))/(oldQTY+QTY_V)  , 



Avg_Elmonsrf_Price= (( oldQTY * OldElmonserfAvgPrice ) +( QTY_V*PurshasePriceWZDiscount_V )) / (oldQTY+QTY_V) 



where M_ID=BillMedical_M_ID_V;







-- Albair







-- update medicine set  Avg_Elmonsrf_Price= (( oldQTY * OldElmonserfAvgPrice ) +( QTY_V*PurshasePriceWZDiscount_V )) / (oldQTY+QTY_V) where M_ID=BillMedical_M_ID_V;



--



end if;















if NOT  EXISTS (select QTY,AllPacketswzQTY from medicinstoreqtyprice where M_ID=BillMedical_M_ID_V and S_ID=S_ID_V and DAY(Expirydate) =DAY( Expiredate_V)  and MONTH(Expirydate) =MONTH( Expiredate_V)  and YEAR(Expirydate) =YEAR( Expiredate_V))



then



	if(m_type='Unit') then



		insert into medicinstoreqtyprice (M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY) values (BillMedical_M_ID_V,S_ID_V,QTY_V,PurshasePriceWZDiscount_V,PurshasePriceWZOUTDiscount_V,Expiredate_V,QTY_V*currPacketsNum);



	else



		insert into medicinstoreqtyprice (M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY) values (BillMedical_M_ID_V,S_ID_V,QTY_V,PurshasePriceWZDiscount_V,PurshasePriceWZOUTDiscount_V,Expiredate_V,1);



	end if;



else



if(m_type='Unit') then



		update medicinstoreqtyprice set QTY=QTY+QTY_V ,Pricewzdiscount=((OldPricewzdiscount* oldQTY ) +( QTY_V*PurshasePriceWZDiscount_V ))/(oldQTY+QTY_V),Pricewzoutdiscount=OldPricewzoutdiscount,AllPacketswzQTY=AllPacketswzQTY+(QTY_V*currPacketsNum) where M_ID=BillMedical_M_ID_V and S_ID=S_ID_V  and DAY(Expirydate) =DAY( Expiredate_V)  and MONTH(Expirydate) =MONTH( Expiredate_V)  and YEAR(Expirydate) =YEAR( Expiredate_V);



	else



		update medicinstoreqtyprice set QTY=QTY+QTY_V ,Pricewzdiscount=((OldPricewzdiscount* oldQTY ) +( QTY_V*PurshasePriceWZDiscount_V ))/(oldQTY+QTY_V),Pricewzoutdiscount=OldPricewzoutdiscount where M_ID=BillMedical_M_ID_V and S_ID=S_ID_V and DAY(Expirydate) =DAY( Expiredate_V)  and MONTH(Expirydate) =MONTH( Expiredate_V)  and YEAR(Expirydate) =YEAR( Expiredate_V);



	end if;



end if;







delete from notebookshortcomings where Drug_ID=BillMedical_M_ID_V;







select (t1.Num +1) into Missing FROM expiration_date AS t1 



LEFT JOIN expiration_date AS t2 ON t1.Num+1 = t2.Num WHERE t2.Num IS NULL ORDER BY t1.Num LIMIT 1 ;















select ifnull(Expiration_Date_ID,0) as Expiration_Date_ID,Num,E_Date into Expiration_Date_ID_curr,Num_curr,E_Date_curr 



from expiration_date where MONTH(E_Date)=MONTH(Expiredate_V) and YEAR(E_Date)=YEAR(Expiredate_V);



if(Expiration_Date_ID_curr = 0 )



then



	insert into expiration_date (E_Date,Num) values (Expiredate_V,Missing);



	select Max(Expiration_Date_ID) into Expiration_Date_ID_Max from expiration_date;



	if(Missing<10)



	then 



		set newBarcode := concat( '0',Missing);



	else



		set newBarcode := Missing;



	end if;



	insert into newbarcode (M_ID,New_Barcode,E_Date) values (BillMedical_M_ID_V,CONCAT(Barcode_V,newBarcode),Expiration_Date_ID_Max);







else



	if not exists (	select New_Barcode from newbarcode where E_Date=Expiration_Date_ID_curr and M_ID=BillMedical_M_ID_V)



	then



		if(Num_curr<10)



		then 



		set newBarcode := concat('0',Num_curr);



		else



		set newBarcode := Num_curr;



		end if;







		insert into newbarcode (M_ID,New_Barcode,E_Date) values (BillMedical_M_ID_V, CONCAT(Barcode_V,newBarcode),Expiration_Date_ID_curr);



	else



		select New_Barcode into newBarcode from newbarcode where E_Date=Expiration_Date_ID_curr and M_ID=BillMedical_M_ID_V;



	end if;











end if;











set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_purchase_bill_order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_purchase_bill_order`(in Total_V DECIMAL(30,3),



in BillDate_V DATETIME,



in Delegate_ID_V INT(11),in User_ID_V INT(11),in Customer_Bill_Number_V VARCHAR(45),out maxID INT(11),out flag Varchar(10))
BEGIN



declare BID_V int default 0;







set flag :='false';







select ifnull(MAX(Purchase_Bill_Order_Num+1),1) into BID_V from purchase_bill_order;







insert into purchase_bill_order (Purchase_Bill_Order_Num,Total,BillDate,Delegate_ID,User_ID,Customer_Bill_Number)



values (BID_V,Total_V,BillDate_V,Delegate_ID_V,User_ID_V,Customer_Bill_Number_V);







select MAX(Purchase_Bill_Order_ID) into maxID from purchase_bill_order;







set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_purchase_bill_order_items` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_purchase_bill_order_items`(in Purchase_Bill_Order_ID_V INT(11),in Drug_ID_V  INT(11)



,in Qty_V  INT(11),in S_ID_V  INT(11),



in S_Place_V VARCHAR(45),in S_Shelf_V VARCHAR(45),in Expiration_Date_V DATE



,in PurshasePriceWZDiscount_V DECIMAL(30,3),in PurshasePriceWZOUTDiscount_V DECIMAL(30,3),



in Discount_Cash_V DECIMAL(30,3),in Tax_Cash_V DECIMAL(30,3),in TaxPer_V DECIMAL(12,3),



in DisPer_V DECIMAL(12,3),in PharWithouttax_V DECIMAL(12,3),in PharmaciestPrice_V DECIMAL(12,3),in Total_V DECIMAL(12,3),out purchase_bill_order_items_V INT(11)

,out flag Varchar(10))
BEGIN



declare BID_V int default 0;











insert into purchase_bill_order_items (Purchase_Bill_Order_ID,Drug_ID,Qty,S_ID,S_Place,S_Shelf,Expiration_Date,PurshasePriceWZDiscount,PurshasePriceWZOUTDiscount,Discount_Cash,Tax_Cash,TaxPer,DisPer,PharWithouttax,PharmaciestPrice,Total) values 



(Purchase_Bill_Order_ID_V,Drug_ID_V,Qty_V,S_ID_V,S_Place_V,S_Shelf_V,Expiration_Date_V,PurshasePriceWZDiscount_V,PurshasePriceWZOUTDiscount_V,



Discount_Cash_V,Tax_Cash_V,TaxPer_V,DisPer_V,PharWithouttax_V,PharmaciestPrice_V,Total_V);







select MAX(Purchase_Bill_Order_Items_ID) INTO purchase_bill_order_items_V

from purchase_bill_order_items ;





set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_Returned_Halek` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_Returned_Halek`(in Price_V DECIMAL(30,3),in AmountValue_V DECIMAL(30,3)



,in BuyBillNum_V int,in QTY_V int,in BillDate_V DATE,in Bill_D_ID_V int,in M_ID_V int,in Expiry_V DATE,



in S_ID_V int,in U_ID_V int,out flag Varchar(10))
BEGIN



declare B_ID_V int default 0;



declare BM_ID_V int default 0;



declare maxID int default 0;



declare PacketsNum_V int default 0;



declare Type_V VARCHAR(10) default '';



declare medicine_QTY int default 0;



declare medicine_AllPacketswzQTY int default 0;



-- Albair Update 24-09



-- declare OldElmonserfAvgPrice DECIMAL(12,3) default 0;



declare NewMedicineQty double default 0;



declare NewAllPacketswzQTY double default 0;



START TRANSACTION;



set flag :='false';







select ifnull(MAX(Num+1),1) into B_ID_V from Returned where TYPE='فاتوره هالك';







select case when Type='Unit' then PacketsNum else 1 end as PacketsNum,  Type,   QTY,        AllPacketswzQTY 



													  into PacketsNum_V,Type_V,medicine_QTY,medicine_AllPacketswzQTY  



                                                      from medicine where M_ID=M_ID_V;



-- 



insert into returned (TYPE,BaidType,AmountValue,BillDate,Bill_D_ID,Num,BuyBillNum,QTY,Price,BillfullDateTime,POS,U_ID)



values



('فاتوره هالك','نقدى',AmountValue_V,BillDate_V,Bill_D_ID_V,B_ID_V,BuyBillNum_V,QTY_V,Price_V,now(),( select POS from users where U_ID=U_ID_V),U_ID_V);







select bm.BM_ID into BM_ID_V



from bill b,billmedical bm



where b.TYPE='فاتوره شراء' and b.Bill_Num=BuyBillNum_V and b.B_ID=bm.BillMedical_B_ID



and bm.BillMedical_M_ID=M_ID_V and YEAR(bm.Expiredate)=YEAR(Expiry_V) and MONTH(bm.Expiredate)=MONTH(Expiry_V);







select MAX(ID) into maxID from Returned where TYPE='فاتوره هالك';



if( Type_V='Package')



then



insert into returned_item (Returned_ID,BM_ID,QTY,medicine_Type,medicine_Units) 



values (maxID,BM_ID_V,QTY_V,Type_V,0);



else 



insert into returned_item (Returned_ID,BM_ID,QTY,medicine_Type,medicine_Units) 



values (maxID,BM_ID_V,QTY_V,Type_V,PacketsNum_V);



end if;







update billmedical set Returned_B_ID=B_ID_V,AllOrPart='True' where BM_ID=BM_ID_V;







if( Type_V='Unit')



then



update medicine set AllPacketswzQTY=medicine_AllPacketswzQTY-QTY_V where M_ID=M_ID_V;



else



-- update medicine set AllPacketswzQTY=medicine_AllPacketswzQTY where M_ID=M_ID_V;



-- AlbairUpdate27-09-2017



update medicine set QTY=medicine_QTY-QTY_V where M_ID=M_ID_V;



end if;







-- Albair Update 24-09



select   QTY,        AllPacketswzQTY 



into NewMedicineQty, NewAllPacketswzQTY  from medicine where M_ID=M_ID_V;







if( Type_V='Unit')



then



	if(NewAllPacketswzQTY = 0 or NewMedicineQty = 0 )



	then



		update medicine



		set Avg_Elmonsrf_Price = ifnull(Avg_Elmonsrf_Price ,0)



		where M_ID=M_ID_V;



	else



		update medicine set QTY= CEIL((AllPacketswzQTY / PacketsNum_V))  ,



		Avg_Elmonsrf_Price= (



							   (



									( medicine_AllPacketswzQTY * (Avg_Elmonsrf_Price / PacketsNum_V ) ) 



												/ 



								( NewAllPacketswzQTY) 



								)   			 *  PacketsNum_V 



							) 



		where M_ID=M_ID_V;



	end if;



else



if(NewMedicineQty = 0 or NewAllPacketswzQTY=0)



	then



    update medicine



		set Avg_Elmonsrf_Price =ifnull(Avg_Elmonsrf_Price ,0)



		where M_ID=M_ID_V;



	else



		update medicine set QTY=medicine_QTY-QTY_V  ,



		Avg_Elmonsrf_Price = ((medicine_QTY * Avg_Elmonsrf_Price )/ (medicine_QTY-QTY_V) )



		where M_ID=M_ID_V;



	end if;



end if;



-- 



insert into delegateaccount (Credit,D_ID,Date,Details,U_ID) values ((QTY_V* Price_V),Bill_D_ID_V,BillDate_V,'فاتوره هالك',U_ID_V);







if( Type_V='Unit')



then



update medicinstoreqtyprice 



set AllPacketswzQTY=AllPacketswzQTY-QTY_V



where S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiry_V) and MONTH(Expirydate)=MONTH(Expiry_V) and M_ID=M_ID_V;



end if;







if( Type_V='Unit')



then



update medicinstoreqtyprice 



set Qty=CEIL((AllPacketswzQTY / PacketsNum_V)) 



where S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiry_V) and MONTH(Expirydate)=MONTH(Expiry_V) and M_ID=M_ID_V;



else



update medicinstoreqtyprice 



set Qty=Qty-QTY_V



where S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiry_V) and MONTH(Expirydate)=MONTH(Expiry_V) and M_ID=M_ID_V;



end if;







if( Type_V='Unit')



then



update medicinstoreqtyprice set QTY = 0 



where AllPacketswzQTY=0 and S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiry_V) and MONTH(Expirydate)=MONTH(Expiry_V) and M_ID=M_ID_V;



update medicine set QTY = 0 where AllPacketswzQTY=0 and M_ID=M_ID_V;



end if;







	update pointofsale set pointofsale_Account=pointofsale_Account+Price_V where pointofsale_id=(select POS from users where U_ID=U_ID_V);



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'MortalInvoice',maxID,AmountValue_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount+AmountValue_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+AmountValue_V where Tr_U_ID=U_ID_V;











COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_return_purchase_bill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_return_purchase_bill`(in Bill_D_ID_V int,in BaidType_V VARCHAR(20)



,in TYPE_V VARCHAR(30),in AmountValue_V DECIMAL(30,3),in PaidValue_V DECIMAL(12,3),in RemainValue_V DECIMAL(12,3),



in BillDate_V DATE,in BuyBillNum_V int,out re_id int ,in U_ID_V int,



in POS_V INT(11),in BillfullDateTime_V datetime,in Return_Cash_Amount_V DOUBLE,in Return_Visa_Amount_V DOUBLE,out flag varchar(10))
BEGIN



declare MaxID int default 0;

set flag :='false';

select ifnull(MAX(re.Num+1),1) into MaxID from Returned as re where re.TYPE='فاتوره مرتجع شراء';

if(BaidType_V='آجل')



then

insert into Returned (Num,Bill_D_ID,BaidType,TYPE,AmountValue,PaidValue,RemainValue,BillDate,BuyBillNum,BillfullDateTime,POS,U_ID,Return_Cash_Amount,Return_Visa_Amount)



values



(MaxID,Bill_D_ID_V,BaidType_V,TYPE_V,AmountValue_V,PaidValue_V,



RemainValue_V,BillDate_V,BuyBillNum_V,BillfullDateTime_V,POS_V,U_ID_V,Return_Cash_Amount_V,Return_Visa_Amount_V);



else



insert into Returned (Num,Bill_D_ID,BaidType,TYPE,AmountValue,BillDate,BuyBillNum,BillfullDateTime,POS,U_ID,Return_Cash_Amount,Return_Visa_Amount) 



values



(MaxID,Bill_D_ID_V,BaidType_V,TYPE_V,AmountValue_V,BillDate_V,BuyBillNum_V,BillfullDateTime_V,( select POS from users where  U_ID=U_ID_V),U_ID_V,Return_Cash_Amount_V,Return_Visa_Amount_V);







end if;







select MAX(ID) into re_id from Returned;







if(BaidType_V='آجل')



then



	insert into delegateaccount (Debit,D_ID,Date,U_ID,Details,bill_ID) values (RemainValue_V,Bill_D_ID_V,BillDate_V,U_ID_V,'فاتوره مرتجع شراء',re_id);



	update pointofsale set pointofsale_Account=pointofsale_Account+PaidValue_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'R_PurchaseInvoice',re_id,PaidValue_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount+PaidValue_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+PaidValue_V where Tr_U_ID=U_ID_V;







else



	update pointofsale set pointofsale_Account=pointofsale_Account+AmountValue_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'R_PurchaseInvoice',re_id,AmountValue_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount+AmountValue_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+AmountValue_V where Tr_U_ID=U_ID_V;



end if;







set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_return_purchase_bill_items` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_return_purchase_bill_items`(in Name_V VARCHAR(100),in Expiredate_V DATE



,in BM_ID_V int,in Returned_ID_V int,in NewQty int,in S_ID_V int,out flag varchar(10))
BEGIN







declare MedicineType VARCHAR(45) default ' ';



declare MType INT(11) default 0;



declare Curr_QTY INT(11) default 0;



declare M_ID_V INT(11) default 0;



declare Curr_NoOfPackets INT(11) default 0;



declare medicinstoreqtyprice_QTY INT(11) default 0;



declare medicinstoreqtyprice_AllPacketswzQTY INT(11) default 0;







-- Albair



 declare OldElmonserfAvgPrice DECIMAL(12,3) default 0;



  declare PurshasePriceWZDiscount_V DECIMAL(12,3) default 0;



 SELECT   PurshasePriceWZDiscount into  PurshasePriceWZDiscount_V FROM pharmacy.billmedical where BM_ID=BM_ID_V;



--



 



set flag :='false';







select M_ID,QTY,AllPacketswzQTY,PacketsNum,Type into M_ID_V,Curr_QTY,Curr_NoOfPackets,MType,MedicineType



from medicine where MedicineName=Name_V LIMIT 1;











insert into returned_item (Returned_ID,BM_ID,QTY,medicine_Type,medicine_Units) values (Returned_ID_V,BM_ID_V,NewQty,



(select mm.Type from medicine mm where mm.M_ID=M_ID_V),(select dd.PacketsNum from medicine dd where dd.M_ID=M_ID_V));











select QTY,AllPacketswzQTY into medicinstoreqtyprice_QTY,medicinstoreqtyprice_AllPacketswzQTY from medicinstoreqtyprice 



where S_ID=S_ID_V and M_ID=M_ID_V and Year(Expirydate)=YEAR(Expiredate_V) and MONTH(Expirydate)=MONTH(Expiredate_V) LIMIT 1;







if(MedicineType='Package')



then



update medicinstoreqtyprice set QTY=medicinstoreqtyprice_QTY-NewQty , AllPacketswzQTY=-1 



where S_ID=S_ID_V and M_ID=M_ID_V and Year(Expirydate)=YEAR(Expiredate_V) and MONTH(Expirydate)=MONTH(Expiredate_V);



else



update medicinstoreqtyprice set QTY=CEIL((medicinstoreqtyprice_AllPacketswzQTY-NewQty)/MType), AllPacketswzQTY=medicinstoreqtyprice_AllPacketswzQTY-NewQty

where S_ID=S_ID_V and M_ID=M_ID_V and Year(Expirydate)=YEAR(Expiredate_V) and MONTH(Expirydate)=MONTH(Expiredate_V);



end if;







if(MedicineType='Package')



then

update medicine set QTY=Curr_QTY-NewQty,AllPacketswzQTY=-1 where M_ID=M_ID_V;

if ( ( select QTY from medicine where M_ID=M_ID_V) >0  )
then

	update medicine set 

	Pricewzdiscount=ifnull( 

	((ifnull( Pricewzdiscount , 0) * Curr_QTY ) -( NewQty * PurshasePriceWZDiscount_V ))/(Curr_QTY - NewQty) ,0) ,

	Avg_Elmonsrf_Price = ifnull( (( Curr_QTY * ifnull( Avg_Elmonsrf_Price,0) ) - ( NewQty * PurshasePriceWZDiscount_V )) / (Curr_QTY - NewQty),0) 

	where M_ID=M_ID_V;

	end if;

else



-- Albair

update medicine set QTY=CEIL((Curr_NoOfPackets-NewQty)/MType),AllPacketswzQTY=Curr_NoOfPackets-NewQty where M_ID=M_ID_V;
if ( ( select QTY from medicine where M_ID=M_ID_V) >0  )
then

	update medicine set 

	Pricewzdiscount=ifnull(( 

					 (((

						(ifnull( Pricewzdiscount , 0) / MType )

										* 

						Curr_NoOfPackets 

					   )				 -

						( NewQty * (PurshasePriceWZDiscount_V / MType))



						)            	 /

						(Curr_NoOfPackets - NewQty)

					   ) * MType ),0),
					   

	Avg_Elmonsrf_Price= ifnull((

						   ((

								( Curr_NoOfPackets * (ifnull( Avg_Elmonsrf_Price,0) / MType ) ) 

											- 

								( NewQty * (PurshasePriceWZDiscount_V / MType) )

							) 				/ 

							(Curr_NoOfPackets - NewQty) 

							)   			 *  MType 

						)  ,0)

	where M_ID=M_ID_V;

end if;

--



end if;







-- Albair



-- update medicine set  Avg_Elmonsrf_Price= (( Curr_QTY * Avg_Elmonsrf_Price ) - ( NewQty * PurshasePriceWZDiscount_V )) / (Curr_QTY - NewQty) where M_ID=M_ID_V;



--







update medicinstoreqtyprice set QTY = 0 



where AllPacketswzQTY=0 and M_ID=M_ID_V and S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiredate_V) and MONTH(Expirydate)=MONTH(Expiredate_V);











set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_return_sales_bill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_return_sales_bill`(in B_ID_V int,in Bill_Cust_ID_V int,in BaidType_V VARCHAR(20),in TYPE_V VARCHAR(30),



in AmountValue_V DECIMAL(30,3),in PaidValue_V DECIMAL(12,3),in RemainValue_V DECIMAL(12,3),in BillDate_V DATE



,in BuyBillNum_V int,in cus_paid_V DECIMAL(12,3),in cus_remain_V DECIMAL(12,3),out max int,



in POS_V INT(11),in BillfullDateTime_V datetime,in User_ID_V INT(11),in Return_Cash_Amount_V DOUBLE,in Return_Visa_Amount_V DOUBLE,out flag varchar(10))
BEGIN



set flag :='false';



insert into Returned (Num,Bill_Cust_ID,BaidType,TYPE,AmountValue,PaidValue,RemainValue,BillDate,BuyBillNum,cus_paid,cus_remain,

POS,BillfullDateTime,U_ID,Return_Cash_Amount,Return_Visa_Amount)

values 

(B_ID_V,Bill_Cust_ID_V,BaidType_V,TYPE_V,AmountValue_V,PaidValue_V,RemainValue_V,NOW(),BuyBillNum_V

,cus_paid_V,cus_remain_V,( select POS from users where  U_ID=User_ID_V),BillfullDateTime_V,User_ID_V,Return_Cash_Amount_V,Return_Visa_Amount_V);



select MAX(ID) into max from Returned;


if(BaidType_V='آجل')

then

	insert into customeraccounts (C_ID,Credit,Date,U_ID,Details,bill_ID) values (Bill_Cust_ID_V,RemainValue_V,NOW(),User_ID_V,'فاتوره مرتجع بيع',max);

	update pointofsale set pointofsale_Account=pointofsale_Account-PaidValue_V where pointofsale_id=POS_V;

	insert into treasury_transaction 

	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)

	values

	((select Tr_ID from treasury where Tr_U_ID=User_ID_V),User_ID_V,'R_SalesInvoice',max,PaidValue_V,

	(select Tr_Amount from treasury where Tr_U_ID=User_ID_V),

	(select Tr_Amount-PaidValue_V from treasury where Tr_U_ID=User_ID_V),NOW());

	update treasury set Tr_Amount=Tr_Amount-PaidValue_V where Tr_U_ID=User_ID_V;

else

	update pointofsale set pointofsale_Account=pointofsale_Account-AmountValue_V where pointofsale_id=POS_V;

	insert into treasury_transaction 

	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)

	values

	((select Tr_ID from treasury where Tr_U_ID=User_ID_V),User_ID_V,'R_SalesInvoice',max,AmountValue_V,

	(select Tr_Amount from treasury where Tr_U_ID=User_ID_V),

	(select Tr_Amount-AmountValue_V from treasury where Tr_U_ID=User_ID_V),NOW());

	update treasury set Tr_Amount=Tr_Amount-AmountValue_V where Tr_U_ID=User_ID_V;



end if;

set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_return_sales_bill_items` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_return_sales_bill_items`(in GVSource_Type VARCHAR(20),in Name_V VARCHAR(100),



in Returned_ID_V int,in BM_ID_V int,in QTY_V int,in ExpiryDate_V DATE,in Rid_V int,in GVSource_NOOFUnits_V int,in S_ID_V int,out flag Varchar(10))
BEGIN



declare M_ID_V int default 0;



declare M_Type_V VARCHAR(20) default '';



declare No_Of_Packets_V int default 0;



-- Albair



 declare OldSalesQty int default 0;



 declare OldSalesAvgPrice DECIMAL(12,3) default 0;



 declare InvoiceUnitPrice DECIMAL(12,3) default 0;



  declare PurshasePriceWZDiscount_V DECIMAL(12,3) default 0;

  declare Dis_Per_V DECIMAL(12,3) default 0;

  



SELECT 

    PurshasePriceWZDiscount, IFNULL(Average_Pur, 0) 

INTO PurshasePriceWZDiscount_V , InvoiceUnitPrice FROM

    pharmacy.billmedical

WHERE

    BM_ID = BM_ID_V;

    

    SELECT 

     Dis INTO Dis_Per_V FROM

    pharmacy.billmedical , pharmacy.bill

WHERE

    BM_ID = BM_ID_V and BillMedical_B_ID=B_ID;



--



set flag :='false';



SELECT 

    M_ID, Type, PacketsNum

INTO M_ID_V , M_Type_V , No_Of_Packets_V FROM

    medicine

WHERE

    MedicineName = Name_V;



insert into returned_item (Returned_ID,BM_ID,QTY,medicine_Type,medicine_Units)



values (Returned_ID_V,BM_ID_V,QTY_V,(select md.Type from medicine md where md.M_ID=M_ID_V)



,(select mdd.PacketsNum from medicine mdd where mdd.M_ID=M_ID_V));



UPDATE billmedical 

SET Returned_B_ID = Rid_V

WHERE BM_ID = BM_ID_V;



if (M_Type_V = 'Package' and GVSource_Type= 'Package')



then



update medicine set QTY=QTY+QTY_V where M_ID=M_ID_V;



-- Albair Update



SELECT 

    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)

INTO OldSalesQty , OldSalesAvgPrice FROM

    pharmacy.medicine

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET Sales_QTY = IFNULL(Sales_QTY, 0) - QTY_V

WHERE M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 



    Avg_Sales_Price = IFNULL((((OldSalesQty) * OldSalesAvgPrice) - (QTY_V * (PurshasePriceWZDiscount_V - ((PurshasePriceWZDiscount_V * Dis_Per_V) /100)))) / (Sales_QTY),

            0),

    Avg_Elmonsrf_Price = IFNULL(((QTY * Avg_Elmonsrf_Price) + (QTY_V * InvoiceUnitPrice)) / (QTY + QTY_V),

            0)

WHERE

    M_ID = M_ID_V;



--



elseif  (M_Type_V = 'Package' and GVSource_Type='Unit')



then



update medicine set QTY=QTY+CEIL((QTY_V/GVSource_NOOFUnits_V)) where M_ID=M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Sales_QTY = CEIL(IFNULL(Sales_QTY, 0) / No_Of_Packets_V)

WHERE

    M_ID = M_ID_V;







SELECT 

    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)

INTO OldSalesQty , OldSalesAvgPrice FROM

    pharmacy.medicine

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Sales_QTY = IFNULL(Sales_QTY, 0) - QTY_V

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Avg_Sales_Price = IFNULL((((OldSalesQty) * OldSalesAvgPrice) - (QTY_V * (PurshasePriceWZDiscount_V - ((PurshasePriceWZDiscount_V * Dis_Per_V) /100)))) / (Sales_QTY),

            0),

    Avg_Elmonsrf_Price = IFNULL(((QTY * Avg_Elmonsrf_Price) + (QTY_V * InvoiceUnitPrice)) / (QTY + QTY_V),

            0)

WHERE

    M_ID = M_ID_V;



elseif (M_Type_V = 'Unit' and GVSource_Type = 'Package')



then



update medicine set QTY=QTY+QTY_V, AllPacketswzQTY=AllPacketswzQTY+(QTY_V*No_Of_Packets_V) where M_ID=M_ID_V;



-- Albair Update No_Of_Packets_V



UPDATE pharmacy.medicine 

SET 

    Sales_QTY = (IFNULL(Sales_QTY, 0) * No_Of_Packets_V)

WHERE

    M_ID = M_ID_V;



SELECT 

    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)

INTO OldSalesQty , OldSalesAvgPrice FROM

    pharmacy.medicine

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Sales_QTY = IFNULL(Sales_QTY, 0) - QTY_V

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Avg_Sales_Price = IFNULL((((OldSalesQty * (OldSalesAvgPrice / No_Of_Packets_V)) - (QTY_V * ((PurshasePriceWZDiscount_V - ((PurshasePriceWZDiscount_V * Dis_Per_V) /100)) / No_Of_Packets_V))) / (OldSalesQty - QTY_V) * No_Of_Packets_V),

            0),

    Avg_Elmonsrf_Price = IFNULL(((((QTY * No_Of_Packets_V) * (Avg_Elmonsrf_Price / No_Of_Packets_V)) + (QTY_V * (InvoiceUnitPrice / No_Of_Packets_V))) / ((QTY * No_Of_Packets_V) + QTY_V) * No_Of_Packets_V),

            0)

WHERE

    M_ID = M_ID_V;



--



elseif (M_Type_V= 'Unit' and GVSource_Type= 'Unit')



then



-- Albair Update 



update medicine set QTY=Ceil((AllPacketswzQTY+QTY_V)/No_Of_Packets_V ), AllPacketswzQTY=AllPacketswzQTY+QTY_V where M_ID=M_ID_V;



-- update medicine set QTY=QTY+(QTY_V/No_Of_Packets_V), AllPacketswzQTY=AllPacketswzQTY+QTY_V where M_ID=M_ID_V;



SELECT 

    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)

INTO OldSalesQty , OldSalesAvgPrice FROM

    pharmacy.medicine

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Sales_QTY = IFNULL(Sales_QTY, 0) - QTY_V

WHERE

    M_ID = M_ID_V;



UPDATE pharmacy.medicine 

SET 

    Avg_Sales_Price = IFNULL((((OldSalesQty * (OldSalesAvgPrice / No_Of_Packets_V)) - (QTY_V * ((PurshasePriceWZDiscount_V - ((PurshasePriceWZDiscount_V * Dis_Per_V) /100)) / No_Of_Packets_V))) / (OldSalesQty - QTY_V) * No_Of_Packets_V),

            0),

    Avg_Elmonsrf_Price = IFNULL(((((QTY * No_Of_Packets_V) * (Avg_Elmonsrf_Price / No_Of_Packets_V)) + (QTY_V * (InvoiceUnitPrice / No_Of_Packets_V))) / ((QTY * No_Of_Packets_V) + QTY_V) * No_Of_Packets_V),

            0)

WHERE

    M_ID = M_ID_V;



--



end if;



if (M_Type_V = 'Package' and GVSource_Type= 'Package')



then



update medicinstoreqtyprice set  QTY=QTY+QTY_V where S_ID=S_ID_V and M_ID=M_ID_V and YEAR(Expirydate)=YEAR(ExpiryDate_V) and MONTH(Expirydate)=MONTH(ExpiryDate_V);



elseif (M_Type_V = 'Package' and GVSource_Type= 'Unit')



then



update medicinstoreqtyprice set  QTY=QTY+(QTY_V/GVSource_NOOFUnits_V) where S_ID=S_ID_V and M_ID=M_ID_V and YEAR(Expirydate)=YEAR(ExpiryDate_V) and MONTH(Expirydate)=MONTH(ExpiryDate_V);



elseif (M_Type_V = 'Unit' and GVSource_Type= 'Package')



then



update medicinstoreqtyprice set  QTY=QTY+QTY_V,AllPacketswzQTY=AllPacketswzQTY+(QTY_V*No_Of_Packets_V) where S_ID=S_ID_V and M_ID=M_ID_V and YEAR(Expirydate)=YEAR(ExpiryDate_V) and MONTH(Expirydate)=MONTH(ExpiryDate_V);



elseif (M_Type_V = 'Unit' and GVSource_Type= 'Unit')



then



update medicinstoreqtyprice set  QTY=QTY+(QTY_V/No_Of_Packets_V),AllPacketswzQTY=AllPacketswzQTY+QTY_V  where S_ID=S_ID_V and M_ID=M_ID_V and YEAR(Expirydate)=YEAR(ExpiryDate_V) and MONTH(Expirydate)=MONTH(ExpiryDate_V);



end if;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sales_bill` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sales_bill`(in Bill_Num_V int,in BaidType_V VARCHAR(20),in TYPE_V VARCHAR(30),



in AmountValue_V DECIMAL(30,3),in BillDate_V datetime,in Notes_V VARCHAR(5000),in Bill_Cust_ID_V int,



in User_ID_V int,in Dis_V DECIMAL(30,3),in Total_V DECIMAL(30,3),in cus_paid_V DECIMAL(12,3),in cus_remain_V DECIMAL(12,3),



in PaidValue_V DECIMAL(12,3),in RemainValue_V DECIMAL(12,3),in AllowedPeriod_V VARCHAR(45),out max int,



in BillfullDateTime_V datetime,in POS_V INT(11),in Invoice_Profit_V DOUBLE,in Cash_Amount_V DOUBLE,in Visa_Amount_V DOUBLE,



in Defer_Amount_V double,in Cash_Chk_V bit(1),in Defer_Chk_V bit(1),in Visa_Chk_V bit(1),out flag VARCHAR(10))
BEGIN



set flag :='false';



insert into bill (Bill_Num,BaidType,TYPE,AmountValue,PaidValue,RemainValue,BillDate,AllowedPeriod,Notes,Bill_Cust_ID,User_ID,Dis,Total,cus_paid,cus_remain,

BillfullDateTime,POS,Invoice_Profit,Cash_Amount,Visa_Amount,Defer_Amount,Cash_Chk,Defer_Chk,Visa_Chk) 

values

(Bill_Num_V,BaidType_V,TYPE_V,AmountValue_V,PaidValue_V,RemainValue_V,NOW(),AllowedPeriod_V,Notes_V,Bill_Cust_ID_V

,User_ID_V,Dis_V,Total_V,cus_paid_V,cus_remain_V,BillfullDateTime_V,POS_V,Invoice_Profit_V,Cash_Amount_V,Visa_Amount_V,Defer_Amount_V,

Cash_Chk_V ,Defer_Chk_V ,Visa_Chk_V ); 



select max(B_ID) into max from bill;



if(BaidType_V='آجل')

then

	insert into customeraccounts (C_ID,Debit,Date,U_ID,Details,bill_ID) values (Bill_Cust_ID_V,RemainValue_V,NOW(),User_ID_V,'فاتوره بيع',max);

	update pointofsale set pointofsale_Account=pointofsale_Account+PaidValue_V where pointofsale_id=POS_V;

	insert into treasury_transaction 

	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)

	values

	((select Tr_ID from treasury where Tr_U_ID=User_ID_V),User_ID_V,'SalesInvoice',max,PaidValue_V,

	(select Tr_Amount from treasury where Tr_U_ID=User_ID_V),

	(select Tr_Amount+PaidValue_V from treasury where Tr_U_ID=User_ID_V),NOW());

	update treasury set Tr_Amount=Tr_Amount+PaidValue_V where Tr_U_ID=User_ID_V;

else

	update pointofsale set pointofsale_Account=pointofsale_Account+AmountValue_V where pointofsale_id=POS_V;

	insert into treasury_transaction 

	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)

	values

	((select Tr_ID from treasury where Tr_U_ID=User_ID_V),User_ID_V,'SalesInvoice',max,AmountValue_V,

	(select Tr_Amount from treasury where Tr_U_ID=User_ID_V),

	(select Tr_Amount+AmountValue_V from treasury where Tr_U_ID=User_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+AmountValue_V where Tr_U_ID=User_ID_V;

end if;

set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sales_bill_Cure` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `add_sales_bill_Cure`(in Bill_Num_V int,in BaidType_V VARCHAR(20),in TYPE_V VARCHAR(30),



in AmountValue_V DECIMAL(30,3),in BillDate_V datetime,in Notes_V VARCHAR(5000),in Bill_Cust_ID_V int,



in User_ID_V int,in Dis_V DECIMAL(30,3),in Total_V DECIMAL(30,3),in cus_paid_V DECIMAL(12,3),in cus_remain_V DECIMAL(12,3),



in PaidValue_V DECIMAL(12,3),in RemainValue_V DECIMAL(12,3),in AllowedPeriod_V VARCHAR(45),out max int,



in BillfullDateTime_V datetime,in POS_V INT(11),in Invoice_Profit_V DOUBLE,in Patient_Name_V VARCHAR(150),out flag VARCHAR(10))
BEGIN







set flag :='false';







insert into bill (Bill_Num,BaidType,TYPE,AmountValue,PaidValue,RemainValue,BillDate,AllowedPeriod,Notes,Bill_Cust_ID,User_ID,Dis,Total,cus_paid,cus_remain,



BillfullDateTime,POS,Invoice_Profit,Patient_Name) 



values



(Bill_Num_V,BaidType_V,TYPE_V,AmountValue_V,PaidValue_V,RemainValue_V,BillDate_V,AllowedPeriod_V,Notes_V,Bill_Cust_ID_V



,User_ID_V,Dis_V,Total_V,cus_paid_V,cus_remain_V,BillfullDateTime_V,POS_V,Invoice_Profit_V,Patient_Name_V);











if(BaidType_V='آجل')



then



insert into customeraccounts (C_ID,Debit,Date,U_ID,Details) values (Bill_Cust_ID_V,RemainValue_V,BillDate_V,User_ID_V,'فاتوره بيع');



end if;











select max(B_ID) into max from bill;











set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sales_bill_items` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sales_bill_items`(in BillMedical_M_ID_V int,in BillMedical_B_ID_V int,in Expiredate_V DATE, 



in PurshasePriceWZDiscount_V DECIMAL(30,3),in S_ID_V int,in QTY_V int,in PurshasePriceWZOUTDiscount_V DECIMAL(30,3)



,in Type_V varchar(20),in MSE_V int,in Packets_Num_V DOUBLE,in Average_Pur_V DOUBLE,IN Dis_V DOUBLE,
in TaxPer_V DOUBLE,out flag VARCHAR(10))
BEGIN



declare medicinstoreqtyprice_AllPacketswzQTY int default 0;



declare QTY_curr int default 0;







-- Albair



 declare OldSalesQty DECIMAL(12,3) default 0;



 declare OldSalesAvgPrice DECIMAL(12,3) default 0;



 declare InvoiceUnitPrice DECIMAL(12,3) default 0;

 --



set flag :='false';



insert into billmedical (BillMedical_M_ID,BillMedical_B_ID,Expiredate,PurshasePriceWZDiscount,S_ID,QTY



,PurshasePriceWZOUTDiscount,medicine_Type,medicine_Units,Average_Pur,TaxPer ) 



values (BillMedical_M_ID_V,BillMedical_B_ID_V,Expiredate_V,PurshasePriceWZDiscount_V,S_ID_V,QTY_V,PurshasePriceWZOUTDiscount_V,



(select md.Type from medicine md where md.M_ID=BillMedical_M_ID_V),(select mdd.PacketsNum from medicine mdd where mdd.M_ID=BillMedical_M_ID_V),

(select mdd.Avg_Elmonsrf_Price from medicine mdd where mdd.M_ID=BillMedical_M_ID_V),TaxPer_V);-- Albair Update,Average_Pur_V );



if(Type_V='Unit')



then



	update medicine 

	set AllPacketswzQTY=AllPacketswzQTY-QTY_V

	where M_ID=BillMedical_M_ID_V;



	UPDATE medicine 
SET 
    QTY = CEIL((AllPacketswzQTY) / Packets_Num_V)
WHERE
    M_ID = BillMedical_M_ID_V;



    -- Albair



set InvoiceUnitPrice = ( PurshasePriceWZDiscount_V / Packets_Num_V );



SELECT 
    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)
INTO OldSalesQty , OldSalesAvgPrice FROM
    pharmacy.medicine
WHERE
    M_ID = BillMedical_M_ID_V;



UPDATE pharmacy.medicine 
SET 
    Sales_QTY = (IFNULL(Sales_QTY, 0) + QTY_V)
WHERE
    M_ID = BillMedical_M_ID_V;



SELECT 
    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)
INTO OldSalesQty , OldSalesAvgPrice FROM
    pharmacy.medicine
WHERE
    M_ID = BillMedical_M_ID_V;



UPDATE pharmacy.medicine 
SET 
    Avg_Sales_Price = IFNULL(((((OldSalesQty - QTY_V) * (OldSalesAvgPrice / Packets_Num_V)) + (QTY_V * InvoiceUnitPrice)) / OldSalesQty) * Packets_Num_V,
            0)
WHERE
    M_ID = BillMedical_M_ID_V;



    --

else

	update medicine set QTY=QTY-QTY_V where M_ID=BillMedical_M_ID_V;

    -- Albair

	set InvoiceUnitPrice = PurshasePriceWZDiscount_V ;



SELECT 
    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)
INTO OldSalesQty , OldSalesAvgPrice FROM
    pharmacy.medicine
WHERE
    M_ID = BillMedical_M_ID_V;



UPDATE pharmacy.medicine 
SET 
    Sales_QTY = IFNULL(Sales_QTY, 0) + QTY_V
WHERE
    M_ID = BillMedical_M_ID_V;

SELECT 
    IFNULL(Sales_QTY, 0), IFNULL(Avg_Sales_Price, 0)
INTO OldSalesQty , OldSalesAvgPrice FROM
    pharmacy.medicine
WHERE
    M_ID = BillMedical_M_ID_V;

UPDATE pharmacy.medicine 
SET 
    Avg_Sales_Price = IFNULL(((((OldSalesQty - QTY_V) * OldSalesAvgPrice) + (QTY_V * (InvoiceUnitPrice - ((InvoiceUnitPrice * Dis_V) / 100)))) / (OldSalesQty)),
            0)
WHERE
    M_ID = BillMedical_M_ID_V;



    --

end if;



SELECT 
    AllPacketswzQTY
INTO medicinstoreqtyprice_AllPacketswzQTY FROM
    medicinstoreqtyprice
WHERE
    MSE = MSE_V;



if(Type_V='Unit')



then



	update medicinstoreqtyprice set AllPacketswzQTY=AllPacketswzQTY-QTY_V

	where MSE=MSE_V;



	UPDATE medicinstoreqtyprice 
SET 
    QTY = CEIL((AllPacketswzQTY) / Packets_Num_V)
WHERE
    MSE = MSE_V;
    

	UPDATE medicinstoreqtyprice 
SET 
    QTY = 0
WHERE
    AllPacketswzQTY = 0 AND MSE = MSE_V;

else

	update medicinstoreqtyprice set QTY=QTY-QTY_V where MSE=MSE_V;



end if;



SELECT 
    QTY
INTO QTY_curr FROM
    medicine
WHERE
    M_ID = BillMedical_M_ID_V;



if(QTY_curr<=1)

then 

	if not exists (select * from notebookshortcomings where Drug_ID=BillMedical_M_ID_V)

then

	insert into notebookshortcomings (Drug_ID,Notebookshortcomings_Date,Quantity) values (BillMedical_M_ID_V,Now(),QTY_V);



end if;

end if;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sessions_returned` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sessions_returned`(IN sr_session_id_V INT(11),IN sr_sessiontab_id_V INT(11),IN sr_BaidType_V VARCHAR(20),IN sr_Return_Cash_Amount_V DOUBLE,IN sr_Return_Visa_Amount_V DOUBLE,IN sr_AmountValue_V DOUBLE,IN sr_PaidValue_V DOUBLE,IN sr_RemainValue_V DOUBLE,IN sr_Bill_D_ID_V INT(11),IN sr_BuyBillNum_V INT(11),IN sr_U_ID_V INT(11),IN sr_POS_V INT(11), out flag VARCHAR(20),OUT sr_id_V INT(11))
BEGIN
START TRANSACTION;
set flag :='false';

	INSERT INTO sessions_returned
    (sr_session_id,sr_sessiontab_id,sr_BaidType,sr_TYPE,sr_Return_Cash_Amount,sr_Return_Visa_Amount,sr_AmountValue,sr_PaidValue,sr_RemainValue,sr_Bill_D_ID,sr_BuyBillNum,sr_U_ID,sr_POS,sr_BillfullDateTime)
    VALUES
    (sr_session_id_V,sr_sessiontab_id_V,sr_BaidType_V,'فاتوره مرتجع شراء',sr_Return_Cash_Amount_V,sr_Return_Visa_Amount_V,sr_AmountValue_V,sr_PaidValue_V,sr_RemainValue_V,sr_Bill_D_ID_V,sr_BuyBillNum_V,sr_U_ID_V,sr_POS_V,NOW());

SELECT MAX(sr_id) INTO sr_id_V FROM sessions_returned;

COMMIT;
set flag :='true';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sessions_returned_item` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sessions_returned_item`(IN sri_Returned_ID_V INT(11),IN sri_BM_ID_V INT(11),IN sri_QTY_V INT(11),IN sr_BaidType_V VARCHAR(20),IN sr_Return_Cash_Amount_V DOUBLE,IN sr_Return_Visa_Amount_V DOUBLE,IN sr_AmountValue_V DOUBLE,IN sr_PaidValue_V DOUBLE,IN sr_RemainValue_V DOUBLE,IN sri_currQTY_V INT(11),IN sri_unitPrie_V DOUBLE,out flag VARCHAR(20))
BEGIN
START TRANSACTION;
set flag :='false';

	INSERT INTO sessions_returned_item
    (sri_Returned_ID,sri_BM_ID,sri_QTY,sri_medicine_Type,sri_medicine_Units,sri_currQTY,sri_unitPrie)
    VALUES
    (sri_Returned_ID_V,sri_BM_ID_V,sri_QTY_V,
    (SELECT Type FROM medicine,billmedical WHERE sri_BM_ID_V=BM_ID and M_ID=BillMedical_M_ID),
    (SELECT PacketsNum FROM medicine,billmedical WHERE sri_BM_ID_V=BM_ID and M_ID=BillMedical_M_ID)
    ,sri_currQTY_V,sri_unitPrie_V);

Update sessions_returned
SET sr_BaidType=sr_BaidType_V ,sr_Return_Cash_Amount=sr_Return_Cash_Amount_V ,sr_Return_Visa_Amount=sr_Return_Visa_Amount_V,sr_AmountValue=sr_AmountValue_V,sr_PaidValue=sr_PaidValue_V ,sr_RemainValue=sr_RemainValue_V
WHERE sr_id=sri_Returned_ID_V;

COMMIT;
set flag :='true';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sessions_returned_item_sales` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sessions_returned_item_sales`(IN sri_Returned_ID_V INT(11),IN sri_BM_ID_V INT(11),IN sri_QTY_V INT(11),IN sr_BaidType_V VARCHAR(20),IN sr_Return_Cash_Amount_V DOUBLE,IN sr_Return_Visa_Amount_V DOUBLE,IN sr_AmountValue_V DOUBLE,IN sr_PaidValue_V DOUBLE,IN sr_RemainValue_V DOUBLE,IN sri_unitPrie_V DOUBLE,IN sr_cus_paid_V DOUBLE,IN sr_cus_remain_V DOUBLE,IN sri_dis_V DOUBLE,out flag VARCHAR(20))
BEGIN
START TRANSACTION;
set flag :='false';

	INSERT INTO sessions_returned_item
    (sri_Returned_ID,sri_BM_ID,sri_QTY,sri_medicine_Type,sri_medicine_Units,sri_unitPrie,sri_dis)
    VALUES
    (sri_Returned_ID_V,sri_BM_ID_V,sri_QTY_V,
    (SELECT Type FROM medicine,billmedical WHERE sri_BM_ID_V=BM_ID and M_ID=BillMedical_M_ID),
    (SELECT PacketsNum FROM medicine,billmedical WHERE sri_BM_ID_V=BM_ID and M_ID=BillMedical_M_ID)
    ,sri_unitPrie_V,sri_dis_V);

Update sessions_returned
SET sr_BaidType=sr_BaidType_V ,sr_Return_Cash_Amount=sr_Return_Cash_Amount_V ,sr_Return_Visa_Amount=sr_Return_Visa_Amount_V,sr_AmountValue=sr_AmountValue_V,sr_PaidValue=sr_PaidValue_V ,sr_RemainValue=sr_RemainValue_V,sr_cus_paid=sr_cus_paid_V,sr_cus_remain=sr_cus_remain_V
WHERE sr_id=sri_Returned_ID_V;

COMMIT;
set flag :='true';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sessions_returned_sales` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sessions_returned_sales`(IN sr_session_id_V INT(11),IN sr_sessiontab_id_V INT(11),IN sr_BaidType_V VARCHAR(20),IN sr_Return_Cash_Amount_V DOUBLE,IN sr_Return_Visa_Amount_V DOUBLE,IN sr_AmountValue_V DOUBLE,IN sr_PaidValue_V DOUBLE,IN sr_RemainValue_V DOUBLE,IN sr_cus_paid_V DOUBLE,IN sr_cus_remain_V DOUBLE,IN sr_Bill_Cust_ID_V INT(11),IN sr_BuyBillNum_V INT(11),IN sr_User_ID_V INT(11),IN sr_POS_V INT(11), out flag VARCHAR(20),OUT sr_id_V INT(11))
BEGIN

START TRANSACTION;
set flag :='false';

	INSERT INTO sessions_returned
    (sr_session_id,sr_sessiontab_id,sr_BaidType,sr_TYPE,sr_Return_Cash_Amount,sr_Return_Visa_Amount,sr_AmountValue,sr_PaidValue,sr_RemainValue,sr_Bill_Cust_ID,sr_BuyBillNum,sr_U_ID,sr_POS,sr_BillfullDateTime,sr_cus_paid,sr_cus_remain)
    VALUES
    (sr_session_id_V,sr_sessiontab_id_V,sr_BaidType_V,'فاتوره مرتجع بيع',sr_Return_Cash_Amount_V,sr_Return_Visa_Amount_V,sr_AmountValue_V,sr_PaidValue_V,sr_RemainValue_V,sr_Bill_Cust_ID_V,sr_BuyBillNum_V,sr_User_ID_V,sr_POS_V,NOW(),sr_cus_paid_V,sr_cus_remain_V);

SELECT MAX(sr_id) INTO sr_id_V FROM sessions_returned;

COMMIT;
set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_sessions_tabs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_sessions_tabs`(IN st_session_id_V INT(11),IN st_name_V VARCHAR(300),out flag Varchar(10))
BEGIN

START TRANSACTION;
set flag :='false';

	INSERT INTO sessions_tabs
    (st_session_id,st_name)
    VALUES
    (st_session_id_V,st_name_V);
    
    select MAX(st_id) as max_st_id from sessions_tabs where st_session_id=st_session_id_V and st_name=st_name_V;

COMMIT;
set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `ChequeSchedule` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `ChequeSchedule`(in Month_V DATE)
BEGIN







SELECT * FROM cheques where Ch_AccountValue > 0 and Ch_Recycle=0 and Ch_Confirmed = false and MONTH(Ch_due_date)=MONTH(Month_V) and YEAR(Ch_due_date)=YEAR(Month_V);







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Cheques_Rpt` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Cheques_Rpt`(in Chq_Due Date)
BEGIN







select Ch_ID,Ch_Num,Ch_Delegate,Ch_Date,Ch_due_date,Ch_Amount,(select Name from users where U_ID=Ch_ID) as 'UserName',Ch_Confirmed,Ch_AccountValue,



Ch_Date_Confirm,(select Name from users where U_ID=Ch_User_Confirm) as 'UserNameConfirm'



from cheques



where MONTH(Ch_due_date) = MONTH(Chq_Due) and YEAR(Ch_due_date) = YEAR(Chq_Due)



and Ch_Recycle=0 and Ch_Visible=true order by Ch_Date ASC;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `convertToStore` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `convertToStore`(in M_ID_V int,in QTY_V int,in CBS_From_Store_V int,in S_ID_V int



,in PacketsNum_V int,in Expiry_V DATE,in Pricewzdiscount_V decimal(30,3),in Pricewzoutdiscount_V decimal(30,3),in AllPacketswzQTYConvert_V INT(11),in AllPacketswzQTY_V int ,out flag Varchar(10))
BEGIN



declare MSE_V int default 0;



START TRANSACTION;



set flag :='false';



insert into convert_between_store (CBS_From_Store,CBS_To_Store,CBS_To_Medicine,CBS_Exp_Date,CBS_Date,CBS_Pricewzdiscount,CBS_Pricewzoutdiscount,CBS_AllPacketswzQTY) values 



(CBS_From_Store_V,S_ID_V,M_ID_V,Expiry_V,now(),Pricewzdiscount_V,Pricewzoutdiscount_V,AllPacketswzQTYConvert_V);







if exists( select * from medicinstoreqtyprice 



where M_ID=M_ID_V and S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiry_V) 



and MONTH(Expirydate)=MONTH(Expiry_V) and DAY(Expirydate)=DAY(Expiry_V))







then 



select MSE into MSE_V from medicinstoreqtyprice 



where M_ID=M_ID_V and S_ID=S_ID_V and YEAR(Expirydate)=YEAR(Expiry_V) 



and MONTH(Expirydate)=MONTH(Expiry_V) and DAY(Expirydate)=DAY(Expiry_V);







update medicinstoreqtyprice mqc,medicine m set mqc.QTY=mqc.QTY+QTY_V,



mqc.AllPacketswzQTY=case when m.Type='Unit' then (mqc.AllPacketswzQTY+ (QTY_V * PacketsNum_V)) else mqc.AllPacketswzQTY end 



where MSE=MSE_V and mqc.M_ID=m.M_ID;







else 







insert into medicinstoreqtyprice (M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY)



values



(M_ID_V,S_ID_V,QTY_V,Pricewzdiscount_V,Pricewzoutdiscount_V,Expiry_V,AllPacketswzQTY_V);



end if;







update medicinstoreqtyprice mqc,medicine m set mqc.QTY=mqc.QTY-QTY_V, 



mqc.AllPacketswzQTY=case when m.Type='Unit' then mqc.AllPacketswzQTY- (QTY_V * PacketsNum_V) else mqc.AllPacketswzQTY end 



where S_ID=CBS_From_Store_V and mqc.M_ID=m.M_ID and YEAR(Expirydate)=YEAR(Expiry_V) and mqc.M_ID=M_ID_V



and MONTH(Expirydate)=MONTH(Expiry_V) and DAY(Expirydate)=DAY(Expiry_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Customer_Order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Customer_Order`(IN Cond VARCHAR(100), IN Header_V VARCHAR(200),IN FromDate DATE,IN ToDate DATE)
BEGIN



if(Cond='InvoiceCount_Asc')

then

	select Header_V,vc.CustomerName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

		   ifnull((select SUM(Debit)-SUM(Credit) from customeraccounts cust_acc where C_ID=cus.Cust_ID and DATE(cust_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_customerinvoices vc

	right join customers cus on cus.Cust_ID = CustomerID

	where CustomerState=true and 

		  CustomerRecycle=0 and 

		  (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null)

	group by CustomerID

	Order by InvoicesCount ASC;



else if(Cond='InvoiceCount_DESC')

then

	select Header_V,vc.CustomerName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

		   ifnull((select SUM(Debit)-SUM(Credit) from customeraccounts cust_acc where C_ID=cus.Cust_ID and DATE(cust_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_customerinvoices vc

	right join customers cus on cus.Cust_ID = CustomerID

	where CustomerState=true and 

		  CustomerRecycle=0 and 

		   (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null)

	group by CustomerID

	Order by InvoicesCount DESC;

else if(Cond='Credit_Asc')

then

	select Header_V,vc.CustomerName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

		   ifnull((select SUM(Debit)-SUM(Credit) from customeraccounts cust_acc where C_ID=cus.Cust_ID and DATE(cust_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_customerinvoices vc

	right join customers cus on cus.Cust_ID = CustomerID

	where CustomerState=true and 

		  CustomerRecycle=0 and 

		   (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null)

	group by CustomerID

	Order by Credit ASC;



else if(Cond='Credit_DESC')

then

	select Header_V,vc.CustomerName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

		   ifnull((select SUM(Debit)-SUM(Credit) from customeraccounts cust_acc where C_ID=cus.Cust_ID and DATE(cust_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_customerinvoices vc

	right join customers cus on cus.Cust_ID = CustomerID

	where CustomerState=true and 

		  CustomerRecycle=0 and 

		   (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null)

	group by CustomerID

	Order by Credit DESC;



end if;

end if;

end if;

end if;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `default_data` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `default_data`()
BEGIN















INSERT INTO `forms` VALUES 







(1,'AddPharmacyData','الصيدلية','Pharmacy'),







(2,'Pharmacies','الصيدليات المجاورة','Pharmacies nearby'),







(3,'Employees','الموظفين','Employees'),







(4,'Stores','المخازن','Stores'),







(5,'ConvertToStore','التحويل بين المخازن','Convert between stores'),







(6,'ConvertExpiredToStore','تحويل الأدوية المنتهية الصلاحية','Transfer Expired Drugs'),







(7,'FormReportEmployee','تقرير الموظفين','Employee Report'),







(8,'FormReportCompany','تقرير الشركات','Companies Report'),







(9,'FormReportEmployeeStore','تقرير المسئول عن المخازن','Responsilble for Stores report'),







(10,'ExportEmployee','مصروفات موظف خلال فتره','Employee Expenses in Period'),







(11,'FormReportAllcostInStores','رصيد الصيدلية فى المخازن','The balance of the pharmacy in Stores'),







(12,'Departments','الأقسام','Departments'),







(13,'Medicine','الأدويه','Drugs'),







(14,'AddAlternativeDrugsNew','الإدوية البديلة','Alternative Drugs'),







(15,'Notebookshortcomings','كشكول النواقص','Notebook shortcomings'),







(16,'DrugFormula','الشكل الدوائى','Dosage Form'),







(17,'MinimumPrice','طباعة باركود','Print Barcode'),







(18,'DrugSearch','البحث','Searching'),







(19,'FormReportDept','تقرير الأقسام','Department Report'),







(20,'FormReportMedicine','تقرير الأدويه','Drug Report'),







(21,'AlterMedecinReport','الأدوية البديلة','Alternative Drugs'),







(22,'CurrentMedicen','مخزون الأدويه الحاليه','Current Drugs in stores'),







(23,'MinimumNeeds','كميات الأدويه المنتهيه','Finished Drugs '),







(24,'Expiredate','الأدوية منتهية الصلاحيه','Expired Drugs'),







(25,'FormReportExpiredInPeriod','الأدويه منتهية الصلاحية خلال فتره','Expired Drugs in Period'),







(26,'FormReportStagnant','الأصناف الراكدة والمتحركة','Items Movement'),







(27,'ProductNotMoved','الأدوية الراكدة','Stagnant drugs'),







(28,'ProductMovedWeak','الأدويـه ذات حركة ضعيفة','Drugs with a weak movement'),







(29,'ItemMovement','حركة الأصناف','Item movement'),







(30,'Customers','العملاء','Customers'),







(31,'FormCustomerAccount','حساب العملاء','Customer Accounts'),







(32,'FormReportCustomer','تقرير العملاء','Customer Report'),







(33,'credit','مديونيه عن','Credit'),







(34,'FormReportCustomerWithinPeriodcs','حسابات العملاء خلال فتره','Customers account within period'),







(35,'AddCompany','الشركات المنتجة','Producer Companies'),







(36,'Delegates','المتعامل معهم','Delegates'),







(37,'CusAndDeleAccounts','حسابات المتعامل معهم','Delegates Account'),







(38,'FormReportMotherCompany','تقرير الشركات المنتجة','Producer Companies Report'),







(39,'FormReportDelegate','تقرير المتعامل معه','Delegate Report'),







(40,'Debt','مديونيه إلى','Debit'),







(41,'FormReportDelegatePrices','أسعار مورد خلال فتره','Delegate Prices within period'),







(42,'FormSales','فاتوره مبيعات','Sales Invoice'),







(43,'ReturnedBuy2','فاتوره مرتجع بيع','Sales Returned Invoice'),







(44,'PurInvoiceOrder','أمر فاتورة شراء','Purchase Order'),







(45,'PurInvoiceOrderDeliver','تسليم أمر فاتوره شراء','Deliver Purchase order'),







(46,'PurBill','فاتوره مشتريات','Purchase Invoice'),







(47,'Returnedsale','فاتوره مرتجع شراء','Purchase Returned Invoice'),







(48,'ReturnedHalek','فاتوره هالك','Mortal Invoice'),







(49,'BillReport','تقرير الفاتورة','Invoice Report'),







(50,'FormReportDailySales','تقرير المبيعات اليومية','Daily sales report'),







(51,'FormReportTotalSales','تقرير أجمالى مبيعات','Total Sales Report'),







(52,'FormReportTotalPur','تقرير إجمالى المشتريات','Total Purchases Report'),







(53,'FormReport_Profit','كل المبيعات خلال فترة','All Sales in period'),







(54,'FormReport_ProfitPurchase','كل المشتريات خلال فترة','All Purchases in period'),







(55,'FormReportTreasury_Account','حساب الخزينة','Treasury Account'),







(56,'buttonItemTotalSalesTime','تقرير مبيعات إجمالى فى الساعة','Total Sales in hour report'),







(57,'FormReportProfit','تقرير الأرباح خلال فتره','Profits within period report'),







(58,'Ash3ar','أشعارات الخصم والإضافة','Discount and Added Notices'),







(59,'Export','الصادرات والواردات','Exports and Revenues'),







(60,'ExportReport','الصادرات والواردات خلال فتره','Exports and Revenues in Period'),







(61,'DataBase_Setting','إعداد قاعدة بيانات','Database Setting'),







(62,'Settings','إعدادات الأجهزة','Devices Settings'),







(63,'Currency','إعدادات العملات','Currency Settings'),







(64,'RecycleBin','سلة المحذوفات','Recycle Bin'),







(65,'Users','المستخدمين','Users'),







(66,'UserGroup2','مجموعات المستخدمين','User Group'),







(67,'PointOfSales','نقطة البيع','Point of Sales'),







(68,'FormReportPOS','تقرير نقاط البيع','POS Report'),







(69,'Backup','عمل نسخة إحتياطية','Backup'),







(70,'Restore','إسترجاع نسخة إحتياطية','Restore'),







(71,'MergeStores','دمج مخازن','Merge Stores'),







(72,'PharmaciesReport','تقرير الصيدليات المجاورة','Pharmacies Report'),







(73,'ConvertBetweenReport','تقرير التحويل بين المخازن','Convert between Stores Report'),







(74,'ConvertStoreExpiredReport','تقرير التحويل إلى مخزن منتهى الصلاحية','Convert to Expired Store Report'),







(75,'BeginingBalances','الأرصدة الإفتتاحية للأدوية','Drugs Begining Balances'),







(76,'FormNotebookReport','تقرير كشكول النواقص','Notebook Shortcomings Report'),







(77,'CustomersGroups','مجموعات العملاء','Customers Groups'),







(78,'DistributionCompanies','شركات التوزيع','Distribution Companies'),







(79,'SellReport','إجمالى المبيعات خلال فترة','Total Sales in Period'),







(80,'PurchaseReport','إجمالى المشتريات خلال فترة','Total Purchases in Period'),







(81,'POrderReport','طباعة أمر الشراء','Print Purchase Order'),







(82,'ReturnedReport','تقرير مرتجعات البيع','Returned Sales Invoices Report'),







(83,'PointOfSales','نقطة البيع','Point of Sales'),







(84,'FormReportPOS','تقرير نقاط البيع','POS Report'),







(85,'GeneralSettings','إعدادات عامة','General Settings'),







(86,'FormReportCustomerOperations','تقرير معاملات العملاء','Customers Deals Report'),







(87,'FormReportCustomerDrugs','تقرير أدوية العملاء','Customers Drugs Reports'),







(88,'FormReporAllCompany','تقرير أدوية الشركات','Company Drugs Reports'),







(89,'FormReportTransactions','تقرير المعاملات','Transactions Report'),







(90,'DistributionCompanies','شركات التوزيع','Distribution Companies'),







(91,'AllSalesInvoicesReport','تقرير فواتير المبيعات','All Sales Invoices'),







(92,'SellDetailsReport','تقرير إجمالى المبيعات باليوم','Daily Sales Report'),







(93,'Returns_Value','تقرير قيمة المرتجعات','Value Of Returns Report'),



(94,'FormReportdrugs_statistics','تقرير الأدوية الأكثر ربيحة خلال فتره','Most Profit Drugs Report Within Period'),



(95,'FormReportCustomerOrder','تقرير حركات العملاء خلال فتره','Customers Movement Report Within Period'),



(96,'Screen_statistics_customer_delegate', 'إحصائيات العملاء والموردين', 'Customers and Delegates Statistics'),



(97,'FormReportDelegateOrder', 'تقرير حركات المتعامل معهم خلال فتره', 'Delegates Movement Report Within Period'),



(98,'FormReport_InvoiceProfit', 'تقرير ربحية الفواتير خلال فترة ', 'Invoices Profits Report Within Period'),



(99,'ScreenTotals', 'شاشة الإجماليات', 'Totals Screen'),



(100,'ScreenValues', 'شاشة إجمالى النقدية', 'Total Cash Screen'),



(101,'IssuingCheques', 'إصدار الشيكات', 'Issuing Cheques'),



(102,'ChequesLimits', 'الحد الأقصى للشيكات', 'Maximum Cheques'),



(103,'ChequesScheduling', 'جدوله الشيكات', 'Cheques Scheduling'),



(104,'ChequeConfirmation', 'إنذار الشيكات', 'Cheques Alert'),



(105,'TreasuryConversions', 'التحويل بين الخزائن', 'Treasury Conversion'),



(106,'Cheques_Report', 'تقرير الشيكات خلال شهر', 'Cheques in month report'),



(107,'FormReportConvertTransition', 'تقرير التحويل بين الخزائن خلال فتره ', 'Treasury Conversion Report Within Period'),



(108,'FormReportTreasuryTransition', 'تقرير تعاملات الخزينه خلال فتره', 'Treasury Transition Report Within Period'),



(109,'FormReportUserLogs', 'تقرير سجل المستخدمين خلال فتره', 'Users Logs Report Within Period')



;















ALTER TABLE `forms` AUTO_INCREMENT = 110;















INSERT INTO `group_permission` VALUES 







(1,2,1,1),(2,1,1,1),(3,3,1,1),(4,4,1,1),(5,5,1,1),







(6,6,1,1),(7,12,1,1),(8,13,1,1),(9,14,1,1),(10,15,1,1),







(11,16,1,1),(12,17,1,1),(13,18,1,1),(14,19,1,1),(15,20,1,1),







(16,21,1,1),(17,22,1,1),(18,24,1,1),(19,23,1,1),(20,27,1,1),







(21,25,1,1),(22,26,1,1),(23,28,1,1),(24,29,1,1),(25,30,1,1),







(26,33,1,1),(27,31,1,1),(28,32,1,1),(29,34,1,1),(30,35,1,1),







(31,36,1,1),(32,37,1,1),(33,38,1,1),(34,39,1,1),(35,40,1,1),







(36,41,1,1),(37,42,1,1),(38,43,1,1),(39,44,1,1),(40,45,1,1),







(41,46,1,1),(42,47,1,1),(43,48,1,1),(44,49,1,1),(45,50,1,1),







(46,53,1,1),(47,54,1,1),(48,52,1,1),(49,51,1,1),(50,55,1,1),







(51,56,1,1),(52,57,1,1),(53,58,1,1),(54,59,1,1),(55,60,1,1),







(56,61,1,1),(57,62,1,1),(58,63,1,1),(59,64,1,1),(60,65,1,1),







(61,66,1,1),(62,67,1,1),(63,68,1,1),(64,69,1,1),(65,70,1,1),







(66,71,1,1),(67,72,1,1),(68,73,1,1),(69,74,1,1),(70,75,1,1),







(71,76,1,1),(72,77,1,1),(73,78,1,1),(74,79,1,1),(75,80,1,1),







(76,81,1,1),(77,82,1,1),(78,83,1,1),(79,84,1,1),(80,85,1,1),







(81,86,1,1),(82,87,1,1),(83,88,1,1),(84,89,1,1),(85,90,1,1),







(86,91,1,1),(87,92,1,1),(88,93,1,1),(89,95,1,1),(90,94,1,1),







(91,96,1,1),(92,97,1,1),(93,98,1,1),(94,99,1,1),(95,100,1,1),







(96,101,1,1),(97,102,1,1),(98,103,1,1),(99,104,1,1),(100,105,1,1),







(101,106,1,1),(102,107,1,1),(103,108,1,1),(104,109,1,1),(105,110,1,1),







(106,111,1,1),(107,112,1,1),(108,113,1,1),(109,114,1,1),(110,115,1,1),







(111,116,1,1),(112,117,1,1),(113,118,1,1),(114,119,1,1),(115,120,1,1),







(116,121,1,1),(117,122,1,1),(118,123,1,1),(119,124,1,1),(120,125,1,1),







(121,126,1,1),(122,127,1,1),(123,128,1,1),(124,129,1,1),(125,130,1,1),







(126,131,1,1),(127,132,1,1),(128,133,1,1),(129,134,1,1),(130,135,1,1),







(131,136,1,1),(132,137,1,1),(133,138,1,1),(134,139,1,1),(135,140,1,1),







(136,141,1,1),(137,142,1,1),(138,143,1,1),(139,144,1,1),(140,145,1,1),







(141,147,1,1),(142,146,1,1),(143,148,1,1),(144,149,1,1),(145,150,1,1),







(146,151,1,1),(147,152,1,1),(148,153,1,1),(149,154,1,1),(150,155,1,1),







(151,156,1,1),(152,157,1,1),(153,158,1,1),(154,159,1,1),(155,160,1,1),







(156,161,1,1),(157,162,1,1),(158,163,1,1),(159,164,1,1),(160,165,1,1),







(161,166,1,1),(162,167,1,1),(163,168,1,1),(164,169,1,1),(165,170,1,1),







(166,171,1,1),(167,172,1,1),(168,174,1,1),(169,175,1,1),(170,176,1,1),







(171,177,1,1),(172,178,1,1),(173,179,1,1),(174,180,1,1),(175,181,1,1),







(176,182,1,1),(177,183,1,1),(178,184,1,1),(179,185,1,1),(180,186,1,1),







(181,187,1,1),(182,188,1,1),(183,189,1,1),(184,190,1,1),(185,191,1,1),







(186,192,1,1),(187,193,1,1),(188,194,1,1),(189,195,1,1),(190,196,1,1),







(191,197,1,1),(192,198,1,1),(193,199,1,1),(194,200,1,1),(195,201,1,1),







(196,202,1,1),(197,203,1,1),(198,204,1,1),(199,205,1,1),(200,206,1,1),







(201,207,1,1),(202,208,1,1),(203,209,1,1),(204,210,1,1),(205,211,1,1),







(206,212,1,1),(207,213,1,1),(208,214,1,1),(209,216,1,1),(210,215,1,1),







(211,217,1,1),(212,219,1,1),(213,218,1,1),(214,220,1,1),(215,222,1,1),







(216,221,1,1),(217,223,1,1),(218,225,1,1),(219,226,1,1),(220,227,1,1),







(221,228,1,1),(222,231,1,1),(223,230,1,1),(224,229,1,1),(225,232,1,1),







(226,233,1,1),(227,234,1,1),(228,235,1,1),(229,236,1,1),(230,237,1,1),







(231,238,1,1),(232,239,1,1),(233,240,1,1),(234,242,1,1),(235,241,1,1),







(236,243,1,1),(237,245,1,1),(238,244,1,1),(239,246,1,1),(240,247,1,1),







(241,248,1,1),(242,250,1,1),(243,249,1,1),(244,251,1,1),(245,252,1,1),







(246,253,1,1),(247,254,1,1),(248,255,1,1),(249,256,1,1),(250,257,1,1),







(251,258,1,1),(252,261,1,1),(253,260,1,1),(254,259,1,1),(255,262,1,1),







(256,263,1,1),(257,264,1,1),(258,265,1,1),(259,266,1,1),(260,267,1,1),







(261,268,1,1),(262,269,1,1),(263,270,1,1),(264,271,1,1),(265,272,1,1),







(266,273,1,1),(267,274,1,1),(268,275,1,1),(269,276,1,1),(270,277,1,1),



(271,278,1,1),(272,279,1,1),(273,280,1,1),(274,281,1,1),(275,282,1,1),



(276,283,1,1),(277,284,1,1),(278,285,1,1),(279,286,1,1),(280,287,1,1),



(281,288,1,1),(282,289,1,1),(283,290,1,1),(284,291,1,1),(285,292,1,1),



(286,293,1,1);















ALTER TABLE `group_permission`  AUTO_INCREMENT = 287;















INSERT INTO `usergroup2` VALUES 







(1,'Group 1','',1,0,0);















ALTER TABLE `usergroup2`  AUTO_INCREMENT = 2;















INSERT INTO `country` VALUES 







(1,'مصر'),(2,'ليبيا'),(3,'السعودية'),(4,'الإمارات'),(5,'السودان'),(6,'العراق'),(7,'سوريا');















ALTER TABLE `country`  AUTO_INCREMENT = 8;















INSERT INTO `formbuttons` VALUES 







(1,1,'btnSave','Save'),(2,1,'PharmacyData','Open'),(3,2,'buttonItemPharmaciests','Open'),







(4,2,'btnSave','Save'),(5,2,'btnUpdate','Update'),(6,2,'btnDelete','Delete'),







(12,3,'Employee','Open'),(13,3,'btnSave','Save'),(14,3,'btnUpdate','Update'),







(15,3,'btnDelete','Delete'),(16,4,'AddStore','Open'),(17,4,'btnSave','Save'),







(18,4,'btnUpdate','Update'),(19,4,'btnDelete','Delete'),(20,5,'buttonItemConvert','Open'),







(21,5,'btnSave','Save'),(22,6,'ConvertExpiredToStore','Open'),(23,6,'btnTransfer','Transfer'),







(24,6,'btnPrint','Print'),(27,7,'buttonItemEmployeeReport','Open'),(28,8,'buttonItemStoreRpt','Open'),







(33,9,'buttonItemResponsibleRpt','Open'),(34,10,'buttonItemEmpExpensesRpt','Open'),(37,11,'buttonItemRaseedRpt','Open'),







(40,12,'AddDepartment','Open'),(41,12,'btnSave','Save'),(42,12,'btnUpdate','Update'),







(43,12,'btnDelete','Delete'),(44,13,'AddMedicine','Open'),(45,13,'btnSave','Save'),







(46,13,'btnUpdate','Update'),(47,13,'btnDelete','Delete'),(48,14,'AlterMedicen','Open'),







(49,14,'btnSave','Save'),(50,15,'Notebookshortcomings','Open'),(51,15,'btnShow','Show'),







(52,15,'btnPrint','Print'),(53,15,'btnSave','Save'),(54,15,'btnDelete','Delete'),







(55,16,'drugFormula','Open'),(56,16,'btnSave','Save'),(57,16,'btnUpdate','Update'),







(58,16,'btnDelete','Delete'),(59,17,'PrintBarcode','Open'),(60,17,'btnPrint','Print'),







(61,18,'Search','Open'),(62,19,'buttonItemDepRpt','Open'),(65,20,'buttonItemMedicineRpt','Open'),







(68,21,'buttonItemAlterRpt','Open'),(71,22,'buttonItemCurrentRpt','Open'),(74,23,'buttonItemFinishedRpt','Open'),







(77,24,'buttonItemExpiredRpt','Open'),(80,25,'buttonItemExpiredPeriodRpt','Open'),(83,26,'buttonItemRakdaRpt','Open'),







(86,27,'buttonItemNotMoved','Open'),(89,28,'buttonItemMovedWeak','Open'),(92,29,'buttonItemMovement','Open'),







(95,29,'btnPrint','Print'),(96,30,'Customers','Open'),(97,30,'bnSave','Save'),







(98,30,'btnUpdate','Update'),(99,30,'btnDelete','Delete'),(100,31,'CustomersAccounts','Open'),







(101,31,'btnShow','Save'),(102,32,'buttonItemCustomersReport','Open'),(105,33,'buttonItemCreditRpt','Open'),







(108,34,'btnCustomerwithinPeriod','Open'),(111,35,'Companies','Open'),(112,35,'btnSave','Save'),







(113,35,'btnUpdate','Update'),(114,35,'btnDelete','Delete'),(115,36,'Delegates','Open'),







(116,36,'btnSave','Save'),(117,36,'btnUpdate','Update'),(118,36,'btnDelete','Delete'),







(119,37,'DelegatesAccounts','Open'),(120,37,'BtnOK','Save'),(121,38,'buttonItemComRpt','Open'),







(124,39,'buttonItemDelegateRpt','Open'),(127,40,'buttonItemDebitRpt','Open'),(130,41,'buttonItemDelegatePrices','Open'),







(133,42,'sellBill','Open'),(134,42,'btnSave','Save'),(135,42,'btnPrint','Print'),







(136,43,'ReturnedsellBill','Open'),(137,43,'btnSave','Save'),(138,43,'btnPrint','Print'),







(139,44,'PurOrder','Open'),(140,44,'btnSave','Save'),(141,45,'DeliverOrder','Open'),(142,45,'btnSave','Save'),







(143,45,'btnDeliver','Deliver'),(144,46,'PurBill','Open'),(145,46,'btnSave','Save'),(146,46,'btnPrint','Print'),







(147,46,'btnPrintCode','Barcode'),(148,47,'ReturnedPurBill','Open'),(149,47,'btnSave','Save'),







(150,47,'btnPrint','Print'),(151,48,'HalekBill','Open'),(152,48,'btnSave','Save'),(153,48,'btnPrint','Print'),







(154,49,'buttonItemInvRpt','Open'),(155,49,'BtnShow','Show'),(156,50,'buttonItemDailySalesRpt','Open'),







(159,51,'buttonItemTotalSalesRpt','Open'),(162,52,'buttonItemTotalPurRpt','Open'),(165,53,'buttonItemAllSales','Open'),







(168,54,'buttonItemAllPurchases','Open'),(171,55,'buttonItemTreasuryAccount','Open'),(172,55,'btnShow','Show'),







(174,56,'buttonItemTotalSalesTime','Open'),(177,57,'btntotalProfitInPeriod','Open'),(180,58,'Notices','Open'),







(181,58,'btnSave','Save'),(182,59,'AddExport','Open'),(183,59,'btnSave','Save'),(184,59,'btnUpdate','Update'),







(185,59,'btnDelete','Delete'),(186,60,'buttonItemImpExRpt','Open'),(189,61,'buttonItemDBSetting','Open'),







(190,61,'btnSave','Save'),(191,62,'buttonItemSettings','Open'),(192,62,'btnSave','Save'),(193,63,'buttonItemCurrency','Open'),







(194,63,'btnSave','Save'),(195,64,'btnRecycleBin','Open'),(196,65,'Users','Open'),(197,65,'btnSave','Save'),







(198,65,'btnUpdate','Update'),(199,65,'btnDelete','Delete'),(200,66,'btnItmUserGroup','Open'),







(201,66,'btnSave','Save'),(202,66,'btnUpdate','Update'),(203,66,'btnDelete','Delete'),







(204,67,'btnPOS','Open'),(205,67,'btnSave','Save'),(206,67,'btnUpdate','Update'),(207,67,'btnDelete','Delete'),







(208,68,'btnPOSReport','Open'),(209,68,'btnShow','Show'),(210,69,'Backup','Open'),(211,70,'Restore','Open'),







(212,71,'MergeStores','Open'),(213,71,'btnSave','Save'),(214,72,'PharmaciesReport','Open'),







(217,73,'ConvertBetweenReport','Open'),(220,74,'ConvertStoreExpiredReport','Open'),(223,75,'BeginingBalances','Open'),







(224,75,'btnAdd','Add'),(225,75,'labelItemSave','Save'),(226,75,'labelItemUpdate','Update'),(227,75,'labelItemDelete','Delete'),







(228,76,'FormNotebookReport','Open'),(230,76,'btnPrint','Print'),(232,77,'CustomersGroups','Open'),(233,77,'btnSave','Save'),







(234,77,'btnUpdate','Update'),(235,77,'btnDelete','Delete'),(236,78,'DistributionCompanies','Open'),(237,78,'btnSave','Save'),







(238,78,'btnUpdate','Update'),(239,78,'btnDelete','Delete'),(240,79,'SellReport','Open'),(243,80,'PurchaseReport','Open'),







(246,81,'POrderReport','Open'),(247,81,'btnShow','Show'),(248,82,'ReturnedReport','Open'),(251,83,'PointOfSales','Open'),







(252,83,'btnSave','Save'),(253,83,'btnUpdate','Update'),(254,83,'btnDelete','Delete'),(255,84,'FormReportPOS','Open'),







(256,84,'btnShow','Show'),(257,85,'GeneralSettings','Open'),(258,85,'btnSave','Save'),(261,86,'FormReportCustomerOperations','Open'),







(262,87,'FormReportCustomerDrugs','Open'),(267,88,'FormReporAllCompany','Open'),(270,89,'btnTransaction','Open'),







(271,90,'CompanyDis','Open'),(272,90,'btnSave','Save'),(273,90,'btnUpdate','Update'),(274,90,'btnDelete','Delete'),







(275,91,'btnAllInvoices','Open'),(276,92,'btnDailySales','Open'),(277,93,'btnReturnValue','Open'),



(278,94,'btn_drug_statistics','Open'),(279,95,'btn_CustomerOrder','Open'),(280,96,'btn_statistics_customer_delegate','Open'),



(281,97,'btn_Delegates_Order','Open'),(282,98,'btnInvoiceProfit','Open'),(283,99,'btn_Totals','Open'),(284,100,'btn_ScreenValues','Open'),



(285,101,'btnIssuingCheques','Open'),(286,102,'btnChequesLimits','Open'),(287,103,'btnChequesScheduling','Open'),(288,104,'btnItm_warning','Open'),



(289,105,'btnTreasuryConversions','Open'),(290,106,'btnCheques_Rpt','Open'),(291,107,'btn_ConvertTransition','Open'),



(292,108,'btn_TreasuryTransition','Open'),(293,109,'btn_UserLogs','Open');















ALTER TABLE `formbuttons` AUTO_INCREMENT = 294;















INSERT INTO `employee` VALUES (1,'موظف مسؤل',NULL,NULL,NULL,1500.000,'1985-08-01',NULL,NULL,'',0);















ALTER TABLE `employee` AUTO_INCREMENT = 2;















INSERT INTO `store` VALUES (1,'مخزن أفتراضى',1,'عام','','','','False','','','',1,1,1,0);















ALTER TABLE `store` AUTO_INCREMENT = 2;















INSERT INTO `currency` VALUES 







(1,1,'الجنية المصرى',0,NULL),(2,1,'ج.م',0,NULL),(3,1,'EGP',1,NULL),(4,2,'دينار ليبى',0,NULL),(5,2,'د.ل',0,NULL),







(6,2,'LYD',0,NULL),(7,3,'ريال سعودى',0,NULL),(8,3,'ر.س',0,NULL),(9,3,'SAR',0,NULL),(10,4,'درهم إماراتى',0,NULL),







(11,4,'د.إ',0,NULL),(12,4,'AED',0,NULL),(13,5,'جنية سودانى',0,NULL),(14,5,'ج.س',0,NULL),(15,5,'SDG',0,NULL),







(16,6,'دينار عراقى',0,NULL),(17,6,'د.ع',0,NULL),(18,6,'IQD',0,NULL),(19,7,'ليرة سورية',0,NULL),(20,7,'ل.س',0,NULL),







(21,7,'SYP',0,NULL),(22,1,'Customized',0,NULL),(23,2,'Customized',0,NULL),(24,3,'Customized',0,NULL),(25,4,'Customized',0,NULL),







(26,5,'Customized',0,NULL),(27,6,'Customized',0,NULL),(28,7,'Customized',0,NULL);















ALTER TABLE `currency`  AUTO_INCREMENT = 29;















INSERT INTO `users` VALUES (1,'admin','admin','',1,'',0,1,'2016-08-17 10:57:09');















ALTER TABLE `users`  AUTO_INCREMENT = 2;















INSERT INTO `treasury` VALUES (1,'Main Treasury',NULL,0,0);







INSERT INTO `treasury` VALUES (2,'Admin Treasury',1,0,0);















ALTER TABLE `treasury`  AUTO_INCREMENT = 3;















INSERT INTO `pointofsale` VALUES (1,'POS',' ','',0,0,0,0,1);















ALTER TABLE `pointofsale`  AUTO_INCREMENT = 2;















INSERT INTO `user_group` VALUES (1,'Administrator',NULL,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1);















ALTER TABLE `user_group`  AUTO_INCREMENT = 2;















END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delegatepurchases_30days` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delegatepurchases_30days`()
BEGIN



select ifnull(SUM(AmountValue),0) -



ifnull((select ifnull(SUM(AmountValue),0) as 'Amount'



from returned ret where TYPE='فاتوره مرتجع شراء' and BillfullDateTime between subDate(NOW(),Interval 30 Day) and NOW() and ret.Bill_D_ID = bll.Bill_D_ID group by Bill_D_ID),0) as RSales



,del.Name



from

bill bll , delegate del

where  TYPE='فاتوره شراء'  and BillfullDateTime between subDate(NOW(),Interval 30 Day) and NOW() and del.D_ID =Bill_D_ID  group by Bill_D_ID;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Delegate_Order` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Delegate_Order`(IN Cond VARCHAR(100), IN Header_V VARCHAR(200),IN FromDate DATE,IN ToDate DATE)
BEGIN



if(Cond='InvoiceCount_Asc')

then

	select Header_V,DelegateName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

	ifnull((select SUM(Debit)-SUM(Credit) from delegateaccount del_acc where D_ID=del.D_ID and DATE(del_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_delegateinvoices

	right join delegate del on del.D_ID = DelegateID

	where DelegateState=true and

		  DelegateRecycle=0 and 

		  (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null )

	group by DelegateID

	Order by InvoicesCount ASC;

else if(Cond='InvoiceCount_DESC')

then

	select Header_V,DelegateName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

	ifnull((select SUM(Debit)-SUM(Credit) from delegateaccount del_acc where D_ID=del.D_ID and DATE(del_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_delegateinvoices

	right join delegate del on del.D_ID = DelegateID

	where DelegateState=true and

		  DelegateRecycle=0 and 

		 (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null )

	group by DelegateID

	Order by InvoicesCount DESC;
    

else if(Cond='Credit_Asc')

then

	select Header_V,DelegateName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

	ifnull((select SUM(Debit)-SUM(Credit) from delegateaccount del_acc where D_ID=del.D_ID and DATE(del_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_delegateinvoices

	right join delegate del on del.D_ID = DelegateID

	where DelegateState=true and

		  DelegateRecycle=0 and

		 (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null )

	group by DelegateID

	Order by Credit ASC;



else if(Cond='Credit_DESC')

then

	select Header_V,DelegateName as 'CustomerName', sum(InvoicesCount) as 'InvoicesCount',sum(ReturnInvoiceCount) as 'ReturnInvoiceCount',sum(TotalBill) as 'Total',

	ifnull((select SUM(Debit)-SUM(Credit) from delegateaccount del_acc where D_ID=del.D_ID and DATE(del_acc.Date) between FromDate and ToDate),0) as 'Credit'

	from view_delegateinvoices

	right join delegate del on del.D_ID = DelegateID

	where DelegateState=true and

		  DelegateRecycle=0 and 

		  (DATE(BillFullDate) between FromDate and ToDate or DATE(BillFullDate) is null )

	group by DelegateID

	Order by Credit DESC;



end if;

end if;

end if;

end if;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_alternativemedicine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_alternativemedicine`(in MID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



delete from alternativemedicine where Main_M_ID=MID_V;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_purchase_bill_order_item` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_purchase_bill_order_item`(in Purchase_Bill_Order_Items_ID_V INT(11),out flag Varchar(10))
BEGIN



declare BID_V int default 0;







delete from purchase_bill_order_items where Purchase_Bill_Order_Items_ID=Purchase_Bill_Order_Items_ID_V;







set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_sessions_returned` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_sessions_returned`(IN sri_BM_ID_V INT(11) , IN sr_id_V INT(11),IN sr_BaidType_V VARCHAR(20),IN sr_Return_Cash_Amount_V DOUBLE,IN sr_Return_Visa_Amount_V DOUBLE,IN sr_AmountValue_V DOUBLE,IN sr_PaidValue_V DOUBLE,IN sr_RemainValue_V DOUBLE)
BEGIN

	delete from sessions_returned_item
    where sri_BM_ID=sri_BM_ID_V;
    
    Update sessions_returned
SET sr_BaidType=sr_BaidType_V ,sr_Return_Cash_Amount=sr_Return_Cash_Amount_V ,sr_Return_Visa_Amount=sr_Return_Visa_Amount_V,sr_AmountValue=sr_AmountValue_V,sr_PaidValue=sr_PaidValue_V ,sr_RemainValue=sr_RemainValue_V
WHERE sr_id=sr_id_V;
    
    IF NOT EXISTS (SELECT * FROM sessions_returned_item WHERE sri_Returned_ID=sr_id_V)
    THEN
		delete from  sessions_returned where sr_id=sr_id_V;
    END IF;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_sessions_returnedsales` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_sessions_returnedsales`(IN sri_BM_ID_V INT(11) , IN sr_id_V INT(11),IN sr_BaidType_V VARCHAR(20),IN sr_Return_Cash_Amount_V DOUBLE,IN sr_Return_Visa_Amount_V DOUBLE,IN sr_AmountValue_V DOUBLE,IN sr_PaidValue_V DOUBLE,IN sr_RemainValue_V DOUBLE,IN sr_cus_paid_V DOUBLE , IN sr_cus_remain_V DOUBLE)
BEGIN
delete from sessions_returned_item
    where sri_BM_ID=sri_BM_ID_V;
    
    Update sessions_returned
SET sr_BaidType=sr_BaidType_V ,sr_Return_Cash_Amount=sr_Return_Cash_Amount_V ,sr_Return_Visa_Amount=sr_Return_Visa_Amount_V,sr_AmountValue=sr_AmountValue_V,sr_PaidValue=sr_PaidValue_V ,sr_RemainValue=sr_RemainValue_V , sr_cus_paid=sr_cus_paid_V,sr_cus_remain=sr_cus_remain_V
WHERE sr_id=sr_id_V;
    
    IF NOT EXISTS (SELECT * FROM sessions_returned_item WHERE sri_Returned_ID=sr_id_V)
    THEN
		delete from  sessions_returned where sr_id=sr_id_V;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_sessions_tabs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_sessions_tabs`(IN st_id_V INT(11),out flag Varchar(10))
BEGIN

	declare st_name_v VARCHAR(100) default '';
    declare session_id_v INT(11) default -1;
    declare sb_id_v INT(11) default -1;
    
	select st_name,st_session_id INTO st_name_v,session_id_v from sessions_tabs where st_id=st_id_V;

IF (st_name_v = 'NewPurBill_Account')
THEN
	select sb_id INTO sb_id_v from sessions_bill where sb_session_id=session_id_v and sb_sessiontab_id=st_id_V and sb_TYPE='فاتوره شراء';
    delete from sessions_billmedical where sbm_BillMedical_B_ID=sb_id_v;
	delete from sessions_bill where sb_id=sb_id_v;
    
ELSE IF (st_name_v = 'NewFormSales_Accounts')
THEN
	select sb_id INTO sb_id_v from sessions_bill where sb_session_id=session_id_v  and sb_sessiontab_id=st_id_V  and sb_TYPE='فاتوره بيع';
    delete from sessions_billmedical where sbm_BillMedical_B_ID=sb_id_v;
	delete from sessions_bill where sb_id=sb_id_v;
    
ELSE IF (st_name_v = 'Returnedsale')
THEN
	select sr_id INTO sb_id_v from sessions_returned where sr_session_id=session_id_v  and sr_sessiontab_id=st_id_V  and sr_TYPE='فاتوره مرتجع شراء';
    delete from sessions_returned_item where sri_Returned_ID=sb_id_v;
	delete from sessions_returned where sr_id=sb_id_v;
    
    ELSE IF (st_name_v = 'ReturnedBuy2')
THEN
	select sr_id INTO sb_id_v from sessions_returned where sr_session_id=session_id_v  and sr_sessiontab_id=st_id_V  and sr_TYPE='فاتوره مرتجع بيع';
    delete from sessions_returned_item where sri_Returned_ID=sb_id_v;
	delete from sessions_returned where sr_id=sb_id_v;
    
END IF;  
END IF;        
END IF;    
END IF;

	DELETE FROM sessions_tabs
    WHERE st_id=st_id_V;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_session_data` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_session_data`(IN session_id_V INT(11) , out flag Varchar(10))
BEGIN

declare sb_id_v int default 0;
START TRANSACTION;
set flag :='false';

delete from sessions_tabs where st_session_id=session_id_V;
delete from sessions where session_id=session_id_V;

delete from sessions_billmedical ;
delete from sessions_bill;


COMMIT;
set flag :='true';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_session_purchase_invoice` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_session_purchase_invoice`(IN sb_id_v INT(11))
BEGIN


delete from sessions_billmedical where sbm_BillMedical_B_ID=sb_id_v;
delete from sessions_bill where sb_id=sb_id_v;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_session_return_purchase_invoice` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_session_return_purchase_invoice`(IN sr_id_V INT(11))
BEGIN

	delete from sessions_returned_item where sri_Returned_ID=sr_id_V;
    delete from sessions_returned where sr_id=sr_id_V;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `dosages_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `dosages_insert`(in DO_DosageName_V VARCHAR(50),



												in DO_Notes_V VARCHAR(5000),in DO_State_V INT(11),



                                                out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into dosages (DO_DosageName,DO_Notes,DO_State) 



			values  (DO_DosageName_V,DO_Notes_V,DO_State_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `dosages_recycle` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `dosages_recycle`(in DO_ID_V INT(11),out flag Varchar(10))
BEGIN







set flag :='false';







update dosages 



set DO_Recycle=1 



where DO_ID=DO_ID_V;











set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `dosages_update` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `dosages_update`(in DO_DosageName_V VARCHAR(50),



												in DO_Notes_V VARCHAR(5000),in DO_State_V INT(11),



												in DO_ID_V int,out flag Varchar(10))
BEGIN



set flag :='false';







update dosages 



set DO_DosageName=DO_DosageName_V,



	DO_Notes=DO_Notes_V,



    DO_State=DO_State_V 



where DO_ID=DO_ID_V;







set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `drugs_profits` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `drugs_profits`(IN FromDate DATE,IN ToDate DATE,IN Header_V VARCHAR(200))
BEGIN



select Header_V,q1.MedicineName,q1.Type,case when q1.Type='Package' then 1 else q1.PacketsNum end as 'PacketsNum', 

	   q1.PriceWZdiscount as 'AvgPurchase',q1.PriceWZOUTdiscount as 'Public_Price',

       ifnull( ifnull(q1.sold,0)-ifnull(q2.sold,0),0) as 'sold',

	   ifnull( ifnull(q1.profit,0)-ifnull(q2.profit,0),0) as 'Profit',q1.Avg_Sales_Price,q1.Avg_Elmonsrf_Price

from (select m.M_ID,ifnull(m.MedicineName,'') as 'MedicineName' ,m.Type,m.PacketsNum,

			 m.PriceWZdiscount,m.PriceWZOUTdiscount,SUM(bm.QTY) as 'sold',

		     ifnull(sum(case when bm.medicine_Type='Package' 

						   then (bm.PurshasePriceWZDiscount -(bm.PurshasePriceWZDiscount*0.01*Dis) - ifnull(bm.Average_Pur,0)) *

								 bm.QTY 

						   else (((bm.PurshasePriceWZDiscount - (bm.PurshasePriceWZDiscount*0.01*Dis)) /bm.medicine_Units) - 

								ifnull(bm.Average_Pur,0)/bm.medicine_Units) * bm.QTY end ),0)  as 'profit',m.Avg_Sales_Price,m.Avg_Elmonsrf_Price

	from bill b , billmedical bm  , medicine m

	where b.TYPE='فاتوره بيع' and 

		  b.B_ID= bm.BillMedical_B_ID  and 

		  bm.BillMedical_M_ID= m.M_ID  and 

		  DATE(b.BillfullDateTime) between DATE(FromDate) and DATE(ToDate)

	group by bm.BillMedical_M_ID) as q1

left outer join

	(select m.M_ID,ifnull(m.MedicineName,'') as 'MedicineName' ,m.Type,m.PacketsNum,

			m.PriceWZdiscount,m.PriceWZOUTdiscount,SUM(rti.QTY) as 'sold',

			ifnull(sum(case when rti.medicine_Type='Package'

					   then (bm.PurshasePriceWZDiscount - (bm.PurshasePriceWZDiscount*0.01*Dis) - ifnull(bm.Average_Pur,0)) * 

							 rti.QTY 

					   else (((bm.PurshasePriceWZDiscount - (bm.PurshasePriceWZDiscount*0.01*Dis))/rti.medicine_Units) - 

							ifnull(bm.Average_Pur,0)/bm.medicine_Units) * rti.QTY end ),0)  as 'profit',m.Avg_Sales_Price,m.Avg_Elmonsrf_Price

	from bill b ,billmedical bm  , medicine m , returned rt , returned_item rti

	where bm.BM_ID = rti.BM_ID and 

		  rt.ID= rti.Returned_ID  and 

           b.B_ID= bm.BillMedical_B_ID  and 

		  DATE(rt.BillfullDateTime) between DATE(FromDate) and DATE(ToDate) and

		  bm.BillMedical_M_ID= m.M_ID  and 

		  rt.TYPE='فاتوره مرتجع بيع'

	group by bm.BillMedical_M_ID) as q2

	on q1.M_ID=q2.M_ID

where ifnull( ifnull(q1.sold,0)-ifnull(q2.sold,0),0) !=0 and

	  ifnull( ifnull(q1.profit,0)-ifnull(q2.profit,0),0) != 0



union 

select Header_V,q1.MedicineName,q1.Type,case when q1.Type='Package' then 1 else q1.PacketsNum end as 'PacketsNum', 

	   q1.PriceWZdiscount as 'AvgPurchase',q1.PriceWZOUTdiscount as 'Public_Price',

       ifnull( ifnull(q1.sold,0)-ifnull(q2.sold,0),0) as 'sold',



	   ifnull( ifnull(q1.profit,0)-ifnull(q2.profit,0),0) as 'Profit',q1.Avg_Sales_Price,q1.Avg_Elmonsrf_Price

from (select m.M_ID,ifnull(m.MedicineName,'') as 'MedicineName' ,m.Type,m.PacketsNum,

			 m.PriceWZdiscount,m.PriceWZOUTdiscount,SUM(bm.QTY) as 'sold',

		  ifnull(sum(case when bm.medicine_Type='Package' 

						  then (bm.PurshasePriceWZDiscount-(bm.PurshasePriceWZDiscount*0.01*Dis) - ifnull(bm.Average_Pur,0)) * 

								bm.QTY 

						  else (((bm.PurshasePriceWZDiscount - (bm.PurshasePriceWZDiscount*0.01*Dis)) /bm.medicine_Units) - 

								 ifnull(bm.Average_Pur,0)/bm.medicine_Units) * bm.QTY end ),0)  as 'profit',m.Avg_Sales_Price,m.Avg_Elmonsrf_Price

   from bill b , billmedical bm  , medicine m

   where b.TYPE='فاتوره بيع' and  b.B_ID= bm.BillMedical_B_ID and bm.BillMedical_M_ID= m.M_ID  and 

		 DATE(b.BillfullDateTime) between DATE(FromDate) and DATE(ToDate) 

   group by bm.BillMedical_M_ID) as q1



right outer join



   (select m.M_ID,ifnull(m.MedicineName,'') as 'MedicineName' ,m.Type,m.PacketsNum,

			 m.PriceWZdiscount,m.PriceWZOUTdiscount,SUM(rti.QTY) as 'sold',

		   ifnull(sum(case when rti.medicine_Type='Package' 

						   then (bm.PurshasePriceWZDiscount -(bm.PurshasePriceWZDiscount*0.01*Dis) - ifnull(bm.Average_Pur,0)) * 

								 rti.QTY 

						   else (((bm.PurshasePriceWZDiscount - (bm.PurshasePriceWZDiscount*0.01*Dis))/rti.medicine_Units) - 

								  ifnull(bm.Average_Pur,0)/bm.medicine_Units) * rti.QTY end ),0)  as 'profit',m.Avg_Sales_Price,m.Avg_Elmonsrf_Price

	from  bill b , billmedical bm  , medicine m , returned rt , returned_item rti

	where bm.BM_ID = rti.BM_ID and  b.B_ID= bm.BillMedical_B_ID  and  rt.ID= rti.Returned_ID  and 

		  DATE(rt.BillfullDateTime) between DATE(FromDate) and DATE(ToDate) and

		  bm.BillMedical_M_ID= m.M_ID  and 

		  rt.TYPE='فاتوره مرتجع بيع'

	group by bm.BillMedical_M_ID) as q2

	on q1.M_ID=q2.M_ID 

where ifnull( ifnull(q1.sold,0)-ifnull(q2.sold,0),0) !=0 and

	  ifnull( ifnull(q1.profit,0)-ifnull(q2.profit,0),0) != 0;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `drugs_profits_old` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `drugs_profits_old`(IN FromDate DATE,IN ToDate DATE,IN Header_V VARCHAR(200))
BEGIN







select Header_V,MedicineName,med.Type,case when med.Type='Package' then 1 else med.PacketsNum end as 'PacketsNum', 



	   PriceWZdiscount as 'AvgPurchase',PriceWZOUTdiscount as 'Public_Price',SUM(bm.QTY) as 'sold',



	   SUM(case when medicine_Type='Unit' then ((bm.PurshasePriceWZDiscount/medicine_Units) - bm.Average_Pur) * bm.QTY else (bm.PurshasePriceWZDiscount - bm.Average_Pur) * bm.QTY end) as 'Profit'



from bill b, billmedical bm,medicine med



where b.B_ID=bm.BillMedical_B_ID and b.TYPE='فاتوره بيع' and BillMedical_M_ID=M_ID and DATE(b.BillfullDateTime) between DATE(FromDate) and DATE(ToDate)



group by BillMedical_M_ID



order by Profit DESC;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `GetCashSum` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `GetCashSum`(IN fromDate DATE,IN ToDate DATE,



OUT SumTotal DOUBLE,OUT SumDis DOUBLE,OUT AmountValue DOUBLE)
BEGIN



select ifnull(sum(Total),0),ifnull(sum(Total* Dis/100),0),ifnull(sum(AmountValue),0)



INTO SumTotal,SumDis,AmountValue



from bill



where BaidType='نقدى' and TYPE='فاتوره بيع' and BillDate between fromDate and ToDate ;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_InvoicesProfit` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_InvoicesProfit`(in Header_V VARCHAR(200) , in FromDate DATE , in ToDate DATE , in U_ID_V INT(11), in users_visible_V BIT(1))
BEGIN



if(U_ID_V != -1)

then

	SELECT Header_V,b.Bill_Num,b.BillfullDateTime,b.BaidType,b.Invoice_Profit,b.AmountValue,

		   ifnull((select sum(ifnull(vb.TotalReturn,0))

					   from view_returnedbillsprofits vb

					   where b.Bill_Num=vb.BuyBillNum

					   group by vb.InvID ,vb.BuyBillNum) ,0) as TotalReturn,

           (b.Invoice_Profit - 

            ifnull((select  sum(ifnull(vb.Profit,0))

					   from view_returnedbillsprofits vb

					   where b.Bill_Num=vb.BuyBillNum

					   group by vb.BuyBillNum) ,0)) as Profit,Name as 'UName'

	FROM bill b left join users on U_ID=User_ID

	where TYPE='فاتوره بيع'  and  DATE(BillDate) between FromDate and ToDate and U_ID=User_ID and users_visible=users_visible_V and U_ID=U_ID_V 

    group by b.Bill_Num

    order by b.Bill_Num;



else



	SELECT Header_V,b.Bill_Num,b.BillfullDateTime,b.BaidType,b.Invoice_Profit,b.AmountValue,

		   ifnull((select SUM(ifnull(vb.TotalReturn,0))

					   from view_returnedbillsprofits vb

					   where b.Bill_Num=vb.BuyBillNum) ,0) as TotalReturn,

           (b.Invoice_Profit - 

            ifnull((select  sum(ifnull(vb.Profit,0))

					   from view_returnedbillsprofits vb

					   where b.Bill_Num=vb.BuyBillNum

					   group by vb.BuyBillNum) ,0)) as Profit,Name as 'UName' 

	FROM bill b left join users on U_ID=User_ID

	where TYPE='فاتوره بيع'  and  DATE(BillDate) between FromDate and ToDate and U_ID=User_ID and users_visible=users_visible_V 

    group by b.Bill_Num

    order by b.Bill_Num;



end if;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `get_treasury_transaction` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `get_treasury_transaction`(IN FromDate DATETIME, IN ToDate DATETIME, IN TreasuryID_V INT ,IN  Header_V VARCHAR(200))
BEGIN



select Header_V,(select Tr_Name from treasury where  tr_treasury=Tr_ID) as 'treasury',ifnull((select Name from users where U_ID=tr_userID),'') as 'UName',tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date,



case when tr_Operation='SalesInvoice' or tr_Operation='PurchaseInvoice'



then (select Bill_Num from bill where B_ID=tr_Operation_ID)



else case when tr_Operation='R_PurchaseInvoice' or  tr_Operation='R_SalesInvoice' or  tr_Operation='MortalInvoice' then (select Num from returned where ID=tr_Operation_ID) 



else case when tr_Operation='Delegate_Account' then (select d.Name from delegate d,delegateaccount da where d.D_ID=da.D_ID and Delegate_Account_ID=tr_Operation_ID) 



else case when tr_Operation='Customer_Account' then (select c.CustomerName from customers c,customeraccounts ca where c.Cust_ID=ca.C_ID and Customer_Accounts_ID=tr_Operation_ID) 



else case when tr_Operation='EmployeeExpensess' then (select Name from employee, export  where Export_E_ID=E_ID and Ex_ID=tr_Operation_ID) 



else case when tr_Operation='Export' or tr_Operation='Import' then tr_Operation



else case when tr_Operation='treasuryconversions' and tr_Amount_before>tr_Amount_After then (select Tr_Name from treasury,treasuryconversions where TC_ToTreasury=Tr_ID and TC_ID=tr_Operation_ID)



else case when tr_Operation='treasuryconversions' and tr_Amount_before<tr_Amount_After then (select Tr_Name from treasury,treasuryconversions where TC_FromTreasury=Tr_ID and TC_ID=tr_Operation_ID)



else null end end end end end end end end



as 'Operation',tr_Operation



from treasury_transaction



WHERE tr_Date between FromDate and ToDate and tr_treasury=TreasuryID_V and tr_Amount>0;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Get_userLogs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Get_userLogs`(IN Header_V VARCHAR(200),IN FromDate Date , IN ToDate Date, IN User_ID_V INT(11),IN Status_V BIT(1))
BEGIN







if(User_ID_V = -1)



then



	select Header_V,(select Name from users where us_lo.UL_U_ID = U_ID and users_visible=Status_V and users_Recycle=0) as 'UserName',



	(select Group_Name from users ,usergroup2  where us_lo.UL_U_ID = U_ID and User_Group_ID=UG_ID and users_visible=Status_V and users_Recycle=0) as 'GroupName' ,UL_Activity as 'Activity',UL_Date as 'Date'



	from user_logs us_lo where DATE(UL_Date) between FromDate and ToDate



	having UserName is not null and  GroupName is not null



	order by UL_Date ASC;



else



	select Header_V,(select Name from users where us_lo.UL_U_ID = U_ID and users_visible=Status_V and users_Recycle=0) as 'UserName',



	(select Group_Name from users ,usergroup2  where us_lo.UL_U_ID = U_ID and User_Group_ID=UG_ID  and users_visible=Status_V and users_Recycle=0) as 'GroupName' ,UL_Activity as 'Activity',UL_Date as 'Date'



	from user_logs us_lo where DATE(UL_Date) between FromDate and ToDate and UL_U_ID=User_ID_V



	having UserName is not null and  GroupName is not null



	order by UL_Date ASC;



end if;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_ash3ar` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_ash3ar`(in Type_V VARCHAR(45),in Price_V DECIMAL(15,3),in Date_V DATETIME



,in Company_ID_V int,in U_ID_V int,out flag Varchar(10))
BEGIN

START TRANSACTION;



set flag :='false';



insert into ash3ar (Type,Price,Date,Company_ID,U_ID) 

values

(Type_V,Price_V,NOW(),Company_ID_V,U_ID_V);



if(Type_V='خصــــم')

then

	insert into delegateaccount (D_ID,Debit,Date,U_ID,Details)

	values (Company_ID_V,Price_V,NOW(),U_ID_V,'دفع');

else
	insert into delegateaccount (D_ID,Credit,Date,U_ID,Details)

	values (Company_ID_V,Price_V,NOW(),U_ID_V,'قبض');

end if;

COMMIT;

set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_Begining_Balance` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_Begining_Balance`(in B_B_M_ID_V INT(11),in B_B_QtyPackage_V INT(11),



in B_B_QtyUnit_V INT(11),



in B_B_Expiration_V DATE,in B_B_StoreID_V INT(11),out flag Varchar(10))
BEGIN



declare M_Type varchar(20) default ' ';



declare M_PacketsNum INT(11) default 0;



declare M_Pricewzdiscount DOUBLE   default 0;



declare M_Pricewzoutdiscount  DOUBLE   default 0;







set flag :='false';



insert into beginig_balance (B_B_M_ID,B_B_QtyPackage,B_B_QtyUnit,B_B_Expiration,B_B_StoreID) 



values (B_B_M_ID_V,B_B_QtyPackage_V,B_B_QtyUnit_V,B_B_Expiration_V,B_B_StoreID_V);







select Type,PacketsNum,PriceWZdiscount,PriceWZOUTdiscount into M_Type,M_PacketsNum,M_Pricewzdiscount,M_Pricewzoutdiscount from medicine where M_ID=B_B_M_ID_V;







if(M_Type='Package')



then



	update medicine set QTY = QTY+B_B_QtyPackage_V where M_ID=B_B_M_ID_V;



	if exists (select * from medicinstoreqtyprice where S_ID=B_B_StoreID_V and 



	MONTH(B_B_Expiration_V) = MONTH(Expirydate) and YEAR(B_B_Expiration_V)=YEAR(Expirydate) and M_ID=B_B_M_ID_V)



	then 



		update medicinstoreqtyprice set QTY =QTY+ B_B_QtyPackage_V where S_ID=B_B_StoreID_V and 



		MONTH(B_B_Expiration_V) = MONTH(Expirydate) and YEAR(B_B_Expiration_V)=YEAR(Expirydate) and M_ID=B_B_M_ID_V;



	else



		insert into medicinstoreqtyprice (M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY) 



		values (B_B_M_ID_V,B_B_StoreID_V,B_B_QtyPackage_V,M_Pricewzdiscount,M_Pricewzoutdiscount,B_B_Expiration_V,-1);



	end if;



else



	update medicine set AllPacketswzQTY=AllPacketswzQTY+(B_B_QtyPackage_V * M_PacketsNum) +B_B_QtyUnit_V ,



	QTY= CEIL( (AllPacketswzQTY ) / M_PacketsNum )  where M_ID=B_B_M_ID_V;



	if exists (select * from medicinstoreqtyprice where S_ID=B_B_StoreID_V and 



	MONTH(B_B_Expiration_V) = MONTH(Expirydate) and YEAR(B_B_Expiration_V)=YEAR(Expirydate) and M_ID=B_B_M_ID_V)



	then



		update medicinstoreqtyprice set AllPacketswzQTY=AllPacketswzQTY+(B_B_QtyPackage_V * M_PacketsNum) +B_B_QtyUnit_V ,



		QTY= CEIL( (AllPacketswzQTY ) / M_PacketsNum ) where S_ID=B_B_StoreID_V and 



		MONTH(B_B_Expiration_V) = MONTH(Expirydate) and YEAR(B_B_Expiration_V)=YEAR(Expirydate) and M_ID=B_B_M_ID_V;







		update medicinstoreqtyprice set QTY= CEIL( (AllPacketswzQTY ) / M_PacketsNum ) where S_ID=B_B_StoreID_V and 



		MONTH(B_B_Expiration_V) = MONTH(Expirydate) and YEAR(B_B_Expiration_V)=YEAR(Expirydate) and M_ID=B_B_M_ID_V;







	else



	insert into medicinstoreqtyprice (M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY) 



	values (B_B_M_ID_V,B_B_StoreID_V,CEIL( ( (B_B_QtyPackage_V * M_PacketsNum) +B_B_QtyUnit_V) / M_PacketsNum ),M_Pricewzdiscount,M_Pricewzoutdiscount,B_B_Expiration_V,(B_B_QtyPackage_V * M_PacketsNum) +B_B_QtyUnit_V);



	end if;







end if;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_chequelimit` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_chequelimit`(in CL_Month_V DATE,in CL_Amount_V DOUBLE,in CL_User_V int, out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if not exists (select * from chequelimit where MONTH(CL_Month)=MONTH(CL_Month_V) and YEAR(CL_Month)=YEAR(CL_Month_V))



then



	INSERT INTO chequelimit (CL_Month,CL_Amount,CL_User)



	VALUES (CL_Month_V,CL_Amount_V,CL_User_V);



	set flag :='true';



else



	set flag :='false';



end if;



call Insert_LastOperation(CL_User_V);



COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Insert_Cheques` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Insert_Cheques`(in Ch_Delegate_V Varchar(200),in Ch_Num_V Varchar(20),in Ch_due_date_V DATE,in Ch_Amount_V DOUBLE,in Ch_User_V INT,in Ch_Visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







INSERT INTO cheques (Ch_Num,Ch_Delegate,Ch_Date,Ch_due_date,Ch_Amount,Ch_User,Ch_Confirmed,Ch_Visible)



VALUES (Ch_Num_V,Ch_Delegate_V,NOW(),Ch_due_date_V,Ch_Amount_V,Ch_User_V,false,Ch_Visible_V);



call Insert_LastOperation(Ch_User_V);



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Insert_ChequeSchedule` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Insert_ChequeSchedule`(in Ch_Delegate_V Varchar(200),in Ch_Num_V Varchar(20),in Ch_due_date_V DATE,in Ch_Amount_V DOUBLE,



in Ch_AccountValue_V DOUBLE,in Ch_User_V INT,in Ch_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if(Ch_ID_V = -1)



then



	INSERT INTO cheques (Ch_Num,Ch_Delegate,Ch_Date,Ch_due_date,Ch_Amount,Ch_User,Ch_Confirmed,Ch_Visible,Ch_AccountValue)



	VALUES (Ch_Num_V,Ch_Delegate_V,NOW(),Ch_due_date_V,Ch_Amount_V,Ch_User_V,false,true,Ch_AccountValue_V);



else



	UPDATE cheques SET Ch_Num=Ch_Num_V,Ch_Delegate=Ch_Delegate_V,Ch_Date=NOW(),Ch_due_date=Ch_due_date_V,Ch_Amount=Ch_Amount_V,Ch_User=Ch_User_V,Ch_AccountValue=Ch_AccountValue_V



	where Ch_ID=Ch_ID_V;



end if;







call Insert_LastOperation(Ch_User_V);



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_company` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_company`(in Name_V VARCHAR(50),in Type_V VARCHAR(20),in Case_V VARCHAR(20),in Notes_V VARCHAR(5000),



in Phone_V VARCHAR(45),in Mobile_V VARCHAR(45),in Address_V VARCHAR(100),in Mobile2_V VARCHAR(45),in Mobile3_V VARCHAR(45),in company_visible_V BIT(1),out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';







insert into company (Name,Type,Case1,Notes,Phone,Mobile,Address,Mobile2,Mobile3,company_visible) 



values 



(Name_V,Type_V,Case_V,Notes_V,Phone_V,Mobile_V,Address_V,Mobile2_V,Mobile3_V,company_visible_V);







COMMIT;



set flag :='true';







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_customer` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_customer`(in CustomerName_V VARCHAR(45),in Parcode_V VARCHAR(45),in Phone_V VARCHAR(20),in Mobile_V VARCHAR(20),



in Email_V VARCHAR(45),in Address_V VARCHAR(500),in Notes_V VARCHAR(5000)



,in Mobile2_V VARCHAR(20),in Mobile3_V VARCHAR(20),in Fax_V VARCHAR(45),in Home_V BIT(1),



in Stopdefer_V BIT(1),in customers_visible_V BIT(1),in C_Discount_V DOUBLE,in CustomerGroup_ID_V INT(11),in LimitedCredit_V DOUBLE,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into customers (CustomerName,Parcode,Phone,Mobile,Email,Address,Notes,Mobile2,Mobile3,Fax,Home,Stopdefer,customers_visible,C_Discount,CustomerGroup_ID,LimitedCredit)



values (CustomerName_V,Parcode_V,Phone_V,Mobile_V,Email_V,Address_V,Notes_V,Mobile2_V,Mobile3_V,Fax_V,Home_V,Stopdefer_V,customers_visible_V,C_Discount_V,CustomerGroup_ID_V,LimitedCredit_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_customeraccounts` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_customeraccounts`(in C_ID_V int,in Credit_V DECIMAL(30,3),in Date_V DATE,in Debit_V DECIMAL(30,3),in U_ID_V int,in Details_V VARCHAR(100),in C_Time_V datetime,in POS_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into customeraccounts (C_ID,Credit,Date,Debit,U_ID,Details,C_Time)



values



(C_ID_V,Credit_V,NOW(),Debit_V,U_ID_V,Details_V,C_Time_V);







if(Details_V ='قبض')



then



	update pointofsale set pointofsale_Account=pointofsale_Account+Credit_V where pointofsale_id=POS_V;



	



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'Customer_Account',( select MAX(Customer_Accounts_ID) from customeraccounts ),Credit_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount+Credit_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+Credit_V where Tr_U_ID=U_ID_V;







else 



	update pointofsale set pointofsale_Account=pointofsale_Account-Debit_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'Customer_Account',( select MAX(Customer_Accounts_ID) from customeraccounts ),Debit_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount-Debit_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount-Debit_V where Tr_U_ID=U_ID_V;







end if;







COMMIT;



set flag :='true';







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_CustomerGroup` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_CustomerGroup`(in CG_Name_V VARCHAR(100),in cg_Notes_V VARCHAR(500),in cg_visible_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into customersgroups (CG_Name,CG_Notes,CG_visible) values (CG_Name_V,cg_Notes_V,cg_visible_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_delegate` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_delegate`(in Name_V VARCHAR(45),in CID_V int,in Address_V VARCHAR(500),in DelegatePhone_V VARCHAR(20)



,in DelegateMobile_V VARCHAR(20),in Notes_V VARCHAR(5000),in Mobile2_V VARCHAR(20),in Mobile3_V VARCHAR(20),



in Fax_V VARCHAR(45),in delegate_visible_V BIT(1),in D_Discount_V DOUBLE, out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';







insert into delegate (Name,CID,Address,DelegatePhone,DelegateMobile,Notes,Mobile2,Mobile3,Fax,delegate_visible,D_Discount)



values (Name_V,CID_V,Address_V,DelegatePhone_V,DelegateMobile_V,Notes_V,Mobile2_V,Mobile3_V,Fax_V,delegate_visible_V,D_Discount_V);







COMMIT;



set flag :='true';







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_delegateaccount` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_delegateaccount`(in DID_V int,in Debit_V DECIMAL(30,3)



,in Date_V DATE, in Credit_V  DECIMAL(30,3),in U_ID_V int,in Details_V VARCHAR(100),in POS_V INT(11),out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';







insert into delegateaccount (D_ID,Debit,Date,Credit,U_ID,Details) 



values



(DID_V,Debit_V,NOW(),Credit_V,U_ID_V,Details_V);







if(Details_V ='قبض')



then



	update pointofsale set pointofsale_Account=pointofsale_Account+Credit_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'Delegate_Account',( select MAX(Delegate_Account_ID) from delegateaccount ),Credit_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount+Credit_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+Credit_V where Tr_U_ID=U_ID_V;







else 



	update pointofsale set pointofsale_Account=pointofsale_Account-Debit_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,'Delegate_Account',( select MAX(Delegate_Account_ID) from delegateaccount ),Debit_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount-Debit_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount-Debit_V where Tr_U_ID=U_ID_V;



end if;











COMMIT;



set flag :='true';







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_department` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_department`(in DepartmentsName_V VARCHAR(50),in Notes_V VARCHAR(5000),in department_visible_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into medicinedepartments (DepartmentsName,Notes,department_visible) values (DepartmentsName_V,Notes_V,department_visible_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_drugformula` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_drugformula`(in DrugFormula_V VARCHAR(100),in Notes_V VARCHAR(500),in drugformula_visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into drugformula (DrugFormula,Notes,drugformula_visible) values (DrugFormula_V,Notes_V,drugformula_visible_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_employee`(in Name_V VARCHAR(50),in Phone_V VARCHAR(20),



in Mobile_V VARCHAR(20),in Email_V VARCHAR(30),in Salary_V DECIMAL(12,3),in BirthDate_V DATE,



in Qualification_V VARCHAR(50),in Notes_V VARCHAR(5000),in Emp_visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



insert into employee (Name,Phone,Mobile,Email,Salary,BirthDate,Qualification,Notes,Emp_visible)



values 



(Name_V,Phone_V,Mobile_V,Email_V,Salary_V,BirthDate_V,Qualification_V,Notes_V,Emp_visible_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_export` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_export`(in Export_E_ID_V int,in Type_V VARCHAR(45),in Amount_V DECIMAL(12,3),in Date_V DATE



,in Description_V VARCHAR(100),in Notes_V VARCHAR(5000),in U_ID_V int,in POS_V INT(11),out flag Varchar(10))
BEGIN



DECLARE Type_En VARCHAR(20) DEFAULT ' ';



START TRANSACTION;



set flag :='false';







if( Type_V='Import' or Type_V='وارد')



then



	SET Type_En='Import';



else



	if(Type_V='نثريات' or Type_V='Export')



		then



			SET Type_En='Export';



		else



			SET Type_En='EmployeeExpensess';



	end if;



end if;







if(Type_V='نثريات' or Type_V='وارد' or Type_V='Import' or Type_V='Export')



then 



insert into export (Type,Amount,Date,Description,Notes,U_ID) 



values (Type_V,Amount_V,NOW(),Description_V,Notes_V,U_ID_V);



else



insert into export (Export_E_ID,Type,Amount,Date,Description,Notes,U_ID) 



values



 (Export_E_ID_V,Type_V,Amount_V,NOW(),Description_V,Notes_V,U_ID_V);



end if;











if(Type_V='وارد' or Type_V='Import')



then



	update pointofsale set pointofsale_Account=pointofsale_Account+Amount_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,Type_En,(select MAX(Ex_ID) from export),Amount_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount+Amount_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount+Amount_V where Tr_U_ID=U_ID_V;







else



	update pointofsale set pointofsale_Account=pointofsale_Account-Amount_V where pointofsale_id=POS_V;



	insert into treasury_transaction 



	(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



	values



	((select Tr_ID from treasury where Tr_U_ID=U_ID_V),U_ID_V,Type_En,(select MAX(Ex_ID) from export),Amount_V,



	(select Tr_Amount from treasury where Tr_U_ID=U_ID_V),



	(select Tr_Amount-Amount_V from treasury where Tr_U_ID=U_ID_V),NOW());



	update treasury set Tr_Amount=Tr_Amount-Amount_V where Tr_U_ID=U_ID_V;



end if;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Insert_GeneralSettings` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Insert_GeneralSettings`(in GS_BarcodeType_V VARCHAR(45),in GS_BarcodePrinter_V VARCHAR(150),in GS_ReceiptPrinter_V VARCHAR(150),in GS_InvoiceSize_V VARCHAR(45),in GS_ReportPrinter_V  VARCHAR(150)



,in GS_InvNo_V VARCHAR(45),in GS_DrugName_V VARCHAR(10),in GS_Invoice_V VARCHAR(10),in GS_POS_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into generalsettings (GS_BarcodeType,GS_BarcodePrinter,GS_ReceiptPrinter,GS_InvoiceSize,GS_ReportPrinter,GS_DrugName,GS_Invoice,GS_POS) 



values 



(GS_BarcodeType_V,GS_BarcodePrinter_V,GS_ReceiptPrinter_V,GS_InvoiceSize_V,GS_ReportPrinter_V,GS_DrugName_V,GS_Invoice_V,GS_POS_V);



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Insert_LastOperation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Insert_LastOperation`(in U_ID_V int)
BEGIN







IF EXISTS ( SELECT * FROM last_operation)



THEN



	UPDATE last_operation SET LO_DateTime=NOW() , LO_User=U_ID_V;



ELSE



	INSERT INTO last_operation (LO_DateTime,LO_User) VALUES (NOW(),U_ID_V);



END IF;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_medicine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_medicine`(in MedicineName_V VARCHAR(100),in Parcode_V VARCHAR(45),in LatinName_V VARCHAR(45),in ChemicalName_V VARCHAR(45),in Type_V VARCHAR(45),in ActiveMaterial_V VARCHAR(70),in Medicine_MD_ID_V INT,in ReasonForUsing_V VARCHAR(150),

in SideEffects_V VARCHAR(200),in MedicinePhoto_V VARCHAR(200),in Contraindications_V VARCHAR(150),in PacketsNum_V int,in Description_V VARCHAR(150),in Notes_V VARCHAR(5000),in DrugFormula_V int,in Company_ID_V int,in Internatinal_Barcode_V VARCHAR(40),in LimitDemand_V int, in ArabicName_V VARCHAR(45),in ChkDrugsTable_V BIT(1),in medicine_visible_V BIT(1),in M_Discount_V DOUBLE,in PriceWZOUTdiscount_V DOUBLE,in Category_V varchar(20),
 in LimitInv_V INT(11),in qr_code_V VARCHAR(250),in tax_per_V DOUBLE,out flag Varchar(10))
BEGIN











START TRANSACTION;



set flag :='false';



insert into medicine (MedicineName,Parcode,LatinName,ChemicalName,Type,



ActiveMaterial,Medicine_MD_ID,ReasonForUsing,SideEffects,MedicinePhoto,Contraindications,PacketsNum,



Description,Notes,DrugFormula,Company_ID,Internatinal_Barcode,LimitDemand,ArabicName,ChkDrugsTable,medicine_visible,M_Discount,Category,LimitInv,PriceWZOUTdiscount,qr_code,tax_per) 



values 



(MedicineName_V,Parcode_V,LatinName_V,ChemicalName_V,Type_V,ActiveMaterial_V,Medicine_MD_ID_V,ReasonForUsing_V,



SideEffects_V,MedicinePhoto_V,Contraindications_V,PacketsNum_V,Description_V,Notes_V,DrugFormula_V,Company_ID_V,



Internatinal_Barcode_V,LimitDemand_V,ArabicName_V,ChkDrugsTable_V,medicine_visible_V,M_Discount_V,Category_V,LimitInv_V,PriceWZOUTdiscount_V,qr_code_V,tax_per_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_notebookshortcomings` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_notebookshortcomings`(in Drug_ID_V int,in Notebookshortcomings_Date_V DATETIME,in Quantity_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into notebookshortcomings (Drug_ID,Notebookshortcomings_Date,Quantity)



values



(Drug_ID_V,Notebookshortcomings_Date_V,Quantity_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_pharmacies` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_pharmacies`(in Pharmacies_Name_V VARCHAR(100),in Pharmacies_Mobile1_V VARCHAR(20)



,in Pharmacies_Mobile2_V VARCHAR(20),in Pharmacies_Mobile3_V VARCHAR(20),in Pharmacies_Phone_V VARCHAR(20)



,in Pharmacies_Fax_V VARCHAR(30),in Pharmacies_Address_V VARCHAR(500),in Pharmacies_Notes_V VARCHAR(500),in Pharmacies_Status_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into pharmacies (Pharmacies_Name,Pharmacies_Mobile1,Pharmacies_Mobile2,Pharmacies_Mobile3,Pharmacies_Phone,Pharmacies_Fax,Pharmacies_Address,Pharmacies_Notes,Pharmacies_Status)



values



(Pharmacies_Name_V,Pharmacies_Mobile1_V,Pharmacies_Mobile2_V,Pharmacies_Mobile3_V,Pharmacies_Phone_V



,Pharmacies_Fax_V,Pharmacies_Address_V,Pharmacies_Notes_V,Pharmacies_Status_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_pharmacy_data` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_pharmacy_data`(in PharmacyName_V VARCHAR(45),in OwnerName_V VARCHAR(45),in Phone_V VARCHAR(20)



,in Mobile_V VARCHAR(20),in Address_V  VARCHAR(500)



,in Fax_V VARCHAR(60),in EMail_V VARCHAR(45),in Logo_V VARCHAR(200),in Notes_V VARCHAR(5000),in Mobile2_V VARCHAR(20)



,in Mobile3_V VARCHAR(20),in Footer_V VARCHAR(50),in logoReciept_V VARCHAR(200)



,in ChkUser_V BIT(1),in ChkRecetPrint_V BIT(1),in logoRecieptBLOB_V LONGBLOB,in LogoBLOB_V LONGBLOB,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into pharmacy (PharmacyName,OwnerName,Phone,Mobile,Address,Fax,EMail,Logo,Notes,Mobile2,Mobile3,Footer,logoReciept,ChkUser,ChkRecetPrint,logoRecieptBLOB,LogoBLOB) 



values 



(PharmacyName_V,OwnerName_V,Phone_V,Mobile_V,Address_V,Fax_V,EMail_V,Logo_V,Notes_V,Mobile2_V,Mobile3_V,Footer_V,logoReciept_V



,ChkUser_V,ChkRecetPrint_V,logoRecieptBLOB_V,LogoBLOB_V);



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_pointofsale` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_pointofsale`(in pointofsale_Name_V VARCHAR(100),



in pointofsale_Notes_V VARCHAR(500),in pointofsale_Status_V BIT(1),in pointofsale_StoreID_V INT(11), out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into pointofsale (pointofsale_Name,pointofsale_Notes,pointofsale_Status,pointofsale_StoreID)



values



(pointofsale_Name_V,pointofsale_Notes_V,pointofsale_Status_V,pointofsale_StoreID_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_store` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_store`(in StoreName_V VARCHAR(50),in ResponsibleName_V INT(11),in Type_V VARCHAR(20)



,in Phone_V VARCHAR(20),in Mobile_V VARCHAR(20),in Notes_V VARCHAR(5000),in ex_V VARCHAR(5),in Mobile2_V VARCHAR(20)



,in Mobile3_V VARCHAR(20),in Fax_V VARCHAR(45),in SalePoint_V BIT(1),in SDefault_V BIT(1),in store_visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







insert into store (StoreName,ResponsibleName,Type,Phone,Mobile,Notes,Expired,Mobile2,Mobile3,Fax,SalePoint,SDefault,store_visible) 



values (StoreName_V,ResponsibleName_V,Type_V,Phone_V,Mobile_V,Notes_V,ex_V,Mobile2_V,Mobile3_V,



Fax_V,SalePoint_V,SDefault_V,store_visible_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_treasuryconversions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_treasuryconversions`(in TC_FromTreasury_V INT(11),in TC_ToTreasury_V INT(11),in TC_Amount_V DOUBLE,in TC_Notes_V VARCHAR(500),in TC_UID_V INT(11),out flag Varchar(10))
BEGIN



declare TC_Amount_old double default 0;



START TRANSACTION;



set flag :='false';







select Tr_Amount into TC_Amount_old 



		from treasury



		where Tr_ID=TC_FromTreasury_V;







if(round((TC_Amount_old-TC_Amount_V),3) <=0 || round((TC_Amount_old-TC_Amount_V),4) <=0 ) then



	set TC_Amount_V=TC_Amount_old;



end if;







INSERT INTO treasuryconversions



(TC_FromTreasury,TC_ToTreasury,TC_Amount,TC_Notes,TC_Date,TC_UID) VALUES



(TC_FromTreasury_V,TC_ToTreasury_V,TC_Amount_V,TC_Notes_V,NOW(),TC_UID_V);







INSERT INTO treasury_transaction



(tr_treasury,tr_userID,tr_Operation,tr_Operation_ID,tr_Amount,tr_Amount_before,tr_Amount_After,tr_Date)



VALUES



(TC_FromTreasury_V,(select Tr_U_ID from treasury where Tr_ID=TC_FromTreasury_V),'treasuryconversions',



(select MAX(TC_ID) from treasuryconversions),TC_Amount_V,( select Tr_Amount from treasury where Tr_ID=TC_FromTreasury_V),



(select Tr_Amount-TC_Amount_V from treasury where Tr_ID=TC_FromTreasury_V),NOW()),







(TC_ToTreasury_V,(select Tr_U_ID from treasury where Tr_ID=TC_ToTreasury_V),'treasuryconversions',



(select MAX(TC_ID) from treasuryconversions),TC_Amount_V,( select Tr_Amount from treasury where Tr_ID=TC_ToTreasury_V),



(select Tr_Amount+TC_Amount_V from treasury where Tr_ID=TC_ToTreasury_V),NOW());







update treasury set Tr_Amount=Tr_Amount+TC_Amount_V where Tr_ID=TC_ToTreasury_V;



update treasury set Tr_Amount=Tr_Amount-TC_Amount_V where Tr_ID=TC_FromTreasury_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_users`(in Name_V VARCHAR(45),



in users_visible_V BIT(1),in POS_V INT(11),in Password_V VARCHAR(45),



in UG_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;















set flag :='false';



insert into users 



(Name,Password,UG_ID,users_visible,POS) values (Name_V,Password_V,UG_ID_V,users_visible_V,POS_V);







INSERT INTO `treasury` (Tr_Name,Tr_U_ID,Tr_Amount) VALUES ( concat(Name_V, ' Treasury'),( select MAX(U_ID) from users),0);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insert_user_group` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `insert_user_group`(in Group_Name_V VARCHAR(100),in Notes_V VARCHAR(500),in checkBoxXPharmrcyData_V BIT(1),in checkBoxXPharmrcyDataAdd_V BIT(1),in checkBoxXEmployee_V BIT(1),in checkBoxXEmployeeAdd_V BIT(1),in checkBoxXEmployeeUpdate_V BIT(1),in checkBoxXUsers_V BIT(1),in checkBoxXUsersAdd_V BIT(1),in checkBoxXUsersUpdate_V BIT(1),



in checkBoxXReopen_V BIT(1),in checkBoxXBackup_V BIT(1),in checkBoxXRestore_V BIT(1),in checkBoxXNotes_V BIT(1),in checkBoxXExit_V BIT(1),in checkBoxXStore_V BIT(1),in checkBoxXStoreAdd_V BIT(1),in checkBoxXStoreUpdate_V BIT(1),in checkBoxXDept_V BIT(1),in checkBoxXDeptAdd_V BIT(1),in checkBoxXDeptUpdate_V BIT(1),in checkBoxXMedicine_V BIT(1),in checkBoxXMedicineAdd_V BIT(1),in checkBoxXMedicineUpdate_V BIT(1),



in checkBoxXExpiredReport_V BIT(1),in checkBoxXExportandEmportReport_V BIT(1),in checkBoxXAlternativesReport_V BIT(1),in checkBoxXExportEmployeeReport_V BIT(1),in checkBoxXCurrentMedicineReport_V BIT(1),in checkBoxXExpiredMedicineReport_V BIT(1),in checkBoxXCreditReport_V BIT(1),in checkBoxXDebitReport_V BIT(1),



in checkBoxXBillReport_V BIT(1),in checkBoxXCustomers_V BIT(1),in checkBoxXCustomersAdd_V BIT(1),in checkBoxXCustomersUpdate_V BIT(1),in checkBoxXCompany_V BIT(1),in checkBoxXCompanyAdd_V BIT(1),in checkBoxXCompanyUpdate_V BIT(1),in checkBoxXDelegate_V BIT(1),in checkBoxXDelegateAdd_V BIT(1),



in checkBoxXDelegateUpdate_V BIT(1),in checkBoxXAlternatives_V BIT(1),in checkBoxXAlternativesAdd_V BIT(1),in checkBoxXAccounts_V BIT(1),in checkBoxXAccountsSave_V BIT(1),in checkBoxXBuyBill_V BIT(1),in checkBoxXBuyBillAdd_V BIT(1),in checkBoxXBuyBillPrint_V BIT(1),in checkBoxXSaleBill_V BIT(1),in checkBoxXSaleBillAdd_V BIT(1),



in checkBoxXSaleBillPrint_V BIT(1),in checkBoxXBuyReturnedBill_V BIT(1),in checkBoxXBuyReturnedBillAdd_V BIT(1),in checkBoxXBuyReturnedBillPrint_V BIT(1),in checkBoxXSaleReturnedBill_V BIT(1),in checkBoxXSaleReturnedBillAdd_V BIT(1),in checkBoxXSaleReturnedBillPrint_V BIT(1),in checkBoxXExportImport_V BIT(1),in checkBoxXExportImportSave_V BIT(1),in checkBoxXExportImportUpdate_V BIT(1),



in checkBoxXEmployeeReport_V BIT(1),in checkBoxXStoreResponsibleReport_V BIT(1),in checkBoxXDeptReport_V BIT(1),in checkBoxXCompanyReport_V BIT(1),in checkBoxXDelegateReport_V BIT(1),in checkBoxXCustomerReport_V BIT(1),in checkBoxXMedicineReport_V BIT(1),in checkBoxXHalekBill_V BIT(1),in checkBoxXHalekBillSave_V BIT(1),



in checkBoxXMinimumPrice_V BIT(1),in checkBoxXMinimumPricePrint_V BIT(1),in checkBoxXMovementReport_V BIT(1),in checkBoxXMoneyReport_V BIT(1),in checkBoxXBuyBillPrice_V BIT(1),in checkBoxXBuyBillDiscount_V BIT(1),in checkBoxXAsh3arat_V BIT(1),in checkBoxXAsh3aratSave_V BIT(1),



in checkBoxXDosageForm_V BIT(1),in checkBoxXDosageFormAdd_V BIT(1),in checkBoxXDosageFormUpdate_V BIT(1),in checkBoxXSearching_V BIT(1),in checkBoxXParentReport_V BIT(1),in checkBoxXExpiredPeriodReport_V BIT(1),in checkBoxXEmployeeDelete_V BIT(1),in checkBoxXUsersDelete_V BIT(1),in checkBoxXStoreDelete_V BIT(1),in checkBoxXDosageFormDelete_V BIT(1),in checkBoxXDeptDelete_V BIT(1),in checkBoxXCustomersDelete_V BIT(1),in checkBoxXCompanyDelete_V BIT(1),in checkBoxXDelegateDelete_V BIT(1),in checkBoxXExportImportDelete_V BIT(1),in checkBoxXDelegateAccount_V BIT(1),in checkBoxXDelegateAccountSave_V BIT(1),in checkBoxXDailySales_V BIT(1),in checkBoxXTotalSales_V BIT(1),in checkBoxXTotalPur_V BIT(1),in checkBoxXFiles_V BIT(1),in checkBoxXVideo_V BIT(1),in checkBoxXContactUs_V BIT(1),in checkBoxXSupport_V BIT(1),in checkBoxXConvertExpiredToStore_V BIT(1),in checkBoxXPurOrder_V BIT(1),in checkBoxXPurOrderSave_V BIT(1),in checkBoxXDeliverOrder_V BIT(1),in checkBoxXDeliverOrderSave_V BIT(1),in checkBoxXUserGroup_V BIT(1),in checkBoxXUserGroupSave_V BIT(1),in checkBoxXUserGroupUpdate_V BIT(1),in checkBoxXUserGroupDelete_V BIT(1),in checkBoxXDatabaseSetting_V BIT(1),



in checkBoxXAllPurReport_V BIT(1),in checkBoxXAllSalesReport_V BIT(1),in checkBoxXTreasury_V BIT(1),in checkBoxXStagnant_V BIT(1),in checkBoxXWeak_V BIT(1),in checkBoxXDevicesSetting_V BIT(1),in checkBoxXCurrencySettings_V BIT(1),out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';











insert into user_group 



(Group_Name,Notes,checkBoxXPharmrcyData,checkBoxXPharmrcyDataAdd,checkBoxXEmployee,checkBoxXEmployeeAdd,checkBoxXEmployeeUpdate,checkBoxXUsers,checkBoxXUsersAdd,checkBoxXUsersUpdate,



checkBoxXReopen,checkBoxXBackup,checkBoxXRestore,checkBoxXNotes,checkBoxXExit,checkBoxXStore,checkBoxXStoreAdd,checkBoxXStoreUpdate,checkBoxXDept,checkBoxXDeptAdd,checkBoxXDeptUpdate,checkBoxXMedicine,checkBoxXMedicineAdd,checkBoxXMedicineUpdate,



checkBoxXExpiredReport,checkBoxXExportandEmportReport,checkBoxXAlternativesReport,checkBoxXExportEmployeeReport,checkBoxXCurrentMedicineReport,checkBoxXExpiredMedicineReport,checkBoxXCreditReport,checkBoxXDebitReport,



checkBoxXBillReport,checkBoxXCustomers,checkBoxXCustomersAdd,checkBoxXCustomersUpdate,checkBoxXCompany,checkBoxXCompanyAdd,checkBoxXCompanyUpdate,checkBoxXDelegate,checkBoxXDelegateAdd,



checkBoxXDelegateUpdate,checkBoxXAlternatives,checkBoxXAlternativesAdd,checkBoxXAccounts,checkBoxXAccountsSave,checkBoxXBuyBill,checkBoxXBuyBillAdd,checkBoxXBuyBillPrint,checkBoxXSaleBill,checkBoxXSaleBillAdd,



checkBoxXSaleBillPrint,checkBoxXBuyReturnedBill,checkBoxXBuyReturnedBillAdd,checkBoxXBuyReturnedBillPrint,checkBoxXSaleReturnedBill,checkBoxXSaleReturnedBillAdd,checkBoxXSaleReturnedBillPrint,checkBoxXExportImport,checkBoxXExportImportSave,checkBoxXExportImportUpdate,



checkBoxXEmployeeReport,checkBoxXStoreResponsibleReport,checkBoxXDeptReport,checkBoxXCompanyReport,checkBoxXDelegateReport,checkBoxXCustomerReport,checkBoxXMedicineReport,checkBoxXHalekBill,checkBoxXHalekBillSave,



checkBoxXMinimumPrice,checkBoxXMinimumPricePrint,checkBoxXMovementReport,checkBoxXMoneyReport,checkBoxXBuyBillPrice,checkBoxXBuyBillDiscount,checkBoxXAsh3arat,checkBoxXAsh3aratSave,



checkBoxXDosageForm,checkBoxXDosageFormAdd,checkBoxXDosageFormUpdate,checkBoxXSearching,checkBoxXParentReport,checkBoxXExpiredPeriodReport,checkBoxXEmployeeDelete,checkBoxXUsersDelete,checkBoxXStoreDelete,checkBoxXDosageFormDelete,checkBoxXDeptDelete,checkBoxXCustomersDelete,checkBoxXCompanyDelete,checkBoxXDelegateDelete,checkBoxXExportImportDelete,checkBoxXDelegateAccount,checkBoxXDelegateAccountSave,checkBoxXDailySales,checkBoxXTotalSales,checkBoxXTotalPur,checkBoxXFiles,checkBoxXVideo,checkBoxXContactUs,checkBoxXSupport,checkBoxXConvertExpiredToStore,checkBoxXPurOrder,checkBoxXPurOrderSave,checkBoxXDeliverOrder,checkBoxXDeliverOrderSave,checkBoxXUserGroup,checkBoxXUserGroupSave,checkBoxXUserGroupUpdate,checkBoxXUserGroupDelete,checkBoxXDatabaseSetting,



checkBoxXAllPurReport,checkBoxXAllSalesReport,checkBoxXTreasury,checkBoxXStagnant,checkBoxXWeak,checkBoxXDevicesSetting,checkBoxXCurrencySettings) 



values 



(Group_Name_V,Notes_V,checkBoxXPharmrcyData_V,checkBoxXPharmrcyDataAdd_V,checkBoxXEmployee_V,checkBoxXEmployeeAdd_V,checkBoxXEmployeeUpdate_V,checkBoxXUsers_V,checkBoxXUsersAdd_V,checkBoxXUsersUpdate_V,



checkBoxXReopen_V,checkBoxXBackup_V,checkBoxXRestore_V,checkBoxXNotes_V,checkBoxXExit_V,checkBoxXStore_V,checkBoxXStoreAdd_V,checkBoxXStoreUpdate_V,checkBoxXDept_V,checkBoxXDeptAdd_V,checkBoxXDeptUpdate_V,checkBoxXMedicine_V,checkBoxXMedicineAdd_V,checkBoxXMedicineUpdate_V,



checkBoxXExpiredReport_V,checkBoxXExportandEmportReport_V,checkBoxXAlternativesReport_V,checkBoxXExportEmployeeReport_V,checkBoxXCurrentMedicineReport_V,checkBoxXExpiredMedicineReport_V,checkBoxXCreditReport_V,checkBoxXDebitReport_V,



checkBoxXBillReport_V,checkBoxXCustomers_V,checkBoxXCustomersAdd_V,checkBoxXCustomersUpdate_V,checkBoxXCompany_V,checkBoxXCompanyAdd_V,checkBoxXCompanyUpdate_V,checkBoxXDelegate_V,checkBoxXDelegateAdd_V,



checkBoxXDelegateUpdate_V,checkBoxXAlternatives_V,checkBoxXAlternativesAdd_V,checkBoxXAccounts_V,checkBoxXAccountsSave_V,checkBoxXBuyBill_V,checkBoxXBuyBillAdd_V,checkBoxXBuyBillPrint_V,checkBoxXSaleBill_V,checkBoxXSaleBillAdd_V,



checkBoxXSaleBillPrint_V,checkBoxXBuyReturnedBill_V,checkBoxXBuyReturnedBillAdd_V,checkBoxXBuyReturnedBillPrint_V,checkBoxXSaleReturnedBill_V,checkBoxXSaleReturnedBillAdd_V,checkBoxXSaleReturnedBillPrint_V,checkBoxXExportImport_V,checkBoxXExportImportSave_V,checkBoxXExportImportUpdate_V,



checkBoxXEmployeeReport_V,checkBoxXStoreResponsibleReport_V,checkBoxXDeptReport_V,checkBoxXCompanyReport_V,checkBoxXDelegateReport_V,checkBoxXCustomerReport_V,checkBoxXMedicineReport_V,checkBoxXHalekBill_V,checkBoxXHalekBillSave_V,



checkBoxXMinimumPrice_V,checkBoxXMinimumPricePrint_V,checkBoxXMovementReport_V,checkBoxXMoneyReport_V,checkBoxXBuyBillPrice_V,checkBoxXBuyBillDiscount_V,checkBoxXAsh3arat_V,checkBoxXAsh3aratSave_V,



checkBoxXDosageForm_V,checkBoxXDosageFormAdd_V,checkBoxXDosageFormUpdate_V,checkBoxXSearching_V,checkBoxXParentReport_V,checkBoxXExpiredPeriodReport_V,checkBoxXEmployeeDelete_V,checkBoxXUsersDelete_V,checkBoxXStoreDelete_V,checkBoxXDosageFormDelete_V,checkBoxXDeptDelete_V,checkBoxXCustomersDelete_V,checkBoxXCompanyDelete_V,checkBoxXDelegateDelete_V,checkBoxXExportImportDelete_V,checkBoxXDelegateAccount_V,checkBoxXDelegateAccountSave_V,checkBoxXDailySales_V,checkBoxXTotalSales_V,checkBoxXTotalPur_V,checkBoxXFiles_V,checkBoxXVideo_V,checkBoxXContactUs_V,checkBoxXSupport_V,checkBoxXConvertExpiredToStore_V,checkBoxXPurOrder_V,checkBoxXPurOrderSave_V,checkBoxXDeliverOrder_V,checkBoxXDeliverOrderSave_V,checkBoxXUserGroup_V,checkBoxXUserGroupSave_V,checkBoxXUserGroupUpdate_V,checkBoxXUserGroupDelete_V,checkBoxXDatabaseSetting_V,



checkBoxXAllPurReport_V,checkBoxXAllSalesReport_V,checkBoxXTreasury_V,checkBoxXStagnant_V,checkBoxXWeak_V,checkBoxXDevicesSetting_V,checkBoxXCurrencySettings_V);







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Insert_user_logs` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Insert_user_logs`(IN UL_U_ID_V INT(11),IN UL_Activity_V VARCHAR(45))
BEGIN







INSERT INTO user_logs (UL_U_ID,UL_Activity,UL_Date)



values



(UL_U_ID_V,UL_Activity_V,NOW());







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Merge_stores` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Merge_stores`(in S_ID_from_V INT(11),in S_ID_to_V INT(11),



in expiry_V DATE,in M_ID_V INT(11),out flag Varchar(10))
BEGIN



declare QTY_V int(11) default 0;



declare AllPacketswzQTY_V int(11) default 0;



declare MSE_V int(11) default 0;



declare M_Type varchar(20) default ' ';



declare PacketsNum_V int(11) default 0;







set flag :='false';











if not exists( select * from medicinstoreqtyprice where S_ID=S_ID_to_V and YEAR(Expirydate)=YEAR(expiry_V) and 



MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V)



then



	update medicinstoreqtyprice set S_ID=S_ID_to_V where S_ID=S_ID_from_V and YEAR(Expirydate)=YEAR(expiry_V) and 



	MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V;



else



	select MSE,QTY,AllPacketswzQTY into MSE_V,QTY_V,AllPacketswzQTY_V from medicinstoreqtyprice



	where S_ID=S_ID_from_V and YEAR(Expirydate)=YEAR(expiry_V) and 



	MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V;



		



	select m.Type,m.PacketsNum into M_Type,PacketsNum_V from medicine m where m.M_ID=M_ID_V;



	if(M_Type='Package')



	then



		update medicinstoreqtyprice set Qty=Qty+QTY_V where S_ID=S_ID_to_V and YEAR(Expirydate)=YEAR(expiry_V) and 



		MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V;



	else



		update medicinstoreqtyprice set AllPacketswzQTY=AllPacketswzQTY+AllPacketswzQTY_V where  S_ID=S_ID_to_V and YEAR(Expirydate)=YEAR(expiry_V) and 



		MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V;



		update medicinstoreqtyprice set Qty=CEIL( AllPacketswzQTY/PacketsNum_V) where S_ID=S_ID_to_V and YEAR(Expirydate)=YEAR(expiry_V) and 



		MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V;



	end if;



		Delete from medicinstoreqtyprice where S_ID=S_ID_from_V and YEAR(Expirydate)=YEAR(expiry_V) and 



MONTH(Expirydate)=MONTH(expiry_V) and M_ID=M_ID_V;



end if;



update store set store_visible=false where S_ID=S_ID_from_V and SDefault=false;











set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Month_Cheques` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Month_Cheques`(in Due_Date DATE)
BEGIN







select ifnull(q1.ChM_Amount_V,0) as 'ChM_Amount_V',ifnull(q2.SUM_Ch_Amount,0) as 'SUM_Ch_Amount'



from



(



select ifnull(CL_Amount,0) as 'ChM_Amount_V' from chequelimit where MONTH(CL_Month)=MONTH(Due_Date) and YEAR(CL_Month)=YEAR(Due_Date)) as q1,



(select ifnull(SUM(ifnull(Ch_Amount,0)),0) as 'SUM_Ch_Amount' from cheques where  MONTH(Ch_due_date)=MONTH(Due_Date) and YEAR(Ch_due_date)=YEAR(Due_Date) and Ch_Recycle=0) as q2;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Month_Cheques_AccountValue` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Month_Cheques_AccountValue`(in Due_Date DATE)
BEGIN







select ifnull(q1.ChM_Amount_V,0) as 'ChM_Amount_V',ifnull(q2.SUM_Ch_Amount,0) as 'SUM_Ch_Amount'



from



(



select ifnull(CL_Amount,0) as 'ChM_Amount_V' from chequelimit where MONTH(CL_Month)=MONTH(Due_Date) and YEAR(CL_Month)=YEAR(Due_Date)) as q1,



(select ifnull(SUM(ifnull(Ch_Amount,0)),0) as 'SUM_Ch_Amount' from cheques where  MONTH(Ch_due_date)=MONTH(Due_Date) and YEAR(Ch_due_date)=YEAR(Due_Date) and Ch_Recycle=0 and Ch_AccountValue=0) as q2;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_AddCompany` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_AddCompany`(in C_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if not exists ( select * from  delegate where CID=C_ID_V and delegate_Recycle=0 and delegate_visible=true) 



then



	update company set company_Recycle=1 where C_ID=C_ID_V;



	update delegate set delegate_Recycle=1 where CID=C_ID_V;



	set flag :='true';







else



	set flag :='false';



end if;







COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_Cheques` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_Cheques`(in Ch_ID_V int,in U_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



	update cheques set Ch_Recycle=1 and Ch_User=U_ID_V where Ch_ID=Ch_ID_V;



	set flag :='true';



call Insert_LastOperation(U_ID_V);



COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Recycle_ChequeSchedule` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Recycle_ChequeSchedule`(in Ch_ID_V int,in Ch_User_V int)
BEGIN



START TRANSACTION;







update  cheques SET Ch_Recycle=1 where Ch_ID=Ch_ID_V;







call Insert_LastOperation(Ch_User_V);



COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_customers` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_customers`(in Cust_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



if not exists (select * from bill where Bill_Cust_ID=Cust_ID_V)



	then



		if not exists (select * from customeraccounts where C_ID=Cust_ID_V)



			then



				update customers set customers_Recycle=1 where Cust_ID=Cust_ID_V;



				set flag :='true';



			else



				set flag :='false';



		end if;



	else



		set flag :='false';



end if;







COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_CustomersGroups` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_CustomersGroups`(in CG_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



if not exists ( select * from customers where CustomerGroup_ID=CG_ID_V and customers_visible=true and customers_Recycle=0)



then



	update customersgroups set CG_Recycle=1 where CG_ID=CG_ID_V;



	update customers set customers_Recycle=1 where CustomerGroup_ID=CG_ID_V;



	set flag :='true';



else



	set flag :='false';



end if;







COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_delegate` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_delegate`(in D_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if not exists (select * from bill where Bill_D_ID=D_ID_V)



then



	if not exists (select * from  delegateaccount where  D_ID=D_ID_V)



	then



		update delegate set delegate_Recycle=1 where D_ID=D_ID_V;



		set flag :='true';



	else



		set flag :='false';



	end if;



else



set flag :='false';



end if;







COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_Departments` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_Departments`(in MD_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update medicinedepartments set department_Recycle=1 where MD_ID=MD_ID_V;



update medicine set medicine_Recycle=1 where Medicine_MD_ID=MD_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_drugformula` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_drugformula`(in DrugFormula_ID_V INT(11), out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update drugformula set drugformula_Recycle=1 where DrugFormula_ID=DrugFormula_ID_V;



update medicine set medicine_Recycle=1 where DrugFormula=DrugFormula_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_employee`(in E_ID_V INT(11) ,out flag Varchar(10) )
BEGIN



START TRANSACTION;



set flag :='false';











if not exists (select * from store where ResponsibleName=E_ID_V and store_Recycle=0)



then 



	if not exists (select * from export where Export_E_ID=E_ID_V)



	then



		update employee set Emp_Recycle=1 where E_ID=E_ID_V;



		update store set store_Recycle=1 where ResponsibleName=E_ID_V;



		set flag :='true';



	else



		set flag :='false';



	end if;



else



	set flag :='false';



end if;



COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_medicine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_medicine`(in M_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



if not exists ( select * from  billmedical where BillMedical_M_ID=M_ID_V)



	then



		update medicine set medicine_Recycle=1 where M_ID=M_ID_V;



		set flag :='true';



	else



		set flag :='false';



end if;



COMMIT;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_Pharmacies` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_Pharmacies`(in Pharmacies_id_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update pharmacies set Pharmacies_Recycle=1 where Pharmacies_id=Pharmacies_id_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_pointofsale` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_pointofsale`(in pointofsale_id_V INT(11), out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if not exists (select * from users where POS=pointofsale_id_V and users_visible=true and users_Recycle=0)



then



	if not exists (select * from bill where POS = pointofsale_id_V)



		then



			update pointofsale set pointofsale_Recycle=1 where pointofsale_id=pointofsale_id_V;



			update users set users_visible=false where POS=pointofsale_id_V;



			set flag :='true';



		else



			set flag :='false';



		end if;



else



	set flag :='false';



end if;







COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_store` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_store`(in S_ID_V INT(11),out flag Varchar(10) )
BEGIN



START TRANSACTION;



set flag :='false';







if not exists (select * from billmedical where S_ID=S_ID_V )



then



	if not exists( select * from medicinstoreqtyprice where S_ID=S_ID_V and QTY>0)



	then 



		update store set store_Recycle=1 where S_ID=S_ID_V;



		set flag :='true';



	else



	set flag :='false';



	end if;



else



set flag :='false';



end if;











COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_usergroup` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_usergroup`(in UserGroup_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







if not exists (select * from users where UG_ID=UserGroup_ID_V and users_visible=true 



and users_Recycle=0)



then



	update usergroup2 set user_group_Recycle=1 where User_Group_ID=UserGroup_ID_V;



	update users set users_Recycle=1 where UG_ID=UserGroup_ID_V;



	set flag :='true';



else



	set flag :='false';



end if;



commit;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `recycle_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `recycle_users`(in U_ID_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



if exists (select * from treasury where Tr_U_ID=U_ID_V and Tr_Amount<=0)

THEN



if not exists (select * from bill where User_ID = U_ID_V)



	then 



		update users set users_Recycle=1 where U_ID=U_ID_V;



		set flag :='true';



	else



		set flag :='false';



	end if;    

ELSE

		set flag :='false';

end if;





COMMIT;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `repair_all` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `repair_all`()
BEGIN







DECLARE endloop INT DEFAULT 0;



  DECLARE tableName char(100);



  DECLARE rCursor CURSOR FOR SELECT `TABLE_NAME` FROM `information_schema`.`TABLES` WHERE `TABLE_SCHEMA`=DATABASE();



  DECLARE CONTINUE HANDLER FOR SQLSTATE '02000' SET endloop=1;







  OPEN rCursor;



  FETCH rCursor INTO tableName;







  WHILE endloop = 0 DO



    SET @sql = CONCAT("REPAIR TABLE `", tableName, "`");



    PREPARE statement FROM @sql;



    EXECUTE statement;







    FETCH rCursor INTO tableName;



  END WHILE;







  CLOSE rCursor;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `ReportSettlementDetails` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `ReportSettlementDetails`(



	in FDate_V datetime,



    in TDate_V datetime



    -- ,in Cond_V varchar(150)



)
BEGIN







set @npfx_query= concat("



SELECT 



			sett.Set_Num as 'SetNumber' ,



		   date( sett.Set_Date) as 'SetDate' ,



			sett.Set_Description as 'Description',



			st.StoreName as 'StoreName' ,



			Mdept.DepartmentsName as 'DepartmentNamne',



			m.MedicineName as 'MedicineName' ,



			date(SetD.SetDet_Expirydate) as  'Expirydate', 



		(case when  m.Type ='Unit' then 



				(



					case when SetD.SetDet_Settlement_UnitQty > 0 then  



					(SetD.SetDet_AllQty_With_Unit - SetD.SetDet_Settlement_AllQty_With_Unit )



					else (-1 *SetD.SetDet_Settlement_AllQty_With_Unit + SetD.SetDet_AllQty_With_Unit )end 



                )



			else (



					case when SetD.SetDet_Settlement_PackageQty > 0 then  



					(SetD.SetDet_PackageQty - SetD.SetDet_Settlement_PackageQty )



					else (-1 *SetD.SetDet_Settlement_PackageQty + SetD.SetDet_PackageQty )end 



				 )end	) as 'SetQty', 



		  (case when  m.Type ='Unit' then SetDet_AllQty_With_Unit else SetDet_PackageQty end)as 'CurrQty' ,



          m.Type  as 'MedicineType' ,



          U.Name as 'UserName'



				 FROM pharmacy.settlement as sett







		join settlement_details as SetD on sett.Set_ID =SetD.SetDet_Set_ID



		join store as st on st.S_ID = SetD.SetDet_Store_ID 



		join medicine as m on m.M_ID = SetD.SetDet_M_ID



		join medicinedepartments as Mdept on m.Medicine_MD_ID =Mdept.MD_ID



        join users as U on  U.U_ID = sett.Set_UserID



	where (date(Set_Date) between '",FDate_V,"' and '",TDate_V,"')



	;");







PREPARE not_prefixed from @npfx_query;



execute not_prefixed;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `report_visatransactions` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `report_visatransactions`(in FromDate_V datetime,in ToDate_V datetime,in Cond_V varchar(250))
BEGIN







set @npfx_query= concat("select *



						 from view_allinvoiceswithvisa 



						 where date(InvDate) between '",FromDate_V,"' and '",ToDate_V,"' ",Cond_V," ;");







PREPARE not_prefixed from @npfx_query;



execute not_prefixed;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `report_visatransactions_purchase` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `report_visatransactions_purchase`(in FromDate_V datetime,in ToDate_V datetime,in Cond_V varchar(250))
BEGIN

set @npfx_query= concat("select *
						 from view_allinvoiceswithvisa_purchase 
						 where date(InvDate) between '",FromDate_V,"' and '",ToDate_V,"' ",Cond_V," ;");

PREPARE not_prefixed from @npfx_query;
execute not_prefixed;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `reset_database` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `reset_database`(IN `DB_NAME` VARCHAR(100))
BEGIN



DECLARE done INT DEFAULT FALSE;



DECLARE tableName VARCHAR(100);



DECLARE cur CURSOR FOR SELECT table_name FROM INFORMATION_SCHEMA.tables WHERE table_schema = DB_NAME AND table_type = 'BASE TABLE';



DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;







start TRANSACTION;



OPEN cur;







SET FOREIGN_KEY_CHECKS = 0;



read_loop: LOOP



FETCH cur INTO tableName;



  IF done THEN LEAVE read_loop; END IF;







IF (tableName != 'medicine' and tableName != 'medicinedepartments' and tableName != 'drugformula')



then



  SET @s = CONCAT('truncate table ',tableName);



  PREPARE stmt1 FROM @s;



  EXECUTE stmt1;



  DEALLOCATE PREPARE stmt1;



  SET @s = CONCAT('ALTER TABLE ',tableName, ' AUTO_INCREMENT = 1;');



  PREPARE stmt1 FROM @s;



  EXECUTE stmt1;



  DEALLOCATE PREPARE stmt1;







end if;







END LOOP;







update medicine set QTY=0, AllPacketswzQTY=0,AvgDis=0 ;







SET FOREIGN_KEY_CHECKS = 1;







CLOSE cur;







call default_data;







commit;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `SalesIn10Days` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `SalesIn10Days`()
BEGIN







select ifnull( SUM(case when BaidType='نقدى' then AmountValue else PaidValue end),0) -



ifnull((select ifnull(SUM(case when BaidType='نقدى' then AmountValue else PaidValue end),0) as 'Amount'



from returned ret where TYPE='فاتوره مرتجع بيع' and BillfullDateTime<=NOW() and DATE(ret.BillfullDateTime) = DATE(bll.BillfullDateTime) group by DATE(BillfullDateTime) LIMIT 10),0) as RSales



,DATE(BillfullDateTime) as 'SBillDate'



from



bill bll



where  TYPE='فاتوره بيع' and BillfullDateTime<= NOW() group by DATE(BillfullDateTime) LIMIT 10;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Sales_returns_30days` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Sales_returns_30days`()
BEGIN



select ifnull( SUM(case when BaidType='نقدى' then AmountValue else PaidValue end),0) as Sales ,



ifnull((select ifnull(SUM(case when BaidType='نقدى' then AmountValue else PaidValue end),0) as 'Amount'



from returned ret where TYPE='فاتوره مرتجع بيع' and subDate(NOW(),Interval 30 Day) and NOW() and DATE(ret.BillfullDateTime) = DATE(bll.BillfullDateTime) group by DATE(BillfullDateTime)),0) as RSales



,DATE(BillfullDateTime) as 'SBillDate'



from



bill bll



where  TYPE='فاتوره بيع' and subDate(NOW(),Interval 30 Day) and NOW() group by DATE(BillfullDateTime);







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `ScreenValues` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `ScreenValues`(in UserID int)
BEGIN



SELECT Total_treasury.Total_treasury as Total_treasury,

		Exports.Exports as Exports ,

        Revenues.Revenues as Revenues,

       -1*( Customer_Receipts.Customer_Recipts + Delegate_Recipts.Delegate_Recipts) as CustomerVendorRecipts ,

       ( Delegate_Payment.Delegate_Payment + Customer_Payment.Customer_Payment) as CustomerVendorPayment ,

       SalesInvoice.SalesInvoice as SalesInvoice,

      -1* PurchaseInvoice.PurchaseInvoice as PurchaseInvoice,

      -1*ReturnSalesInvoice.ReturnSalesInvoice as ReturnSalesInvoice,

      ReturnPurchaseInvoice.ReturnPurchaseInvoice as ReturnPurchaseInvoice

FROM

(select IFNULL(SUM(Tr_Amount),0) as 'Total_treasury' from treasury where Tr_U_ID =UserID) as Total_treasury,

(SELECT ifnull(sum(Amount),0) as 'Exports' FROM pharmacy.export

where ( Type='نثريات' or Type='مصروفات موظف') and U_ID =UserID ) as Exports,



(SELECT ifnull(sum(Amount),0) as 'Revenues'

FROM pharmacy.export

where  Type='وارد' and U_ID =UserID ) as Revenues,

(SELECT ifnull(sum(Credit),0) as 'Delegate_Recipts' FROM pharmacy.delegateaccount where U_ID =UserID) as Delegate_Recipts,

(SELECT ifnull(sum(Credit),0) as 'Customer_Recipts' FROM pharmacy.customeraccounts where U_ID =UserID) as Customer_Receipts,

(SELECT ifnull(sum(Debit),0)  as 'Delegate_Payment' FROM pharmacy.delegateaccount where U_ID =UserID) as Delegate_Payment,

(SELECT ifnull(sum(Debit),0)  as 'Customer_Payment' FROM pharmacy.customeraccounts where U_ID =UserID) as Customer_Payment,

(SELECT ifnull(SUM(Cash_Amount+Visa_Amount),0)  as 'SalesInvoice' FROM pharmacy.bill where TYPE='فاتوره بيع' and User_ID=UserID) as SalesInvoice,

(SELECT ifnull(SUM(Cash_Amount+Visa_Amount),0)  as 'PurchaseInvoice' FROM pharmacy.bill where TYPE='فاتوره شراء' and User_ID=UserID) as PurchaseInvoice,

(SELECT ifnull(sum(ifnull(Return_Cash_Amount,0)+ ifnull(Return_Visa_Amount,0) ),0) as  'ReturnSalesInvoice'  FROM pharmacy.returned where TYPE='فاتوره مرتجع بيع'  and U_ID=UserID) as ReturnSalesInvoice,

(SELECT ifnull(sum(ifnull(Return_Cash_Amount,0)+ ifnull(Return_Visa_Amount,0)),0) as 'ReturnPurchaseInvoice' FROM pharmacy.returned where TYPE='فاتوره مرتجع شراء' and U_ID=UserID) as ReturnPurchaseInvoice;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sending_reports_details_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sending_reports_details_insert`(in SRD_ReportName_V VARCHAR(300),



							in SRD_DateToSend_V datetime,in SRD_Period_V varchar(150),



                            in SRD_FirstDateTimeSend_V datetime,in SRD_ID_V int(11),



                            in SRD_SendCheck_V bit(1),in SRD_FormID_V int(11),



                            out SRD_ID_New_V int(11))
BEGIN







if exists(select * from  sending_reports_details where SRD_ID=SRD_ID_V limit 1) then







update sending_reports_details



set SRD_ReportName=SRD_ReportName_V,



	SRD_DateToSend=SRD_DateToSend_V,



    SRD_Period=SRD_Period_V,



    SRD_FirstDateTimeSend=SRD_FirstDateTimeSend_V,



    SRD_SendCheck=SRD_SendCheck_V,



    SRD_FormID=SRD_FormID_V



where SRD_ID=SRD_ID_V;







set SRD_ID_New_V=SRD_ID_V;







update sending_reports_schedule



set SRS_SendingDate=CONCAT_WS(' ',DATE(SRS_SendingDate), time(SRD_DateToSend_V)) 



where SRS_SRDetails=SRD_ID_V and SRS_IS_Sent=0;







else







insert into sending_reports_details(SRD_ReportName,SRD_DateToSend,SRD_Period,SRD_FirstDateTimeSend,SRD_SendCheck,SRD_FormID)



							 values(SRD_ReportName_V,SRD_DateToSend_V,SRD_Period_V,SRD_FirstDateTimeSend_V,SRD_SendCheck_V,SRD_FormID_V);







select max(SRD_ID) into SRD_ID_New_V from sending_reports_details;







end if;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sending_reports_master_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sending_reports_master_insert`(in SRM_FromEmail_V varchar(300),



										in SRM_ToEmail_V varchar(300),in SRM_UserName_V varchar(300),



                                        in SRM_Password_V varchar(300),in SRM_Subject_V varchar(300),



                                        in SRM_Body_V varchar(1000),in SRM_ReportLanguage_V varchar(150))
BEGIN







if exists(select * from sending_reports_master) then 







update sending_reports_master



set SRM_FromEmail=SRM_FromEmail_V,



	SRM_ToEmail=SRM_ToEmail_V,



    SRM_UserName=SRM_UserName_V,



    SRM_Password=SRM_Password_V,



    SRM_Subject=SRM_Subject_V,



    SRM_Body=SRM_Body_V,



    SRM_ReportLanguage=SRM_ReportLanguage_V;







else







insert into sending_reports_master(SRM_FromEmail,SRM_ToEmail,SRM_UserName,SRM_Password,SRM_Subject,SRM_Body,SRM_ReportLanguage)



							values(SRM_FromEmail_V,SRM_ToEmail_V,SRM_UserName_V,SRM_Password_V,SRM_Subject_V,SRM_Body_V,SRM_ReportLanguage_V);







end if;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sending_reports_schedule_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sending_reports_schedule_insert`(in SRS_SRDetails_V int(11),



											in SRS_LastSendingDate_V datetime,in SRS_SendingDate_V datetime,



                                            in SRS_IS_Sent_V bit(1))
BEGIN







insert into sending_reports_schedule(SRS_SRDetails,SRS_LastSendingDate,SRS_SendingDate,SRS_IS_Sent)



							  values(SRS_SRDetails_V,SRS_LastSendingDate_V,SRS_SendingDate_V,SRS_IS_Sent_V);







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sending_reports_schedule_Update` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sending_reports_schedule_Update`(in SRS_ID_V int(11),in SRS_SRDetails_V int(11))
BEGIN







declare SRD_Period_V varchar(150);



declare SRS_SendingDate_V datetime;



declare NextSendingDate_V datetime;







start transaction;







set SRS_SendingDate_V =(select SRS_SendingDate



						from sending_reports_schedule



						where SRS_ID=SRS_ID_V);







set SRD_Period_V=(select SRD_Period 



				  from sending_reports_details 



                  where SRD_ID=SRS_SRDetails_V);







if(SRD_Period_V='Daily') then







	if((SRS_SendingDate_V + INTERVAL 1 DAY) < now()) then



		set NextSendingDate_V=(now() + INTERVAL 1 DAY);



	else



		set NextSendingDate_V=(SRS_SendingDate_V + INTERVAL 1 DAY);



	end if;







else if(SRD_Period_V='Weekly') then







	if((SRS_SendingDate_V + INTERVAL 7 DAY) < now()) then



		set NextSendingDate_V=(now() + INTERVAL 7 DAY);



	else



		set NextSendingDate_V=(SRS_SendingDate_V + INTERVAL 7 DAY);



	end if;







else







	if((SRS_SendingDate_V + INTERVAL 1 MONTH) < now()) then



		set NextSendingDate_V=(now() + INTERVAL 1 MONTH);



	else



		set NextSendingDate_V=(SRS_SendingDate_V + INTERVAL 1 MONTH);



	end if;







end if;



end if;











update sending_reports_schedule



set SRS_IS_Sent=1



where SRS_ID=SRS_ID_V;







insert into sending_reports_schedule(SRS_SRDetails,SRS_LastSendingDate,SRS_SendingDate,SRS_IS_Sent)



							  values(SRS_SRDetails_V,now(),NextSendingDate_V,0);







commit;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_billmedical_add_purchase` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_billmedical_add_purchase`(IN sbm_BillMedical_M_ID_V INT(11),IN sbm_QTY_V INT(11),IN sbm_BillMedical_B_ID_V INT(11),IN sbm_S_ID_V INT(11),IN sbm_S_Place_V VARCHAR(45),IN sbm_S_Shelf_V VARCHAR(45),IN sbm_Expiredate_V DATE,IN sbm_PurshasePriceWZDiscount_V DOUBLE,IN sbm_PurshasePriceWZOUTDiscount_V DOUBLE,IN sbm_Discount_Cash_V DOUBLE,IN sbm_Tax_Cash_V DOUBLE,IN sbm_TaxPer_V DOUBLE,IN sbm_DisPer_V DOUBLE,IN sbm_PharWithouttax_V DOUBLE,IN sbm_PharmaciestPrice_V DOUBLE,IN sbm_Total_V DOUBLE,IN sb_Total_V DOUBLE,
out flag varchar(10))
BEGIN
START TRANSACTION;
set flag :='false';


IF NOt EXISTS (SELECT * FROM sessions_billmedical 
				where sbm_BillMedical_B_ID=sbm_BillMedical_B_ID_V and sbm_BillMedical_M_ID=sbm_BillMedical_M_ID_V
                and YEAR(sbm_Expiredate)=YEAR(sbm_Expiredate_V) and YEAR(sbm_Expiredate)=YEAR(sbm_Expiredate_V))
THEN

INSERT INTO sessions_billmedical
(sbm_BillMedical_M_ID,sbm_QTY,sbm_BillMedical_B_ID,sbm_S_ID,sbm_S_Place,sbm_S_Shelf,sbm_Expiredate,sbm_PurshasePriceWZDiscount,
sbm_PurshasePriceWZOUTDiscount,sbm_Discount_Cash,sbm_Tax_Cash,sbm_TaxPer,sbm_DisPer,sbm_PharWithouttax,sbm_PharmaciestPrice,sbm_Total,
sbm_medicine_Type,sbm_medicine_Units)
VALUES 
(sbm_BillMedical_M_ID_V,sbm_QTY_V,sbm_BillMedical_B_ID_V,sbm_S_ID_V,sbm_S_Place_V,sbm_S_Shelf_V,sbm_Expiredate_V,sbm_PurshasePriceWZDiscount_V,
sbm_PurshasePriceWZOUTDiscount_V,sbm_Discount_Cash_V,sbm_Tax_Cash_V,sbm_TaxPer_V,sbm_DisPer_V,sbm_PharWithouttax_V,sbm_PharmaciestPrice_V,sbm_Total_V,
(select mdd.Type from medicine mdd where mdd.M_ID=sbm_BillMedical_M_ID_V),(select mm.PacketsNum from medicine mm where mm.M_ID=sbm_BillMedical_M_ID_V));

UPDATE sessions_bill SET sb_Total=sb_Total_V , sb_AmountValue=sb_Total_V
WHERE sb_id=sbm_BillMedical_B_ID_V;

END IF;
COMMIT;
set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_billmedical_add_sales` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_billmedical_add_sales`(in sbm_BillMedical_M_ID_V int,in sbm_BillMedical_B_ID_V int,in sbm_Expiredate_V DATE, 
in sbm_PurshasePriceWZDiscount_V DECIMAL(30,3),in sbm_S_ID_V int,in sbm_QTY_V int,in sbm_PurshasePriceWZOUTDiscount_V DECIMAL(30,3)
,in sbm_Type_V varchar(20),in sbm_MSE_V int,in sbm_Packets_Num_V DOUBLE,in sbm_Average_Pur_V DOUBLE,IN sbm_Dis_V DOUBLE,IN sbm_Total_V DOUBLE,
IN sb_Total_V DOUBLE,IN sb_Invoice_Profit_V DOUBLE,IN sb_Bill_Cust_ID_V INT(11),IN sbm_DisPer_V DOUBLE,
IN sbm_package_V INT(11),IN sbm_unit_V INT(11),IN sbm_UnitPrice_V DOUBLE,IN sbm_newbarcode_V varbinary(45),IN TaxPer_V DOUBLE
,out flag VARCHAR(10))
BEGIN

START TRANSACTION;
set flag :='false';

insert into sessions_billmedical (sbm_BillMedical_M_ID,sbm_BillMedical_B_ID,sbm_Expiredate,sbm_PurshasePriceWZDiscount,sbm_S_ID,sbm_QTY
,sbm_PurshasePriceWZOUTDiscount,sbm_medicine_Type,sbm_medicine_Units,sbm_Average_Pur,sbm_Total,sbm_MSE,sbm_package ,sbm_unit,sbm_UnitPrice,sbm_newbarcode,sbm_DisPer,sbm_TaxPer) 

values (sbm_BillMedical_M_ID_V,sbm_BillMedical_B_ID_V,sbm_Expiredate_V,sbm_PurshasePriceWZDiscount_V,sbm_S_ID_V,sbm_QTY_V,sbm_PurshasePriceWZOUTDiscount_V,
(select md.Type from medicine md where md.M_ID=sbm_BillMedical_M_ID_V),(select mdd.PacketsNum from medicine mdd where mdd.M_ID=sbm_BillMedical_M_ID_V),
(select mdd.Avg_Elmonsrf_Price from medicine mdd where mdd.M_ID=sbm_BillMedical_M_ID_V),sbm_Total_V,sbm_MSE_V,sbm_package_V,sbm_unit_V,sbm_UnitPrice_V,sbm_newbarcode_V,sbm_DisPer_V,TaxPer_V);

UPDATE sessions_bill SET sb_Total=sb_Total_V , sb_AmountValue=sb_Total_V , sb_Invoice_Profit=sb_Invoice_Profit_V , sb_Bill_Cust_ID=sb_Bill_Cust_ID_V
WHERE sb_id=sbm_BillMedical_B_ID_V ;

COMMIT;
set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_billmedical_delete` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_billmedical_delete`(IN sbm_BillMedical_B_ID_V INT(11),
IN sbm_BillMedical_M_ID_V INT(11) , IN sbm_Expiredate_V DATE,IN sb_Total_V DOUBLE)
BEGIN

delete from sessions_billmedical
where sbm_BillMedical_B_ID=sbm_BillMedical_B_ID_V and sbm_BillMedical_M_ID=sbm_BillMedical_M_ID_V
and YEAR(sbm_Expiredate) = YEAR(sbm_Expiredate_V) and MONTH(sbm_Expiredate) = MONTH(sbm_Expiredate_V) ;

UPDATE sessions_bill SET sb_Total=sb_Total_V , sb_AmountValue=sb_Total_V
WHERE sb_id=sbm_BillMedical_B_ID_V;

IF NOT EXISTS (SELECT * FROM sessions_billmedical WHERE sbm_BillMedical_B_ID=sbm_BillMedical_B_ID_V)
THEN
	DELETE FROM sessions_bill WHERE sb_id=sbm_BillMedical_B_ID_V;
END IF;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_billmedical_delete_sales` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_billmedical_delete_sales`(IN sbm_BillMedical_B_ID_v INT(11))
BEGIN

	delete from sessions_billmedical
    where sbm_BillMedical_B_ID=sbm_BillMedical_B_ID_v;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_bill_add_purchase` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_bill_add_purchase`(IN sb_session_id_V INT(11),IN sb_sessiontab_id_V INT(11),
IN sb_AmountValue_V DOUBLE, IN sb_Customer_Bill_Number_V VARCHAR(45), IN sb_Total_V DOUBLE, IN sb_User_ID_V INT(11)
, IN sb_Order_ID_V INT(11), IN sb_POS_V INT(11), 
OUT flag VARCHAR(20),OUT sb_id_V INT(11))
BEGIN

START TRANSACTION;
set flag :='false';

INSERT INTO sessions_bill
(sb_session_id,sb_sessiontab_id,sb_TYPE,sb_AmountValue,sb_BillDate,sb_Customer_Bill_Number,sb_Total,sb_User_ID,sb_Order_ID,sb_POS)
VALUES
(sb_session_id_V,sb_sessiontab_id_V,'فاتوره شراء',sb_AmountValue_V,NOW(),sb_Customer_Bill_Number_V,sb_Total_V,sb_User_ID_V,sb_Order_ID_V,sb_POS_V);

SELECT MAX(sb_id) INTO sb_id_V from sessions_bill;

COMMIT;
set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_bill_add_sales` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_bill_add_sales`(IN sb_session_id_V INT(11),IN sb_sessiontab_id_V INT(11),IN sb_Bill_Cust_ID_V INT(11),
IN sb_AmountValue_V DOUBLE, IN sb_Total_V DOUBLE, IN sb_User_ID_V INT(11)
,IN sb_POS_V INT(11),IN sb_Invoice_Profit_V DOUBLE, OUT flag VARCHAR(20),OUT sb_id_V INT(11))
BEGIN

	
START TRANSACTION;
set flag :='false';

INSERT INTO sessions_bill
(sb_session_id,sb_sessiontab_id,sb_Bill_Cust_ID,sb_TYPE,sb_AmountValue,sb_BillDate,sb_Total,sb_User_ID,sb_POS,sb_Invoice_Profit)
VALUES
(sb_session_id_V,sb_sessiontab_id_V,sb_Bill_Cust_ID_V,'فاتوره بيع',sb_AmountValue_V,NOW(),sb_Total_V,sb_User_ID_V,sb_POS_V,sb_Invoice_Profit_V);

SELECT MAX(sb_id) INTO sb_id_V from sessions_bill;

COMMIT;
set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_bill_get` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_bill_get`(IN sb_session_id_V INT(11),IN sb_sessiontab_id_V INT(11),IN sb_TYPE_V varchar(50))
BEGIN

	SELECT * ,
    (select Parcode from medicine WHERE M_ID= sbm_BillMedical_M_ID ) as 'Parcode',
    (select MedicineName from medicine WHERE M_ID= sbm_BillMedical_M_ID ) as 'MedicineName',
    (select  StoreName from store where  S_ID=sbm_S_ID) as 'StoreName',
    DATE_FORMAT(sbm_Expiredate,'%m/%Y') as sbm_Expiredate_v,
    (SELECT DepartmentsName FROM medicinedepartments , medicine
	where MD_ID = Medicine_MD_ID and M_ID= sbm_BillMedical_M_ID) as 'DepartmentsName'
    FROM sessions_bill , sessions_billmedical
    WHERE sb_session_id=sb_session_id_V and sb_id=sbm_BillMedical_B_ID and sb_TYPE=sb_TYPE_V and sb_sessiontab_id=sb_sessiontab_id_V;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_insert`(IN session_user_id_V INT(11), OUT flag VARCHAR(20) )
BEGIN
START TRANSACTION;
set flag :='false';

IF NOT EXISTS (SELECT * FROM sessions WHERE session_user_id=session_user_id_V and session_open=true and session_close=false)
THEN
	INSERT INTO sessions
	(session_user_id,session_date) VALUES (session_user_id_V,NOW());
    SELECT * FROM sessions WHERE session_user_id=session_user_id_V and session_open=true and session_close=false;
    set flag :='true';
ELSE

	SELECT * FROM sessions
    
    left join sessions_tabs 
    on session_user_id=session_user_id_V and session_open=true and session_close=false
    and session_id=st_session_id;
    set flag :='exists';
    
END IF;
	
COMMIT;

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `sessions_return_bill_get` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `sessions_return_bill_get`(IN sr_session_id_V INT(11),IN sr_sessiontab_id_V INT(11), IN sr_TYPE_V VARCHAR(30))
BEGIN

SELECT *,
    (select Parcode from medicine WHERE M_ID= bm.BillMedical_M_ID ) as 'Parcode',
    (select MedicineName from medicine WHERE M_ID= bm.BillMedical_M_ID ) as 'MedicineName',
    (select  st.StoreName from store st where  st.S_ID=bm.S_ID) as 'StoreName',
    DATE_FORMAT(Expiredate,'%m/%Y') as sbm_Expiredate_v,
   IFNULL( (select CustomerName from customers where sr_Bill_Cust_ID=Cust_ID ),NULL) as 'CustomerName'

FROM sessions_returned , sessions_returned_item , billmedical bm
WHERE sr_id=sri_Returned_ID and sr_session_id=sr_session_id_V and sr_sessiontab_id=sr_sessiontab_id_V and sr_TYPE=sr_TYPE_V and 
sri_BM_ID = BM_ID;


END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `settlement_details_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `settlement_details_insert`(in SetDet_Set_ID_V int(11),



							in SetDet_MSE_ID_V int(11),in SetDet_Store_ID_V int(11),



                            in SetDet_M_ID_V int(11),in SetDet_Expirydate_V date,



                            in SetDet_PackageQty_V double,in SetDet_UnitQty_V double,



                            in SetDet_AllQty_With_Unit_V double,in SetDet_Settlement_PackageQty_V double,



                            in SetDet_Settlement_UnitQty_V double,in SetDet_Settlement_AllQty_With_Unit_V double)
BEGIN







declare Old_QTY double;



declare Old_AllPacketswzQTY double;



-- Albair Update 25-09



declare Type_V VARCHAR(10) default '';



declare OldMedicineQty double default 0;



declare NewMedicineQty double default 0;



declare NewAllPacketswzQTY double default 0;



declare PacketsNum_V int default 0;



select   Type,   QTY , case when Type='Unit' then PacketsNum else 1 end as PacketsNum



	into Type_V , OldMedicineQty ,PacketsNum_V from medicine where M_ID=SetDet_M_ID_V ;



-- 



set Old_QTY=(select QTY from medicinstoreqtyprice where MSE=SetDet_MSE_ID_V);



set Old_AllPacketswzQTY=(select AllPacketswzQTY from medicinstoreqtyprice where MSE=SetDet_MSE_ID_V);















insert into settlement_details(SetDet_Set_ID,SetDet_MSE_ID,SetDet_Store_ID,SetDet_M_ID,SetDet_Expirydate,



							   SetDet_PackageQty,SetDet_UnitQty,SetDet_AllQty_With_Unit,



                               SetDet_Settlement_PackageQty,SetDet_Settlement_UnitQty,SetDet_Settlement_AllQty_With_Unit)



						values(SetDet_Set_ID_V,SetDet_MSE_ID_V,SetDet_Store_ID_V,SetDet_M_ID_V,SetDet_Expirydate_V,



							   SetDet_PackageQty_V,SetDet_UnitQty_V,SetDet_AllQty_With_Unit_V,



                               SetDet_Settlement_PackageQty_V,SetDet_Settlement_UnitQty_V,SetDet_Settlement_AllQty_With_Unit_V);







update medicinstoreqtyprice



set QTY=SetDet_PackageQty_V,



	AllPacketswzQTY=SetDet_AllQty_With_Unit_V



where MSE=SetDet_MSE_ID_V;







update medicine



set QTY=(QTY-Old_QTY)+SetDet_PackageQty_V,



	AllPacketswzQTY=(AllPacketswzQTY-Old_AllPacketswzQTY)+SetDet_AllQty_With_Unit_V where M_ID=SetDet_M_ID_V ;







-- Albair Update 25-09



select   QTY,        AllPacketswzQTY 



into NewMedicineQty, NewAllPacketswzQTY  from medicine where M_ID=SetDet_M_ID_V ;











if( Type_V='Unit')



then



 if(NewMedicineQty = 0 or OldMedicineQty = 0)



	then



		update medicine



		set Avg_Elmonsrf_Price = Avg_Elmonsrf_Price



		where M_ID=SetDet_M_ID_V ;



  else



		update medicine



		set Avg_Elmonsrf_Price =( ((



									(OldMedicineQty * PacketsNum_V)



													* 



                                    (Avg_Elmonsrf_Price /PacketsNum_V) )



													/



                                    (NewAllPacketswzQTY) ) * PacketsNum_V )



		where M_ID=SetDet_M_ID_V ;



  end if;



else



  if(NewMedicineQty = 0 or OldMedicineQty = 0)



	then



		update medicine



		set Avg_Elmonsrf_Price = Avg_Elmonsrf_Price



		where M_ID=SetDet_M_ID_V ;



  else



		update medicine



		set Avg_Elmonsrf_Price = ((OldMedicineQty * Avg_Elmonsrf_Price )/ (NewMedicineQty) )



		where M_ID=SetDet_M_ID_V ;



  end if;



end if;



--     



    



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `settlement_insert` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `settlement_insert`(in Set_Num_V int(11),



						in Set_SerialNum_V int(11),in Set_Description_V varchar(500),



                        in Set_UserID_V int(11),out Set_ID_V int(11))
BEGIN







insert into settlement(Set_Num,Set_SerialNum,Set_Date,Set_Description,Set_UserID)



				values(Set_Num_V,Set_SerialNum_V,now(),Set_Description_V,Set_UserID_V);







select max(Set_ID) into Set_ID_V from settlement limit 1;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `statistics_customer_delegate` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `statistics_customer_delegate`()
BEGIN



select * from 



(select count(Cust_ID) as 'Active_Customers' from customers where customers_Recycle=0 and customers_visible=true) as Active_Customers,



(select count(Cust_ID) as 'countCustomers' from customers) as countCustomers,



(select case when SUM(Credit) - SUM(Debit) >0 then SUM(Credit) - SUM(Debit) else 0 end  as 'CustomerCredit' from customeraccounts ) as CustomerCredit,



(select case when SUM(Debit) - SUM(Credit) >0 then SUM(Debit) - SUM(Credit) else 0 end  as 'CustomerDebit' from customeraccounts ) as CustomerDebit,



(select count(D_ID) as 'Active_Delegate' from delegate where delegate_Recycle=0 and delegate_visible=true) as Active_Delegate,



(select case when SUM(Credit) - SUM(Debit) >0 then SUM(Credit) - SUM(Debit) else 0 end as 'DelegateCredit' from delegateaccount ) as DelegateCredit,



(select case when SUM(Debit) - SUM(Credit) >0 then SUM(Debit) - SUM(Credit) else 0 end as 'DelegateDebit' from delegateaccount ) as DelegateDebit,



(select count(D_ID) as 'countDelegate' from delegate) as countDelegate;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `TotalScreen` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `TotalScreen`(in s DATETIME ,in e DATETIME)
BEGIN







select *from(



(select IFNULL(SUM( Cash_Amount ),0)  as 'SalseCash_Amount' ,

        IFNULL(SUM( Defer_Amount ),0) as 'SalseDefer_Amount' ,

	    IFNULL(SUM( Visa_Amount ),0)  as 'SalseVisa_Amount'

from bill where TYPE='فاتوره بيع' and BillfullDateTime between s and e) as Salse,



(select IFNULL(SUM( Cash_Amount ),0)  as 'PurchaseCash_Amount' ,

        IFNULL(SUM( Defer_Amount ),0) as 'PurchaseDefer_Amount' ,

	    IFNULL(SUM( Visa_Amount ),0)  as 'PurchaseVisa_Amount'

from bill where TYPE='فاتوره شراء'  and BillfullDateTime between s and e)as Purchase,



(select IFNULL(SUM( Return_Cash_Amount ),0)  as 'RSalesCash_Amount' ,

        IFNULL(SUM( RemainValue ),0)   		 as 'RSalesDefer_Amount' ,

	    IFNULL(SUM( Return_Visa_Amount ),0)  as 'RSalesVisa_Amount'

from  returned where TYPE='فاتوره مرتجع بيع'  and BillfullDateTime between s and e ) as RSales,



(select IFNULL(SUM( Return_Cash_Amount ),0)  as 'RPurchaseCash_Amount' ,

        IFNULL(SUM( RemainValue ),0)  		 as 'RPurchaseDefer_Amount' ,

	    IFNULL(SUM( Return_Visa_Amount ),0)  as 'RPurchaseVisa_Amount'

from  returned where TYPE='فاتوره مرتجع شراء'  and BillfullDateTime between s and e ) as RPurchase,



(select IFNULL(SUM(Profit),0) as 'Profit' 

from profit_returnedprofit_frombills where InvoiceDate between s and e) as Profit

);

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `T_Conversion` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `T_Conversion`(IN FromDate DATE, IN ToDate DATE,IN Header_V VARCHAR(200))
BEGIN







select Header_V,(select Tr_Name from treasury where Tr_ID=TC_FromTreasury) as 'T_From',



(select Tr_Name from treasury where Tr_ID=TC_ToTreasury) as 'T_To',TC_Amount,TC_Notes,TC_Date,



(select Name from users where TC_UID=U_ID) as 'User'



from treasuryconversions



where DATE(TC_Date) between FromDate and ToDate;



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Update_ChequeConfirmation` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Update_ChequeConfirmation`(in Ch_ID_V int,in Ch_Num_V VARCHAR(20),in Ch_User_Confirm_V int)
BEGIN



update cheques set Ch_Num=Ch_Num_V , Ch_Date_Confirm=NOW() , Ch_User_Confirm=Ch_User_Confirm_V,Ch_Confirmed=true



where Ch_ID=Ch_ID_V;



call Insert_LastOperation(Ch_User_Confirm_V);



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Update_chequelimit` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Update_chequelimit`(in CL_Month_V DATE,in CL_Amount_V DOUBLE,in CL_User_V int, in CL_ID_V int, out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';







if not exists (select * from chequelimit where MONTH(CL_Month)=MONTH(CL_Month_V) and YEAR(CL_Month)=YEAR(CL_Month_V) and CL_ID != CL_ID_V)



then



	UPDATE chequelimit SET CL_Month=CL_Month_V,CL_Amount=CL_Amount_V,CL_User=CL_User_V where CL_ID=CL_ID_V;



	set flag :='true';



else



	set flag :='false';



end if;



call Insert_LastOperation(CL_User_V);



COMMIT;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Update_Cheques` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Update_Cheques`(in Ch_Delegate_V Varchar(200),in Ch_Num_V Varchar(20),in Ch_due_date_V DATE,in Ch_Amount_V DOUBLE,in Ch_User_V INT,in Ch_Visible_V BIT(1),in Ch_ID_V INT,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







UPDATE cheques set Ch_Num=Ch_Num_V,Ch_Delegate=Ch_Delegate_V,Ch_Date=NOW(),Ch_due_date=Ch_due_date_V,



Ch_Amount=Ch_Amount_V,Ch_User=Ch_User_V,Ch_Visible=Ch_Visible_V where Ch_ID= Ch_ID_V;







call Insert_LastOperation(Ch_User_V);



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_company` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_company`(in Name_V VARCHAR(50),in Type_V VARCHAR(20),in Case_V VARCHAR(20),in Notes_V VARCHAR(5000),



in Phone_V VARCHAR(45),in Mobile_V VARCHAR(45),in Address_V VARCHAR(100),in Mobile2_V VARCHAR(45),in Mobile3_V VARCHAR(45),in C_ID_V int,in company_visible_V BIT(1),out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';



	update company set Name=Name_V,Type=Type_V,Case1=Case_V,Notes=Notes_V,Phone=Phone_V,Mobile=Mobile_V,Mobile2=Mobile2_V,Mobile3=Mobile3_V,Address=Address_V,company_visible=company_visible_V where C_ID=C_ID_V;



	update delegate set delegate_visible=company_visible_V where CID=C_ID_V;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_customer` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_customer`(in CustomerName_V VARCHAR(45),in Parcode_V VARCHAR(45),in Phone_V VARCHAR(20),in Mobile_V VARCHAR(20),



in Email_V VARCHAR(45),in Address_V VARCHAR(500),in Notes_V VARCHAR(5000)



,in Mobile2_V VARCHAR(20),in Mobile3_V VARCHAR(20),in Fax_V VARCHAR(45),in Home_V BIT(1),



in Stopdefer_V BIT(1),in customers_visible_V BIT(1),in C_Discount_V DOUBLE,in Cust_ID_V int,in CustomerGroup_ID_V INT(11),in LimitedCredit_V DOUBLE,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update customers set CustomerName=CustomerName_V,Parcode=Parcode_V,Phone=Phone_V,Mobile=Mobile_V,



Email=Email_V,Address=Address_V,Notes=Notes_V,Mobile2=Mobile2_V,Mobile3=Mobile3_V,Fax=Fax_V,Home=Home_V



,Stopdefer=Stopdefer_V,customers_visible=customers_visible_V,C_Discount=C_Discount_V,CustomerGroup_ID=CustomerGroup_ID_V,LimitedCredit=LimitedCredit_V where Cust_ID=Cust_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_CustomerGroup` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_CustomerGroup`(in CG_Name_V VARCHAR(100),in CG_Notes_V VARCHAR(500),in CG_visible_V INT(11),in CG_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update customersgroups set CG_Name=CG_Name_V,CG_Notes=CG_Notes_V,CG_visible=CG_visible_V where CG_ID=CG_ID_V;



update customers set customers_visible=CG_visible_V where CustomerGroup_ID=CG_ID_V;















COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_delegate` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_delegate`(in Name_V VARCHAR(45),in CID_V int,in Address_V VARCHAR(500),in DelegatePhone_V VARCHAR(20)



,in DelegateMobile_V VARCHAR(20),in Notes_V VARCHAR(5000),in Mobile2_V VARCHAR(20),in Mobile3_V VARCHAR(20),in Fax_V VARCHAR(45),in delegate_visible_V BIT(1),in D_Discount_V DOUBLE,in D_ID_V int,out flag Varchar(10))
BEGIN











START TRANSACTION;



set flag :='false';







update delegate set Name=Name_V,CID=CID_V,Address=Address_V,DelegatePhone=DelegatePhone_V,



DelegateMobile=DelegateMobile_V,Notes=Notes_V,Mobile2=Mobile2_V,Mobile3=Mobile3_V,Fax=Fax_V,delegate_visible=delegate_visible_V,D_Discount=D_Discount_V where D_ID=D_ID_V;







COMMIT;



set flag :='true';







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_department` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_department`(in DepartmentsName_V VARCHAR(50),in Notes_V VARCHAR(5000),in department_visible_V INT(11),in MD_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update medicinedepartments set DepartmentsName=DepartmentsName_V,Notes=Notes_V,department_visible=department_visible_V where MD_ID=MD_ID_V;







update medicine set medicine_visible=department_visible_V where Medicine_MD_ID=MD_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_drugformula` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_drugformula`(in DrugFormula_V VARCHAR(100),in Notes_V VARCHAR(500),in DrugFormula_ID_V int,in drugformula_visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



update drugformula set DrugFormula=DrugFormula_V,Notes=Notes_V,drugformula_visible=drugformula_visible_V where DrugFormula_ID=DrugFormula_ID_V;







update medicine set medicine_visible=drugformula_visible_V where DrugFormula=DrugFormula_ID_V;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_employee` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_employee`(in Name_V VARCHAR(50),in Phone_V VARCHAR(20),



in Mobile_V VARCHAR(20),in Email_V VARCHAR(30),in Salary_V DECIMAL(12,3),in BirthDate_V DATE,



in Qualification_V VARCHAR(50),in Notes_V VARCHAR(5000),in E_ID_V int,in Emp_visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



update employee set Name=Name_V,Phone=Phone_V,Mobile=Mobile_V,Email=Email_V,



Salary=Salary_V,BirthDate=BirthDate_V,Qualification=Qualification_V,Notes=Notes_V,



Emp_visible=Emp_visible_V where E_ID=E_ID_V;







update store set store_visible=Emp_visible_V where ResponsibleName=E_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_export` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_export`(in Export_E_ID_V int,in Type_V VARCHAR(45),in Amount_V DECIMAL(12,3),in Date_V DATE



,in Description_V VARCHAR(100),in Notes_V VARCHAR(5000),in U_ID_V int,in Ex_ID_V int,out flag Varchar(10))
BEGIN







START TRANSACTION;



set flag :='false';







if(Type_V='نثريات' or Type_V='وارد' or Type_V='Import' or Type_V='Export')



then 



update export set Type=Type_V,Amount=Amount_V,Export_E_ID=NULL,Date=NOW(),Description=Description_V,



Notes=Notes_V,U_ID=U_ID_V where Ex_ID=Ex_ID_V;



else



update export set Export_E_ID=Export_E_ID_V,Type=Type_V,Amount=Amount_V,Date=NOW(),Description=Description_V,



Notes=Notes_V,U_ID=U_ID_V where Ex_ID=Ex_ID_V;



end if;



COMMIT;



set flag :='true';







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `Update_GeneralSettings` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `Update_GeneralSettings`(in GS_BarcodeType_V VARCHAR(45),in GS_BarcodePrinter_V VARCHAR(150),in GS_ReceiptPrinter_V VARCHAR(150),in GS_InvoiceSize_V VARCHAR(45),in GS_ReportPrinter_V  VARCHAR(150)



,in GS_InvNo_V VARCHAR(45),in GS_DrugName_V VARCHAR(10),in GS_Invoice_V VARCHAR(10),in GS_POS_V int,in GS_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update generalsettings set GS_BarcodeType=GS_BarcodeType_V,GS_BarcodePrinter=GS_BarcodePrinter_V,GS_ReceiptPrinter=GS_ReceiptPrinter_V,



GS_InvoiceSize=GS_InvoiceSize_V,GS_ReportPrinter=GS_ReportPrinter_V,GS_InvNo=GS_InvNo_V,GS_DrugName=GS_DrugName_V,GS_Invoice=GS_Invoice_V,GS_POS=GS_POS_V



where GS_ID=GS_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_medicine` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_medicine`(in MedicineName_V VARCHAR(100),in Parcode_V VARCHAR(45),in LatinName_V VARCHAR(45),in ChemicalName_V VARCHAR(45),in Type_V VARCHAR(45),in ActiveMaterial_V VARCHAR(70),in Medicine_MD_ID_V INT,in ReasonForUsing_V VARCHAR(150),in SideEffects_V VARCHAR(200),in MedicinePhoto_V VARCHAR(200),in Contraindications_V VARCHAR(150),in PacketsNum_V int,in Description_V VARCHAR(150),in Notes_V VARCHAR(5000),in DrugFormula_V int,in Company_ID_V int,

in Internatinal_Barcode_V VARCHAR(40),in LimitDemand_V int,in M_ID_V int,in PriceWZOUTdiscount_V DECIMAL(12,3), in ArabicName_V VARCHAR(45),in ChkDrugsTable_V BIT(1),in medicine_visible_V BIT(1),in M_Discount_V DOUBLE,in Category_V varchar(20), in LimitInv_V INT(11),in qr_code_V VARCHAR(250),in tax_per_V DOUBLE,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



update medicine set MedicineName=MedicineName_V,Parcode=Parcode_V,LatinName=LatinName_V,

ChemicalName=ChemicalName_V,Type=Type_V,ActiveMaterial=ActiveMaterial_V,Medicine_MD_ID=Medicine_MD_ID_V,ReasonForUsing=ReasonForUsing_V

,SideEffects=SideEffects_V,MedicinePhoto=MedicinePhoto_V,Contraindications=Contraindications_V

,PacketsNum=PacketsNum_V,Description=Description_V,Notes=Notes_V,PriceWZOUTdiscount=PriceWZOUTdiscount_V,DrugFormula=DrugFormula_V,Company_ID=Company_ID_V,

Internatinal_Barcode=Internatinal_Barcode_V,LimitDemand=LimitDemand_V,AllPacketswzQTY=( case when AllPacketswzQTY<0 then 0 else  AllPacketswzQTY end),

ArabicName=ArabicName_V,ChkDrugsTable=ChkDrugsTable_V,medicine_visible=medicine_visible_V,M_Discount=M_Discount_V,

Category=Category_V,LimitInv=LimitInv_V,qr_code=qr_code_V,tax_per=tax_per_V where M_ID=M_ID_V;



update medicinstoreqtyprice set AllPacketswzQTY=( case when QTY=0 then 0 else  AllPacketswzQTY end) where M_ID=M_ID_V;



COMMIT;

set flag :='true';

END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_medicinstoreqtyprice_store` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_medicinstoreqtyprice_store`(in S_ID_V int,in MSE_V int,out flag Varchar(10))
BEGIN



declare M_ID_V int default 0;



declare FS_ID_V int default 0;



declare QTY_V int default 0;



declare Pricewzdiscount_V double default 0;



declare Pricewzoutdiscount_V double default 0;



declare Expirydate_V date;



declare AllPacketswzQTY_V int default 0;







declare MSE_New int default 0;







START TRANSACTION;



set flag :='false';







select M_ID,S_ID,QTY,Pricewzdiscount,Pricewzoutdiscount,Expirydate,AllPacketswzQTY into



 M_ID_V,FS_ID_V,QTY_V,Pricewzdiscount_V,Pricewzoutdiscount_V,Expirydate_V,AllPacketswzQTY_V from medicinstoreqtyprice where MSE=MSE_V;











insert into convert_store_expired (CSE_FromStore,CSE_ToStore,CSE_MedicienID,CSE_Qty,CSE_Date,CSE_ExDate,CSE_Pricewzdiscount,CSE_Pricewzoutdiscount) 



values 



(FS_ID_V,S_ID_V,M_ID_V,QTY_V,now(),Expirydate_V,Pricewzdiscount_V,Pricewzoutdiscount_V);











if exists ( select MSE from medicinstoreqtyprice where S_ID=S_ID_V and M_ID=M_ID_V and YEAR(Expirydate_V)=YEAR(Expirydate) and MONTH(Expirydate_V)=MONTH(Expirydate))



then



	select MSE into MSE_New from medicinstoreqtyprice where S_ID=S_ID_V and M_ID=M_ID_V and YEAR(Expirydate_V)=YEAR(Expirydate) and MONTH(Expirydate_V)=MONTH(Expirydate);



	



	update medicinstoreqtyprice mqc,medicine m set



	mqc.QTY= case when m.Type='Unit' then ((mqc.AllPacketswzQTY + AllPacketswzQTY_V) DIV m.PacketsNum) else mqc.QTY+QTY_V end,



	mqc.AllPacketswzQTY=case when m.Type='Unit' then (mqc.AllPacketswzQTY+ AllPacketswzQTY_V) else mqc.AllPacketswzQTY end 



	where MSE=MSE_New and mqc.M_ID=m.M_ID;







	delete from medicinstoreqtyprice where MSE=MSE_V;







else



	update medicinstoreqtyprice set S_ID=S_ID_V where MSE=MSE_V;



end if;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_Pharmacies` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_Pharmacies`(in Pharmacies_Name_V VARCHAR(100),in Pharmacies_Mobile1_V VARCHAR(20)



,in Pharmacies_Mobile2_V VARCHAR(20),in Pharmacies_Mobile3_V VARCHAR(20),in Pharmacies_Phone_V VARCHAR(20)



,in Pharmacies_Fax_V VARCHAR(30),in Pharmacies_Address_V VARCHAR(500),in Pharmacies_Notes_V VARCHAR(500),



in Pharmacies_Status_V BIT(1),in Pharmacies_id_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



update pharmacies set Pharmacies_Name=Pharmacies_Name_V,Pharmacies_Mobile1=Pharmacies_Mobile1_V,



Pharmacies_Mobile2=Pharmacies_Mobile2_V,Pharmacies_Mobile3=Pharmacies_Mobile3_V,Pharmacies_Phone=Pharmacies_Phone_V



,Pharmacies_Fax=Pharmacies_Fax_V,Pharmacies_Address=Pharmacies_Address_V,Pharmacies_Notes=Pharmacies_Notes_V,



Pharmacies_Status=Pharmacies_Status_V



where Pharmacies_id=Pharmacies_id_V  and Pharmacies_Recycle!=2;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_pharmacy_data` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_pharmacy_data`(in PharmacyName_V VARCHAR(45),in OwnerName_V VARCHAR(45),in Phone_V VARCHAR(20)



,in Mobile_V VARCHAR(20),in Address_V  VARCHAR(500)



,in Fax_V VARCHAR(60),in EMail_V VARCHAR(45),in Logo_V VARCHAR(200),in Notes_V VARCHAR(5000),in Mobile2_V VARCHAR(20)



,in Mobile3_V VARCHAR(20),in Footer_V VARCHAR(50),in logoReciept_V VARCHAR(200)



,in ChkUser_V BIT(1),in ChkRecetPrint_V BIT(1),in logoRecieptBLOB_V LONGBLOB,in LogoBLOB_V LONGBLOB,in P_ID_V int,out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update pharmacy set PharmacyName=PharmacyName_V,OwnerName=OwnerName_V,Phone=Phone_V,



Mobile=Mobile_V,Address=Address_V,Fax=Fax_V,EMail=EMail_V,Logo=Logo_V,Notes=Notes_V,Mobile2=Mobile2_V,



Mobile3=Mobile3_V,Footer=Footer_V,logoReciept=logoReciept_V,ChkUser=ChkUser_V,ChkRecetPrint=ChkRecetPrint_V,



logoRecieptBLOB=logoRecieptBLOB_V, LogoBLOB=LogoBLOB_V



where P_ID=P_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_pointofsale` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_pointofsale`(in pointofsale_Name_V VARCHAR(100),



in pointofsale_Notes_V VARCHAR(500),in pointofsale_Status_V BIT(1), in pointofsale_id_V INT(11),in pointofsale_StoreID_V INT(11), out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update pointofsale set pointofsale_Name=pointofsale_Name_V,pointofsale_Notes=pointofsale_Notes_V,



pointofsale_Status=pointofsale_Status_V,pointofsale_StoreID=pointofsale_StoreID_V



where pointofsale_id=pointofsale_id_V;



update users set users_visible=pointofsale_Status_V where POS=pointofsale_id_V;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_purchase_bill_order_footer` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_purchase_bill_order_footer`(in Total_V DECIMAL(30,3),



in Delegate_ID_V INT(11),in User_ID_V INT(11),in Customer_Bill_Number_V VARCHAR(45),



in Purchase_Bill_Order_Num_V INT(11),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';



update purchase_bill_order set Total=Total_V,Delegate_ID=Delegate_ID_V,User_ID=User_ID_V,



Customer_Bill_Number=Customer_Bill_Number_V



where Purchase_Bill_Order_Num=Purchase_Bill_Order_Num_V;



COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_purchase_bill_order_items` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_purchase_bill_order_items`(in Purchase_Bill_Order_Items_ID_V INT(11),in Drug_ID_V  INT(11)



,in Qty_V  INT(11),in S_ID_V  INT(11),



in S_Place_V VARCHAR(45),in S_Shelf_V VARCHAR(45),in Expiration_Date_V DATE



,in PurshasePriceWZDiscount_V DECIMAL(30,3),in PurshasePriceWZOUTDiscount_V DECIMAL(30,3),



in Discount_Cash_V DECIMAL(30,3),in Tax_Cash_V DECIMAL(30,3),in TaxPer_V DECIMAL(12,3),



in DisPer_V DECIMAL(12,3),in PharWithouttax_V DECIMAL(12,3),in PharmaciestPrice_V DECIMAL(12,3),in Total_V DECIMAL(12,3),out flag Varchar(10))
BEGIN



declare BID_V int default 0;



START TRANSACTION;







update purchase_bill_order_items set Drug_ID=Drug_ID_V,Qty=Qty_V,S_ID=S_ID_V,S_Place=S_Place_V,



S_Shelf=S_Shelf_V,Expiration_Date=Expiration_Date_V,PurshasePriceWZDiscount=PurshasePriceWZDiscount_V



,PurshasePriceWZOUTDiscount=PurshasePriceWZOUTDiscount_V,Discount_Cash=Discount_Cash_V,Tax_Cash=Tax_Cash_V



,TaxPer=TaxPer_V,DisPer=DisPer_V,PharWithouttax=PharWithouttax_V,



PharmaciestPrice=PharmaciestPrice_V,Total=Total_V



where Purchase_Bill_Order_Items_ID=Purchase_Bill_Order_Items_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_session` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_session`(IN old_session_id INT(11), OUT flag VARCHAR(20))
BEGIN

declare session_user_id_v int default -1;

START TRANSACTION;
set flag :='false';

SELECT session_user_id INTO session_user_id_v FROM sessions WHERE session_id=old_session_id;

delete from sessions where session_id=old_session_id;

INSERT INTO sessions (session_user_id,session_date) VALUES (session_user_id_v,NOW());

UPDATE sessions_tabs SET st_session_id = (select max(session_id) from sessions)
where st_session_id=old_session_id;

UPDATE sessions_bill
SET sb_session_id  = (select max(session_id) from sessions)
WHERE sb_session_id=old_session_id;


UPDATE sessions_returned
SET sr_session_id  = (select max(session_id) from sessions)
WHERE sr_session_id=old_session_id;

select max(session_id) as session_id_v from sessions;

COMMIT;
set flag :='true';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_store` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_store`(in StoreName_V VARCHAR(50),in ResponsibleName_V INT(11),in Type_V VARCHAR(20)



,in Phone_V VARCHAR(20),in Mobile_V VARCHAR(20),in Notes_V VARCHAR(5000),in Expired_V VARCHAR(5),in Mobile2_V VARCHAR(20)



,in Mobile3_V VARCHAR(20),in Fax_V VARCHAR(45),in SalePoint_V BIT(1),in SDefault_V BIT(1),in S_ID_V int,in store_visible_V BIT(1),out flag Varchar(10))
BEGIN



START TRANSACTION;



set flag :='false';







update store set StoreName=StoreName_V,Expired=Expired_V,ResponsibleName=ResponsibleName_V,Type=Type_V,



Phone=Phone_V,Mobile=Mobile_V,Notes=Notes_V,Mobile2=Mobile2_V,Mobile3=Mobile3_V,Fax=Fax_V,SalePoint=SalePoint_V,SDefault=SDefault_V,



store_visible=store_visible_V where S_ID=S_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_users` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_users`(in Name_V VARCHAR(45),



in users_visible_V BIT(1),in POS_V INT(11),in Password_V VARCHAR(45),



in UG_ID_V int,out flag Varchar(10),in U_ID_V int)
BEGIN



START TRANSACTION;



set flag :='false';







update users set Name=Name_V,Password=Password_V,UG_ID=UG_ID_V,



users_visible=users_visible_V,POS=POS_V



 where U_ID=U_ID_V;







COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_user_group` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = '' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_user_group`(in Group_Name_V VARCHAR(100),in Notes_V VARCHAR(500),in checkBoxXPharmrcyData_V BIT(1),in checkBoxXPharmrcyDataAdd_V BIT(1),in checkBoxXEmployee_V BIT(1),in checkBoxXEmployeeAdd_V BIT(1),in checkBoxXEmployeeUpdate_V BIT(1),in checkBoxXUsers_V BIT(1),in checkBoxXUsersAdd_V BIT(1),in checkBoxXUsersUpdate_V BIT(1),



in checkBoxXReopen_V BIT(1),in checkBoxXBackup_V BIT(1),in checkBoxXRestore_V BIT(1),in checkBoxXNotes_V BIT(1),in checkBoxXExit_V BIT(1),in checkBoxXStore_V BIT(1),in checkBoxXStoreAdd_V BIT(1),in checkBoxXStoreUpdate_V BIT(1),in checkBoxXDept_V BIT(1),in checkBoxXDeptAdd_V BIT(1),in checkBoxXDeptUpdate_V BIT(1),in checkBoxXMedicine_V BIT(1),in checkBoxXMedicineAdd_V BIT(1),in checkBoxXMedicineUpdate_V BIT(1),



in checkBoxXExpiredReport_V BIT(1),in checkBoxXExportandEmportReport_V BIT(1),in checkBoxXAlternativesReport_V BIT(1),in checkBoxXExportEmployeeReport_V BIT(1),in checkBoxXCurrentMedicineReport_V BIT(1),in checkBoxXExpiredMedicineReport_V BIT(1),in checkBoxXCreditReport_V BIT(1),in checkBoxXDebitReport_V BIT(1),



in checkBoxXBillReport_V BIT(1),in checkBoxXCustomers_V BIT(1),in checkBoxXCustomersAdd_V BIT(1),in checkBoxXCustomersUpdate_V BIT(1),in checkBoxXCompany_V BIT(1),in checkBoxXCompanyAdd_V BIT(1),in checkBoxXCompanyUpdate_V BIT(1),in checkBoxXDelegate_V BIT(1),in checkBoxXDelegateAdd_V BIT(1),



in checkBoxXDelegateUpdate_V BIT(1),in checkBoxXAlternatives_V BIT(1),in checkBoxXAlternativesAdd_V BIT(1),in checkBoxXAccounts_V BIT(1),in checkBoxXAccountsSave_V BIT(1),in checkBoxXBuyBill_V BIT(1),in checkBoxXBuyBillAdd_V BIT(1),in checkBoxXBuyBillPrint_V BIT(1),in checkBoxXSaleBill_V BIT(1),in checkBoxXSaleBillAdd_V BIT(1),



in checkBoxXSaleBillPrint_V BIT(1),in checkBoxXBuyReturnedBill_V BIT(1),in checkBoxXBuyReturnedBillAdd_V BIT(1),in checkBoxXBuyReturnedBillPrint_V BIT(1),in checkBoxXSaleReturnedBill_V BIT(1),in checkBoxXSaleReturnedBillAdd_V BIT(1),in checkBoxXSaleReturnedBillPrint_V BIT(1),in checkBoxXExportImport_V BIT(1),in checkBoxXExportImportSave_V BIT(1),in checkBoxXExportImportUpdate_V BIT(1),



in checkBoxXEmployeeReport_V BIT(1),in checkBoxXStoreResponsibleReport_V BIT(1),in checkBoxXDeptReport_V BIT(1),in checkBoxXCompanyReport_V BIT(1),in checkBoxXDelegateReport_V BIT(1),in checkBoxXCustomerReport_V BIT(1),in checkBoxXMedicineReport_V BIT(1),in checkBoxXHalekBill_V BIT(1),in checkBoxXHalekBillSave_V BIT(1),



in checkBoxXMinimumPrice_V BIT(1),in checkBoxXMinimumPricePrint_V BIT(1),in checkBoxXMovementReport_V BIT(1),in checkBoxXMoneyReport_V BIT(1),in checkBoxXBuyBillPrice_V BIT(1),in checkBoxXBuyBillDiscount_V BIT(1),in checkBoxXAsh3arat_V BIT(1),in checkBoxXAsh3aratSave_V BIT(1),



in checkBoxXDosageForm_V BIT(1),in checkBoxXDosageFormAdd_V BIT(1),in checkBoxXDosageFormUpdate_V BIT(1),in checkBoxXSearching_V BIT(1),in checkBoxXParentReport_V BIT(1),in checkBoxXExpiredPeriodReport_V BIT(1),in checkBoxXEmployeeDelete_V BIT(1),in checkBoxXUsersDelete_V BIT(1),in checkBoxXStoreDelete_V BIT(1),in checkBoxXDosageFormDelete_V BIT(1),in checkBoxXDeptDelete_V BIT(1),in checkBoxXCustomersDelete_V BIT(1),in checkBoxXCompanyDelete_V BIT(1),in checkBoxXDelegateDelete_V BIT(1),in checkBoxXExportImportDelete_V BIT(1),in checkBoxXDelegateAccount_V BIT(1),in checkBoxXDelegateAccountSave_V BIT(1),in checkBoxXDailySales_V BIT(1),in checkBoxXTotalSales_V BIT(1),in checkBoxXTotalPur_V BIT(1),in checkBoxXFiles_V BIT(1),in checkBoxXVideo_V BIT(1),in checkBoxXContactUs_V BIT(1),in checkBoxXSupport_V BIT(1),in checkBoxXConvertExpiredToStore_V BIT(1),in checkBoxXPurOrder_V BIT(1),in checkBoxXPurOrderSave_V BIT(1),in checkBoxXDeliverOrder_V BIT(1),in checkBoxXDeliverOrderSave_V BIT(1),in checkBoxXUserGroup_V BIT(1),in checkBoxXUserGroupSave_V BIT(1),in checkBoxXUserGroupUpdate_V BIT(1),in checkBoxXUserGroupDelete_V BIT(1),in checkBoxXDatabaseSetting_V BIT(1),



in checkBoxXAllPurReport_V BIT(1),in checkBoxXAllSalesReport_V BIT(1),in checkBoxXTreasury_V BIT(1),in checkBoxXStagnant_V BIT(1),in checkBoxXWeak_V BIT(1),in checkBoxXDevicesSetting_V BIT(1),in checkBoxXCurrencySettings_V BIT(1),in User_Group_ID_V int,out flag Varchar(10))
BEGIN











START TRANSACTION;



set flag :='false';



update user_group set Group_Name=Group_Name_V,Notes=Notes_V,checkBoxXPharmrcyData=checkBoxXPharmrcyData_V,checkBoxXPharmrcyDataAdd=checkBoxXPharmrcyDataAdd_V,checkBoxXEmployee=checkBoxXEmployee_V,checkBoxXEmployeeAdd=checkBoxXEmployeeAdd_V,checkBoxXEmployeeUpdate=checkBoxXEmployeeUpdate_V,checkBoxXUsers=checkBoxXUsers_V,checkBoxXUsersAdd=checkBoxXUsersAdd_V,checkBoxXUsersUpdate=checkBoxXUsersUpdate_V,



checkBoxXReopen=checkBoxXReopen_V,checkBoxXBackup=checkBoxXBackup_V,checkBoxXRestore=checkBoxXRestore_V,checkBoxXNotes=checkBoxXNotes_V,checkBoxXExit=checkBoxXExit_V,checkBoxXStore=checkBoxXStore_V,checkBoxXStoreAdd=checkBoxXStoreAdd_V,checkBoxXStoreUpdate=checkBoxXStoreUpdate_V,checkBoxXDept=checkBoxXDept_V,checkBoxXDeptAdd=checkBoxXDeptAdd_V,checkBoxXDeptUpdate=checkBoxXDeptUpdate_V,checkBoxXMedicine=checkBoxXMedicine_V,checkBoxXMedicineAdd=checkBoxXMedicineAdd_V,checkBoxXMedicineUpdate=checkBoxXMedicineUpdate_V,



checkBoxXExpiredReport=checkBoxXExpiredReport_V,checkBoxXExportandEmportReport=checkBoxXExportandEmportReport_V,checkBoxXAlternativesReport=checkBoxXAlternativesReport_V,checkBoxXExportEmployeeReport=checkBoxXExportEmployeeReport_V,checkBoxXCurrentMedicineReport=checkBoxXCurrentMedicineReport_V,checkBoxXExpiredMedicineReport=checkBoxXExpiredMedicineReport_V,checkBoxXCreditReport=checkBoxXCreditReport_V,checkBoxXDebitReport=checkBoxXDebitReport_V,



checkBoxXBillReport=checkBoxXBillReport_V,checkBoxXCustomers=checkBoxXCustomers_V,checkBoxXCustomersAdd=checkBoxXCustomersAdd_V,checkBoxXCustomersUpdate=checkBoxXCustomersUpdate_V,checkBoxXCompany=checkBoxXCompany_V,checkBoxXCompanyAdd=checkBoxXCompanyAdd_V,checkBoxXCompanyUpdate=checkBoxXCompanyUpdate_V,checkBoxXDelegate=checkBoxXDelegate_V,checkBoxXDelegateAdd=checkBoxXDelegateAdd_V,



checkBoxXDelegateUpdate=checkBoxXDelegateUpdate_V,checkBoxXAlternatives=checkBoxXAlternatives_V,checkBoxXAlternativesAdd=checkBoxXAlternativesAdd_V,checkBoxXAccounts=checkBoxXAccounts_V,checkBoxXAccountsSave=checkBoxXAccountsSave_V,checkBoxXBuyBill=checkBoxXBuyBill_V,checkBoxXBuyBillAdd=checkBoxXBuyBillAdd_V,checkBoxXBuyBillPrint=checkBoxXBuyBillPrint_V,checkBoxXSaleBill=checkBoxXSaleBill_V,checkBoxXSaleBillAdd=checkBoxXSaleBillAdd_V,



checkBoxXSaleBillPrint=checkBoxXSaleBillPrint_V,checkBoxXBuyReturnedBill=checkBoxXBuyReturnedBill_V,checkBoxXBuyReturnedBillAdd=checkBoxXBuyReturnedBillAdd_V,checkBoxXBuyReturnedBillPrint=checkBoxXBuyReturnedBillPrint_V,checkBoxXSaleReturnedBill=checkBoxXSaleReturnedBill_V,checkBoxXSaleReturnedBillAdd=checkBoxXSaleReturnedBillAdd_V,checkBoxXSaleReturnedBillPrint=checkBoxXSaleReturnedBillPrint_V,checkBoxXExportImport=checkBoxXExportImport_V,checkBoxXExportImportSave=checkBoxXExportImportSave_V,checkBoxXExportImportUpdate=checkBoxXExportImportUpdate_V,



checkBoxXEmployeeReport=checkBoxXEmployeeReport_V,checkBoxXStoreResponsibleReport=checkBoxXStoreResponsibleReport_V,checkBoxXDeptReport=checkBoxXDeptReport_V,checkBoxXCompanyReport=checkBoxXCompanyReport_V,checkBoxXDelegateReport=checkBoxXDelegateReport_V,checkBoxXCustomerReport=checkBoxXCustomerReport_V,checkBoxXMedicineReport=checkBoxXMedicineReport_V,



checkBoxXHalekBill=checkBoxXHalekBill_V,checkBoxXHalekBillSave=checkBoxXHalekBillSave_V,



checkBoxXMinimumPrice=checkBoxXMinimumPrice_V,checkBoxXMinimumPricePrint=checkBoxXMinimumPricePrint_V,checkBoxXMovementReport=checkBoxXMovementReport_V,checkBoxXMoneyReport=checkBoxXMoneyReport_V,checkBoxXBuyBillPrice=checkBoxXBuyBillPrice_V,checkBoxXBuyBillDiscount=checkBoxXBuyBillDiscount_V,checkBoxXAsh3arat=checkBoxXAsh3arat_V,checkBoxXAsh3aratSave=checkBoxXAsh3aratSave_V,



checkBoxXDosageForm=checkBoxXDosageForm_V,checkBoxXDosageFormAdd=checkBoxXDosageFormAdd_V,checkBoxXDosageFormUpdate=checkBoxXDosageFormUpdate_V,checkBoxXSearching=checkBoxXSearching_V,checkBoxXParentReport=checkBoxXParentReport_V,checkBoxXExpiredPeriodReport=checkBoxXExpiredPeriodReport_V,checkBoxXEmployeeDelete=checkBoxXEmployeeDelete_V,checkBoxXUsersDelete=checkBoxXUsersDelete_V,checkBoxXStoreDelete=checkBoxXStoreDelete_V,checkBoxXDosageFormDelete=checkBoxXDosageFormDelete_V,checkBoxXDeptDelete=checkBoxXDeptDelete_V,checkBoxXCustomersDelete=checkBoxXCustomersDelete_V,checkBoxXCompanyDelete=checkBoxXCompanyDelete_V,checkBoxXDelegateDelete=checkBoxXDelegateDelete_V,checkBoxXExportImportDelete=checkBoxXExportImportDelete_V,checkBoxXDelegateAccount=checkBoxXDelegateAccount_V,checkBoxXDelegateAccountSave=checkBoxXDelegateAccountSave_V,checkBoxXDailySales=checkBoxXDailySales_V,checkBoxXTotalSales=checkBoxXTotalSales_V,checkBoxXTotalPur=checkBoxXTotalPur_V,checkBoxXFiles=checkBoxXFiles_V,checkBoxXVideo=checkBoxXVideo_V,checkBoxXContactUs=checkBoxXContactUs_V,checkBoxXSupport=checkBoxXSupport_V,checkBoxXConvertExpiredToStore=checkBoxXConvertExpiredToStore_V,



checkBoxXPurOrder=checkBoxXPurOrder_V,checkBoxXPurOrderSave=checkBoxXPurOrderSave_V,checkBoxXDeliverOrder=checkBoxXDeliverOrder_V,



checkBoxXDeliverOrderSave=checkBoxXDeliverOrderSave_V,checkBoxXUserGroup=checkBoxXUserGroup_V,checkBoxXUserGroupSave=checkBoxXUserGroupSave_V,checkBoxXUserGroupUpdate=checkBoxXUserGroupUpdate_V,checkBoxXUserGroupDelete=checkBoxXUserGroupDelete_V,checkBoxXDatabaseSetting=checkBoxXDatabaseSetting_V,



checkBoxXAllPurReport=checkBoxXAllPurReport_V,checkBoxXAllSalesReport=checkBoxXAllSalesReport_V,checkBoxXTreasury=checkBoxXTreasury_V,checkBoxXStagnant=checkBoxXStagnant_V,checkBoxXWeak=checkBoxXWeak_V,checkBoxXDevicesSetting=checkBoxXDevicesSetting_V,checkBoxXCurrencySettings=checkBoxXCurrencySettings_V where User_Group_ID=User_Group_ID_V;











COMMIT;



set flag :='true';



END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `usersales_30days` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8 */ ;
/*!50003 SET character_set_results = utf8 */ ;
/*!50003 SET collation_connection  = utf8_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `usersales_30days`()
BEGIN







select ifnull( SUM(case when BaidType='نقدى' then AmountValue else PaidValue end),0) -



ifnull((select ifnull(SUM(case when BaidType='نقدى' then AmountValue else PaidValue end),0) as 'Amount'



from returned ret where TYPE='فاتوره مرتجع بيع' and BillfullDateTime between subDate(NOW(),Interval 30 Day) and NOW() and ret.U_ID = bll.User_ID group by U_ID),0) as RSales



,usr.Name



from



bill bll , users usr



where  TYPE='فاتوره بيع'  and BillfullDateTime between subDate(NOW(),Interval 30 Day) and NOW() and usr.U_ID =User_ID  group by User_ID;







END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `cashsum`
--

/*!50001 DROP VIEW IF EXISTS `cashsum`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `cashsum` AS select ifnull(`bill`.`Total`,0) AS `Total`,ifnull(`bill`.`Dis`,0) AS `Dis`,ifnull(`bill`.`PaidValue`,0) AS `AmountValue`,ifnull(`bill`.`BillDate`,'') AS `BillDate`,ifnull(`bill`.`User_ID`,'') AS `User_ID`,`bill`.`POS` AS `POS`,`bill`.`Cash_Chk` AS `Cash_Chk`,`bill`.`Defer_Chk` AS `Defer_Chk`,`bill`.`Visa_Chk` AS `Visa_Chk`,`bill`.`Cash_Amount` AS `Cash_Amount`,`bill`.`Visa_Amount` AS `Visa_Amount`,`bill`.`Defer_Amount` AS `Defer_Amount` from `bill` where (((`bill`.`Cash_Chk` = 1) or (`bill`.`Visa_Chk` = 1)) and (`bill`.`TYPE` = _utf8'فاتوره بيع')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `cashsum_returns`
--

/*!50001 DROP VIEW IF EXISTS `cashsum_returns`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `cashsum_returns` AS select ifnull(`returned`.`AmountValue`,0) AS `Total`,0 AS `Dis`,ifnull(`returned`.`AmountValue`,0) AS `AmountValue`,ifnull(`returned`.`BillfullDateTime`,'') AS `BillDate`,ifnull(`returned`.`U_ID`,'') AS `User_ID`,`returned`.`Return_Cash_Amount` AS `Return_Cash_Amount`,`returned`.`Return_Visa_Amount` AS `Return_Visa_Amount` from `returned` where (((ifnull(`returned`.`Return_Cash_Amount`,0) > 0) or (ifnull(`returned`.`Return_Visa_Amount`,0) > 0)) and (`returned`.`TYPE` = _utf8'فاتوره مرتجع بيع')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `cashsumpurchase`
--

/*!50001 DROP VIEW IF EXISTS `cashsumpurchase`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `cashsumpurchase` AS select `bill`.`Total` AS `Total`,`bill`.`Dis` AS `Dis`,`bill`.`AmountValue` AS `AmountValue`,`bill`.`BillDate` AS `BillDate`,`bill`.`User_ID` AS `User_ID`,`bill`.`POS` AS `POS`,`bill`.`Cash_Chk` AS `Cash_Chk`,`bill`.`Defer_Chk` AS `Defer_Chk`,`bill`.`Visa_Chk` AS `Visa_Chk`,`bill`.`Cash_Amount` AS `Cash_Amount`,`bill`.`Visa_Amount` AS `Visa_Amount`,`bill`.`Defer_Amount` AS `Defer_Amount` from `bill` where ((`bill`.`Defer_Chk` = 1) and (`bill`.`TYPE` = _utf8'فاتوره شراء')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `debitsum`
--

/*!50001 DROP VIEW IF EXISTS `debitsum`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `debitsum` AS select `bill`.`Total` AS `Total`,`bill`.`Dis` AS `Dis`,`bill`.`PaidValue` AS `PaidValue`,`bill`.`RemainValue` AS `RemainValue`,`bill`.`BillDate` AS `BillDate`,`bill`.`User_ID` AS `User_ID`,`bill`.`POS` AS `POS`,`bill`.`Cash_Chk` AS `Cash_Chk`,`bill`.`Defer_Chk` AS `Defer_Chk`,`bill`.`Visa_Chk` AS `Visa_Chk`,`bill`.`Cash_Amount` AS `Cash_Amount`,`bill`.`Visa_Amount` AS `Visa_Amount`,`bill`.`Defer_Amount` AS `Defer_Amount` from `bill` where ((`bill`.`Defer_Chk` = 1) and (`bill`.`TYPE` = _utf8'فاتوره بيع')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `debitsum_returns`
--

/*!50001 DROP VIEW IF EXISTS `debitsum_returns`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `debitsum_returns` AS select `returned`.`RemainValue` AS `Total`,0 AS `Dis`,`returned`.`PaidValue` AS `PaidValue`,`returned`.`RemainValue` AS `RemainValue`,`returned`.`BillfullDateTime` AS `BillDate`,`returned`.`U_ID` AS `User_ID` from `returned` where ((ifnull(`returned`.`RemainValue`,0) > 0) and (`returned`.`TYPE` = _utf8'فاتوره مرتجع بيع')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `debitsumpurchase`
--

/*!50001 DROP VIEW IF EXISTS `debitsumpurchase`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `debitsumpurchase` AS select `bill`.`Total` AS `Total`,`bill`.`Dis` AS `Dis`,`bill`.`PaidValue` AS `PaidValue`,`bill`.`RemainValue` AS `RemainValue`,`bill`.`BillDate` AS `BillDate`,`bill`.`User_ID` AS `User_ID`,`bill`.`POS` AS `POS`,`bill`.`Cash_Chk` AS `Cash_Chk`,`bill`.`Defer_Chk` AS `Defer_Chk`,`bill`.`Visa_Chk` AS `Visa_Chk`,`bill`.`Cash_Amount` AS `Cash_Amount`,`bill`.`Visa_Amount` AS `Visa_Amount`,`bill`.`Defer_Amount` AS `Defer_Amount` from `bill` where ((`bill`.`Defer_Chk` = 1) and (`bill`.`TYPE` = _utf8'فاتوره شراء')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `get_allbuttons`
--

/*!50001 DROP VIEW IF EXISTS `get_allbuttons`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `get_allbuttons` AS select `forms`.`Forms_ID` AS `Forms_ID`,`forms`.`FormArabicName` AS `FormArabicName`,`forms`.`FormEnglishName` AS `FormEnglishName`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Open') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Open`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Save') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Save`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Update') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Update`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Delete') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Delete`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Barcode') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Barcode`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Deliver') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Deliver`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'ExportExcel') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `ExportExcel`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Print') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Print`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Show') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Show`,(select `formbuttons`.`Button_Activity` AS `Button_Activity` from `formbuttons` where ((`formbuttons`.`Button_Activity` = _utf8'Transfer') and (`forms`.`Forms_ID` = `formbuttons`.`FormID`))) AS `Transfer` from `forms` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `get_buttons_permissions`
--

/*!50001 DROP VIEW IF EXISTS `get_buttons_permissions`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `get_buttons_permissions` AS select `gp`.`Check` AS `Check`,`fb`.`Button_Name` AS `Button_Name`,`frm`.`Form_Name` AS `Form_Name`,`us`.`U_ID` AS `U_ID` from (((`formbuttons` `fb` join `group_permission` `gp`) join `users` `us`) join `forms` `frm`) where ((`gp`.`Formbutton` = `fb`.`FormButtons_ID`) and (`gp`.`groupid` = `us`.`UG_ID`) and (`frm`.`Forms_ID` = `fb`.`FormID`) and (`fb`.`Button_Activity` <> _utf8'Open')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `getbuyinvoices`
--

/*!50001 DROP VIEW IF EXISTS `getbuyinvoices`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `getbuyinvoices` AS select ifnull(`bill`.`TYPE`,'') AS `TYPE`,ifnull(`bill`.`Bill_Num`,'') AS `BillNum`,ifnull(`bill`.`BaidType`,'') AS `BaidType`,ifnull(`bill`.`AmountValue`,'') AS `AmountValue`,ifnull(`bill`.`BillfullDateTime`,`bill`.`BillDate`) AS `BillDate`,ifnull(`bill`.`Dis`,0) AS `Dis`,ifnull(`bill`.`Total`,0) AS `Total`,ifnull(`bill`.`User_ID`,'') AS `User_ID`,ifnull((select `customers`.`CustomerName` AS `CustomerName` from `customers` where (`customers`.`Cust_ID` = `bill`.`Bill_Cust_ID`)),'') AS `CName`,ifnull(`bill`.`Cash_Amount`,0) AS `Cash_Amount`,ifnull(`bill`.`Visa_Amount`,0) AS `Visa_Amount`,ifnull(`bill`.`Defer_Amount`,0) AS `Defer_Amount`,ifnull(`bill`.`Cash_Chk`,0) AS `Cash_Chk`,ifnull(`bill`.`Defer_Chk`,0) AS `Defer_Chk`,ifnull(`bill`.`Visa_Chk`,0) AS `Visa_Chk` from `bill` where (`bill`.`TYPE` = _utf8'فاتوره بيع') union all select ifnull(`returned`.`TYPE`,'') AS `TYPE`,ifnull(`returned`.`Num`,'') AS `BillNum`,ifnull(`returned`.`BaidType`,'') AS `BaidType`,ifnull(`returned`.`AmountValue`,0) AS `AmountValue`,ifnull(`returned`.`BillfullDateTime`,`returned`.`BillDate`) AS `BillDate`,0 AS `Dis`,ifnull(`returned`.`AmountValue`,0) AS `Total`,ifnull(`returned`.`U_ID`,'') AS `User_ID`,ifnull((select `customers`.`CustomerName` AS `CustomerName` from `customers` where (`customers`.`Cust_ID` = `returned`.`Bill_Cust_ID`)),'') AS `CName`,ifnull(`returned`.`Return_Cash_Amount`,0) AS `Cash_Amount`,ifnull(`returned`.`Return_Visa_Amount`,0) AS `Visa_Amount`,ifnull(`returned`.`RemainValue`,0) AS `Defer_Amount`,(case when (ifnull(`returned`.`Return_Cash_Amount`,0) > 0) then 1 else 0 end) AS `Cash_Chk`,(case when (ifnull(`returned`.`RemainValue`,0) > 0) then 1 else 0 end) AS `Defer_Chk`,(case when (ifnull(`returned`.`Return_Visa_Amount`,0) > 0) then 1 else 0 end) AS `Visa_Chk` from `returned` where (`returned`.`TYPE` = 'فاتوره مرتجع بيع') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `getpurchaseinvoice`
--

/*!50001 DROP VIEW IF EXISTS `getpurchaseinvoice`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `getpurchaseinvoice` AS select ifnull(`bill`.`TYPE`,'') AS `TYPE`,ifnull(`bill`.`Bill_Num`,'') AS `BillNum`,ifnull(`bill`.`BaidType`,'') AS `BaidType`,ifnull(`bill`.`AmountValue`,0) AS `AmountValue`,ifnull(`bill`.`BillfullDateTime`,`bill`.`BillDate`) AS `BillDate`,ifnull(`bill`.`Dis`,0) AS `Dis`,ifnull(`bill`.`Total`,0) AS `Total`,ifnull(`bill`.`User_ID`,'') AS `User_ID`,ifnull(`bill`.`Tax`,0) AS `Tax`,(case when (`bill`.`Cash_Chk` = 1) then 1 else 0 end) AS `Cash_Chk`,(case when (`bill`.`Defer_Chk` = 1) then 1 else 0 end) AS `Defer_Chk`,(case when (`bill`.`Visa_Chk` = 1) then 1 else 0 end) AS `Visa_Chk`,`bill`.`Cash_Amount` AS `Cash_Amount`,`bill`.`Visa_Amount` AS `Visa_Amount`,`bill`.`Defer_Amount` AS `Defer_Amount`,ifnull((select `delegate`.`Name` AS `Name` from `delegate` where (`delegate`.`D_ID` = `bill`.`Bill_D_ID`)),'') AS `CName` from `bill` where (`bill`.`TYPE` = _utf8'فاتوره شراء') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `itemmovement`
--

/*!50001 DROP VIEW IF EXISTS `itemmovement`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `itemmovement` AS select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,`c`.`CustomerName` AS `D_DName`,`b`.`TYPE` AS `Inv_Type`,(case when (`bm`.`medicine_Type` = 'Unit') then (`bm`.`QTY` DIV `bm`.`medicine_Units`) else `bm`.`QTY` end) AS `Qty`,(case when (`bm`.`medicine_Type` = 'Unit') then (`bm`.`QTY` % `bm`.`medicine_Units`) else 0 end) AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`b`.`BillDate` AS `Date`,ifnull(`b`.`BillfullDateTime`,`b`.`BillDate`) AS `BillDate`,`b`.`Bill_Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` DIV `m`.`PacketsNum`) else `m`.`QTY` end) AS `mQty`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` % `m`.`PacketsNum`) else 0 end) AS `mUnit` from (((((`medicine` `m` join `customers` `c`) join `bill` `b`) join `billmedical` `bm`) join `users` `us`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_Cust_ID` = `c`.`Cust_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع') and (`us`.`U_ID` = `b`.`User_ID`)) union all select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,_utf8'' AS `D_DName`,`b`.`TYPE` AS `Inv_Type`,(case when (`bm`.`medicine_Type` = 'Unit') then (`bm`.`QTY` DIV `bm`.`medicine_Units`) else `bm`.`QTY` end) AS `Qty`,(case when (`bm`.`medicine_Type` = 'Unit') then (`bm`.`QTY` % `bm`.`medicine_Units`) else 0 end) AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`b`.`BillDate` AS `Date`,ifnull(`b`.`BillfullDateTime`,`b`.`BillDate`) AS `BillDate`,`b`.`Bill_Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` DIV `m`.`PacketsNum`) else `m`.`QTY` end) AS `mQty`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` % `m`.`PacketsNum`) else 0 end) AS `mUnit` from ((((`medicine` `m` join `bill` `b`) join `billmedical` `bm`) join `users` `us`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and isnull(`b`.`Bill_Cust_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع') and (`us`.`U_ID` = `b`.`User_ID`)) union all select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,`d`.`Name` AS `D_DName`,`b`.`TYPE` AS `Inv_Type`,`bm`.`QTY` AS `Qty`,0 AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`b`.`BillDate` AS `Date`,ifnull(`b`.`BillfullDateTime`,`b`.`BillDate`) AS `BillDate`,`b`.`Bill_Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` DIV `m`.`PacketsNum`) else `m`.`QTY` end) AS `mQty`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` % `m`.`PacketsNum`) else 0 end) AS `mUnit` from (((((`medicine` `m` join `delegate` `d`) join `bill` `b`) join `billmedical` `bm`) join `users` `us`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_D_ID` = `d`.`D_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره شراء') and (`us`.`U_ID` = `b`.`User_ID`)) union all select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,_utf8'' AS `D_DName`,`b`.`TYPE` AS `Inv_Type`,`bm`.`QTY` AS `Qty`,0 AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`b`.`BillDate` AS `Date`,ifnull(`b`.`BillfullDateTime`,`b`.`BillDate`) AS `BillDate`,`b`.`Bill_Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` DIV `m`.`PacketsNum`) else `m`.`QTY` end) AS `mQty`,(case when (`m`.`Type` = 'Unit') then (`m`.`AllPacketswzQTY` % `m`.`PacketsNum`) else 0 end) AS `mUnit` from ((((`medicine` `m` join `bill` `b`) join `billmedical` `bm`) join `users` `us`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and isnull(`b`.`Bill_D_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره شراء') and (`us`.`U_ID` = `b`.`User_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,`de`.`Name` AS `D_DName`,`ret`.`TYPE` AS `Inv_Type`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` DIV `retit`.`medicine_Units`) else `retit`.`QTY` end) AS `Qty`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` % `retit`.`medicine_Units`) else 0 end) AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`ret`.`BillfullDateTime` AS `Date`,ifnull(`ret`.`BillfullDateTime`,`ret`.`BillDate`) AS `BillDate`,`ret`.`Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from ((((((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) join `delegate` `de`) join `users` `us`) join `store` `s`) where ((`ret`.`ID` = `retit`.`Returned_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره مرتجع شراء') and (`de`.`D_ID` = `ret`.`Bill_D_ID`) and (`us`.`U_ID` = `ret`.`U_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,_utf8' ' AS `D_DName`,`ret`.`TYPE` AS `Inv_Type`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` DIV `retit`.`medicine_Units`) else `retit`.`QTY` end) AS `Qty`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` % `retit`.`medicine_Units`) else 0 end) AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`ret`.`BillfullDateTime` AS `Date`,ifnull(`ret`.`BillfullDateTime`,`ret`.`BillDate`) AS `BillDate`,`ret`.`Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from (((((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) join `users` `us`) join `store` `s`) where ((`ret`.`ID` = `retit`.`Returned_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره مرتجع بيع') and isnull(`ret`.`Bill_Cust_ID`) and (`us`.`U_ID` = `ret`.`U_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,`cus`.`CustomerName` AS `D_DName`,`ret`.`TYPE` AS `Inv_Type`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` DIV `retit`.`medicine_Units`) else `retit`.`QTY` end) AS `Qty`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` % `retit`.`medicine_Units`) else 0 end) AS `Unit`,`bm`.`PurshasePriceWZOUTDiscount` AS `price`,`ret`.`BillfullDateTime` AS `Date`,ifnull(`ret`.`BillfullDateTime`,`ret`.`BillDate`) AS `BillDate`,`ret`.`Num` AS `NUM`,`us`.`Name` AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from ((((((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) join `customers` `cus`) join `users` `us`) join `store` `s`) where ((`ret`.`ID` = `retit`.`Returned_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره مرتجع بيع') and (`ret`.`Bill_Cust_ID` = `cus`.`Cust_ID`) and (`us`.`U_ID` = `ret`.`U_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`bm`.`Expiredate` AS `Expiredate`,`de`.`Name` AS `D_DName`,`ret`.`TYPE` AS `Inv_Type`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` DIV `retit`.`medicine_Units`) else `retit`.`QTY` end) AS `Qty`,(case when (`retit`.`medicine_Type` = 'Unit') then (`retit`.`QTY` % `retit`.`medicine_Units`) else 0 end) AS `Unit`,`bm`.`PurshasePriceWZDiscount` AS `price`,`ret`.`BillfullDateTime` AS `Date`,ifnull(`ret`.`BillfullDateTime`,`ret`.`BillDate`) AS `BillDate`,`ret`.`Num` AS `NUM`,' ' AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from (((((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) join `delegate` `de`) join `store` `s`) where ((`ret`.`ID` = `retit`.`Returned_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره هالك') and (`de`.`D_ID` = `ret`.`Bill_D_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`cs`.`CSE_ExDate` AS `Expiredate`,' ' AS `D_DName`,'Convert' AS `Inv_Type`,(case when (`md`.`Type` = 'Unit') then (`cs`.`CSE_Qty` DIV `md`.`PacketsNum`) else `cs`.`CSE_Qty` end) AS `Qty`,(case when (`md`.`Type` = 'Unit') then (`cs`.`CSE_Qty` % `md`.`PacketsNum`) else 0 end) AS `Unit`,`cs`.`CSE_Pricewzdiscount` AS `price`,`cs`.`CSE_Date` AS `Date`,`cs`.`CSE_Date` AS `BillDate`,' ' AS `NUM`,' ' AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from ((`convert_store_expired` `cs` join `medicine` `md`) join `store` `s`) where ((`md`.`M_ID` = `cs`.`CSE_MedicienID`) and (`cs`.`CSE_FromStore` = `s`.`S_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`cs`.`CBS_Exp_Date` AS `Expiredate`,' ' AS `D_DName`,'Convert_Stores' AS `Inv_Type`,(case when (`md`.`Type` = 'Unit') then (`cs`.`CBS_AllPacketswzQTY` DIV `md`.`PacketsNum`) else `cs`.`CBS_AllPacketswzQTY` end) AS `Qty`,(case when (`md`.`Type` = 'Unit') then (`cs`.`CBS_AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `Unit`,`cs`.`CBS_Pricewzdiscount` AS `price`,`cs`.`CBS_Date` AS `Date`,`cs`.`CBS_Date` AS `BillDate`,' ' AS `NUM`,' ' AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from ((`convert_between_store` `cs` join `medicine` `md`) join `store` `s`) where ((`md`.`M_ID` = `cs`.`CBS_To_Medicine`) and (`cs`.`CBS_From_Store` = `s`.`S_ID`)) union all select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`cs`.`SetDet_Expirydate` AS `Expiredate`,' ' AS `D_DName`,'settlement' AS `Inv_Type`,(case when (`md`.`Type` = 'Unit') then (`cs`.`SetDet_Settlement_PackageQty` DIV `md`.`PacketsNum`) else `cs`.`SetDet_Settlement_PackageQty` end) AS `Qty`,(case when (`md`.`Type` = 'Unit') then (`cs`.`SetDet_Settlement_PackageQty` % `md`.`PacketsNum`) else 0 end) AS `Unit`,`md`.`PriceWZdiscount` AS `price`,`settlement`.`Set_Date` AS `Date`,`settlement`.`Set_Date` AS `BillDate`,' ' AS `NUM`,(select `users`.`Name` from `users` where (`settlement`.`Set_UserID` = `users`.`U_ID`)) AS `Name`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` DIV `md`.`PacketsNum`) else `md`.`QTY` end) AS `mQty`,(case when (`md`.`Type` = 'Unit') then (`md`.`AllPacketswzQTY` % `md`.`PacketsNum`) else 0 end) AS `mUnit` from (((`settlement` join `settlement_details` `cs`) join `medicine` `md`) join `store` `s`) where ((`md`.`M_ID` = `cs`.`SetDet_M_ID`) and (`cs`.`SetDet_Store_ID` = `s`.`S_ID`) and (`cs`.`SetDet_Set_ID` = `settlement`.`Set_ID`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `itemmovement_excel`
--

/*!50001 DROP VIEW IF EXISTS `itemmovement_excel`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `itemmovement_excel` AS select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,`c`.`CustomerName` AS `DelCus`,`b`.`TYPE` AS `TYPE`,`bm`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`b`.`BillDate` AS `BillDate` from (((`medicine` `m` join `customers` `c`) join `bill` `b`) join `billmedical` `bm`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_Cust_ID` = `c`.`Cust_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع')) union select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,_utf8'' AS `DelCus`,`b`.`TYPE` AS `TYPE`,`bm`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`b`.`BillDate` AS `BillDate` from ((`medicine` `m` join `bill` `b`) join `billmedical` `bm`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and isnull(`b`.`Bill_Cust_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع')) union select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,`d`.`Name` AS `DelCus`,`b`.`TYPE` AS `TYPE`,`bm`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`b`.`BillDate` AS `BillDate` from (((`medicine` `m` join `delegate` `d`) join `bill` `b`) join `billmedical` `bm`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_D_ID` = `d`.`D_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره شراء')) union select `m`.`M_ID` AS `M_ID`,`m`.`MedicineName` AS `MedicineName`,_utf8'' AS `DelCus`,`b`.`TYPE` AS `TYPE`,`bm`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`b`.`BillDate` AS `BillDate` from ((`medicine` `m` join `bill` `b`) join `billmedical` `bm`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and isnull(`b`.`Bill_D_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره شراء')) union select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`de`.`Name` AS `DelCus`,`ret`.`TYPE` AS `TYPE`,`retit`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`ret`.`BillDate` AS `BillDate` from ((((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) join `delegate` `de`) where ((`ret`.`ID` = `retit`.`Returned_Item_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره مرتجع شراء') and (`de`.`D_ID` = `ret`.`Bill_D_ID`)) union select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,_utf8' ' AS `DelCus`,`ret`.`TYPE` AS `TYPE`,`retit`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`ret`.`BillDate` AS `BillDate` from (((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) where ((`ret`.`ID` = `retit`.`Returned_Item_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره مرتجع بيع') and isnull(`ret`.`Bill_Cust_ID`)) union select `md`.`M_ID` AS `M_ID`,`md`.`MedicineName` AS `MedicineName`,`cus`.`CustomerName` AS `DelCus`,`ret`.`TYPE` AS `TYPE`,`retit`.`QTY` AS `QTY`,`bm`.`PurshasePriceWZDiscount` AS `PurshasePriceWZDiscount`,`ret`.`BillDate` AS `BillDate` from ((((`returned` `ret` join `returned_item` `retit`) join `medicine` `md`) join `billmedical` `bm`) join `customers` `cus`) where ((`ret`.`ID` = `retit`.`Returned_Item_ID`) and (`retit`.`BM_ID` = `bm`.`BM_ID`) and (`bm`.`BillMedical_M_ID` = `md`.`M_ID`) and (`ret`.`TYPE` = _utf8'فاتوره مرتجع بيع') and (`ret`.`Bill_Cust_ID` = `cus`.`Cust_ID`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `profit_returnedprofit_frombills`
--

/*!50001 DROP VIEW IF EXISTS `profit_returnedprofit_frombills`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `profit_returnedprofit_frombills` AS (select ifnull(`bill`.`Invoice_Profit`,0) AS `Profit`,`bill`.`BillfullDateTime` AS `InvoiceDate` from `bill` where (`bill`.`TYPE` = 'فاتوره بيع')) union (select ifnull((case when (`rti`.`medicine_Type` = 'Package') then (-(1) * (((`bm`.`PurshasePriceWZDiscount` - ((`bm`.`PurshasePriceWZDiscount` * 0.01) * `b`.`Dis`)) - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`)) else (-(1) * ((((`bm`.`PurshasePriceWZDiscount` - ((`bm`.`PurshasePriceWZDiscount` * 0.01) * `b`.`Dis`)) / `rti`.`medicine_Units`) - (ifnull(`bm`.`Average_Pur`,0) / `rti`.`medicine_Units`)) * `rti`.`QTY`)) end),0) AS `Profit`,`rt`.`BillfullDateTime` AS `InvoiceDate` from (((`returned_item` `rti` join `returned` `rt` on((`rt`.`ID` = `rti`.`Returned_ID`))) join `bill` `b` on((`b`.`Bill_Num` = `rt`.`BuyBillNum`))) join `billmedical` `bm` on((`bm`.`BillMedical_B_ID` = `b`.`B_ID`))) where ((`rt`.`TYPE` = 'فاتوره مرتجع بيع') and (`b`.`TYPE` = 'فاتوره بيع'))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `returnedsales_report`
--

/*!50001 DROP VIEW IF EXISTS `returnedsales_report`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `returnedsales_report` AS select `returned`.`BillDate` AS `BillDate`,(case when (`billmedical`.`medicine_Type` = _utf8'Package') then `returned_item`.`QTY` else (`returned_item`.`QTY` DIV `billmedical`.`medicine_Units`) end) AS `PackageQty`,(case when (`billmedical`.`medicine_Type` = _utf8'Package') then 0 else (`returned_item`.`QTY` % `billmedical`.`medicine_Units`) end) AS `UnitQty`,`billmedical`.`medicine_Units` AS `medicine_Units`,`billmedical`.`PurshasePriceWZOUTDiscount` AS `PurshasePriceWZOUTDiscount`,`users`.`Name` AS `Name`,`billmedical`.`Expiredate` AS `Expiredate`,`medicine`.`MedicineName` AS `MedicineName`,`medicine`.`Parcode` AS `Parcode`,`users`.`U_ID` AS `U_ID` from ((((`returned` join `returned_item`) join `users`) join `billmedical`) join `medicine`) where ((`returned`.`TYPE` = _utf8'فاتوره مرتجع بيع') and (`returned_item`.`Returned_ID` = `returned`.`ID`) and (`returned`.`U_ID` = `users`.`U_ID`) and (`medicine`.`M_ID` = `billmedical`.`BillMedical_M_ID`) and (`billmedical`.`BM_ID` = `returned_item`.`BM_ID`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_employee_en`
--

/*!50001 DROP VIEW IF EXISTS `select_employee_en`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_employee_en` AS select `employee`.`E_ID` AS `E_ID`,`employee`.`Name` AS `Name`,`employee`.`Phone` AS `Phone`,`employee`.`Mobile` AS `Mobile`,`employee`.`Email` AS `Email`,`employee`.`Salary` AS `Salary`,`employee`.`BirthDate` AS `BirthDate`,`employee`.`Qualification` AS `Qualification`,`employee`.`Notes` AS `Notes` from `employee` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_expirationdrug`
--

/*!50001 DROP VIEW IF EXISTS `select_expirationdrug`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_expirationdrug` AS select distinct `ms`.`MSE` AS `MSE`,`s`.`StoreName` AS `المخــزن`,`s`.`S_ID` AS `S_ID`,`ms`.`M_ID` AS `ms_M_ID`,date_format(`ms`.`Expirydate`,_utf8'%m/%Y') AS `تاريخ الصلاحية`,(case when (`m`.`Type` = _utf8'Unit') then (`ms`.`AllPacketswzQTY` DIV `m`.`PacketsNum`) else `ms`.`QTY` end) AS `الكميـه`,(case when (`m`.`Type` = _utf8'Unit') then `ms`.`AllPacketswzQTY` else 0 end) AS `الوحدة`,`ms`.`Expirydate` AS `Expirydate`,`m`.`M_ID` AS `M_ID`,`ms`.`S_ID` AS `msS_ID` from ((`medicinstoreqtyprice` `ms` join `store` `s`) join `medicine` `m`) where ((`s`.`SalePoint` = 1) and (`ms`.`S_ID` = `s`.`S_ID`) and (`s`.`Expired` <> _utf8'True') and (`ms`.`QTY` > 0)) order by `ms`.`Expirydate` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_expiredate`
--

/*!50001 DROP VIEW IF EXISTS `select_expiredate`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_expiredate` AS select `s`.`StoreName` AS `StoreName`,`m`.`MedicineName` AS `MedicineName`,date_format(`ms`.`Expirydate`,_utf8'%m/%Y') AS `ex`,(case when (`m`.`Type` = _utf8'Unit') then (`ms`.`AllPacketswzQTY` DIV `m`.`PacketsNum`) else `ms`.`QTY` end) AS `QTY`,(case when (`m`.`Type` = _utf8'Unit') then (`ms`.`AllPacketswzQTY` % `m`.`PacketsNum`) else 0 end) AS `Unit`,`m`.`PriceWZOUTdiscount` AS `Unit Price`,`q1`.`New_Barcode` AS `New_Barcode`,(case when (`m`.`Type` = _utf8'Unit') then (((`m`.`PriceWZOUTdiscount` / `m`.`PacketsNum`) * (`ms`.`AllPacketswzQTY` % `m`.`PacketsNum`)) + (`m`.`PriceWZOUTdiscount` * (`ms`.`AllPacketswzQTY` DIV `m`.`PacketsNum`))) else (`m`.`PriceWZOUTdiscount` * `ms`.`QTY`) end) AS `Total`,`ms`.`S_ID` AS `msS_ID`,`q1`.`S_ID` AS `S_ID` from (((`store` `s` join `medicinstoreqtyprice` `ms`) join `medicine` `m`) join `select_newbarcode_all` `q1`) where ((`ms`.`S_ID` = `s`.`S_ID`) and (`ms`.`M_ID` = `m`.`M_ID`) and (`q1`.`y` = year(`ms`.`Expirydate`)) and (`q1`.`m` = month(`ms`.`Expirydate`)) and (`ms`.`M_ID` = `q1`.`M_ID`)) group by `ms`.`MSE` order by `m`.`MedicineName` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_export_employee`
--

/*!50001 DROP VIEW IF EXISTS `select_export_employee`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_export_employee` AS select `ex`.`Ex_ID` AS `Ex_ID`,`ex`.`Type` AS `Type`,`e`.`Name` AS `Name`,`ex`.`Amount` AS `Amount`,`ex`.`Date` AS `Date`,`e`.`E_ID` AS `E_ID`,`ex`.`Description` AS `Description`,`ex`.`Notes` AS `Notes` from (`employee` `e` join `export` `ex`) where (`e`.`E_ID` = `ex`.`Export_E_ID`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_m_id`
--

/*!50001 DROP VIEW IF EXISTS `select_m_id`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_m_id` AS select `ms`.`M_ID` AS `M_ID` from `medicinstoreqtyprice` `ms` where (not(`ms`.`M_ID` in (select `newbarcode`.`M_ID` AS `M_ID` from `newbarcode`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_missing`
--

/*!50001 DROP VIEW IF EXISTS `select_missing`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_missing` AS select (`t1`.`Num` + 1) AS `Missing` from (`expiration_date` `t1` left join `expiration_date` `t2` on(((`t1`.`Num` + 1) = `t2`.`Num`))) where isnull(`t2`.`Num`) order by `t1`.`Num` limit 1 */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_newbarcode`
--

/*!50001 DROP VIEW IF EXISTS `select_newbarcode`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_newbarcode` AS select `newbarcode`.`NewBarcode_ID` AS `NewBarcode_ID`,`newbarcode`.`M_ID` AS `M_ID`,`newbarcode`.`New_Barcode` AS `New_Barcode`,`expiration_date`.`E_Date` AS `E_Date` from (`newbarcode` join `expiration_date`) where (`newbarcode`.`E_Date` = `expiration_date`.`Expiration_Date_ID`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_newbarcode_all`
--

/*!50001 DROP VIEW IF EXISTS `select_newbarcode_all`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_newbarcode_all` AS select `select_newbarcode_part1`.`New_Barcode` AS `New_Barcode`,`select_newbarcode_part1`.`y` AS `y`,`select_newbarcode_part1`.`m` AS `m`,`select_newbarcode_part1`.`M_ID` AS `M_ID`,`select_newbarcode_part1`.`S_ID` AS `S_ID` from `select_newbarcode_part1` union select `select_newbarcode_part2`.`NULL` AS `NULL`,`select_newbarcode_part2`.`y` AS `y`,`select_newbarcode_part2`.`m` AS `m`,`select_newbarcode_part2`.`M_ID` AS `M_ID`,`select_newbarcode_part2`.`S_ID` AS `S_ID` from `select_newbarcode_part2` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_newbarcode_part1`
--

/*!50001 DROP VIEW IF EXISTS `select_newbarcode_part1`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_newbarcode_part1` AS select `nb`.`New_Barcode` AS `New_Barcode`,year(`ms`.`Expirydate`) AS `y`,month(`ms`.`Expirydate`) AS `m`,`ms`.`M_ID` AS `M_ID`,`ms`.`S_ID` AS `S_ID` from ((`expiration_date` `ed` join `newbarcode` `nb`) join `medicinstoreqtyprice` `ms`) where ((`ed`.`Expiration_Date_ID` = `nb`.`E_Date`) and (`ms`.`M_ID` = `nb`.`M_ID`) and (year(`ms`.`Expirydate`) = year(`ed`.`E_Date`)) and (month(`ms`.`Expirydate`) = month(`ed`.`E_Date`)) and (`ms`.`QTY` > 0)) group by `ms`.`MSE` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_newbarcode_part2`
--

/*!50001 DROP VIEW IF EXISTS `select_newbarcode_part2`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_newbarcode_part2` AS select NULL AS `NULL`,year(`ms`.`Expirydate`) AS `y`,month(`ms`.`Expirydate`) AS `m`,`ms`.`M_ID` AS `M_ID`,`ms`.`S_ID` AS `S_ID` from (`medicinstoreqtyprice` `ms` join `select_m_id` `newq`) where ((`newq`.`M_ID` = `ms`.`M_ID`) and (`ms`.`QTY` > 0)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_nocustomer_noreturn`
--

/*!50001 DROP VIEW IF EXISTS `select_nocustomer_noreturn`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_nocustomer_noreturn` AS select _utf8' ' AS `CustomerName`,`b`.`Bill_Num` AS `BillNum`,`b`.`AmountValue` AS `AmountValue`,`b`.`BaidType` AS `BaidType`,_utf8'Sales invoice' AS `TYPE`,ifnull(`b`.`PaidValue`,`b`.`AmountValue`) AS `PaidValue`,ifnull(`b`.`RemainValue`,0) AS `RemainValue`,`b`.`BillDate` AS `BillDate`,`b`.`AllowedPeriod` AS `AllowedPeriod`,`m`.`MedicineName` AS `MedicineName`,`bm`.`QTY` AS `QTY`,(case when (`m`.`Type` = _utf8'Package') then `bm`.`PurshasePriceWZDiscount` else (`bm`.`PurshasePriceWZDiscount` / `m`.`PacketsNum`) end) AS `Price`,`m`.`Type` AS `PType`,NULL AS `Returned`,`b`.`Dis` AS `Dis`,`b`.`Total` AS `Total` from ((`billmedical` `bm` join `bill` `b`) join `medicine` `m`) where ((not(`bm`.`BM_ID` in (select `ri`.`BM_ID` AS `BM_ID` from `returned_item` `ri`))) and (`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع') and isnull(`b`.`Bill_Cust_ID`) and (`m`.`M_ID` = `bm`.`BillMedical_M_ID`)) group by `bm`.`BM_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_nocustomer_return`
--

/*!50001 DROP VIEW IF EXISTS `select_nocustomer_return`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_nocustomer_return` AS select _utf8' ' AS `CustomerName`,`b`.`Bill_Num` AS `BillNum`,`b`.`AmountValue` AS `AmountValue`,`b`.`BaidType` AS `BaidType`,_utf8'Sales invoice' AS `TYPE`,ifnull(`b`.`PaidValue`,`b`.`AmountValue`) AS `PaidValue`,ifnull(`b`.`RemainValue`,0) AS `RemainValue`,`b`.`BillDate` AS `BillDate`,`b`.`AllowedPeriod` AS `AllowedPeriod`,`m`.`MedicineName` AS `MedicineName`,`bm`.`QTY` AS `QTY`,(case when (`m`.`Type` = _utf8'Package') then `bm`.`PurshasePriceWZDiscount` else (`bm`.`PurshasePriceWZDiscount` / `m`.`PacketsNum`) end) AS `Price`,`m`.`Type` AS `PType`,sum(`ri`.`QTY`) AS `Returned`,`b`.`Dis` AS `Dis`,`b`.`Total` AS `Total` from (((`returned_item` `ri` join `billmedical` `bm`) join `bill` `b`) join `medicine` `m`) where ((`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`ri`.`BM_ID` = `bm`.`BM_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع') and isnull(`b`.`Bill_Cust_ID`) and (`m`.`M_ID` = `bm`.`BillMedical_M_ID`)) group by `bm`.`BM_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_notebookshortcomings`
--

/*!50001 DROP VIEW IF EXISTS `select_notebookshortcomings`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_notebookshortcomings` AS select `notebookshortcomings`.`Notebookshortcomings_ID` AS `Notebookshortcomings_ID`,`notebookshortcomings`.`Drug_ID` AS `Drug_ID`,`notebookshortcomings`.`Notebookshortcomings_Date` AS `Notebookshortcomings_Date`,`notebookshortcomings`.`Quantity` AS `Quantity` from `notebookshortcomings` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_purbill`
--

/*!50001 DROP VIEW IF EXISTS `select_purbill`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_purbill` AS select date_format(`b`.`BillDate`,_utf8'%d/%m/%Y') AS `BillDate`,`b`.`BillDate` AS `bBillDate`,`b`.`Bill_Num` AS `Bill_Num`,`b`.`Customer_Bill_Number` AS `Customer_Bill_Number`,`d`.`Name` AS `dName`,`b`.`BaidType` AS `BaidType`,`b`.`AmountValue` AS `AmountValue`,`b`.`PaidValue` AS `PaidValue`,`b`.`RemainValue` AS `RemainValue`,`b`.`Dis` AS `Dis`,`b`.`Tax` AS `Tax`,`u`.`Name` AS `uName`,`m`.`MedicineName` AS `MedicineName`,`s`.`StoreName` AS `StoreName`,`m`.`Internatinal_Barcode` AS `Internatinal_Barcode` from (((((`bill` `b` join `billmedical` `bm`) join `delegate` `d`) join `users` `u`) join `medicine` `m`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_D_ID` = `d`.`D_ID`) and (`b`.`TYPE` = _utf8'فاتوره شراء') and (`u`.`U_ID` = `b`.`User_ID`) and (`bm`.`S_ID` = `s`.`S_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`)) group by `b`.`B_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_purdetails`
--

/*!50001 DROP VIEW IF EXISTS `select_purdetails`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_purdetails` AS select `b`.`Bill_Num` AS `Bill_Num`,`b`.`Bill_Num` AS `رقم الفاتوره`,`m`.`MedicineName` AS `أسم الدواء`,date_format(`bm`.`Expiredate`,_utf8'%m/%y') AS `تاريخ أنتهاء الصلاحية`,`bm`.`PurshasePriceWZDiscount` AS `سعـر الصيدلى شامل الضريبه`,`bm`.`QTY` AS `الكمية`,`s`.`StoreName` AS `المخــزن`,`bm`.`PurshasePriceWZOUTDiscount` AS `سعر الجمهور`,`bm`.`Discount_Cash` AS `قيمه الخصم`,`bm`.`Tax_Cash` AS `قيمه ضريبه المبيعات`,`bm`.`TaxPer` AS `نسبة ضريبه المبيعات`,`bm`.`DisPer` AS `نسبه الخصم`,`bm`.`PharWithouttax` AS `سعر الصيدلى غير شامل الضريبه`,`bm`.`PharmaciestPrice` AS `سعر الجمهور غير شامل الضريبه`,`bm`.`Total` AS `الإجمالى`,`nb`.`New_Barcode` AS `الباركـود`,`ed`.`Num` AS `الرقم المسلسل` from ((((((`bill` `b` join `billmedical` `bm`) join `delegate` `d`) join `medicine` `m`) join `store` `s`) join `newbarcode` `nb`) join `expiration_date` `ed`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_D_ID` = `d`.`D_ID`) and (`bm`.`BillMedical_M_ID` = `m`.`M_ID`) and (`b`.`TYPE` = _utf8'فاتوره شراء') and (`s`.`S_ID` = `bm`.`S_ID`) and (year(`ed`.`E_Date`) = year(`bm`.`Expiredate`)) and (month(`ed`.`E_Date`) = month(`bm`.`Expiredate`)) and (`ed`.`Expiration_Date_ID` = `nb`.`E_Date`) and (`nb`.`M_ID` = `bm`.`BillMedical_M_ID`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_purreturn_internalquery`
--

/*!50001 DROP VIEW IF EXISTS `select_purreturn_internalquery`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_purreturn_internalquery` AS select `msqp`.`QTY` AS `sum`,`msqp`.`AllPacketswzQTY` AS `AllPacketswzQTY`,`msqp`.`MSE` AS `MSE`,`m`.`Parcode` AS `Parcode`,`m`.`MedicineName` AS `MedicineName`,`b`.`Bill_D_ID` AS `Bill_D_ID`,year(`b`.`BillDate`) AS `y`,month(`b`.`BillDate`) AS `m`,dayofmonth(`b`.`BillDate`) AS `d`,`b`.`Bill_Num` AS `Bill_Num` from (((`medicinstoreqtyprice` `msqp` join `bill` `b`) join `billmedical` `bm`) join `medicine` `m`) where ((`m`.`M_ID` = `bm`.`BillMedical_M_ID`) and (`bm`.`BillMedical_M_ID` = `msqp`.`M_ID`) and (`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`bm`.`Expiredate` = `msqp`.`Expirydate`) and (`bm`.`S_ID` = `msqp`.`S_ID`)) group by `msqp`.`MSE` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_q1count`
--

/*!50001 DROP VIEW IF EXISTS `select_q1count`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_q1count` AS select count(`bm`.`BillMedical_M_ID`) AS `count`,`bm`.`BillMedical_M_ID` AS `BillMedical_M_ID` from (`billmedical` `bm` join `bill` `b`) where ((`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_withcustomer`
--

/*!50001 DROP VIEW IF EXISTS `select_withcustomer`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_withcustomer` AS select `b`.`BillDate` AS `BillDate`,`b`.`Bill_Num` AS `Bill_Num`,`c`.`CustomerName` AS `CustomerName`,`b`.`BaidType` AS `BaidType`,`b`.`AmountValue` AS `AmountValue`,`b`.`PaidValue` AS `PaidValue`,`b`.`RemainValue` AS `RemainValue`,`b`.`Dis` AS `Dis`,`b`.`Total` AS `Total`,`u`.`Name` AS `Name`,`s`.`StoreName` AS `StoreName`,`m`.`MedicineName` AS `MedicineName`,`m`.`Parcode` AS `Parcode` from (((((`bill` `b` join `billmedical` `bm`) join `customers` `c`) join `users` `u`) join `medicine` `m`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`Bill_Cust_ID` = `c`.`Cust_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع') and (`b`.`Bill_Cust_ID` is not null) and (`u`.`U_ID` = `b`.`User_ID`) and (`m`.`M_ID` = `bm`.`BillMedical_M_ID`) and (`s`.`S_ID` = `bm`.`S_ID`)) group by `b`.`B_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `select_withoutcustomer`
--

/*!50001 DROP VIEW IF EXISTS `select_withoutcustomer`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `select_withoutcustomer` AS select `b`.`BillDate` AS `BillDate`,`b`.`Bill_Num` AS `Bill_Num`,_utf8' ' AS `CustomerName`,`b`.`BaidType` AS `BaidType`,`b`.`AmountValue` AS `AmountValue`,`b`.`PaidValue` AS `PaidValue`,`b`.`RemainValue` AS `RemainValue`,`b`.`Dis` AS `Dis`,`b`.`Total` AS `Total`,`u`.`Name` AS `Name`,`s`.`StoreName` AS `StoreName`,`m`.`MedicineName` AS `MedicineName`,`m`.`Parcode` AS `Parcode` from ((((`bill` `b` join `billmedical` `bm`) join `users` `u`) join `medicine` `m`) join `store` `s`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`b`.`TYPE` = _utf8'فاتوره بيع') and isnull(`b`.`Bill_Cust_ID`) and (`u`.`U_ID` = `b`.`User_ID`) and (`m`.`M_ID` = `bm`.`BillMedical_M_ID`) and (`s`.`S_ID` = `bm`.`S_ID`)) group by `b`.`B_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `selectpharmacy_data`
--

/*!50001 DROP VIEW IF EXISTS `selectpharmacy_data`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `selectpharmacy_data` AS select `pharmacy`.`ChkRecetPrint` AS `ChkRecetPrint`,`pharmacy`.`Footer` AS `Footer`,`pharmacy`.`logoReciept` AS `logoReciept`,`pharmacy`.`ChkUser` AS `ChkUser`,`pharmacy`.`P_ID` AS `P_ID`,`pharmacy`.`pharmacyName` AS `PharmacyName`,`pharmacy`.`OwnerName` AS `OwnerName`,`pharmacy`.`Phone` AS `Phone`,`pharmacy`.`Mobile` AS `Mobile`,`pharmacy`.`Address` AS `Address`,`pharmacy`.`Fax` AS `Fax`,`pharmacy`.`EMail` AS `EMail`,`pharmacy`.`Logo` AS `Logo`,`pharmacy`.`Notes` AS `Notes`,`pharmacy`.`Mobile2` AS `Mobile2`,`pharmacy`.`Mobile3` AS `Mobile3` from `pharmacy` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `selectq2month`
--

/*!50001 DROP VIEW IF EXISTS `selectq2month`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `selectq2month` AS select ((((year(max(`b`.`BillDate`)) - year(min(`b`.`BillDate`))) * 12) + (month(max(`b`.`BillDate`)) - month(min(`b`.`BillDate`)))) + 1) AS `Months`,`bm`.`BillMedical_M_ID` AS `BillMedical_M_ID` from (`billmedical` `bm` join `bill` `b`) where (`b`.`TYPE` = _utf8'فاتوره بيع') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `sum_customeraccounts`
--

/*!50001 DROP VIEW IF EXISTS `sum_customeraccounts`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `sum_customeraccounts` AS select (sum(`customeraccounts`.`Debit`) - sum(`customeraccounts`.`Credit`)) AS `sum`,`customeraccounts`.`C_ID` AS `C_ID` from `customeraccounts` group by `customeraccounts`.`C_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `sum_delegateaccount`
--

/*!50001 DROP VIEW IF EXISTS `sum_delegateaccount`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `sum_delegateaccount` AS select (sum(`delegateaccount`.`Credit`) - sum(`delegateaccount`.`Debit`)) AS `sum`,`delegateaccount`.`D_ID` AS `D_ID` from `delegateaccount` group by `delegateaccount`.`D_ID` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `totalsales_customer`
--

/*!50001 DROP VIEW IF EXISTS `totalsales_customer`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `totalsales_customer` AS select `b`.`Bill_Num` AS `Bill_Num`,`b`.`BillDate` AS `BillDate`,`b`.`AmountValue` AS `AmountValue`,`b`.`Dis` AS `Dis`,`b`.`Tax` AS `Tax`,`b`.`BaidType` AS `BaidType`,`c`.`CustomerName` AS `CustomerName`,`u`.`Name` AS `Name`,`b`.`Total` AS `Total`,`b`.`User_ID` AS `User_ID` from ((`bill` `b` join `customers` `c`) join `users` `u`) where ((`b`.`TYPE` = _utf8'فاتوره بيع') and (`b`.`Bill_Cust_ID` is not null) and (`c`.`Cust_ID` = `b`.`Bill_Cust_ID`) and (`u`.`U_ID` = `b`.`User_ID`)) order by `b`.`Bill_Num` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `totalsales_nocustomer`
--

/*!50001 DROP VIEW IF EXISTS `totalsales_nocustomer`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `totalsales_nocustomer` AS select `b`.`Bill_Num` AS `Bill_Num`,`b`.`BillDate` AS `BillDate`,`b`.`AmountValue` AS `AmountValue`,`b`.`Dis` AS `Dis`,`b`.`Tax` AS `Tax`,`b`.`BaidType` AS `BaidType`,_utf8'' AS `CustomerName`,`u`.`Name` AS `Name`,`b`.`Total` AS `Total`,`b`.`User_ID` AS `User_ID` from (`bill` `b` join `users` `u`) where ((`b`.`TYPE` = _utf8'فاتوره بيع') and (`u`.`U_ID` = `b`.`User_ID`) and isnull(`b`.`Bill_Cust_ID`)) order by `b`.`Bill_Num` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `transaction`
--

/*!50001 DROP VIEW IF EXISTS `transaction`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `transaction` AS select `bill`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`bill`.`User_ID` AS `U_ID`,`users`.`Name` AS `Name`,ifnull(`bill`.`BillfullDateTime`,`bill`.`BillDate`) AS `BillDate`,`bill`.`TYPE` AS `Type`,`bill`.`AmountValue` AS `AmountValue`,(case when ((`bill`.`BaidType` = 'نقدى') or (`bill`.`BaidType` = 'فيزا')) then `bill`.`AmountValue` else `bill`.`PaidValue` end) AS `Debit`,0 AS `Credit`,`bill`.`B_ID` AS `B_ID` from ((`bill` left join `users` on((`bill`.`User_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `bill`.`POS`))) where (`bill`.`TYPE` = 'فاتوره بيع') union all select `returned`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`returned`.`U_ID` AS `U_ID`,`users`.`Name` AS `Name`,ifnull(`returned`.`BillfullDateTime`,`returned`.`BillDate`) AS `BillDate`,`returned`.`TYPE` AS `Type`,`returned`.`AmountValue` AS `AmountValue`,(case when ((`returned`.`BaidType` = 'نقدى') or (`returned`.`BaidType` = 'فيزا')) then ifnull(`returned`.`AmountValue`,0) else ifnull(`returned`.`PaidValue`,0) end) AS `Debit`,0 AS `Credit`,`returned`.`ID` AS `B_ID` from ((`returned` left join `users` on((`returned`.`U_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `returned`.`POS`))) where ((`returned`.`TYPE` = 'فاتوره مرتجع شراء') or (`returned`.`TYPE` = 'فاتوره هالك')) union all select `bill`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`bill`.`User_ID` AS `U_ID`,`users`.`Name` AS `Name`,ifnull(`bill`.`BillfullDateTime`,`bill`.`BillDate`) AS `ifnull(BillfullDateTime,``bill``.``BillDate``)`,`bill`.`TYPE` AS `Type`,`bill`.`AmountValue` AS `AmountValue`,0 AS `Debit`,(case when ((`bill`.`BaidType` = 'نقدى') or (`bill`.`BaidType` = 'فيزا')) then `bill`.`AmountValue` else `bill`.`PaidValue` end) AS `Credit`,`bill`.`B_ID` AS `B_ID` from ((`bill` left join `users` on((`bill`.`User_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `bill`.`POS`))) where (`bill`.`TYPE` = 'فاتوره شراء') union all select `returned`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`returned`.`U_ID` AS `U_ID`,`users`.`Name` AS `Name`,ifnull(`returned`.`BillfullDateTime`,`returned`.`BillDate`) AS `BillDate`,`returned`.`TYPE` AS `Type`,`returned`.`AmountValue` AS `AmountValue`,0 AS `Debit`,(case when ((`returned`.`BaidType` = 'نقدى') or (`returned`.`BaidType` = 'فيزا')) then `returned`.`AmountValue` else `returned`.`PaidValue` end) AS `Credit`,`returned`.`ID` AS `B_ID` from ((`returned` left join `users` on((`returned`.`U_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `returned`.`POS`))) where (`returned`.`TYPE` = 'فاتوره مرتجع بيع') union all select `users`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`export`.`U_ID` AS `U_ID`,`users`.`Name` AS `Name`,`export`.`Date` AS `Date`,concat(`export`.`Type`,'-',`export`.`Description`) AS `Type`,`export`.`Amount` AS `Amount`,(case when (`export`.`Type` = 'وارد') then `export`.`Amount` else 0 end) AS `Debit`,(case when (`export`.`Type` = 'وارد') then 0 else `export`.`Amount` end) AS `Credit`,'' AS `B_ID` from ((`export` left join `users` on((`export`.`U_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `users`.`POS`))) union all select `users`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`customeraccounts`.`U_ID` AS `U_ID`,`users`.`Name` AS `Name`,ifnull(`customeraccounts`.`C_Time`,`customeraccounts`.`Date`) AS `Date`,concat(`customeraccounts`.`Details`,'-','عملاء') AS `Details`,(case when (`customeraccounts`.`Details` = 'قبض') then `customeraccounts`.`Credit` else `customeraccounts`.`Debit` end) AS `AmountValue`,ifnull(`customeraccounts`.`Credit`,0) AS `ifnull(Debit,0)`,ifnull(`customeraccounts`.`Debit`,0) AS `ifnull(Credit,0)`,'' AS `B_ID` from ((`customeraccounts` left join `users` on((`customeraccounts`.`U_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `users`.`POS`))) where (`customeraccounts`.`Details` in ('قبض','دفع')) union all select `users`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`delegateaccount`.`U_ID` AS `U_ID`,`users`.`Name` AS `Name`,`delegateaccount`.`Date` AS `Date`,concat(`delegateaccount`.`Details`,'-','متعامل معهم') AS `Details`,(case when (`delegateaccount`.`Details` = 'قبض') then `delegateaccount`.`Credit` else `delegateaccount`.`Debit` end) AS `AmountValue`,ifnull(`delegateaccount`.`Credit`,0) AS `ifnull(Debit,0)`,ifnull(`delegateaccount`.`Debit`,0) AS `ifnull(Credit,0)`,'' AS `B_ID` from ((`delegateaccount` left join `users` on((`delegateaccount`.`U_ID` = `users`.`U_ID`))) left join `pointofsale` on((`pointofsale`.`pointofsale_id` = `users`.`POS`))) where (`delegateaccount`.`Details` in ('قبض','دفع')) union all select `users`.`POS` AS `POS`,`pointofsale`.`pointofsale_Name` AS `pointofsale_Name`,`users`.`U_ID` AS `U_ID`,`users`.`Name` AS `Name`,`treasury_transaction`.`tr_Date` AS `BillDate`,'تحويل بين الخزائن' AS `Type`,`treasuryconversions`.`TC_Amount` AS `AmountValue`,(case when (`treasury_transaction`.`tr_treasury` = `treasuryconversions`.`TC_ToTreasury`) then `treasuryconversions`.`TC_Amount` else 0 end) AS `Credit`,(case when (`treasury_transaction`.`tr_treasury` = `treasuryconversions`.`TC_FromTreasury`) then `treasuryconversions`.`TC_Amount` else 0 end) AS `Debit`,'' AS `B_ID` from (((`treasury_transaction` join `pointofsale`) join `users`) join `treasuryconversions`) where ((`treasury_transaction`.`tr_userID` = `users`.`U_ID`) and (`users`.`POS` = `pointofsale`.`pointofsale_id`) and (`treasury_transaction`.`tr_Operation` = 'treasuryconversions') and (`treasuryconversions`.`TC_ID` = `treasury_transaction`.`tr_Operation_ID`)) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `view_allinvoiceswithvisa`
--

/*!50001 DROP VIEW IF EXISTS `view_allinvoiceswithvisa`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_allinvoiceswithvisa` AS select `bill`.`Bill_Num` AS `InvNum`,`bill`.`TYPE` AS `InvType`,`customers`.`CustomerName` AS `CustomerName`,`bill`.`BillfullDateTime` AS `InvDate`,`bill`.`Visa_Amount` AS `TransactionValue` from (`bill` left join `customers` on((`bill`.`Bill_Cust_ID` = `customers`.`Cust_ID`))) where (`bill`.`Visa_Chk` = 1) union select `returned`.`Num` AS `InvNum`,`returned`.`TYPE` AS `InvType`,`customers`.`CustomerName` AS `CustomerName`,`returned`.`BillfullDateTime` AS `InvDate`,`returned`.`AmountValue` AS `TransactionValue` from (`returned` left join `customers` on((`returned`.`Bill_Cust_ID` = `customers`.`Cust_ID`))) where (`returned`.`BaidType` = 'فيزا') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `view_allinvoiceswithvisa_purchase`
--

/*!50001 DROP VIEW IF EXISTS `view_allinvoiceswithvisa_purchase`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_allinvoiceswithvisa_purchase` AS select `bill`.`Bill_Num` AS `InvNum`,`bill`.`TYPE` AS `InvType`,`delegate`.`Name` AS `CustomerName`,`bill`.`BillfullDateTime` AS `InvDate`,`bill`.`Visa_Amount` AS `TransactionValue` from (`bill` left join `delegate` on((`bill`.`Bill_D_ID` = `delegate`.`D_ID`))) where (`bill`.`Visa_Chk` = 1) union select `returned`.`Num` AS `InvNum`,`returned`.`TYPE` AS `InvType`,`delegate`.`Name` AS `CustomerName`,`returned`.`BillfullDateTime` AS `InvDate`,`returned`.`AmountValue` AS `TransactionValue` from (`returned` left join `delegate` on((`returned`.`Bill_D_ID` = `delegate`.`D_ID`))) where (`returned`.`BaidType` = 'فيزا') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `view_customerinvoices`
--

/*!50001 DROP VIEW IF EXISTS `view_customerinvoices`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_customerinvoices` AS select `cus`.`Cust_ID` AS `CustomerID`,`cus`.`CustomerName` AS `CustomerName`,`cus`.`customers_visible` AS `CustomerState`,`cus`.`customers_Recycle` AS `CustomerRecycle`,ifnull(`bl`.`Bill_Num`,'') AS `Bill_Num`,ifnull(`bl`.`BaidType`,'') AS `BaidType`,ifnull(`bl`.`TYPE`,'') AS `BillType`,ifnull(`bl`.`BillfullDateTime`,`bl`.`BillDate`) AS `BillFullDate`,(case when isnull(`bl`.`Bill_Num`) then 0 else 1 end) AS `InvoicesCount`,0 AS `ReturnInvoiceCount`,ifnull(`bl`.`AmountValue`,0) AS `TotalBill` from (`customers` `cus` left join `bill` `bl` on((`cus`.`Cust_ID` = `bl`.`Bill_Cust_ID`))) union all select `cus`.`Cust_ID` AS `CustomerID`,`cus`.`CustomerName` AS `CustomerName`,`cus`.`customers_visible` AS `CustomerState`,`cus`.`customers_Recycle` AS `CustomerRecycle`,ifnull(`r`.`Num`,'') AS `Bill_Num`,ifnull(`r`.`BaidType`,'') AS `BaidType`,ifnull(`r`.`TYPE`,'') AS `BillType`,`r`.`BillfullDateTime` AS `BillFullDate`,0 AS `InvoicesCount`,(case when isnull(`r`.`Num`) then 0 else 1 end) AS `ReturnInvoiceCount`,ifnull((-(1) * `r`.`AmountValue`),0) AS `TotalBill` from (`customers` `cus` left join `returned` `r` on((`cus`.`Cust_ID` = `r`.`Bill_Cust_ID`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `view_delegateinvoices`
--

/*!50001 DROP VIEW IF EXISTS `view_delegateinvoices`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_delegateinvoices` AS select `del`.`D_ID` AS `DelegateID`,`del`.`Name` AS `DelegateName`,`del`.`delegate_visible` AS `DelegateState`,`del`.`delegate_Recycle` AS `DelegateRecycle`,ifnull(`bl`.`Bill_Num`,'') AS `Bill_Num`,ifnull(`bl`.`BaidType`,'') AS `BaidType`,ifnull(`bl`.`TYPE`,'') AS `BillType`,ifnull(`bl`.`BillfullDateTime`,`bl`.`BillDate`) AS `BillFullDate`,(case when isnull(`bl`.`Bill_Num`) then 0 else 1 end) AS `InvoicesCount`,0 AS `ReturnInvoiceCount`,ifnull((case when (`bl`.`BaidType` in ('نقدى','فيزا')) then `bl`.`AmountValue` else `bl`.`PaidValue` end),0) AS `TotalBill` from (`delegate` `del` left join `bill` `bl` on((`del`.`D_ID` = `bl`.`Bill_D_ID`))) union all select `del`.`D_ID` AS `DelegateID`,`del`.`Name` AS `DelegateName`,`del`.`delegate_visible` AS `DelegateState`,`del`.`delegate_Recycle` AS `DelegateRecycle`,ifnull(`r`.`Num`,'') AS `Bill_Num`,ifnull(`r`.`BaidType`,'') AS `BaidType`,ifnull(`r`.`TYPE`,'') AS `BillType`,ifnull(`r`.`BillfullDateTime`,`r`.`BillDate`) AS `BillFullDate`,0 AS `InvoicesCount`,(case when isnull(`r`.`Num`) then 0 else 1 end) AS `ReturnInvoiceCount`,ifnull((case when (`r`.`BaidType` in ('نقدى','فيزا')) then (-(1) * `r`.`AmountValue`) else (-(1) * `r`.`PaidValue`) end),0) AS `TotalBill` from (`delegate` `del` left join `returned` `r` on((`del`.`D_ID` = `r`.`Bill_D_ID`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `view_returnedbillsprofits`
--

/*!50001 DROP VIEW IF EXISTS `view_returnedbillsprofits`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_returnedbillsprofits` AS select `rt`.`ID` AS `InvID`,`rt`.`BuyBillNum` AS `BuyBillNum`,`rt`.`BillfullDateTime` AS `BillfullDateTime`,sum(ifnull((`bm`.`PurshasePriceWZOUTDiscount` * `rti`.`QTY`),0)) AS `TotalReturn_B_Dis`,sum(ifnull(`rt`.`AmountValue`,0)) AS `TotalReturn`,ifnull(sum((case when (`rti`.`medicine_Type` = 'Package') then (((`bm`.`PurshasePriceWZDiscount` - ((`bm`.`PurshasePriceWZDiscount` * 0.01) * `b`.`Dis`)) - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) else ((((`bm`.`PurshasePriceWZDiscount` - ((`bm`.`PurshasePriceWZDiscount` * 0.01) * `b`.`Dis`)) / `rti`.`medicine_Units`) - (ifnull(`bm`.`Average_Pur`,0) / `rti`.`medicine_Units`)) * `rti`.`QTY`) end)),0) AS `Profit` from (((`bill` `b` join `returned_item` `rti`) join `returned` `rt`) join `billmedical` `bm`) where ((`b`.`B_ID` = `bm`.`BillMedical_B_ID`) and (`rt`.`TYPE` = 'فاتوره مرتجع بيع') and (`rt`.`ID` = `rti`.`Returned_ID`) and (`rti`.`BM_ID` = `bm`.`BM_ID`)) group by `rt`.`BuyBillNum` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `view_returnedbillsprofits_old`
--

/*!50001 DROP VIEW IF EXISTS `view_returnedbillsprofits_old`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8 */;
/*!50001 SET character_set_results     = utf8 */;
/*!50001 SET collation_connection      = utf8_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `view_returnedbillsprofits_old` AS select distinct `rt`.`ID` AS `InvID`,`rt`.`BuyBillNum` AS `BuyBillNum`,`rt`.`BillfullDateTime` AS `BillfullDateTime`,ifnull((case when (`rt`.`BaidType` = 'آجل') then `rt`.`PaidValue` else `rt`.`AmountValue` end),0) AS `TotalReturn`,(ifnull((case when (`rti`.`medicine_Type` = 'Package') then ((`bm`.`PurshasePriceWZDiscount` - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) else (((`bm`.`PurshasePriceWZDiscount` / `rti`.`medicine_Units`) - ifnull(`bm`.`Average_Pur`,0)) * `rti`.`QTY`) end),0) * (1 - (`b`.`Dis` * 0.01))) AS `Profit` from (((`returned_item` `rti` join `returned` `rt` on((`rt`.`ID` = `rti`.`Returned_ID`))) join `bill` `b` on((`b`.`Bill_Num` = `rt`.`BuyBillNum`))) join `billmedical` `bm` on(((`bm`.`BillMedical_B_ID` = `b`.`B_ID`) and (`rti`.`BM_ID` = `bm`.`BM_ID`)))) where ((`rt`.`TYPE` = 'فاتوره مرتجع بيع') and (`b`.`TYPE` = 'فاتوره بيع')) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2018-01-11 13:45:34
