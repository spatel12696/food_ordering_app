class Plan {
  final int? id;
  final String selectedDate;
  final double targetCost;
  final double totalCost;

  Plan({
    this.id,
    required this.selectedDate,
    required this.targetCost,
    required this.totalCost,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'selected_date': selectedDate,
    'target_cost': targetCost,
    'total_cost': totalCost,
  };

  static Plan fromMap(Map<String, dynamic> map) {
    return Plan(
      id: map['id'],
      selectedDate: map['selected_date'],
      targetCost: map['target_cost'],
      totalCost: map['total_cost'],
    );
  }
}
