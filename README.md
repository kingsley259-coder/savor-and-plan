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

## Repository status

This repository currently contains the project overview only. The source archive and reproducible setup steps will be added after the submitted files have been reviewed for sharing.
