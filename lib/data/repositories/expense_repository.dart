import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/firebase_service.dart';
import '../models/expense_model.dart';

class ExpenseRepository {
  final FirebaseService _firebaseService;

  ExpenseRepository(this._firebaseService);

  CollectionReference get _expensesCollection =>
      _firebaseService.firestore.collection('expenses');

  /// Create expense
  Future<ExpenseModel> createExpense(ExpenseModel expense) async {
    try {
      final doc = await _expensesCollection.add(expense.toFirestore());
      _firebaseService.logger.i('Expense created: ${doc.id}');
      return expense.copyWith(id: doc.id);
    } catch (e) {
      _firebaseService.logger.e('Failed to create expense', error: e);
      rethrow;
    }
  }

  /// Get expense by ID
  Future<ExpenseModel?> getExpenseById(String expenseId) async {
    try {
      final doc = await _expensesCollection.doc(expenseId).get();
      if (!doc.exists) return null;
      return ExpenseModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get expense', error: e);
      return null;
    }
  }

  /// Get expenses for date range
  Future<List<ExpenseModel>> getExpensesByDateRange({
    required DateTime startDate,
    required DateTime endDate,
    ExpenseCategory? category,
  }) async {
    try {
      Query query = _expensesCollection
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .where('isVoided', isEqualTo: false)
          .orderBy('date', descending: true);

      if (category != null) {
        query = query.where('category', isEqualTo: category.name);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get expenses', error: e);
      return [];
    }
  }

  /// Get all expenses (paginated)
  Future<List<ExpenseModel>> getAllExpenses({
    int limit = 50,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _expensesCollection
          .where('isVoided', isEqualTo: false)
          .orderBy('date', descending: true);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      query = query.limit(limit);

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      _firebaseService.logger.e('Failed to get all expenses', error: e);
      return [];
    }
  }

  /// Void expense (with reason and authorization)
  Future<void> voidExpense({
    required String expenseId,
    required String reason,
    required String voidedBy,
  }) async {
    try {
      await _expensesCollection.doc(expenseId).update({
        'isVoided': true,
        'voidReason': reason,
        'voidedAt': FieldValue.serverTimestamp(),
        'voidedBy': voidedBy,
      });

      _firebaseService.logger.i('Expense voided: $expenseId');
    } catch (e) {
      _firebaseService.logger.e('Failed to void expense', error: e);
      rethrow;
    }
  }

  /// Get total expenses by category for date range
  Future<Map<ExpenseCategory, double>> getExpensesByCategory({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final expenses = await getExpensesByDateRange(
        startDate: startDate,
        endDate: endDate,
      );

      final Map<ExpenseCategory, double> totals = {};

      for (final expense in expenses) {
        totals[expense.category] =
            (totals[expense.category] ?? 0.0) + expense.amount;
      }

      return totals;
    } catch (e) {
      _firebaseService.logger.e('Failed to get expenses by category', error: e);
      return {};
    }
  }
}
