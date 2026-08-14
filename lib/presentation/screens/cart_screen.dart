import 'package:flutter/material.dart';
import '../../models/meal_model.dart';
import '../../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final CartService _cartService = CartService();
  late Future<List<CartItem>> _cartFuture;

  @override
  void initState() {
    super.initState();
    _cartFuture = _cartService.getCart();
  }

  void _refresh() => setState(() => _cartFuture = _cartService.getCart());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: FutureBuilder<List<CartItem>>(
        future: _cartFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final cart = snapshot.data!;
          if (cart.isEmpty) return const Center(child: Text('Votre panier est vide'));

          final subtotal = cart.fold<double>(0, (sum, item) => sum + item.total);
          final delivery = subtotal > 50 ? 0.0 : 5.90;
          final total = subtotal + delivery;

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: cart.length,
                  itemBuilder: (context, i) {
                    final item = cart[i];
                    return ListTile(
                      leading: Image.network(item.meal.image, width: 56, height: 56, fit: BoxFit.cover),
                      title: Text(item.meal.name),
                      subtitle: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: () async {
                              await _cartService.updateQuantity(item.meal.id, -1);
                              _refresh();
                            },
                          ),
                          Text('${item.quantity}'),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () async {
                              await _cartService.updateQuantity(item.meal.id, 1);
                              _refresh();
                            },
                          ),
                        ],
                      ),
                      trailing: Text('${item.total.toStringAsFixed(2)} DT'),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Sous-total'), Text('${subtotal.toStringAsFixed(2)} DT'),
                    ]),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Livraison'), Text(delivery == 0 ? 'Gratuite' : '${delivery.toStringAsFixed(2)} DT'),
                    ]),
                    const Divider(),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('Total TTC', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('${total.toStringAsFixed(2)} DT', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(onPressed: () {}, child: const Text('Procéder au paiement')),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}