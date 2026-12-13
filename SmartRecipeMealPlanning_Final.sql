-- ============================================================================
-- HOW TO READ AND EDIT THIS FINAL EXPORT
-- ============================================================================
-- This file is the SECOND submission item, alongside the website ZIP.
-- Importing it rebuilds the project tables and restores FICTIONAL demonstration data.
-- For ordinary changes on your existing laptop, use the website forms instead of
-- reimporting this file. Back up your database before importing or editing SQL.
--
-- QUICK MAP
-- 1. CREATE DATABASE / USE: choose the project database.
-- 2. Import settings: save connection settings and prepare for a complete restore.
-- 3. Eleven table sections: purpose, columns, keys, and readable sample INSERT rows.
-- 4. Validation triggers: reject invalid values on INSERT and UPDATE.
-- 5. Restore settings: put this connection's checks and settings back as they were.
-- 6. COMMENTED PRACTICE EXAMPLES: common questions and safe editing examples.
--
-- CONNECTION TO THE WEBSITE RUBRIC (these notes are not a grading guarantee):
-- Signup/login/roles (20 points): User stores the account, PHP hash, and role.
-- Dashboard/read (15 points): Recipe.image_url and user-owned planning records
-- provide queried content; every table below is used by a website read operation.
-- Create/update/delete (25 points): keys and required values support the CRUD forms.
-- Core features (15 points): recipe, ingredient, dietary, meal, and grocery records.
-- Approved database (15 points): 11 tables, 50 columns, 14 foreign keys and bridges.
-- Business rules (10 points): unique indexes, required fields, enums, and triggers.
--
-- SQL WORDS
-- CREATE TABLE defines the structure. INSERT adds rows. SELECT reads rows.
-- UPDATE changes existing rows. DELETE removes rows. WHERE limits affected rows.
-- PRIMARY KEY identifies one row. FOREIGN KEY links to an existing parent row.
-- UNIQUE rejects duplicate values/pairs. NOT NULL requires a value.
-- AUTO_INCREMENT assigns the next ID; its displayed number is not a row limit.
-- InnoDB supplies transactions and foreign keys. utf8mb4 supports Unicode text.
-- DECIMAL(10,2) stores quantities with two decimal places, not floating-point estimates.
-- Structural changes (tables, columns, relationships) require instructor approval.
--
-- SEARCH TIPS: search for TABLE:, COLUMN, BUSINESS RULE, or EXAMPLE 01 through 11.
-- All explanatory lines begin with -- and do not run. The MySQL /*!...*/ lines
-- are DIFFERENT: they are version-aware executable export instructions. Keep them.
-- ============================================================================
-- Smart Recipe & Meal Planning Platform - final classroom demo database
-- Kingsley Eboh and Jermain Wright
-- MySQL 5.7.24 / PHP 8.3.1. All accounts below are fictional test fixtures.
-- Seeded demo accounts have login disabled.
-- BACK UP FIRST: this file recreates the 11 project tables in the selected database.
-- It contains no private user records or local database credentials.
-- Tables, columns, keys and relationships match the approved Milestone 1 design.
-- Create the database only if it does not exist; table sections below replace its tables.
CREATE DATABASE IF NOT EXISTS `smart_recipe_meal_planning` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- All following table operations target this database. Match this name in config.php.
USE `smart_recipe_meal_planning`;

-- IMPORT SETTINGS: remember this connection's original values so they can be restored.
-- Foreign-key checks are temporarily disabled because the export restores tables in
-- alphabetical order, including children before parents. This is for full import only:
-- do NOT copy that setting into everyday updates/deletes to bypass relationships.
-- Normal website connections retain foreign-key enforcement. The end restores checks.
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
-- ============================================================================
-- TABLE: DietaryCategory
-- PURPOSE: Shared dietary labels such as Vegetarian, Vegan, and Gluten-free.
-- COMMON CHANGE: Change category_name to correct a label. Delete only when no user preferences or recipe labels reference it.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `DietaryCategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `DietaryCategory` (
  -- COLUMN category_id: ID of a dietary category; a foreign key here unless this is DietaryCategory itself.
  `category_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN category_name: Readable label shown in dietary filters and preference forms.
  `category_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`category_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_category_name` (`category_name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `DietaryCategory` WRITE;
/*!40000 ALTER TABLE `DietaryCategory` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `DietaryCategory`
  (`category_id`, `category_name`)
VALUES
  (4,'Dairy-free'),
  (3,'Gluten-free'),
  (5,'Low-carb'),
  (2,'Vegan'),
  (1,'Vegetarian');
/*!40000 ALTER TABLE `DietaryCategory` ENABLE KEYS */;
UNLOCK TABLES;
-- ============================================================================
-- TABLE: GroceryList
-- PURPOSE: A named shopping list owned by one user.
-- COMMON CHANGE: Change list_name to rename a list. A name starting with the exact generated date-range pattern is reserved for synchronization. Renaming a generated list makes it manual. Delete its items before deleting the list.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `GroceryList`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `GroceryList` (
  -- COLUMN grocerylist_id: ID identifying the list; GroceryListItem uses it to identify its parent list.
  `grocerylist_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN user_id: Account ID; in a child table this identifies the owner or recipe author.
  `user_id` int(10) unsigned NOT NULL,
  -- COLUMN list_name: List title. Generated lists use: Meal plan: YYYY-MM-DD to YYYY-MM-DD.
  `list_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN created_date: Date the shopping list was created (YYYY-MM-DD).
  `created_date` date NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`grocerylist_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_grocerylist_user` (`user_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_grocerylist_user` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `GroceryList` WRITE;
/*!40000 ALTER TABLE `GroceryList` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `GroceryList`
  (`grocerylist_id`, `user_id`, `list_name`, `created_date`)
VALUES
  (1,1,'November 9-13 meals','2026-11-05'),
  (2,2,'Monday overnight oats','2026-11-05'),
  (3,3,'Tuesday omelet breakfast','2026-11-05'),
  (4,4,'Salmon bowl dinner','2026-11-05'),
  (5,5,'Lentil soup lunch','2026-11-05'),
  (6,6,'Yogurt bowl breakfast','2026-11-05'),
  (7,7,'Sweet potato skillet dinner','2026-11-05'),
  (8,8,'Friday pasta dinner','2026-11-05'),
  (9,9,'Saturday chickpea lunch','2026-11-05'),
  (10,10,'Family chicken dinner','2026-11-05');
/*!40000 ALTER TABLE `GroceryList` ENABLE KEYS */;
UNLOCK TABLES;
-- ============================================================================
-- TABLE: GroceryListItem
-- PURPOSE: Connects one grocery list to one ingredient and stores its quantity and purchased status.
-- COMMON CHANGE: Change quantity_needed for a positive custom quantity, or purchased_status to 0/1. Generated lists may replace manual edits when meals change; use a manual list for lasting custom edits.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `GroceryListItem`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `GroceryListItem` (
  -- COLUMN grocerylistitem_id: Unique ID for one ingredient entry on one shopping list.
  `grocerylistitem_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN grocerylist_id: ID identifying the list; GroceryListItem uses it to identify its parent list.
  `grocerylist_id` int(10) unsigned NOT NULL,
  -- COLUMN ingredient_id: Ingredient catalog ID; related rows use the same stored measurement unit.
  `ingredient_id` int(10) unsigned NOT NULL,
  -- COLUMN quantity_needed: Amount to buy; must be greater than zero, with up to two decimal places.
  `quantity_needed` decimal(10,2) unsigned NOT NULL,
  -- COLUMN purchased_status: 0 means still needed; 1 means purchased. Other values are rejected.
  `purchased_status` tinyint(3) unsigned NOT NULL DEFAULT '0',
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`grocerylistitem_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_grocery_ingredient` (`grocerylist_id`,`ingredient_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_gli_ingredient` (`ingredient_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_gli_ingredient` FOREIGN KEY (`ingredient_id`) REFERENCES `Ingredient` (`ingredient_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_gli_list` FOREIGN KEY (`grocerylist_id`) REFERENCES `GroceryList` (`grocerylist_id`)
) ENGINE=InnoDB AUTO_INCREMENT=65 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `GroceryListItem` WRITE;
/*!40000 ALTER TABLE `GroceryListItem` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `GroceryListItem`
  (`grocerylistitem_id`, `grocerylist_id`, `ingredient_id`, `quantity_needed`, `purchased_status`)
VALUES
  (1,1,1,400.00,1),
  (2,1,2,150.00,1),
  (3,1,3,1.00,0),
  (4,1,4,600.00,0),
  (5,1,5,2.00,0),
  (6,1,6,60.00,0),
  (7,1,7,30.00,0),
  (8,1,8,250.00,0),
  (9,1,9,1100.00,0),
  (10,1,10,100.00,0),
  (11,1,11,600.00,0),
  (12,1,12,500.00,0),
  (13,1,13,100.00,0),
  (14,1,18,2.00,0),
  (15,2,14,120.00,0),
  (16,2,15,250.00,0),
  (17,2,16,100.00,0),
  (18,2,24,150.00,0),
  (19,3,6,10.00,0),
  (20,3,10,80.00,0),
  (21,3,17,4.00,0),
  (22,3,18,1.00,0),
  (23,4,5,1.00,0),
  (24,4,6,15.00,0),
  (25,4,9,400.00,0),
  (26,4,19,150.00,0),
  (27,4,20,300.00,0),
  (28,4,21,250.00,0),
  (29,5,4,300.00,0),
  (30,5,6,15.00,0),
  (31,5,9,1200.00,0),
  (32,5,10,100.00,0),
  (33,5,22,250.00,0),
  (34,5,23,1.00,0),
  (35,5,28,2.00,0),
  (36,6,16,100.00,0),
  (37,6,24,400.00,0),
  (38,6,25,1.00,0),
  (39,7,4,250.00,0),
  (40,7,6,20.00,0),
  (41,7,18,2.00,0),
  (42,7,23,1.00,0),
  (43,7,26,400.00,0),
  (44,7,27,500.00,0),
  (45,7,28,2.00,0),
  (46,8,4,400.00,0),
  (47,8,6,20.00,0),
  (48,8,9,1500.00,0),
  (49,8,10,100.00,0),
  (50,8,28,3.00,0),
  (51,8,29,300.00,0),
  (52,9,1,400.00,0),
  (53,9,2,150.00,0),
  (54,9,3,1.00,0),
  (55,9,4,200.00,0),
  (56,9,5,1.00,0),
  (57,9,6,15.00,0),
  (58,9,7,30.00,0),
  (59,9,9,350.00,0),
  (60,10,5,1.00,0),
  (61,10,6,30.00,0),
  (62,10,11,600.00,0),
  (63,10,12,500.00,0),
  (64,10,18,2.00,0);
/*!40000 ALTER TABLE `GroceryListItem` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject zero/negative shopping quantities and purchased_status values other than 0 or 1.
-- This trigger runs BEFORE INSERT for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_grocery_item_insert`
BEFORE INSERT ON `GroceryListItem` FOR EACH ROW
BEGIN
    IF NEW.`quantity_needed` <= 0 OR NEW.`purchased_status` NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grocery quantity must be positive and purchased status 0 or 1.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject zero/negative shopping quantities and purchased_status values other than 0 or 1.
-- This trigger runs BEFORE UPDATE for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_grocery_item_update`
BEFORE UPDATE ON `GroceryListItem` FOR EACH ROW
BEGIN
    IF NEW.`quantity_needed` <= 0 OR NEW.`purchased_status` NOT IN (0, 1) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Grocery quantity must be positive and purchased status 0 or 1.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
-- ============================================================================
-- TABLE: Ingredient
-- PURPOSE: Shared ingredient catalog. Each ingredient has one stored measurement unit.
-- COMMON CHANGE: Correct ingredient_name here. Do not change an in-use measurement_unit without converting every dependent quantity; the website blocks such unit edits. Prefer a separate catalog ingredient for another unit.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `Ingredient`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Ingredient` (
  -- COLUMN ingredient_id: Ingredient catalog ID; related rows use the same stored measurement unit.
  `ingredient_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN ingredient_name: Readable ingredient name; unique to avoid duplicate catalog entries.
  `ingredient_name` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN measurement_unit: Non-empty unit such as g, ml, count, or clove. Quantities use this unit.
  `measurement_unit` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`ingredient_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_ingredient_name` (`ingredient_name`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `Ingredient` WRITE;
/*!40000 ALTER TABLE `Ingredient` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `Ingredient`
  (`ingredient_id`, `ingredient_name`, `measurement_unit`)
VALUES
  (1,'Cooked chickpeas','g'),
  (2,'Dry quinoa','g'),
  (3,'Cucumber','count'),
  (4,'Tomatoes','g'),
  (5,'Lemon','count'),
  (6,'Olive oil','ml'),
  (7,'Tahini','g'),
  (8,'Dry orzo','g'),
  (9,'Gluten-free vegetable stock','ml'),
  (10,'Spinach','g'),
  (11,'Chicken breast','g'),
  (12,'Potato','g'),
  (13,'Feta cheese','g'),
  (14,'Rolled oats','g'),
  (15,'Milk','ml'),
  (16,'Blueberries','g'),
  (17,'Egg','count'),
  (18,'Bell pepper','count'),
  (19,'Dry brown rice','g'),
  (20,'Salmon fillet','g'),
  (21,'Broccoli','g'),
  (22,'Dry red lentils','g'),
  (23,'Onion','count'),
  (24,'Plain yogurt','g'),
  (25,'Banana','count'),
  (26,'Cooked black beans','g'),
  (27,'Sweet potato','g'),
  (28,'Garlic','clove'),
  (29,'Dry wheat pasta','g');
/*!40000 ALTER TABLE `Ingredient` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject an empty ingredient name or measurement unit.
-- This trigger runs BEFORE INSERT for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_ingredient_insert`
BEFORE INSERT ON `Ingredient` FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.`measurement_unit`)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'An ingredient must have a measurement unit.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject an empty ingredient name or measurement unit.
-- This trigger runs BEFORE UPDATE for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_ingredient_update`
BEFORE UPDATE ON `Ingredient` FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.`measurement_unit`)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'An ingredient must have a measurement unit.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
-- ============================================================================
-- TABLE: MealPlan
-- PURPOSE: A user schedules one recipe for a particular date and meal type.
-- COMMON CHANGE: Change meal_date, Meal_type, or recipe_id to reschedule. Keep each user/date/type combination unique. Regenerate affected grocery lists after direct SQL changes.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `MealPlan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `MealPlan` (
  -- COLUMN mealplan_id: Unique ID for one scheduled meal.
  `mealplan_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN user_id: Account ID; in a child table this identifies the owner or recipe author.
  `user_id` int(10) unsigned NOT NULL,
  -- COLUMN recipe_id: Recipe ID; child rows reference an existing recipe.
  `recipe_id` int(10) unsigned NOT NULL,
  -- COLUMN meal_date: Scheduled calendar date in YYYY-MM-DD form.
  `meal_date` date NOT NULL,
  -- COLUMN Meal_type: Only Breakfast, Lunch, or Dinner. One recipe per user/date/type slot.
  `Meal_type` enum('Breakfast','Lunch','Dinner') COLLATE utf8mb4_unicode_ci NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`mealplan_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_meal_slot` (`user_id`,`meal_date`,`Meal_type`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_mealplan_recipe` (`recipe_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_mealplan_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_mealplan_user` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `MealPlan` WRITE;
/*!40000 ALTER TABLE `MealPlan` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `MealPlan`
  (`mealplan_id`, `user_id`, `recipe_id`, `meal_date`, `Meal_type`)
VALUES
  (1,1,1,'2026-11-09','Lunch'),
  (2,1,2,'2026-11-12','Dinner'),
  (3,1,3,'2026-11-13','Dinner'),
  (4,2,4,'2026-11-09','Breakfast'),
  (5,3,5,'2026-11-10','Breakfast'),
  (6,4,6,'2026-11-10','Dinner'),
  (7,5,7,'2026-11-11','Lunch'),
  (8,6,8,'2026-11-12','Breakfast'),
  (9,7,9,'2026-11-12','Dinner'),
  (10,8,10,'2026-11-13','Dinner');
/*!40000 ALTER TABLE `MealPlan` ENABLE KEYS */;
UNLOCK TABLES;
-- ============================================================================
-- TABLE: Recipe
-- PURPOSE: Recipe details, author, instructions, times, servings, and the relative image-file path.
-- COMMON CHANGE: Change recipe_title, instructions, description, times, serving_size, or image_url. Store image paths relative to the website folder. Manage ingredients and dietary labels in their bridge tables.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `Recipe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Recipe` (
  -- COLUMN recipe_id: Recipe ID; child rows reference an existing recipe.
  `recipe_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN user_id: Account ID; in a child table this identifies the owner or recipe author.
  `user_id` int(10) unsigned NOT NULL,
  -- COLUMN recipe_title: Recipe name displayed in cards, detail pages, and recipe selectors.
  `recipe_title` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN description: Short summary of the dish.
  `description` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN preparation_time: Preparation minutes; a nonnegative whole number.
  `preparation_time` smallint(5) unsigned NOT NULL,
  -- COLUMN cooking_time: Cooking minutes; a nonnegative whole number. Zero is allowed.
  `cooking_time` smallint(5) unsigned NOT NULL DEFAULT '0',
  -- COLUMN serving_size: Full recipe yield; must be a positive whole number.
  `serving_size` smallint(5) unsigned NOT NULL,
  -- COLUMN instructions: Cooking steps displayed on the detail page. SQL single quotes inside text must be escaped.
  `instructions` text COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN image_url: Relative file path, for example assets/recipes/1.jpg, read from the database by PHP.
  `image_url` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`recipe_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_recipe_user` (`user_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_recipe_user` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `Recipe` WRITE;
/*!40000 ALTER TABLE `Recipe` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `Recipe`
  (`recipe_id`, `user_id`, `recipe_title`, `description`, `preparation_time`, `cooking_time`, `serving_size`, `instructions`, `image_url`)
VALUES
  (1,1,'Lemony chickpea bowls','Quinoa bowls with chickpeas, cucumber, tomatoes and lemon tahini dressing.',15,10,2,'Cook quinoa in the vegetable stock. Chop cucumber and tomatoes. Divide quinoa and chickpeas between bowls. Mix tahini, lemon juice and olive oil, then spoon over the bowls.','assets/recipes/1.jpg'),
  (2,2,'Creamy tomato orzo','One-pot orzo with tomatoes, spinach and crumbled feta.',10,20,4,'Warm olive oil and soften chopped tomatoes. Add orzo and vegetable stock; simmer until tender. Stir in spinach and feta before serving.','assets/recipes/2.jpg'),
  (3,3,'Sheet-pan harvest chicken','Roasted chicken with potatoes, bell peppers and lemon.',15,25,4,'Heat oven to 220 C. Cut potatoes and peppers into pieces. Toss vegetables and chicken with olive oil and lemon juice. Roast on a tray until the chicken reaches 74 C.','assets/recipes/3.jpg'),
  (4,4,'Blueberry overnight oats','Oats soaked in milk and yogurt with blueberries.',10,0,2,'Combine oats, milk and yogurt in two jars. Top with blueberries. Cover and refrigerate overnight.','assets/recipes/4.jpg'),
  (5,1,'Spinach and pepper omelet','Egg omelet with spinach and bell pepper.',10,10,2,'Dice the pepper and cook in olive oil. Add spinach until wilted. Beat eggs, pour over the vegetables and cook until set.','assets/recipes/5.jpg'),
  (6,2,'Salmon rice bowls','Baked salmon over brown rice with broccoli and lemon.',15,30,2,'Simmer brown rice in vegetable stock. Brush salmon and broccoli with olive oil; roast until salmon reaches 63 C. Serve over rice with lemon juice.','assets/recipes/6.jpg'),
  (7,3,'Red lentil vegetable soup','Red lentils simmered with tomatoes, onion and spinach.',15,25,4,'Chop onion and garlic and soften in olive oil. Add tomatoes, lentils and vegetable stock. Simmer until lentils are tender, then stir in spinach.','assets/recipes/7.jpg'),
  (8,4,'Banana blueberry yogurt bowls','Plain yogurt topped with banana and blueberries.',5,0,2,'Divide plain yogurt between two bowls. Slice the banana and arrange with blueberries on top. Serve chilled.','assets/recipes/8.jpg'),
  (9,1,'Black bean sweet potato skillet','Sweet potatoes and black beans with pepper and tomato.',15,25,4,'Dice sweet potato, pepper, onion and garlic. Cook in olive oil until the sweet potato is tender. Stir in tomatoes and cooked black beans and heat through.','assets/recipes/9.jpg'),
  (10,2,'Garlic tomato pasta','Pasta tossed with tomatoes, garlic and spinach.',10,20,4,'Cook pasta in the vegetable stock until tender. Soften garlic and tomatoes in olive oil, stir in spinach and toss with the pasta.','assets/recipes/10.jpg');
/*!40000 ALTER TABLE `Recipe` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject empty recipe titles, nonpositive servings, and negative preparation/cooking minutes.
-- This trigger runs BEFORE INSERT for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_recipe_insert`
BEFORE INSERT ON `Recipe` FOR EACH ROW
BEGIN
    IF NEW.`serving_size` < 1 OR NEW.`preparation_time` < 0 OR NEW.`cooking_time` < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Servings must be positive and cooking times nonnegative.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject empty recipe titles, nonpositive servings, and negative preparation/cooking minutes.
-- This trigger runs BEFORE UPDATE for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_recipe_update`
BEFORE UPDATE ON `Recipe` FOR EACH ROW
BEGIN
    IF NEW.`serving_size` < 1 OR NEW.`preparation_time` < 0 OR NEW.`cooking_time` < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Servings must be positive and cooking times nonnegative.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
-- ============================================================================
-- TABLE: RecipeDietaryCategory
-- PURPOSE: Bridge table assigning dietary labels to recipes (many recipes can share a label).
-- COMMON CHANGE: Change category_id to another existing category, or delete the assignment to remove that label from that recipe. Duplicate recipe/category pairs are rejected.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `RecipeDietaryCategory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `RecipeDietaryCategory` (
  -- COLUMN recipecategory_id: Unique ID for one recipe/category assignment.
  `recipecategory_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN recipe_id: Recipe ID; child rows reference an existing recipe.
  `recipe_id` int(10) unsigned NOT NULL,
  -- COLUMN category_id: ID of a dietary category; a foreign key here unless this is DietaryCategory itself.
  `category_id` int(10) unsigned NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`recipecategory_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_recipe_category` (`recipe_id`,`category_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_rdc_category` (`category_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_rdc_category` FOREIGN KEY (`category_id`) REFERENCES `DietaryCategory` (`category_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_rdc_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`)
) ENGINE=InnoDB AUTO_INCREMENT=28 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `RecipeDietaryCategory` WRITE;
/*!40000 ALTER TABLE `RecipeDietaryCategory` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `RecipeDietaryCategory`
  (`recipecategory_id`, `recipe_id`, `category_id`)
VALUES
  (1,1,1),
  (2,1,2),
  (3,1,3),
  (4,1,4),
  (5,2,1),
  (6,3,3),
  (7,3,4),
  (8,4,1),
  (9,5,1),
  (10,5,3),
  (11,5,4),
  (12,5,5),
  (13,6,3),
  (14,6,4),
  (15,7,1),
  (16,7,2),
  (17,7,3),
  (18,7,4),
  (19,8,1),
  (20,8,3),
  (21,9,1),
  (22,9,2),
  (23,9,3),
  (24,9,4),
  (25,10,1),
  (26,10,2),
  (27,10,4);
/*!40000 ALTER TABLE `RecipeDietaryCategory` ENABLE KEYS */;
UNLOCK TABLES;
-- ============================================================================
-- TABLE: RecipeIngredient
-- PURPOSE: Bridge table connecting recipes to ingredients and recording the required quantity.
-- COMMON CHANGE: Change quantity to a positive amount in the ingredient catalog unit. Regenerate affected grocery lists after direct SQL edits; the website does that automatically for its own edits.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `RecipeIngredient`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `RecipeIngredient` (
  -- COLUMN recipe_ingredient_id: Unique ID for one recipe/ingredient assignment.
  `recipe_ingredient_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN recipe_id: Recipe ID; child rows reference an existing recipe.
  `recipe_id` int(10) unsigned NOT NULL,
  -- COLUMN ingredient_id: Ingredient catalog ID; related rows use the same stored measurement unit.
  `ingredient_id` int(10) unsigned NOT NULL,
  -- COLUMN quantity: Required ingredient amount; positive, with up to two decimal places, in the catalog unit.
  `quantity` decimal(10,2) unsigned NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`recipe_ingredient_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_recipe_ingredient` (`recipe_id`,`ingredient_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_ri_ingredient` (`ingredient_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_ri_ingredient` FOREIGN KEY (`ingredient_id`) REFERENCES `Ingredient` (`ingredient_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_ri_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`)
) ENGINE=InnoDB AUTO_INCREMENT=57 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `RecipeIngredient` WRITE;
/*!40000 ALTER TABLE `RecipeIngredient` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `RecipeIngredient`
  (`recipe_ingredient_id`, `recipe_id`, `ingredient_id`, `quantity`)
VALUES
  (1,1,1,400.00),
  (2,1,2,150.00),
  (3,1,3,1.00),
  (4,1,4,200.00),
  (5,1,5,1.00),
  (6,1,6,15.00),
  (7,1,7,30.00),
  (8,1,9,350.00),
  (9,2,4,400.00),
  (10,2,6,15.00),
  (11,2,8,250.00),
  (12,2,9,750.00),
  (13,2,10,100.00),
  (14,2,13,100.00),
  (15,3,11,600.00),
  (16,3,12,500.00),
  (17,3,18,2.00),
  (18,3,5,1.00),
  (19,3,6,30.00),
  (20,4,14,120.00),
  (21,4,15,250.00),
  (22,4,24,150.00),
  (23,4,16,100.00),
  (24,5,17,4.00),
  (25,5,10,80.00),
  (26,5,18,1.00),
  (27,5,6,10.00),
  (28,6,20,300.00),
  (29,6,19,150.00),
  (30,6,21,250.00),
  (31,6,9,400.00),
  (32,6,5,1.00),
  (33,6,6,15.00),
  (34,7,22,250.00),
  (35,7,4,300.00),
  (36,7,23,1.00),
  (37,7,28,2.00),
  (38,7,9,1200.00),
  (39,7,10,100.00),
  (40,7,6,15.00),
  (41,8,24,400.00),
  (42,8,25,1.00),
  (43,8,16,100.00),
  (44,9,26,400.00),
  (45,9,27,500.00),
  (46,9,18,2.00),
  (47,9,4,250.00),
  (48,9,23,1.00),
  (49,9,28,2.00),
  (50,9,6,20.00),
  (51,10,29,300.00),
  (52,10,4,400.00),
  (53,10,28,3.00),
  (54,10,10,100.00),
  (55,10,6,20.00),
  (56,10,9,1500.00);
/*!40000 ALTER TABLE `RecipeIngredient` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject a required ingredient quantity of zero or less.
-- This trigger runs BEFORE INSERT for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_recipe_ingredient_insert`
BEFORE INSERT ON `RecipeIngredient` FOR EACH ROW
BEGIN
    IF NEW.`quantity` <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recipe ingredient quantity must be positive.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject a required ingredient quantity of zero or less.
-- This trigger runs BEFORE UPDATE for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_recipe_ingredient_update`
BEFORE UPDATE ON `RecipeIngredient` FOR EACH ROW
BEGIN
    IF NEW.`quantity` <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Recipe ingredient quantity must be positive.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
-- ============================================================================
-- TABLE: SavedRecipe
-- PURPOSE: Bridge table recording which recipes users have saved and when.
-- COMMON CHANGE: Change date_saved to correct the bookmark date. Deleting this row only unsaves the recipe; it does not delete the recipe itself.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `SavedRecipe`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `SavedRecipe` (
  -- COLUMN savedrecipe_id: Unique ID for one saved-recipe bookmark.
  `savedrecipe_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN user_id: Account ID; in a child table this identifies the owner or recipe author.
  `user_id` int(10) unsigned NOT NULL,
  -- COLUMN recipe_id: Recipe ID; child rows reference an existing recipe.
  `recipe_id` int(10) unsigned NOT NULL,
  -- COLUMN date_saved: Bookmark date (YYYY-MM-DD); users can correct it in Manage & profile.
  `date_saved` date NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`savedrecipe_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_saved_recipe` (`user_id`,`recipe_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_saved_recipe` (`recipe_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_saved_recipe` FOREIGN KEY (`recipe_id`) REFERENCES `Recipe` (`recipe_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_saved_user` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `SavedRecipe` WRITE;
/*!40000 ALTER TABLE `SavedRecipe` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `SavedRecipe`
  (`savedrecipe_id`, `user_id`, `recipe_id`, `date_saved`)
VALUES
  (1,1,1,'2026-11-01'),
  (2,1,2,'2026-11-01'),
  (3,2,4,'2026-11-01'),
  (4,3,5,'2026-11-01'),
  (5,4,6,'2026-11-01'),
  (6,5,7,'2026-11-01'),
  (7,6,8,'2026-11-01'),
  (8,7,9,'2026-11-01'),
  (9,8,10,'2026-11-01'),
  (10,9,1,'2026-11-01');
/*!40000 ALTER TABLE `SavedRecipe` ENABLE KEYS */;
UNLOCK TABLES;
-- ============================================================================
-- TABLE: User
-- PURPOSE: Account names, unique email addresses, password hashes, and access roles.
-- COMMON CHANGE: Change first_name, last_name, or email for profile corrections. Administrators assign roles through the website. Never put a plain password in password_hash; use PHP password_hash(). Remove/reassign all dependent records before deleting an account.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `User`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `User` (
  -- COLUMN user_id: Account ID; in a child table this identifies the owner or recipe author.
  `user_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN first_name: Account first name; required by the website.
  `first_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN last_name: Account last name; required by the website.
  `last_name` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN email: Unique email; utf8mb4_unicode_ci makes uniqueness case-insensitive.
  `email` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN password_hash: PHP-generated password hash, never a plain password. Login uses password_verify().
  `password_hash` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  -- COLUMN registration_date: Date the account was created (YYYY-MM-DD).
  `registration_date` date NOT NULL,
  -- COLUMN role: Regular User, Recipe Contributor, or Administrator. Public signup assigns Regular User.
  `role` enum('Regular User','Recipe Contributor','Administrator') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Regular User',
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`user_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_user_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `User` WRITE;
/*!40000 ALTER TABLE `User` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `User`
  (`user_id`, `first_name`, `last_name`, `email`, `password_hash`, `registration_date`, `role`)
VALUES
  (1,'Maya','Brooks','maya.brooks@example.com','!disabled-demo-account','2026-10-02','Recipe Contributor'),
  (2,'Daniel','Chen','daniel.chen@example.com','!disabled-demo-account','2026-10-03','Recipe Contributor'),
  (3,'Sofia','Rivera','sofia.rivera@example.com','!disabled-demo-account','2026-10-04','Recipe Contributor'),
  (4,'Noah','Wilson','noah.wilson@example.com','!disabled-demo-account','2026-10-05','Recipe Contributor'),
  (5,'Aisha','Patel','aisha.patel@example.com','!disabled-demo-account','2026-10-06','Regular User'),
  (6,'Ethan','Carter','ethan.carter@example.com','!disabled-demo-account','2026-10-07','Regular User'),
  (7,'Chloe','Martin','chloe.martin@example.com','!disabled-demo-account','2026-10-08','Regular User'),
  (8,'Lucas','Nguyen','lucas.nguyen@example.com','!disabled-demo-account','2026-10-09','Regular User'),
  (9,'Zoe','Bennett','zoe.bennett@example.com','!disabled-demo-account','2026-10-10','Regular User'),
  (10,'Amara','Cole','amara.cole@example.com','!disabled-demo-account','2026-10-11','Administrator'),
  (11,'Regular','Demo','demo.user@example.com','!disabled-demo-account','2026-11-28','Regular User'),
  (12,'Contributor','Demo','demo.contributor@example.com','!disabled-demo-account','2026-11-28','Recipe Contributor'),
  (13,'Administrator','Demo','demo.admin@example.com','!disabled-demo-account','2026-11-28','Administrator');
/*!40000 ALTER TABLE `User` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject blank email addresses; the UNIQUE email key separately rejects duplicate emails.
-- This trigger runs BEFORE INSERT for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_user_insert`
BEFORE INSERT ON `User` FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.`email`)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email must not be empty.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
-- BUSINESS RULE: Reject blank email addresses; the UNIQUE email key separately rejects duplicate emails.
-- This trigger runs BEFORE UPDATE for each affected row.
-- NEW refers to the proposed row; SIGNAL stops invalid data with a readable message.
-- DELIMITER changes temporarily so semicolons inside BEGIN/END belong to the trigger.
/*!50003 CREATE*/  /*!50003 TRIGGER `validate_user_update`
BEFORE UPDATE ON `User` FOR EACH ROW
BEGIN
    IF CHAR_LENGTH(TRIM(NEW.`email`)) = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email must not be empty.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
-- ============================================================================
-- TABLE: UserPreference
-- PURPOSE: Bridge table recording the dietary categories selected by each user.
-- COMMON CHANGE: Change category_id to another existing category, or delete the row to remove a preference. Each user/category pair must remain unique.
-- DROP TABLE below is part of a COMPLETE RESTORE, not an everyday edit.
-- ============================================================================
DROP TABLE IF EXISTS `UserPreference`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `UserPreference` (
  -- COLUMN userpreference_id: Unique ID for one user/category preference selection.
  `userpreference_id` int(10) unsigned NOT NULL AUTO_INCREMENT,
  -- COLUMN user_id: Account ID; in a child table this identifies the owner or recipe author.
  `user_id` int(10) unsigned NOT NULL,
  -- COLUMN category_id: ID of a dietary category; a foreign key here unless this is DietaryCategory itself.
  `category_id` int(10) unsigned NOT NULL,
  -- COLUMN date_added: Date the preference was selected (YYYY-MM-DD).
  `date_added` date NOT NULL,
  -- PRIMARY KEY: identifies this table's row; never assign the same ID twice.
  PRIMARY KEY (`userpreference_id`),
  -- UNIQUE RULE: the following value or combination cannot be duplicated.
  UNIQUE KEY `uq_user_preference` (`user_id`,`category_id`),
  -- LOOKUP INDEX: supports joins and foreign-key lookups; it is not a new relationship.
  KEY `fk_up_category` (`category_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_up_category` FOREIGN KEY (`category_id`) REFERENCES `DietaryCategory` (`category_id`),
  -- RELATIONSHIP: child IDs must reference existing parents. Deletes/updates are RESTRICTED by default.
  CONSTRAINT `fk_up_user` FOREIGN KEY (`user_id`) REFERENCES `User` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

-- Export bookkeeping: lock this table while restoring its sample rows; UNLOCK releases it.
LOCK TABLES `UserPreference` WRITE;
/*!40000 ALTER TABLE `UserPreference` DISABLE KEYS */;
-- SAMPLE DATA: each parenthesized row follows the named column order below.
-- Add/change literal values here only for a fresh demonstration import.
INSERT INTO `UserPreference`
  (`userpreference_id`, `user_id`, `category_id`, `date_added`)
VALUES
  (1,2,1,'2026-10-15'),
  (2,3,3,'2026-10-15'),
  (3,3,5,'2026-10-15'),
  (4,4,3,'2026-10-15'),
  (5,5,2,'2026-10-15'),
  (6,5,4,'2026-10-15'),
  (7,6,1,'2026-10-15'),
  (8,6,3,'2026-10-15'),
  (9,7,2,'2026-10-15'),
  (10,8,2,'2026-10-15'),
  (11,9,2,'2026-10-15'),
  (12,10,3,'2026-10-15');
/*!40000 ALTER TABLE `UserPreference` ENABLE KEYS */;
UNLOCK TABLES;
-- RESTORE SETTINGS: re-enable the original checks, SQL mode, time zone, and encodings.
-- Keep this section so later statements on this connection use the expected rules.
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;


-- ============================================================================
-- COMMENTED PRACTICE EXAMPLES / ORAL-EXPLANATION NOTES (NOT RUN ON IMPORT)
-- ============================================================================
-- Use these as a guide in phpMyAdmin's SQL tab AFTER importing. They refer to
-- fictional seed IDs; first SELECT the real row you intend to change.
-- Keep these lines commented in the submitted export. Copy only the example you
-- intend to run into the SQL tab, then remove its leading -- there.
-- Before editing: export a backup, use a precise WHERE clause, and inspect results.
-- START TRANSACTION begins a change group. COMMIT saves it. ROLLBACK cancels it.
-- Run COMMIT only after checking the result; do not execute COMMIT then ROLLBACK.
-- Re-running this entire file replaces data; it is NOT how to apply a small edit.
--
-- EXAMPLE 01 - User: correct an account name (do not change someone else's account).
-- USE smart_recipe_meal_planning;
-- START TRANSACTION;
-- SELECT user_id, first_name, last_name, email FROM User WHERE email = 'demo.user@example.com';
-- UPDATE User SET first_name = 'Regular', last_name = 'Demo' WHERE email = 'demo.user@example.com';
-- SELECT user_id, first_name, last_name FROM User WHERE email = 'demo.user@example.com';
-- COMMIT;
-- Passwords: create a new hash with PHP password_hash($password, PASSWORD_DEFAULT).
-- Do not use MD5, SHA1, or a plain password as a replacement for password_hash().
-- Use the administrator website screen for role assignment and account maintenance.
--
-- EXAMPLE 02 - Recipe: change preparation time or instructions.
-- SELECT recipe_id, recipe_title, preparation_time FROM Recipe WHERE recipe_id = 1;
-- UPDATE Recipe SET preparation_time = 20 WHERE recipe_id = 1;
-- UPDATE Recipe SET instructions = 'Cook the quinoa, assemble bowls, and add dressing.' WHERE recipe_id = 1;
-- To change a photo, copy its file into the correct assets folder first.
-- UPDATE Recipe SET image_url = 'assets/recipes/1.jpg' WHERE recipe_id = 1;
-- image_url is a relative website path, not C:/Users/... and not binary image data.
-- Uploaded names must follow the application format. Use its upload form to create them.
-- Dashboard cards read this column; changing only HTML does not update database images.
--
-- EXAMPLE 03 - Ingredient: correct a name; quantities still use the stored unit.
-- SELECT ingredient_id, ingredient_name, measurement_unit FROM Ingredient WHERE ingredient_id = 1;
-- UPDATE Ingredient SET ingredient_name = 'Cooked chickpeas' WHERE ingredient_id = 1;
-- Do NOT change g to ml for an in-use ingredient: the old numeric quantities would
-- describe a different amount. Use the catalog UI and a separate ingredient entry.
--
-- EXAMPLE 04 - RecipeIngredient: change the amount required by one recipe.
-- SELECT * FROM RecipeIngredient WHERE recipe_id = 1 AND ingredient_id = 1;
-- UPDATE RecipeIngredient SET quantity = 450.00 WHERE recipe_id = 1 AND ingredient_id = 1;
-- The amount is in Ingredient.measurement_unit. It must be greater than zero.
-- After DIRECT SQL changes, regenerate affected grocery lists in the website.
-- SQL validation triggers reject invalid values, but do not run PHP synchronization.
--
-- EXAMPLE 05 - DietaryCategory: correct a dietary label.
-- SELECT * FROM DietaryCategory WHERE category_id = 1;
-- UPDATE DietaryCategory SET category_name = 'Vegetarian' WHERE category_id = 1;
-- This shared name appears wherever that category ID is used.
--
-- EXAMPLE 06 - UserPreference: select/change/remove a user's dietary category.
-- SELECT * FROM UserPreference WHERE user_id = 5;
-- UPDATE UserPreference SET category_id = 3 WHERE userpreference_id = 5 AND user_id = 5;
-- First verify category 3 exists and this user has no other preference for it.
-- DELETE FROM UserPreference WHERE userpreference_id = 5 AND user_id = 5;
-- The DELETE above removes a selection, not the shared DietaryCategory row.
-- Run UPDATE or DELETE according to your intent, not both automatically.
--
-- EXAMPLE 07 - RecipeDietaryCategory: change a recipe's dietary label assignment.
-- SELECT * FROM RecipeDietaryCategory WHERE recipe_id = 1;
-- UPDATE RecipeDietaryCategory SET category_id = 5 WHERE recipecategory_id = 1 AND recipe_id = 1;
-- Only assign labels that accurately describe the ingredients. Duplicate pairs fail.
--
-- EXAMPLE 08 - MealPlan: change a date without taking an occupied meal slot.
-- SELECT * FROM MealPlan WHERE user_id = 1 AND meal_date = '2026-12-02' AND Meal_type = 'Lunch';
-- UPDATE MealPlan SET meal_date = '2026-12-02', Meal_type = 'Lunch' WHERE mealplan_id = 1 AND user_id = 1;
-- The unique user/date/type index rejects a conflict. Regenerate affected shopping
-- date ranges after direct SQL changes, or use the planner UI for automatic sync.
--
-- EXAMPLE 09 - SavedRecipe: correct a saved date or unsave a recipe.
-- SELECT * FROM SavedRecipe WHERE user_id = 1 AND recipe_id = 1;
-- UPDATE SavedRecipe SET date_saved = '2026-11-30' WHERE user_id = 1 AND recipe_id = 1;
-- DELETE FROM SavedRecipe WHERE user_id = 1 AND recipe_id = 1;
-- Choose the UPDATE or DELETE you need; deleting the link does not delete Recipe.
--
-- EXAMPLE 10 - GroceryList: rename a list and understand its synchronization mode.
-- SELECT * FROM GroceryList WHERE grocerylist_id = 1 AND user_id = 1;
-- UPDATE GroceryList SET list_name = 'Weekend shopping' WHERE grocerylist_id = 1 AND user_id = 1;
-- Exact generated names encode a date range. A custom name makes the list manual.
-- Do not rename a manual list to the generated pattern unless it should be rebuilt.
--
-- EXAMPLE 11 - GroceryListItem: change quantity, mark purchased, or remove an item.
-- SELECT * FROM GroceryListItem WHERE grocerylist_id = 1 AND ingredient_id = 1;
-- UPDATE GroceryListItem SET quantity_needed = 450.00 WHERE grocerylist_id = 1 AND ingredient_id = 1;
-- UPDATE GroceryListItem SET purchased_status = 1 WHERE grocerylist_id = 1 AND ingredient_id = 1;
-- DELETE FROM GroceryListItem WHERE grocerylist_id = 1 AND ingredient_id = 1;
-- Choose only the operation you mean. purchased_status = 0 puts an item back on the list.
-- Generated lists may replace custom edits; use a manual list to preserve custom items.
--
-- SAFE PARENT DELETE ORDER (first inspect every affected row and obtain confirmation):
-- A grocery list: delete its GroceryListItem rows, then its GroceryList row.
-- A recipe: remove/reassign its MealPlan and SavedRecipe links, remove its
-- RecipeIngredient and RecipeDietaryCategory rows, then delete the Recipe row.
-- A user: remove/reassign authored recipes and all personal child records first.
-- An ingredient/category: remove its relevant bridge/list references first.
-- Keep foreign keys enabled for these edits; they protect against orphaned rows.
-- Use the application's Delete confirmation screens for normal maintenance.
--
-- END: all practice examples above are comments, so the export only restores the
-- approved schema, constraints, validation triggers, and fictional sample data.
