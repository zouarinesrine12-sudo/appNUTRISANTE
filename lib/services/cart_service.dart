import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/meal_model.dart';
import '../data/meals_data.dart';

class CartService {
  static const String _cartKey = 'nutrisante_cart';

  // Équivalent de getCart()
  Future<List<CartItem>> getCart() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_cartKey);
    if (saved == null) return [];

    final List decoded = jsonDecode(saved);
    return decoded.map((json) => CartItem.fromJson(json, mealsData)).toList();
  }

  // Équivalent de saveCart()
  Future<void> _saveCart(List<CartItem> cart) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(cart.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, encoded);
  }

  // Équivalent de addToCart()
  Future<void> addToCart(Meal meal) async {
    final cart = await getCart();
    final existingIndex = cart.indexWhere((item) => item.meal.id == meal.id);

    if (existingIndex != -1) {
      cart[existingIndex].quantity += 1;
    } else {
      cart.add(CartItem(meal: meal));
    }
    await _saveCart(cart);
  }

  // Équivalent de updateQuantity()
  Future<void> updateQuantity(int mealId, int delta) async {
    final cart = await getCart();
    final index = cart.indexWhere((item) => item.meal.id == mealId);
    if (index == -1) return;

    cart[index].quantity += delta;
    if (cart[index].quantity <= 0) {
      cart.removeAt(index);
    }
    await _saveCart(cart);
  }

  // Équivalent de removeItem()
  Future<void> removeItem(int mealId) async {
    final cart = await getCart();
    cart.removeWhere((item) => item.meal.id == mealId);
    await _saveCart(cart);
  }

  // Équivalent de clearCart()
  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }

  // Équivalent de updateCartCount()
  Future<int> getCartCount() async {
    final cart = await getCart();
    return cart.fold<int>(0, (total, item) => total + item.quantity);
  }
}