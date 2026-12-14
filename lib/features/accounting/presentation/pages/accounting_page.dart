import 'package:flutter/material.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/date_range_utils.dart';
import '../../../../data/models/financial_summary_model.dart';
import '../../../admin/presentation/widgets/admin_layout.dart';

class AccountingPage extends StatefulWidget {
  const AccountingPage({super.key});

  @override
  State<AccountingPage> createState() => _AccountingPageState();
}

class _AccountingPageState extends State<AccountingPage> {
  DateRangePreset _selectedPreset = DateRangePreset.currentMonth;
  DateTime? _customStart;
  DateTime? _customEnd;
  FinancialSummaryModel? _summary;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  Future<void> _loadFinancialData() async {
    setState(() => _isLoading = true);

    try {
      final range = DateRangeUtils.getDateRange(
        _selectedPreset,
        customStart: _customStart,
        customEnd: _customEnd,
      );

      // Get financial service from context
      // For now, create mock data
      await Future.delayed(const Duration(seconds: 1));

      final summary = FinancialSummaryModel.empty(range.start, range.end);

      setState(() {
        _summary = summary;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل البيانات: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'الحسابات والتقارير',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Range Selector
            _buildDateRangeSelector(),
            const SizedBox(height: AppSpacing.xl),

            // Loading or Content
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryAccent,
                ),
              )
            else if (_summary != null) ...[
              // Financial Summary
              _buildFinancialSummary(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('الفترة الزمنية', style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: DateRangePreset.values.map((preset) {
              final isSelected = _selectedPreset == preset;
              return _buildPresetChip(preset, isSelected);
            }).toList(),
          ),
          if (_summary != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              DateRangeUtils.formatDateRange(
                _summary!.startDate,
                _summary!.endDate,
              ),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPresetChip(DateRangePreset preset, bool isSelected) {
    return InkWell(
      onTap: () {
        setState(() => _selectedPreset = preset);
        _loadFinancialData();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAccent : AppColors.background,
          border: Border.all(
            color: isSelected ? AppColors.primaryAccent : AppColors.border,
          ),
        ),
        child: Text(
          DateRangeUtils.getLabel(preset),
          style: AppTextStyles.bodyMedium.copyWith(
            color: isSelected ? AppColors.textInverse : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildFinancialSummary() {
    return Column(
      children: [
        // Revenue Section
        _buildSection(
          title: 'الإيرادات',
          icon: Icons.trending_up,
          color: AppColors.success,
          children: [
            _buildMetricCard(
              'إجمالي قيمة الطلبات',
              '${_summary!.grossOrderValue.toStringAsFixed(2)} ج.م',
              'قيمة جميع الطلبات المكتملة قبل الخصومات',
            ),
            _buildMetricCard(
              'الخصومات',
              '-${_summary!.discounts.toStringAsFixed(2)} ج.م',
              'إجمالي الخصومات الممنوحة',
              valueColor: AppColors.warning,
            ),
            _buildMetricCard(
              'المرتجعات والاسترجاعات',
              '-${_summary!.refunds.toStringAsFixed(2)} ج.م',
              'المبالغ المستردة للعملاء',
              valueColor: AppColors.error,
            ),
            _buildMetricCard(
              'صافي إيرادات المبيعات',
              '${_summary!.netSalesRevenue.toStringAsFixed(2)} ج.م',
              'الإيرادات بعد الخصومات والمرتجعات',
              isHighlighted: true,
            ),
            _buildMetricCard(
              'إيرادات الشحن',
              '${_summary!.shippingRevenue.toStringAsFixed(2)} ج.م',
              'رسوم الشحن المحصلة من العملاء',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Costs Section
        _buildSection(
          title: 'التكاليف',
          icon: Icons.trending_down,
          color: AppColors.error,
          children: [
            _buildMetricCard(
              'تكلفة البضاعة المباعة (COGS)',
              '${_summary!.costOfGoodsSold.toStringAsFixed(2)} ج.م',
              'تكلفة المنتجات المباعة (التكلفة التاريخية وقت الطلب)',
            ),
            _buildMetricCard(
              'مصاريف الشحن',
              '${_summary!.shippingExpenses.toStringAsFixed(2)} ج.م',
              'المصاريف الفعلية للشحن',
            ),
            _buildMetricCard(
              'المصاريف التشغيلية',
              '${_summary!.operatingExpenses.toStringAsFixed(2)} ج.م',
              'إجمالي المصروفات (إعلانات، رواتب، إيجار، إلخ)',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Profit Section
        _buildSection(
          title: 'الربحية',
          icon: Icons.account_balance_wallet,
          color: AppColors.primaryAccent,
          children: [
            _buildMetricCard(
              'إجمالي الربح (Gross Profit)',
              '${_summary!.grossProfit.toStringAsFixed(2)} ج.م',
              'صافي الإيرادات - تكلفة البضاعة المباعة',
              isHighlighted: true,
            ),
            _buildMetricCard(
              'هامش الربح الإجمالي',
              '${_summary!.grossMarginPercentage.toStringAsFixed(1)}%',
              '(إجمالي الربح ÷ صافي الإيرادات) × 100',
            ),
            _buildMetricCard(
              'صافي الربح التشغيلي (Net Operating Profit)',
              '${_summary!.netOperatingProfit.toStringAsFixed(2)} ج.م',
              'إجمالي الربح - المصاريف التشغيلية',
              isHighlighted: true,
              valueColor: _summary!.netOperatingProfit >= 0
                  ? AppColors.success
                  : AppColors.error,
            ),
            _buildMetricCard(
              'هامش الربح الصافي',
              '${_summary!.netMarginPercentage.toStringAsFixed(1)}%',
              '(صافي الربح ÷ صافي الإيرادات) × 100',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Orders Section
        _buildSection(
          title: 'الطلبات',
          icon: Icons.shopping_bag,
          color: AppColors.info,
          children: [
            _buildMetricCard(
              'إجمالي الطلبات',
              '${_summary!.orderCount}',
              'جميع الطلبات في الفترة',
            ),
            _buildMetricCard(
              'طلبات مكتملة',
              '${_summary!.completedOrders}',
              'طلبات تم توصيلها أو شحنها',
            ),
            _buildMetricCard(
              'طلبات ملغاة',
              '${_summary!.cancelledOrders}',
              'طلبات تم إلغاؤها',
            ),
            _buildMetricCard(
              'طلبات مرتجعة',
              '${_summary!.returnedOrders}',
              'طلبات مرتجعة كلياً أو جزئياً',
            ),
            _buildMetricCard(
              'متوسط قيمة الطلب (AOV)',
              '${_summary!.averageOrderValue.toStringAsFixed(2)} ج.م',
              'صافي الإيرادات ÷ عدد الطلبات المكتملة',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Inventory Section
        _buildSection(
          title: 'المخزون',
          icon: Icons.inventory,
          color: AppColors.warning,
          children: [
            _buildMetricCard(
              'قيمة المخزون (بالتكلفة)',
              '${_summary!.inventoryValue.toStringAsFixed(2)} ج.م',
              'القيمة الحالية للمخزون بناءً على تكلفة الشراء',
            ),
            _buildMetricCard(
              'القيمة البيعية المحتملة',
              '${_summary!.potentialSellingValue.toStringAsFixed(2)} ج.م',
              'القيمة المحتملة بأسعار البيع الحالية (تقديرية)',
            ),
            _buildMetricCard(
              'الهامش المحتمل (غير محقق)',
              '${_summary!.estimatedPotentialMargin.toStringAsFixed(2)} ج.م',
              'الفرق بين القيمة البيعية والتكلفة (ليس ربح فعلي)',
              valueColor: AppColors.warning,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Cash Flow Section
        _buildSection(
          title: 'التدفق النقدي (معلوماتي)',
          icon: Icons.payments,
          color: AppColors.info,
          children: [
            _buildMetricCard(
              'النقد المحصل',
              '${_summary!.cashCollected.toStringAsFixed(2)} ج.م',
              'المدفوعات الفعلية المستلمة',
            ),
            _buildMetricCard(
              'مصروفات المشتريات',
              '${_summary!.purchaseSpending.toStringAsFixed(2)} ج.م',
              'الأموال المنفقة على شراء المخزون',
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),

        // Disclaimers
        _buildDisclaimers(),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(color: color.withOpacity(0.1)),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(title, style: AppTextStyles.headlineSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    String explanation, {
    bool isHighlighted = false,
    Color? valueColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.primaryLight : AppColors.background,
        border: Border.all(
          color: isHighlighted ? AppColors.primaryAccent : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: isHighlighted
                      ? AppTextStyles.titleMedium.copyWith(
                          color: AppColors.primaryAccent,
                        )
                      : AppTextStyles.titleSmall,
                ),
              ),
              Text(
                value,
                style: AppTextStyles.titleLarge.copyWith(
                  color:
                      valueColor ??
                      (isHighlighted
                          ? AppColors.primaryAccent
                          : AppColors.textPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            explanation,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimers() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        border: Border.all(color: AppColors.info),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline, color: AppColors.info),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'ملاحظات مهمة',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _buildDisclaimerItem(
            'تستخدم الحسابات طريقة المتوسط المرجح لتكلفة البضاعة المباعة.',
          ),
          _buildDisclaimerItem(
            'الأرقام المعروضة تستند إلى البيانات المسجلة في النظام فقط.',
          ),
          _buildDisclaimerItem(
            'صافي الربح التشغيلي لا يشمل الضرائب أو رسوم بوابات الدفع (إن وجدت).',
          ),
          _buildDisclaimerItem(
            'القيمة البيعية المحتملة للمخزون هي تقديرية وليست ربح محقق.',
          ),
          _buildDisclaimerItem(
            'المشتريات تؤثر على التدفق النقدي ولكنها ليست مصروف حتى يتم بيع المخزون.',
          ),
        ],
      ),
    );
  }

  Widget _buildDisclaimerItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(color: AppColors.info)),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
