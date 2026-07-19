import 'package:flutter/material.dart';

class AgroMartPage extends StatelessWidget {
  const AgroMartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: _mockProducts.length,
        itemBuilder: (context, index) {
          final product = _mockProducts[index];
          return Card(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 3,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    child: Icon(product.icon, size: 64, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          product.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '₹${product.price}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text('Contact Dealer', style: TextStyle(fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MockProduct {
  final String name;
  final double price;
  final IconData icon;

  _MockProduct({
    required this.name,
    required this.price,
    required this.icon,
  });
}

final List<_MockProduct> _mockProducts = [
  _MockProduct(name: 'Organic NPK Fertilizer (50kg)', price: 1200.0, icon: Icons.grass),
  _MockProduct(name: 'Drip Irrigation Kit (1 Acre)', price: 15000.0, icon: Icons.water_drop),
  _MockProduct(name: 'Cardamom Seedlings (Pack of 100)', price: 2500.0, icon: Icons.local_florist),
  _MockProduct(name: 'Bio-Pesticide Neem Oil (5L)', price: 850.0, icon: Icons.pest_control),
  _MockProduct(name: 'Soil Moisture Sensor Pro', price: 3200.0, icon: Icons.sensors),
  _MockProduct(name: 'Heavy Duty Pruning Shears', price: 450.0, icon: Icons.content_cut),
];
