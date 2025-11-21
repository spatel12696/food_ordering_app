import 'package:flutter/material.dart';

class FoodTile extends StatelessWidget {
  final String name;
  final double price;

  final bool? isSelected; // Checkbox mode
  final ValueChanged<bool?>? onSelect;

  final VoidCallback? onEdit;   // Manage screen
  final VoidCallback? onDelete;

  const FoodTile({
    super.key,
    required this.name,
    required this.price,
    this.isSelected,
    this.onSelect,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        title: Text(
          name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        subtitle: Text("\$${price.toStringAsFixed(2)}"),
        trailing: _buildTrailing(),
      ),
    );
  }

  Widget _buildTrailing() {
    if (isSelected != null && onSelect != null) {
      // Checkbox mode
      return Checkbox(
        value: isSelected,
        onChanged: onSelect,
      );
    }

    if (onEdit != null && onDelete != null) {
      // Edit + Delete mode
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.blue),
            onPressed: onEdit,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      );
    }

    return Text(
      "\$${price.toStringAsFixed(2)}",
      style: const TextStyle(fontWeight: FontWeight.bold),
    );
  }
}
