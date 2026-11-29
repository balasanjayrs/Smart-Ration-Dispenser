-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: ration_dispenser
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `category_quota`
--

DROP TABLE IF EXISTS `category_quota`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `category_quota` (
  `quota_id` int NOT NULL AUTO_INCREMENT,
  `category` enum('AAY','BPL','APL') NOT NULL,
  `product_id` int NOT NULL,
  `monthly_quota` decimal(6,2) NOT NULL,
  `price_override` decimal(6,2) DEFAULT NULL,
  PRIMARY KEY (`quota_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `category_quota_ibfk_1` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `category_quota`
--

LOCK TABLES `category_quota` WRITE;
/*!40000 ALTER TABLE `category_quota` DISABLE KEYS */;
INSERT INTO `category_quota` VALUES (1,'AAY',1,5.00,NULL),(2,'AAY',2,2.00,NULL),(3,'AAY',3,1.00,13.50),(4,'AAY',4,1.00,NULL),(5,'AAY',5,3.00,NULL),(6,'BPL',1,3.00,NULL),(7,'BPL',2,1.00,NULL),(8,'BPL',3,0.50,NULL),(9,'BPL',4,0.50,NULL),(10,'APL',1,2.00,NULL),(11,'APL',3,0.50,NULL);
/*!40000 ALTER TABLE `category_quota` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `family_members`
--

DROP TABLE IF EXISTS `family_members`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `family_members` (
  `member_id` int NOT NULL AUTO_INCREMENT,
  `card_id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `age` int DEFAULT NULL,
  `relation` varchar(50) DEFAULT NULL,
  `fingerprint_id` varchar(50) DEFAULT NULL,
  `photo_path` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`member_id`),
  UNIQUE KEY `fingerprint_id` (`fingerprint_id`),
  KEY `card_id` (`card_id`),
  CONSTRAINT `family_members_ibfk_1` FOREIGN KEY (`card_id`) REFERENCES `ration_cards` (`card_id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `family_members`
--

LOCK TABLES `family_members` WRITE;
/*!40000 ALTER TABLE `family_members` DISABLE KEYS */;
INSERT INTO `family_members` VALUES (6,1,'Bala Sanjay',21,'Head','1','photos/bala.jpg'),(7,1,'Rahul',50,'Father','FP002',NULL),(8,1,'Uma',45,'Mother','FP003',NULL),(9,1,'Divya',23,'Sister','FP004',NULL),(10,1,'Kaviya',20,'Sister','FP005',NULL),(11,2,'Baheej',21,'Head','2','photos/baheej.jpg'),(12,2,'Muhammed Ali',52,'Father',NULL,NULL),(13,2,'Fathima',48,'Mother',NULL,NULL),(14,2,'Ayesha',19,'Sister',NULL,NULL),(15,3,'Naveen',21,'Head',NULL,NULL),(16,3,'Krishnan',55,'Father',NULL,NULL),(17,3,'Sandhiya',50,'Mother',NULL,NULL),(18,3,'Pooja',25,'Sister',NULL,NULL),(19,4,'Kousic',21,'Head',NULL,NULL),(20,4,'Ganesan',48,'Father',NULL,NULL),(21,4,'Kalyani',44,'Mother',NULL,NULL),(22,4,'Deepak',18,'Brother',NULL,NULL),(23,5,'Anish',21,'Head',NULL,NULL),(24,5,'Prakash',53,'Father',NULL,NULL),(25,5,'Radha',49,'Mother',NULL,NULL),(26,5,'Sneha',24,'Sister',NULL,NULL);
/*!40000 ALTER TABLE `family_members` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `pending_dues`
--

DROP TABLE IF EXISTS `pending_dues`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `pending_dues` (
  `due_id` int NOT NULL AUTO_INCREMENT,
  `card_id` int NOT NULL,
  `product_id` int NOT NULL,
  `pending_quantity` decimal(6,2) NOT NULL,
  `created_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `status` enum('pending','fulfilled') NOT NULL DEFAULT 'pending',
  PRIMARY KEY (`due_id`),
  KEY `card_id` (`card_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `pending_dues_ibfk_1` FOREIGN KEY (`card_id`) REFERENCES `ration_cards` (`card_id`),
  CONSTRAINT `pending_dues_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `pending_dues`
--

LOCK TABLES `pending_dues` WRITE;
/*!40000 ALTER TABLE `pending_dues` DISABLE KEYS */;
/*!40000 ALTER TABLE `pending_dues` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `product_id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `unit` varchar(10) NOT NULL,
  `price_per_unit` decimal(6,2) NOT NULL,
  `stock_quantity` decimal(8,2) NOT NULL,
  PRIMARY KEY (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'Rice','kg',0.00,48.50),(2,'Dal','kg',30.00,18.00),(3,'Sugar','kg',25.00,17.00),(4,'Oil','litre',120.00,10.50),(5,'Wheat','kg',0.00,28.50);
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ration_cards`
--

DROP TABLE IF EXISTS `ration_cards`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `ration_cards` (
  `card_id` int NOT NULL AUTO_INCREMENT,
  `rfid_tag` varchar(50) NOT NULL,
  `card_number` varchar(20) NOT NULL,
  `head_name` varchar(100) NOT NULL,
  `category` enum('AAY','BPL','APL') NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  `phone_number` varchar(15) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`card_id`),
  UNIQUE KEY `rfid_tag` (`rfid_tag`),
  UNIQUE KEY `card_number` (`card_number`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ration_cards`
--

LOCK TABLES `ration_cards` WRITE;
/*!40000 ALTER TABLE `ration_cards` DISABLE KEYS */;
INSERT INTO `ration_cards` VALUES (1,'F1283701','RC1001','Bala Sanjay','BPL','12 Gandhi Street, Coimbatore','9876543210','2026-08-25 08:37:27'),(2,'4420DD06','RC1002','Baheej','AAY','45 Nehru Road, Coimbatore','9876543211','2026-08-25 08:37:27'),(3,'865CDB06','RC1003','Naveen','APL','78 Anna Nagar, Coimbatore','9876543212','2026-08-25 08:37:27'),(4,'526F0002','RC1004','Kousic','BPL','23 Race Course, Coimbatore','9876543213','2026-08-25 08:37:27'),(5,'8454E006','RC1005','Anish','AAY','56 RS Puram, Coimbatore','9876543214','2026-08-25 08:37:27');
/*!40000 ALTER TABLE `ration_cards` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transaction_items`
--

DROP TABLE IF EXISTS `transaction_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transaction_items` (
  `item_id` int NOT NULL AUTO_INCREMENT,
  `transaction_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity_ordered` decimal(6,2) NOT NULL,
  `expected_weight` decimal(6,2) NOT NULL,
  `actual_weight` decimal(6,2) DEFAULT NULL,
  `weight_status` enum('pending','verified','mismatch','partial') DEFAULT 'pending',
  PRIMARY KEY (`item_id`),
  KEY `transaction_id` (`transaction_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `transaction_items_ibfk_1` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`transaction_id`),
  CONSTRAINT `transaction_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`)
) ENGINE=InnoDB AUTO_INCREMENT=161 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transaction_items`
--

LOCK TABLES `transaction_items` WRITE;
/*!40000 ALTER TABLE `transaction_items` DISABLE KEYS */;
INSERT INTO `transaction_items` VALUES (1,1,1,2.00,2.00,2.00,'verified'),(2,2,1,3.00,3.00,3.00,'verified'),(3,2,2,1.00,1.00,1.00,'verified'),(4,3,1,1.00,1.00,1.00,'verified'),(5,4,1,1.00,1.00,1.00,'verified'),(6,4,4,0.50,0.50,0.50,'verified'),(7,5,1,1.00,1.00,1.00,'verified'),(8,5,2,2.00,2.00,2.00,'verified'),(9,6,2,0.50,0.50,0.50,'verified'),(10,8,1,2.00,2.00,2.00,'verified'),(11,8,2,2.00,2.00,2.00,'verified'),(12,8,4,0.50,0.50,0.50,'verified'),(13,9,1,3.00,3.00,3.00,'verified'),(14,9,2,1.00,1.00,1.00,'verified'),(15,10,1,1.00,1.00,1.00,'verified'),(16,10,4,0.50,0.50,0.50,'verified'),(17,11,1,2.00,2.00,2.00,'verified'),(18,11,2,1.00,1.00,1.00,'verified'),(19,12,1,2.00,2.00,2.00,'verified'),(20,12,3,0.50,0.50,0.50,'verified'),(21,12,5,2.00,2.00,2.00,'verified'),(22,13,2,1.00,1.00,1.00,'verified'),(23,13,5,1.00,1.00,1.00,'verified'),(24,14,2,1.00,1.00,1.00,'verified'),(25,14,3,0.50,0.50,0.50,'verified'),(26,14,5,1.00,1.00,1.00,'verified'),(27,15,2,1.00,1.00,1.00,'verified'),(28,15,3,0.50,0.50,0.50,'verified'),(29,15,5,1.00,1.00,1.00,'verified'),(30,16,2,1.00,1.00,1.00,'verified'),(31,16,3,0.50,0.50,0.50,'verified'),(32,17,2,1.00,1.00,1.00,'verified'),(33,18,1,1.50,1.50,1.50,'verified'),(34,18,2,1.00,1.00,1.00,'verified'),(35,18,3,0.50,0.50,0.50,'verified'),(36,18,5,1.00,1.00,1.00,'verified'),(37,19,1,0.50,0.50,0.50,'verified'),(38,19,2,0.50,0.50,0.50,'verified'),(39,19,3,0.50,0.50,0.50,'verified'),(40,19,5,0.50,0.50,0.50,'verified'),(41,20,1,0.50,0.50,0.50,'verified'),(42,20,2,0.50,0.50,0.50,'verified'),(43,20,3,0.50,0.50,0.50,'verified'),(44,20,5,0.50,0.50,0.50,'verified'),(45,21,1,0.50,0.50,0.50,'verified'),(46,21,2,0.50,0.50,0.50,'verified'),(47,21,3,0.50,0.50,0.50,'verified'),(48,21,5,0.50,0.50,0.50,'verified'),(49,22,1,0.50,0.50,0.50,'verified'),(50,22,2,0.50,0.50,0.50,'verified'),(51,22,3,0.50,0.50,0.50,'verified'),(52,22,5,0.50,0.50,0.50,'verified'),(53,23,1,3.00,3.00,3.00,'verified'),(54,23,3,0.50,0.50,0.50,'verified'),(55,23,5,0.50,0.50,0.50,'verified'),(56,24,1,1.00,1.00,1.00,'verified'),(57,24,2,0.50,0.50,0.50,'verified'),(58,24,5,1.00,1.00,1.00,'verified'),(59,25,1,0.50,0.50,0.50,'verified'),(60,25,2,0.50,0.50,0.50,'verified'),(61,25,3,0.50,0.50,0.50,'verified'),(62,26,1,1.00,1.00,1.00,'verified'),(63,26,2,0.50,0.50,0.50,'verified'),(64,26,3,0.50,0.50,0.50,'verified'),(65,27,2,1.00,1.00,1.00,'verified'),(66,28,1,1.00,1.00,1.00,'verified'),(67,28,3,0.50,0.50,0.50,'verified'),(68,28,5,2.00,2.00,2.00,'verified'),(69,29,1,1.00,1.00,1.00,'verified'),(70,29,2,1.00,1.00,1.00,'verified'),(71,29,3,1.00,1.00,1.00,'verified'),(72,30,1,1.00,1.00,1.00,'verified'),(73,30,3,0.50,0.50,0.50,'verified'),(74,31,2,1.00,1.00,1.00,'verified'),(75,32,1,1.00,1.00,1.00,'verified'),(76,32,2,1.00,1.00,1.00,'verified'),(77,32,3,0.50,0.50,0.50,'verified'),(78,32,5,1.00,1.00,1.00,'verified'),(79,33,2,1.00,1.00,1.00,'verified'),(80,33,5,1.00,1.00,1.00,'verified'),(81,34,1,0.50,0.50,0.50,'verified'),(82,34,2,0.50,0.50,0.50,'verified'),(83,35,1,0.50,0.50,0.50,'verified'),(84,35,2,0.50,0.50,0.50,'verified'),(85,36,2,0.50,0.50,0.50,'verified'),(86,37,1,0.50,0.50,0.50,'verified'),(87,37,2,0.50,0.50,0.50,'verified'),(88,38,1,0.50,0.50,0.50,'verified'),(89,38,2,0.50,0.50,0.50,'verified'),(90,38,5,0.50,0.50,0.50,'verified'),(91,39,1,0.50,0.50,0.50,'verified'),(92,39,2,0.50,0.50,0.50,'verified'),(93,39,3,0.50,0.50,0.50,'verified'),(94,39,5,0.50,0.50,0.50,'verified'),(95,40,1,0.50,0.50,0.50,'verified'),(96,40,2,0.50,0.50,0.50,'verified'),(97,40,4,0.50,0.50,0.50,'verified'),(98,40,5,0.50,0.50,0.50,'verified'),(99,41,5,2.00,2.00,2.00,'verified'),(100,42,3,0.50,0.50,0.50,'verified'),(101,43,4,0.50,0.50,0.50,'verified'),(102,44,5,1.00,1.00,1.00,'verified'),(103,45,3,0.50,0.50,0.50,'verified'),(104,46,1,1.00,1.00,1.00,'verified'),(105,46,3,0.50,0.50,0.50,'verified'),(106,47,2,0.50,0.50,0.50,'verified'),(107,48,1,0.50,0.50,0.50,'verified'),(108,48,2,0.50,0.50,0.50,'verified'),(109,48,3,0.50,0.50,0.50,'verified'),(110,48,5,0.50,0.50,0.50,'verified'),(111,49,1,1.00,1.00,1.00,'verified'),(112,49,2,1.00,1.00,1.00,'verified'),(113,49,4,0.50,0.50,0.50,'verified'),(114,49,5,1.00,1.00,1.00,'verified'),(115,50,1,1.00,1.00,1.00,'verified'),(116,50,3,0.50,0.50,0.50,'verified'),(117,50,5,1.00,1.00,1.00,'verified'),(118,51,1,1.00,1.00,1.00,'verified'),(119,52,1,1.00,1.00,1.00,'verified'),(120,53,1,0.50,0.50,0.50,'verified'),(121,54,1,0.50,0.50,0.50,'verified'),(122,54,4,0.50,0.50,0.50,'verified'),(123,55,1,0.50,0.50,0.50,'verified'),(124,55,4,0.50,0.50,0.50,'verified'),(125,56,1,0.50,0.50,0.50,'verified'),(126,56,4,1.00,1.00,1.00,'verified'),(127,57,1,0.50,0.50,0.50,'verified'),(128,57,4,1.00,1.00,1.00,'verified'),(129,58,1,0.50,0.50,0.50,'verified'),(130,58,4,1.00,1.00,1.00,'verified'),(131,59,1,1.00,1.00,1.00,'verified'),(132,59,4,0.50,0.50,0.50,'verified'),(133,60,2,1.00,1.00,1.00,'verified'),(134,61,1,0.50,0.50,0.50,'verified'),(135,61,2,0.50,0.50,0.50,'verified'),(136,62,1,0.50,0.50,0.50,'verified'),(137,62,2,0.50,0.50,0.50,'verified'),(138,63,1,0.50,0.50,0.50,'verified'),(139,63,2,0.50,0.50,0.50,'verified'),(140,63,4,0.50,0.50,0.50,'verified'),(141,64,1,0.50,0.50,0.50,'verified'),(142,64,2,0.50,0.50,0.50,'verified'),(143,64,3,0.50,0.50,0.50,'verified'),(144,64,5,0.50,0.50,0.50,'verified'),(145,65,1,0.50,0.50,0.50,'verified'),(146,65,4,0.50,0.50,0.50,'verified'),(147,66,1,0.50,0.50,0.50,'verified'),(148,67,1,0.50,0.50,0.50,'verified'),(149,67,4,0.50,0.50,0.50,'verified'),(150,68,1,0.50,0.50,0.50,'verified'),(151,68,2,0.50,0.50,0.50,'verified'),(152,68,3,0.50,0.50,0.50,'verified'),(153,68,5,0.50,0.50,0.50,'verified'),(154,69,1,0.50,0.50,0.50,'verified'),(155,69,2,0.50,0.50,0.50,'verified'),(156,70,1,0.50,0.50,0.50,'verified'),(157,70,4,0.50,0.50,0.50,'verified'),(158,71,1,3.00,3.00,3.00,'verified'),(159,71,2,0.50,0.50,0.50,'verified'),(160,71,3,0.50,0.50,0.50,'verified');
/*!40000 ALTER TABLE `transaction_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `transactions`
--

DROP TABLE IF EXISTS `transactions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `transactions` (
  `transaction_id` int NOT NULL AUTO_INCREMENT,
  `card_id` int NOT NULL,
  `member_id` int NOT NULL,
  `worker_id` int NOT NULL,
  `total_amount` decimal(8,2) NOT NULL,
  `payment_method` enum('cash','upi') NOT NULL DEFAULT 'upi',
  `amount_received` decimal(8,2) DEFAULT NULL,
  `payment_status` enum('pending','paid','failed') DEFAULT 'pending',
  `transaction_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`transaction_id`),
  KEY `card_id` (`card_id`),
  KEY `member_id` (`member_id`),
  KEY `worker_id` (`worker_id`),
  CONSTRAINT `transactions_ibfk_1` FOREIGN KEY (`card_id`) REFERENCES `ration_cards` (`card_id`),
  CONSTRAINT `transactions_ibfk_2` FOREIGN KEY (`member_id`) REFERENCES `family_members` (`member_id`),
  CONSTRAINT `transactions_ibfk_3` FOREIGN KEY (`worker_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=72 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `transactions`
--

LOCK TABLES `transactions` WRITE;
/*!40000 ALTER TABLE `transactions` DISABLE KEYS */;
INSERT INTO `transactions` VALUES (1,1,10,1,50.00,'cash',50.00,'paid','2026-09-04 07:33:08'),(2,1,7,1,165.00,'upi',NULL,'paid','2026-09-04 07:43:30'),(3,4,22,1,25.00,'upi',NULL,'paid','2026-09-04 14:35:04'),(4,1,6,1,85.00,'cash',85.00,'paid','2026-09-08 08:05:14'),(5,2,13,1,205.00,'cash',205.00,'paid','2026-09-08 08:39:05'),(6,5,23,1,15.00,'cash',15.00,'paid','2026-09-08 09:01:39'),(7,2,11,1,0.00,'upi',NULL,'paid','2026-09-08 09:06:03'),(8,2,13,1,120.00,'cash',120.00,'paid','2026-09-08 09:08:37'),(9,1,7,1,30.00,'cash',30.00,'paid','2026-09-09 05:03:22'),(10,1,6,1,60.00,'upi',NULL,'paid','2026-09-11 09:32:19'),(11,1,6,1,30.00,'cash',30.00,'paid','2026-09-12 08:23:51'),(12,1,6,1,12.50,'cash',12.50,'paid','2026-09-12 09:02:49'),(13,1,6,1,30.00,'cash',30.00,'paid','2026-09-12 09:08:48'),(14,1,6,1,42.50,'cash',42.50,'paid','2026-09-12 09:18:42'),(15,1,6,1,42.50,'cash',49.00,'paid','2026-09-12 10:51:38'),(16,1,6,1,42.50,'cash',80.00,'paid','2026-09-14 13:35:56'),(17,1,6,1,30.00,'cash',30.00,'paid','2026-09-15 02:05:59'),(18,1,6,1,42.50,'cash',47.00,'paid','2026-09-15 02:10:08'),(19,1,6,1,27.50,'cash',30.00,'paid','2026-09-15 06:07:48'),(20,1,6,1,27.50,'cash',30.00,'paid','2026-09-15 06:26:31'),(21,1,6,1,27.50,'cash',30.00,'paid','2026-09-15 06:31:10'),(22,1,6,1,27.50,'cash',30.00,'paid','2026-09-15 06:38:46'),(23,1,6,1,12.50,'cash',15.00,'paid','2026-09-15 06:54:08'),(24,1,6,1,15.00,'cash',20.00,'paid','2026-09-15 08:16:02'),(25,1,6,1,27.50,'cash',30.00,'paid','2026-09-15 08:21:28'),(26,2,11,1,21.75,'cash',30.00,'paid','2026-09-15 09:03:41'),(27,1,6,1,30.00,'cash',30.00,'paid','2026-09-15 09:43:35'),(28,1,6,1,12.50,'cash',16.00,'paid','2026-09-26 01:28:10'),(29,2,11,1,43.50,'cash',50.00,'paid','2026-09-26 01:55:36'),(30,1,6,1,12.50,'cash',13.00,'paid','2026-09-26 03:58:42'),(31,1,6,1,30.00,'cash',30.00,'paid','2026-09-26 05:33:55'),(32,1,6,1,42.50,'cash',50.00,'paid','2026-09-26 05:35:04'),(33,1,6,1,30.00,'cash',30.00,'paid','2026-09-26 06:04:32'),(34,1,6,1,15.00,'cash',20.00,'paid','2026-09-26 06:42:30'),(35,1,6,1,15.00,'cash',15.00,'paid','2026-09-26 06:48:55'),(36,1,6,1,15.00,'cash',15.00,'paid','2026-09-26 07:21:21'),(37,1,6,1,15.00,'cash',20.00,'paid','2026-09-26 07:33:26'),(38,1,6,1,15.00,'cash',15.00,'paid','2026-09-26 07:46:30'),(39,1,6,1,27.50,'cash',30.00,'paid','2026-09-26 07:55:23'),(40,1,6,1,75.00,'cash',75.00,'paid','2026-09-26 08:02:39'),(41,2,11,1,0.00,'upi',NULL,'paid','2026-09-29 04:47:05'),(42,1,6,1,12.50,'cash',13.00,'paid','2026-09-29 05:27:03'),(43,2,11,1,60.00,'upi',NULL,'paid','2026-10-15 08:58:05'),(44,2,11,1,0.00,'cash',23.00,'paid','2026-10-15 09:06:18'),(45,2,11,1,6.75,'cash',7.00,'paid','2026-10-23 11:40:09'),(46,1,6,1,12.50,'cash',13.00,'paid','2026-10-23 13:50:43'),(47,1,6,1,15.00,'cash',20.00,'paid','2026-10-23 18:50:57'),(48,2,11,1,21.75,'cash',23.00,'paid','2026-10-23 21:16:55'),(49,1,6,1,90.00,'cash',100.00,'paid','2026-10-23 23:17:12'),(50,2,11,1,6.75,'cash',8.00,'paid','2026-10-23 23:18:09'),(51,2,11,1,0.00,'cash',8.00,'paid','2026-10-23 23:33:15'),(52,2,11,1,0.00,'cash',8.00,'paid','2026-10-23 23:38:31'),(53,2,11,1,0.00,'cash',5.00,'paid','2026-10-23 23:40:11'),(54,2,11,1,60.00,'cash',60.00,'paid','2026-10-24 04:05:39'),(55,1,6,1,60.00,'cash',60.00,'paid','2026-10-24 04:07:09'),(56,2,11,1,120.00,'cash',120.00,'paid','2026-10-24 04:08:08'),(57,2,11,1,120.00,'cash',120.00,'paid','2026-10-24 04:22:49'),(58,2,11,1,120.00,'cash',120.00,'paid','2026-10-24 04:24:07'),(59,2,11,1,60.00,'cash',102.00,'paid','2026-10-24 04:27:00'),(60,1,6,1,30.00,'cash',30.00,'paid','2026-10-27 17:42:32'),(61,1,6,1,15.00,'cash',15.00,'paid','2026-10-28 03:40:01'),(62,1,6,1,15.00,'cash',15.00,'paid','2026-10-28 03:41:01'),(63,1,6,1,75.00,'cash',75.00,'paid','2026-10-28 04:30:05'),(64,2,11,1,21.75,'cash',23.00,'paid','2026-10-28 04:33:41'),(65,2,11,1,60.00,'cash',60.00,'paid','2026-10-28 04:56:56'),(66,2,11,1,0.00,'cash',2.00,'paid','2026-10-28 05:01:53'),(67,1,6,1,60.00,'cash',66.00,'paid','2026-10-28 05:44:46'),(68,2,11,1,21.75,'cash',22.00,'paid','2026-10-28 06:06:48'),(69,1,6,1,15.00,'cash',15.00,'paid','2026-10-31 10:21:16'),(70,1,6,1,60.00,'cash',70.00,'paid','2026-10-31 11:36:07'),(71,1,6,1,27.50,'cash',40.00,'paid','2026-11-25 10:09:19');
/*!40000 ALTER TABLE `transactions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('worker','admin') DEFAULT 'worker',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES (1,'worker1','password123','worker','2026-08-25 08:39:09');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-29 13:49:37
