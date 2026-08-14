import 'package:flutter/material.dart';
import '../../data/meals_data.dart';
import '../../models/meal_model.dart';
import '../../services/cart_service.dart';
import '../widgets/meal_card.dart';
import 'cart_screen.dart';
class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});
  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final CartService _cartService = CartService();
  String _activeFilter = 'all';

  final List<String> filters = ['all', 'Sans gluten', 'Sans lactose', 'Diabétique', 'Faible en sel'];

  List<Meal> get filteredMeals {
    if (_activeFilter == 'all') return mealsData;
    return mealsData.where((m) => m.tags.contains(_activeFilter)).toList();
  }

  Future<void> _addToCart(Meal meal) async {
    await _cartService.addToCart(meal);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produit ajouté au panier'), duration: Duration(seconds: 1)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: const Text('Nos repas'),
  actions: [
    IconButton(
      icon: const Icon(Icons.shopping_cart),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CartScreen()),
        );
      },
    ),
  ],
),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: filters.map((filter) {
                final isActive = filter == _activeFilter;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(filter == 'all' ? 'Tous' : filter),
                    selected: isActive,
                    onSelected: (_) => setState(() => _activeFilter = filter),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.68,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredMeals.length,
              itemBuilder: (context, index) {
                final meal = filteredMeals[index];
                return MealCard(meal: meal, onAdd: () => _addToCart(meal));
              },
            ),
          ),
        ],
      ),
    );
  }
}