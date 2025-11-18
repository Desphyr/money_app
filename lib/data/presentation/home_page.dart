import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:money_app/data/repository/money_repository.dart';
import 'package:money_app/data/model/transaction.dart';
import 'package:money_app/data/presentation/insert_page.dart';
import 'package:money_app/data/presentation/detail_page.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double? _balance;
  double? _income;
  double? _expense;
  final _repo = MoneyRepository();
  List<Transaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _getAllTransactions();
    _loadBalance();
    _loadIncome();
    _loadExpense();
  }

  void _getAllTransactions() async {
    try {
      final tsx = await _repo.getAllTransactions();
      setState(() {
        _transactions = tsx.cast<Transaction>();
      });
    } catch (e) {
      debugPrint('Failed to load transactions: $e');
    }
  }

  void _loadBalance() async {
    try {
      final b = await _repo.getBalance();
      setState(() {
        _balance = b;
      });
    } catch (e) {
      log('Failed to load balance: $e');
    }
  }

  void _loadIncome() async {
    try {
      final i = await _repo.getIncome();
      setState(() {
        _income = i;
      });
    } catch (e) {
      log('Failed to load income: $e');
    }
  }

  void _loadExpense() async {
    try {
      final e = await _repo.getExpense();
      setState(() {
        _expense = e;
      });
    } catch (e) {
      log('Failed to load expense: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Money Tracker'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            children: [
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        size: 48,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Balance",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _balance == null
                            ? "Rp0.0"
                            : "Rp${_balance!.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Card(
                              color: Colors.green.shade50,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.trending_up,
                                      color: Colors.green,
                                      size: 24,
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "Income",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                    Text(
                                      _income == null
                                          ? "Rp0.0"
                                          : "Rp${_income!.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Card(
                              color: Colors.red.shade50,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  children: [
                                    const Icon(
                                      Icons.trending_down,
                                      color: Colors.red,
                                      size: 24,
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      "Expense",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                    Text(
                                      _expense == null
                                          ? "Rp0.0"
                                          : "Rp${_expense!.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                "Recent Transactions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _transactions.isEmpty
                    ? const Center(
                        child: Text(
                          "No transactions yet.\nTap + to add one.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: _transactions.length,
                        itemBuilder: (context, index) {
                          final tx = _transactions[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DetailPage(ts: tx),
                                  ),
                                ).then((result) {
                                  if (result == true) {
                                    _loadBalance();
                                    _loadIncome();
                                    _loadExpense();
                                    _getAllTransactions();
                                  }
                                });
                              },
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: tx.type == 'income'
                                      ? Colors.lightBlue.shade100
                                      : Colors.blue.shade100,
                                  child: Icon(
                                    tx.type == 'income'
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,
                                    color: tx.type == 'income'
                                        ? Colors.lightBlue
                                        : Colors.blue,
                                  ),
                                ),
                                title: Text(tx.description),
                                subtitle: Text(
                                  "${tx.category} • ${tx.date.toLocal().toString().split(' ')[0]}",
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: Text(
                                  "Rp${tx.amount.toStringAsFixed(2)}",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: tx.type == 'income'
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const InsertPage()),
          ).then((_) {
            _loadBalance();
            _loadIncome();
            _loadExpense();
            _getAllTransactions();
          });
        },
        tooltip: 'Add Transaction',
        child: const Icon(Icons.add),
      ),
    );
  }
}