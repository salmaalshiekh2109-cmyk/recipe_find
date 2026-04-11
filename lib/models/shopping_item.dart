class ShoppingItem {
  final String id;
  final String name;
  final double amount;
  final String unit;
  final bool isChecked;
  final int recipeId;
  final String recipeName;

  const ShoppingItem({
    required this.id,
    required this.name,
    required this.amount,
    required this.unit,
    this.isChecked = false,
    required this.recipeId,
    required this.recipeName,
  });

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    id: json['id'] as String,
    name: json['name'] as String,
    amount: (json['amount'] as num).toDouble(),
    unit: json['unit'] as String? ?? '',
    isChecked: json['isChecked'] as bool? ?? false,
    recipeId: json['recipeId'] as int,
    recipeName: json['recipeName'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'amount': amount,
    'unit': unit,
    'isChecked': isChecked,
    'recipeId': recipeId,
    'recipeName': recipeName,
  };

  ShoppingItem copyWith({double? amount, String? unit, bool? isChecked}) =>
      ShoppingItem(
        id: id,
        name: name,
        amount: amount ?? this.amount,
        unit: unit ?? this.unit,
        isChecked: isChecked ?? this.isChecked,
        recipeId: recipeId,
        recipeName: recipeName,
      );
}
