import 'package:equatable/equatable.dart';

/// Financial summary for a given date range
/// All amounts in base currency (EGP)
class FinancialSummaryModel extends Equatable {
  // Revenue Metrics
  final double
  grossOrderValue; // Total of all completed orders before discounts
  final double discounts; // Total discounts given
  final double netSalesRevenue; // Gross - Discounts - Refunds
  final double shippingRevenue; // Shipping fees collected
  final double refunds; // Total refunded to customers

  // Cost Metrics
  final double costOfGoodsSold; // COGS using weighted average or FIFO
  final double shippingExpenses; // Actual shipping costs paid
  final double operatingExpenses; // Sum of all expenses in period

  // Profit Metrics
  final double grossProfit; // Net Sales - COGS
  final double netOperatingProfit; // Gross Profit - Operating Expenses

  // Order Metrics
  final int orderCount;
  final int completedOrders;
  final int cancelledOrders;
  final int returnedOrders;

  // Inventory Metrics
  final double inventoryValue; // Current inventory at cost
  final double potentialSellingValue; // Inventory at current selling prices
  final double estimatedPotentialMargin; // Difference (not realized profit)

  // Cash Flow (informational)
  final double cashCollected; // Actual payments received
  final double purchaseSpending; // Money spent on inventory purchases

  // Date Range
  final DateTime startDate;
  final DateTime endDate;

  const FinancialSummaryModel({
    required this.grossOrderValue,
    required this.discounts,
    required this.netSalesRevenue,
    required this.shippingRevenue,
    required this.refunds,
    required this.costOfGoodsSold,
    required this.shippingExpenses,
    required this.operatingExpenses,
    required this.grossProfit,
    required this.netOperatingProfit,
    required this.orderCount,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.returnedOrders,
    required this.inventoryValue,
    required this.potentialSellingValue,
    required this.estimatedPotentialMargin,
    required this.cashCollected,
    required this.purchaseSpending,
    required this.startDate,
    required this.endDate,
  });

  // Average order value
  double get averageOrderValue =>
      completedOrders > 0 ? netSalesRevenue / completedOrders : 0.0;

  // Gross margin percentage
  double get grossMarginPercentage =>
      netSalesRevenue > 0 ? (grossProfit / netSalesRevenue) * 100 : 0.0;

  // Net margin percentage
  double get netMarginPercentage =>
      netSalesRevenue > 0 ? (netOperatingProfit / netSalesRevenue) * 100 : 0.0;

  // Empty summary
  factory FinancialSummaryModel.empty(DateTime startDate, DateTime endDate) {
    return FinancialSummaryModel(
      grossOrderValue: 0.0,
      discounts: 0.0,
      netSalesRevenue: 0.0,
      shippingRevenue: 0.0,
      refunds: 0.0,
      costOfGoodsSold: 0.0,
      shippingExpenses: 0.0,
      operatingExpenses: 0.0,
      grossProfit: 0.0,
      netOperatingProfit: 0.0,
      orderCount: 0,
      completedOrders: 0,
      cancelledOrders: 0,
      returnedOrders: 0,
      inventoryValue: 0.0,
      potentialSellingValue: 0.0,
      estimatedPotentialMargin: 0.0,
      cashCollected: 0.0,
      purchaseSpending: 0.0,
      startDate: startDate,
      endDate: endDate,
    );
  }

  @override
  List<Object?> get props => [
    grossOrderValue,
    discounts,
    netSalesRevenue,
    shippingRevenue,
    refunds,
    costOfGoodsSold,
    shippingExpenses,
    operatingExpenses,
    grossProfit,
    netOperatingProfit,
    orderCount,
    completedOrders,
    cancelledOrders,
    returnedOrders,
    inventoryValue,
    potentialSellingValue,
    estimatedPotentialMargin,
    cashCollected,
    purchaseSpending,
    startDate,
    endDate,
  ];
}
