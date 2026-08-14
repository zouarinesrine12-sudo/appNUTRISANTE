class Meal {
  final int id;
  final String name;
  final double price;
  final String image;
  final double rating;
  final List<String> tags;
  final String calories;
  final String proteins;
  final String carbs;
  final String fats;
  final String allergens;

  Meal({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    this.rating = 4.5,
    required this.tags,
    required this.calories,
    required this.proteins,
    required this.carbs,
    required this.fats,
    required this.allergens,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'image': image,
        'tags': tags,
        'quantity': 1,
      };
}

class CartItem {
  final Meal meal;
  int quantity;

  CartItem({required this.meal, this.quantity = 1});

  double get total => meal.price * quantity;

  Map<String, dynamic> toJson() => {
        'id': meal.id,
        'name': meal.name,
        'price': meal.price,
        'image': meal.image,
        'tags': meal.tags,
        'quantity': quantity,
      };

  factory CartItem.fromJson(Map<String, dynamic> json, List<Meal> allMeals) {
    final meal = allMeals.firstWhere((m) => m.id == json['id']);
    return CartItem(meal: meal, quantity: json['quantity'] ?? 1);
  }
}