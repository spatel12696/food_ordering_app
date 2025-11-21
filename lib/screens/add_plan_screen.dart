import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../widgets/food_tile.dart';

class AddPlanScreen extends StatefulWidget {
  final int? planId;
  final String? existingDate;
  final double? existingTarget;
  final List<Map<String, dynamic>>? existingItems;

  const AddPlanScreen({
    super.key,
    this.planId,
    this.existingDate,
    this.existingTarget,
    this.existingItems,
  });

  @override
  State<AddPlanScreen> createState() => _AddPlanScreenState();
}

class _AddPlanScreenState extends State<AddPlanScreen> {
  final TextEditingController _targetCostController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();

  List<Map<String, dynamic>> foodList = [];
  List<bool> selected = [];
  double totalCost = 0.0;

  bool get isEditMode => widget.planId != null;

  @override
  void initState() {
    super.initState();
    _loadFoodItems();
  }

  Future<void> _loadFoodItems() async {
    final data = await DatabaseHelper.instance.getFoods();
    setState(() {
      foodList = data;
      selected = List<bool>.filled(foodList.length, false);
    });

    // Pre-fill editing data
    if (isEditMode) {
      _dateController.text = widget.existingDate!;
      _targetCostController.text = widget.existingTarget!.toString();

      for (int i = 0; i < foodList.length; i++) {
        for (var item in widget.existingItems!) {
          if (item['name'] == foodList[i]['name']) {
            selected[i] = true;
          }
        }
      }

      _updateTotalCost();
    }
  }

  Future<void> _pickDate() async {
    FocusScope.of(context).unfocus();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      _dateController.text =
      "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  void _updateTotalCost() {
    double sum = 0.0;
    for (int i = 0; i < foodList.length; i++) {
      if (selected[i]) sum += foodList[i]['price'];
    }
    setState(() => totalCost = sum);
  }

  Future<void> _savePlan() async {
    final date = _dateController.text.trim();
    final target = double.tryParse(_targetCostController.text.trim());

    if (date.isEmpty || target == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill date and target cost.")),
      );
      return;
    }

    if (totalCost > target) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Total exceeds target cost.")),
      );
      return;
    }

    final db = DatabaseHelper.instance;

    if (!isEditMode) {
      // NEW PLAN
      final planId = await db.insertPlan(date, target, totalCost);
      for (int i = 0; i < foodList.length; i++) {
        if (selected[i]) {
          await db.insertPlanItem(planId, foodList[i]['id']);
        }
      }
    } else {
      // EDIT PLAN
      final planId = widget.planId!;
      await db.updatePlan(planId, date, target, totalCost);

      await db.deletePlanItems(planId);

      for (int i = 0; i < foodList.length; i++) {
        if (selected[i]) {
          await db.insertPlanItem(planId, foodList[i]['id']);
        }
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEditMode ? "Plan updated!" : "Plan saved!")),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? "Edit Plan" : "Add Plan"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _dateController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: "Select Date",
                suffixIcon: Icon(Icons.calendar_today),
              ),
              onTap: _pickDate,
            ),

            const SizedBox(height: 15),

            TextField(
              controller: _targetCostController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Target Cost"),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Choose Food Items",
                    style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text(
                  "Total: \$${totalCost.toStringAsFixed(2)}",
                  style: TextStyle(
                      fontSize: 16,
                      color: totalCost >
                          (double.tryParse(_targetCostController.text.isEmpty
                              ? "0"
                              : _targetCostController.text) ??
                              999999)
                          ? Colors.red
                          : Colors.green),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: foodList.length,
                itemBuilder: (context, index) {
                  final f = foodList[index];

                  return FoodTile(
                    name: f['name'],
                    price: f['price'],
                    isSelected: selected[index],
                    onSelect: (value) {
                      selected[index] = value!;
                      _updateTotalCost();
                    },
                  );
                },
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _savePlan,
                child: Text(isEditMode ? "Save Changes" : "Save Plan"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
