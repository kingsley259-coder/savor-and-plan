# Savor & Plan

Savor & Plan is a PHP and MySQL web app for saving recipes, scheduling meals, and generating a grocery list from the plan. Kingsley Eboh and Jermain Wright built it as a team project for COSC 459 at Morgan State University.

## What it does

- Organizes recipes, dietary preferences, and meals by date and meal type.
- Prevents a user from scheduling two recipes in the same meal slot.
- Combines ingredient quantities across scheduled recipes into a grocery list.
- Separates the permissions of regular users, recipe contributors, and administrators.

## Database design

The MySQL schema has 11 InnoDB tables and 14 foreign keys. Junction tables connect recipes to their ingredients and dietary categories. A unique key on user, date, and meal type protects the planner against duplicate slots. The grocery workflow aggregates recipe ingredient quantities for the selected plan and stores the resulting list separately from the recipes.

## Stack

PHP (PDO), MySQL, HTML, CSS, and JavaScript. The course project was developed and documented for local use with MAMP.

## Download and run locally

- [Reviewed source archive](savor-and-plan-source.zip): the PHP app, assets, schema and seed data, and a local setup guide.
- [Browse the MySQL export](SmartRecipeMealPlanning_Final.sql): tables, constraints, triggers, and fictional seed data.

Extract the archive into your local Apache document root. Import the SQL only into a **disposable local database**: the export recreates the project's tables. Copy the example config and supply your own local database settings. The seeded account passwords were removed; sign up for a fresh local account. Original image credits are included in the archive.
