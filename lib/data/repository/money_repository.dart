import 'package:money_app/data/db/transaction_dao.dart';
import 'package:money_app/data/model/transaction.dart';

class MoneyRepository {
  final moneyDao = TransactionDao();

  Future<int> insertTransaction(Transaction transaction) async {
    return await moneyDao.insertTransaction(transaction);
  }

  Future<List<Transaction>> getAllTransactions() async {
    return await moneyDao.getAllTransaction();
  }

  Future<double> getBalance() async {
    final income = await moneyDao.getIncome();
    final expense = await moneyDao.getExpense();
    return income - expense;
  }

  Future<int> updateTransaction(Transaction transaction) async {
    return await moneyDao.updateTransaction(transaction);
  }

  Future<int> deleteTransaction(int id) async {
    return await moneyDao.deleteTransaction(id);
  }

  Future<double> getIncome() async {
    return await moneyDao.getIncome();
  }

  Future<double> getExpense() async {
    return await moneyDao.getExpense();
  }
}