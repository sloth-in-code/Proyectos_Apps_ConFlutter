import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/expense_provider.dart';
import '../widgets/transaction_tile.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'ALL';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final allTransactions = provider.transactions;

    final filteredTransactions = allTransactions.where((tx) {
      if (_filter == 'INCOME' && !tx.isIncome) return false;
      if (_filter == 'EXPENSE' && !tx.isExpense) return false;
      if (_searchQuery.isNotEmpty &&
          !tx.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Movimientos'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Buscar movimiento',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ChoiceChip(
                      label: const Text('Todos'),
                      selected: _filter == 'ALL',
                      onSelected: (selected) {
                        if (selected) setState(() => _filter = 'ALL');
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Ingresos'),
                      selected: _filter == 'INCOME',
                      selectedColor: Colors.green.shade100,
                      onSelected: (selected) {
                        if (selected) setState(() => _filter = 'INCOME');
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Gastos'),
                      selected: _filter == 'EXPENSE',
                      selectedColor: Colors.red.shade100,
                      onSelected: (selected) {
                        if (selected) setState(() => _filter = 'EXPENSE');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: filteredTransactions.isEmpty
                ? const Center(
                    child: Text(
                      'No se encontraron movimientos',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = filteredTransactions[index];
                      final category = provider.getCategoryById(tx.categoryId);
                      return TransactionTile(
                        transaction: tx,
                        category: category,
                        onDelete: () {
                          provider.deleteTransaction(tx.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Movimiento eliminado')),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
