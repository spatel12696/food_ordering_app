import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB("food_ordering.db");
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // -------- TABLE: foods --------
    await db.execute('''
      CREATE TABLE foods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL
      );
    ''');

    // -------- TABLE: plans --------
    await db.execute('''
      CREATE TABLE plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        selected_date TEXT NOT NULL,
        target_cost REAL NOT NULL,
        total_cost REAL NOT NULL
      );
    ''');

    // -------- TABLE: plan_items --------
    await db.execute('''
      CREATE TABLE plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_id INTEGER NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES plans(id),
        FOREIGN KEY (food_id) REFERENCES foods(id)
      );
    ''');

    // -------- INSERT DEFAULT 20 FOOD ITEMS --------
    const foods = [
      ["Pizza Slice", 4.50],
      ["Burger", 6.99],
      ["Pasta", 8.50],
      ["Salad", 5.25],
      ["Chicken Wrap", 7.00],
      ["Fries", 2.99],
      ["Sushi Roll", 9.50],
      ["Tacos", 3.99],
      ["Sandwich", 4.99],
      ["Noodles", 7.25],
      ["Steak", 12.50],
      ["Soup", 3.75],
      ["Ice Cream", 2.50],
      ["Smoothie", 4.75],
      ["Coffee", 1.99],
      ["Tea", 1.50],
      ["Chocolate Cake", 3.50],
      ["Pancakes", 4.25],
      ["Waffles", 4.50],
      ["Falafel", 6.00],
    ];

    for (var food in foods) {
      await db.insert("foods", {"name": food[0], "price": food[1]});
    }
  }

  // ========================================================
  //                     FOOD CRUD
  // ========================================================

  Future<List<Map<String, dynamic>>> getFoods() async {
    final db = await instance.database;
    return db.query("foods", orderBy: "name ASC");
  }

  Future<int> insertFood(String name, double price) async {
    final db = await instance.database;
    return db.insert("foods", {"name": name, "price": price});
  }

  Future<int> updateFood(int id, String name, double price) async {
    final db = await instance.database;
    return db.update(
      "foods",
      {"name": name, "price": price},
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<int> deleteFood(int id) async {
    final db = await instance.database;
    return db.delete(
      "foods",
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // ========================================================
  //                     PLAN CRUD
  // ========================================================

  Future<int> insertPlan(String date, double target, double total) async {
    final db = await instance.database;
    return db.insert("plans", {
      "selected_date": date,
      "target_cost": target,
      "total_cost": total,
    });
  }

  Future<Map<String, dynamic>?> getPlanByDate(String date) async {
    final db = await instance.database;
    final result = await db.query(
      "plans",
      where: "selected_date = ?",
      whereArgs: [date],
    );
    return result.isNotEmpty ? result.first : null;
  }

  // -------- UPDATE PLAN --------
  Future<int> updatePlan(
      int id, String date, double target, double total) async {
    final db = await instance.database;
    return db.update(
      "plans",
      {
        "selected_date": date,
        "target_cost": target,
        "total_cost": total,
      },
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // -------- DELETE PLAN --------
  Future<int> deletePlan(int id) async {
    final db = await instance.database;
    return db.delete(
      "plans",
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // ========================================================
  //                 PLAN ITEMS CRUD
  // ========================================================

  Future<void> insertPlanItem(int planId, int foodId) async {
    final db = await instance.database;
    await db.insert("plan_items", {
      "plan_id": planId,
      "food_id": foodId,
    });
  }

  Future<List<Map<String, dynamic>>> getPlanItems(int planId) async {
    final db = await instance.database;
    return db.rawQuery('''
      SELECT foods.name, foods.price
      FROM plan_items
      INNER JOIN foods ON foods.id = plan_items.food_id
      WHERE plan_items.plan_id = ?
    ''', [planId]);
  }

  // -------- DELETE ALL ITEMS FOR A PLAN --------
  Future<int> deletePlanItems(int planId) async {
    final db = await instance.database;
    return db.delete(
      "plan_items",
      where: "plan_id = ?",
      whereArgs: [planId],
    );
  }
}
