import 'package:money_app/data/db/db_helper.dart';
import 'package:money_app/data/model/transaction.dart';
import 'package:logger/logger.dart';

class TransactionDao {
  final _logger = Logger();
  final dbHelper = DbHelper();
  Future<int> insertTransaction
  (Transaction transaction) async {
    final db = await dbHelper.database;
    return await db.insert('Transactions', transaction.toMap());
  }

  Future<List<Transaction>> getAllTransaction() async {
    final db = await dbHelper.database;
    final result = await db.query('Transactions');
    for (var map in result) {
      _logger.d('Transaction from DB: ${Transaction.fromMap(map).toJson()}');
    }
    return result.map((map) => Transaction.fromMap(map)).toList();
  }

    Future<double> getIncome() async {
      final db = await dbHelper.database;
      final incomeResult = await db.rawQuery(
        'SELECT SUM (amount) as total_income FROM transactions WHERE TYPE = ?',
        ['income'],
      );
      return (incomeResult.first['total_income'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> getExpense() async {
      final db = await dbHelper.database;
      final expenseResult = await db.rawQuery(
        'SELECT SUM (amount) as total_expense FROM transactions WHERE TYPE = ?',
        ['expense'],
      );
      return (expenseResult.first['total_expense'] as num?)?.toDouble() ?? 0.0;
    }

  Future<int> updateTransaction(Transaction transaction) async {
    final db = await dbHelper.database;
    return await db.update(
      'Transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await dbHelper.database;
    return await db.delete(
      'Transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}