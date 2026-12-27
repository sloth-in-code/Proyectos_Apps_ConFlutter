import 'package:flutter/material.dart';

enum CategoryType { expense, income }

class Category {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final CategoryType type;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.type = CategoryType.expense,
  });

  /// Categorías por defecto para inicializar la aplicación
  static List<Category> get defaultCategories => const [
        Category(
          id: 'food',
          name: 'Comida',
          icon: Icons.restaurant,
          color: Colors.orange,
        ),
        Category(
          id: 'transport',
          name: 'Transporte',
          icon: Icons.directions_bus,
          color: Colors.blue,
        ),
        Category(
          id: 'services',
          name: 'Servicios',
          icon: Icons.receipt_long,
          color: Colors.purple,
        ),
        Category(
          id: 'entertainment',
          name: 'Entretenimiento',
          icon: Icons.movie,
          color: Colors.pink,
        ),
        Category(
          id: 'shopping',
          name: 'Compras',
          icon: Icons.shopping_bag,
          color: Colors.teal,
        ),
        Category(
          id: 'salary',
          name: 'Sueldo',
          icon: Icons.attach_money,
          color: Colors.green,
          type: CategoryType.income,
        ),
        Category(
          id: 'investment',
          name: 'Inversiones',
          icon: Icons.trending_up,
          color: Colors.lightGreen,
          type: CategoryType.income,
        ),
        Category(
          id: 'other',
          name: 'Otros',
          icon: Icons.more_horiz,
          color: Colors.grey,
        ),
      ];
}
