import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/financial_summary_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/expense_model.dart';
import '../../data/models/product_model.dart';
import 'firebase_service.dart';

/// Financial calculations service
/// Uses weighted-average cost method for COGS
class FinancialService {
  final FirebaseService _firebaseService;

  FinancialService(this._firebaseService);

  /// Calculate financial summary for date range
  Future<FinancialSummaryModel> calculateFinancialSummary({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      // Fetch orders in date range
      final ordersQuery = await _firebaseService.firestore
          .collection('orders')
          .where(
            'createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          )
          .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();

      final orders = ordersQuery.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();

      // Cost prices live in their own admin-only collection.
      final costs = await _loadProductCosts();

      // Fetch expenses in date range
      final expensesQuery = await _firebaseService.firestore
          .collection('expenses')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .where('isVoided', isEqualTo: false)
          .get();

      final expenses = expensesQuery.docs
          .map((doc) => ExpenseModel.fromFirestore(doc))
          .toList();

      // Calculate order metrics
      final completedOrders = orders
          .where(
            (o) =>
                o.status == OrderStatus.delivered ||
                o.status == OrderStatus.shipped,
          )
          .toList();

      final cancelledOrders = orders
          .where((o) => o.status == OrderStatus.cancelled)
          .toList();

      final returnedOrders = orders
          .where(
            (o) =>
                o.status == OrderStatus.returned ||
                o.status == OrderStatus.partiallyReturned,
          )
          .toList();

      // Calculate revenue metrics
      double grossOrderValue = 0.0;
      double discounts = 0.0;
      double shippingRevenue = 0.0;
      double refunds = 0.0;
      double costOfGoodsSold = 0.0;
      double cashCollected = 0.0;

      for (final order in completedOrders) {
        // Gross order value (before discounts)
        grossOrderValue += order.subtotal;

        // Discounts
        discounts += order.totalDiscount;

        // Shipping revenue
        shippingRevenue += order.shippingFee;

        // COGS - the cost snapshot on older orders, the current cost price
        // for orders placed after costs moved out of the public document.
        for (final item in order.items) {
          final unitCost =
              item.unitCost > 0 ? item.unitCost : (costs[item.productId] ?? 0.0);
          costOfGoodsSold += unitCost * item.quantity;
        }

        // Cash collected (if payment is completed)
        if (order.payment.isPaid) {
          cashCollected += order.total;
        }
      }

      // Calculate refunds from returned orders
      for (final order in returnedOrders) {
        refunds += order.total; // Simplified: full refund
        // In production, handle partial refunds
      }

      // Net sales revenue = Gross - Discounts - Refunds
      final netSalesRevenue = grossOrderValue - discounts - refunds;

      // Operating expenses
      final operatingExpenses = expenses.fold(
        0.0,
        (sum, expense) => sum + expense.amount,
      );

      // Shipping expenses (from expense records)
      final shippingExpenses = expenses
          .where((e) => e.category == ExpenseCategory.shipping)
          .fold(0.0, (sum, e) => sum + e.amount);

      // Gross profit = Net Sales - COGS
      final grossProfit = netSalesRevenue - costOfGoodsSold;

      // Net operating profit = Gross Profit - Operating Expenses
      final netOperatingProfit = grossProfit - operatingExpenses;

      // Get current inventory valuation
      final inventory = await _calculateInventoryValuation(costs);

      // Purchase spending (from expenses or inventory purchases)
      // Simplified: use purchase category expenses
      final purchaseSpending = expenses
          .where(
            (e) =>
                e.category == ExpenseCategory.miscellaneous &&
                e.description.contains('شراء'),
          )
          .fold(0.0, (sum, e) => sum + e.amount);

      return FinancialSummaryModel(
        grossOrderValue: _roundToTwoDecimals(grossOrderValue),
        discounts: _roundToTwoDecimals(discounts),
        netSalesRevenue: _roundToTwoDecimals(netSalesRevenue),
        shippingRevenue: _roundToTwoDecimals(shippingRevenue),
        refunds: _roundToTwoDecimals(refunds),
        costOfGoodsSold: _roundToTwoDecimals(costOfGoodsSold),
        shippingExpenses: _roundToTwoDecimals(shippingExpenses),
        operatingExpenses: _roundToTwoDecimals(operatingExpenses),
        grossProfit: _roundToTwoDecimals(grossProfit),
        netOperatingProfit: _roundToTwoDecimals(netOperatingProfit),
        orderCount: orders.length,
        completedOrders: completedOrders.length,
        cancelledOrders: cancelledOrders.length,
        returnedOrders: returnedOrders.length,
        inventoryValue: inventory['cost']!,
        potentialSellingValue: inventory['selling']!,
        estimatedPotentialMargin: inventory['margin']!,
        cashCollected: _roundToTwoDecimals(cashCollected),
        purchaseSpending: _roundToTwoDecimals(purchaseSpending),
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      _firebaseService.logger.e(
        'Failed to calculate financial summary',
        error: e,
      );
      return FinancialSummaryModel.empty(startDate, endDate);
    }
  }

  /// Cost price per product id, from the admin-only product_costs collection.
  Future<Map<String, double>> _loadProductCosts() async {
    try {
      final snapshot =
          await _firebaseService.firestore.collection('product_costs').get();
      final costs = <String, double>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final cost = (data['costPrice'] as num?)?.toDouble();
        if (cost != null) costs[doc.id] = cost;
      }
      return costs;
    } catch (e) {
      _firebaseService.logger.e('Failed to load product costs', error: e);
      return {};
    }
  }

  /// Calculate current inventory valuation
  Future<Map<String, double>> _calculateInventoryValuation(
    Map<String, double> costs,
  ) async {
    try {
      final productsQuery = await _firebaseService.firestore
          .collection('products')
          .where('isActive', isEqualTo: true)
          .get();

      double inventoryCost = 0.0;
      double inventorySelling = 0.0;

      for (final doc in productsQuery.docs) {
        final product = ProductModel.fromFirestore(doc);
        final stock = product.stock;
        final costPrice = costs[product.id] ?? product.price;

        inventoryCost += costPrice * stock;
        inventorySelling += product.price * stock;
      }

      final margin = inventorySelling - inventoryCost;

      return {
        'cost': _roundToTwoDecimals(inventoryCost),
        'selling': _roundToTwoDecimals(inventorySelling),
        'margin': _roundToTwoDecimals(margin),
      };
    } catch (e) {
      _firebaseService.logger.e(
        'Failed to calculate inventory valuation',
        error: e,
      );
      return {'cost': 0.0, 'selling': 0.0, 'margin': 0.0};
    }
  }

  /// Round to 2 decimal places (monetary precision)
  double _roundToTwoDecimals(double value) {
    return (value * 100).round() / 100;
  }
}
