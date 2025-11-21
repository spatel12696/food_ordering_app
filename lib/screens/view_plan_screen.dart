import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import 'add_plan_screen.dart';

class ViewPlanScreen extends StatefulWidget {
  const ViewPlanScreen({super.key});

  @override
  State<ViewPlanScreen> createState() => _ViewPlanScreenState();
}

class _ViewPlanScreenState extends State<ViewPlanScreen> {
  final TextEditingController _dateController = TextEditingController();

  Map<String, dynamic>? planData;
  List<Map<String, dynamic>> foodItems = [];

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

  Future<void> _searchPlan() async {
    final db = DatabaseHelper.instance;
    final date = _dateController.text.trim();
    if (date.isEmpty) return;

    final result = await db.getPlanByDate(date);

    if (result == null) {
      setState(() {
        planData = null;
        foodItems = [];
      });
      return;
    }

    final items = await db.getPlanItems(result['id']);

    setState(() {
      planData = result;
      foodItems = items;
    });
  }

  Future<void> _deletePlan() async {
    final db = DatabaseHelper.instance;

    await db.deletePlanItems(planData!['id']);
    await db.deletePlan(planData!['id']);

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Plan deleted")));

    setState(() {
      planData = null;
      foodItems = [];
    });
  }

  Future<void> _updatePlan() async {
    final updated = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPlanScreen(
          planId: planData!['id'],
          existingDate: planData!['selected_date'],
          existingTarget: planData!['target_cost'],
          existingItems: foodItems,
        ),
      ),
    );

    if (updated == true) {
      _searchPlan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("View Plan")),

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

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _searchPlan,
                child: const Text("Search Plan"),
              ),
            ),

            const SizedBox(height: 20),

            planData == null
                ? const Text("No plan found for this date.",
                style: TextStyle(fontSize: 18, color: Colors.grey))
                : Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Date: ${planData!['selected_date']}"),
                  Text("Target Cost: \$${planData!['target_cost']}"),
                  Text("Total Cost: \$${planData!['total_cost']}"),

                  const SizedBox(height: 20),
                  const Text("Food Items:",
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),

                  Expanded(
                    child: ListView.builder(
                      itemCount: foodItems.length,
                      itemBuilder: (_, i) {
                        final f = foodItems[i];
                        return ListTile(
                          title: Text(f['name']),
                          trailing: Text("\$${f['price']}"),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _updatePlan,
                          child: const Text("Update Plan"),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _deletePlan,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red),
                          child: const Text("Delete Plan"),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
