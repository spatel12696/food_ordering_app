import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../widgets/food_tile.dart';

class ManageFoodScreen extends StatefulWidget {
  const ManageFoodScreen({super.key});

  @override
  State<ManageFoodScreen> createState() => _ManageFoodScreenState();
}

class _ManageFoodScreenState extends State<ManageFoodScreen> {
  List<Map<String, dynamic>> foods = [];

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadFoods();
  }

  Future<void> _loadFoods() async {
    final data = await DatabaseHelper.instance.getFoods();
    setState(() {
      foods = data;
    });
  }

  Future<void> _addFood() async {
    _nameController.clear();
    _priceController.clear();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Food Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Food Name"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final price = double.tryParse(_priceController.text.trim());

              if (name.isNotEmpty && price != null) {
                await DatabaseHelper.instance.insertFood(name, price);
                Navigator.pop(context);
                _loadFoods();
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> _updateFood(int id, String currentName, double currentPrice) async {
    _nameController.text = currentName;
    _priceController.text = currentPrice.toString();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Update Food Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Food Name"),
            ),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              final name = _nameController.text.trim();
              final price = double.tryParse(_priceController.text.trim());

              if (name.isNotEmpty && price != null) {
                await DatabaseHelper.instance.updateFood(id, name, price);
                Navigator.pop(context);
                _loadFoods();
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteFood(int id) async {
    await DatabaseHelper.instance.deleteFood(id);
    _loadFoods();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Food Items"),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addFood,
        child: const Icon(Icons.add),
      ),

      body: foods.isEmpty
          ? const Center(
        child: Text(
          "No foods found.",
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: foods.length,
        itemBuilder: (context, index) {
          final item = foods[index];
          return FoodTile(
            name: item['name'],
            price: item['price'],
            onEdit: () {
              _updateFood(item['id'], item['name'], item['price']);
            },
            onDelete: () {
              _deleteFood(item['id']);
            },
          );
        },
      ),
    );
  }
}
