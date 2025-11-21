# Daily Food Cost Planner (Assignment 3)

A Flutter mobile application designed to help users plan their daily
food expenses, track selected food items, and manage daily budgets. This
project demonstrates full CRUD functionality using SQLite as a local
database and showcases clean architecture, reusable widgets, and
structured UI screens.

------------------------------------------------------------------------

## 📱 Features

### ✅ Food Management

-   Add new food items (name + price)
-   Edit existing food entries
-   Delete food items
-   20 default foods inserted on first launch
-   Displayed using a reusable `FoodTile` widget

### ✅ Plan Creation (Add Daily Plan)

-   Select a date using a date picker
-   Enter a target cost (daily budget)
-   Choose food items from the food database
-   Real-time total cost calculation
-   Validation: total cost cannot exceed the target
-   Saves data into `plans` and `plan_items` tables

### ✏️ Plan Editing

-   Reuses the Add Plan Screen in edit mode
-   Pre-filled fields and pre-selected food items
-   Updates the original plan and replaces associated items

### 🔍 View Plan

-   Search plans by date
-   Displays all selected items and costs
-   Supports Update or Delete actions

------------------------------------------------------------------------

## 🗂 Project Structure

    lib/
    │
    ├── db/
    │   └── database_helper.dart   # SQLite database and CRUD logic
    │
    ├── screens/
    │   ├── home_screen.dart       # Main navigation
    │   ├── add_plan_screen.dart   # Create or edit plans
    │   ├── view_plan_screen.dart  # Search and display plans
    │   └── manage_food_screen.dart# Food CRUD operations
    │
    ├── widgets/
    │   └── food_tile.dart         # Reusable UI component
    │
    └── main.dart                  # App entry point & routing

------------------------------------------------------------------------

## 🧱 Database Design

The app uses **SQLite** with three normalized tables:

-   **foods** --- stores all food items\
-   **plans** --- stores each daily plan\
-   **plan_items** --- many-to-many relation between plans and foods

Designed for clean structure and efficient querying.

------------------------------------------------------------------------

## 🚀 Getting Started

### 1️⃣ Install Dependencies

Run the following:

``` bash
flutter pub get
```

### 2️⃣ Run the App

``` bash
flutter run
```

Make sure you have an emulator or physical device connected.

------------------------------------------------------------------------

## 📦 Packages Used

-   `sqflite` -- SQLite database driver
-   `path` -- for constructing database file paths
-   `flutter/material.dart` -- UI components

------------------------------------------------------------------------

## 🎯 Purpose of the App

This app was built for **Assignment 3**, demonstrating: - Local database
integration - Full CRUD operations - Clean architecture - Reusable
widgets - Form validation - Real-time UI updates

------------------------------------------------------------------------
