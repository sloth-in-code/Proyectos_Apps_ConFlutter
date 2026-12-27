import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class ExpenseProvider extends ChangeNotifier {
  final List<Transaction> _transactions = [
    Transaction(
      id: '1',
      title: 'Supermercado',
      amount: 45.50,
      date: DateTime.now().subtract(const Duration(hours: 4)),
      type: TransactionType.expense,
      categoryId: 'food',
      note: 'Compras para la semana',
    ),
    Transaction(
      id: '2',
      title: 'Pago de nómina',
      amount: 1200.00,
      date: DateTime.now().subtract(const Duration(days: 2)),
      type: TransactionType.income,
      categoryId: 'salary',
    ),
    Transaction(
      id: '3',
      title: 'Carga de Gasolina',
      amount: 25.00,
      date: DateTime.now().subtract(const Duration(days: 3)),
      type: TransactionType.expense,
      categoryId: 'transport',
    ),
  ];

  final List<Category> _categories = Category.defaultCategories;

  final Map<String, double> _budgetLimits = {
    'food': 200.0,
    'transport': 100.0,
    'services': 150.0,
    'entertainment': 80.0,
  };

  // Getters
  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Category> get categories => List.unmodifiable(_categories);
  Map<String, double> get budgetLimits => Map.unmodifiable(_budgetLimits);

  /// Obtiene los movimientos del mes actual (o de la fecha proporcionada)
  List<Transaction> getTransactionsForMonth([DateTime? date]) {
    final targetDate = date ?? DateTime.now();
    return _transactions.where((tx) {
      return tx.date.year == targetDate.year && tx.date.month == targetDate.month;
    }).toList();
  }

  /// Calcula el balance total (Ingresos - Gastos)
  double get totalBalance => totalIncome - totalExpense;

  /// Calcula el total de ingresos del mes actual
  double get totalIncome {
    final currentMonthTxs = getTransactionsForMonth();
    return currentMonthTxs
        .where((tx) => tx.isIncome)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  /// Calcula el total de gastos del mes actual
  double get totalExpense {
    final currentMonthTxs = getTransactionsForMonth();
    return currentMonthTxs
        .where((tx) => tx.isExpense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  /// Obtiene el total gastado en una categoría específica en el mes actual
  double getSpentForCategory(String categoryId) {
    final currentMonthTxs = getTransactionsForMonth();
    return currentMonthTxs
        .where((tx) => tx.categoryId == categoryId && tx.isExpense)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  /// Busca una categoría por su ID
  Category getCategoryById(String categoryId) {
    return _categories.firstWhere(
      (cat) => cat.id == categoryId,
      orElse: () => const Category(
        id: 'unknown',
        name: 'Otros',
        icon: Icons.help_outline,
        color: Colors.grey,
      ),
    );
  }

  /// Agrega una nueva transacción
  void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction); // Las más recientes primero
    notifyListeners();
  }

  /// Elimina una transacción por su ID
  void deleteTransaction(String id) {
    _transactions.removeWhere((tx) => tx.id == id);
    notifyListeners();
  }

  /// Asigna o actualiza el presupuesto mensual para una categoría
  void setBudgetLimit(String categoryId, double limit) {
    _budgetLimits[categoryId] = limit;
    notifyListeners();
  }
}
