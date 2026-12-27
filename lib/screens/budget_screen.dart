import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category.dart';
import '../state/expense_provider.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  void _showSetBudgetDialog(BuildContext context, Category category, double currentLimit) {
    final controller = TextEditingController(
      text: currentLimit > 0 ? currentLimit.toStringAsFixed(0) : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Presupuesto para ${category.name}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Límite Mensual (\$)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final newLimit = double.tryParse(controller.text.trim()) ?? 0.0;
              context.read<ExpenseProvider>().setBudgetLimit(category.id, newLimit);
              Navigator.of(ctx).pop();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final expenseCategories = provider.categories
        .where((cat) => cat.type == CategoryType.expense)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Presupuestos y Categorías'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: expenseCategories.length,
        itemBuilder: (context, index) {
          final category = expenseCategories[index];
          final spent = provider.getSpentForCategory(category.id);
          final limit = provider.budgetLimits[category.id] ?? 0.0;
          final percentage = limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
          final isExceeded = limit > 0 && spent > limit;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: category.color.withAlpha(40),
                        child: Icon(category.icon, color: category.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              limit > 0
                                  ? 'Gastado \$${spent.toStringAsFixed(2)} de \$${limit.toStringAsFixed(2)}'
                                  : 'Sin presupuesto asignado',
                              style: TextStyle(
                                color: isExceeded ? Colors.red : Colors.grey.shade700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showSetBudgetDialog(context, category, limit),
                      ),
                    ],
                  ),
                  if (limit > 0) ...[
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                      value: percentage,
                      backgroundColor: Colors.grey.shade200,
                      color: isExceeded ? Colors.red : category.color,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${(percentage * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isExceeded ? Colors.red : category.color,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
