import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/models/product_model.dart';
import '../widgets/admin_layout.dart';

class NewInventoryPage extends StatefulWidget {
  const NewInventoryPage({super.key});

  @override
  State<NewInventoryPage> createState() => _NewInventoryPageState();
}

class _NewInventoryPageState extends State<NewInventoryPage> {
  String _searchQuery = '';
  String? _filterCategory;
  String? _filterStatus;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    return AdminLayout(
      title: 'إدارة المنتجات والمخزون',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Actions
            _buildHeader(context, isMobile),
            const SizedBox(height: 24),

            // Stats Cards
            _buildStatsCards(context, isMobile),
            const SizedBox(height: 32),

            // Filters and Search
            _buildFiltersAndSearch(context, isMobile),
            const SizedBox(height: 24),

            // Products Table
            _buildProductsTable(context, isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isMobile) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'عرض المنتجات (١-٦ من ٨٤ منتج)',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        if (!isMobile)
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.file_download, size: 20),
            label: const Text('تصدير ملف CSV'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.textPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: () => context.go('/admin/products/new'),
          icon: const Icon(Icons.add, size: 20),
          label: Text(isMobile ? 'إضافة' : 'إضافة منتج جديد'),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 20,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsCards(BuildContext context, bool isMobile) {
    final stats = [
      {
        'icon': Icons.inventory_2,
        'title': 'القيمة الإجمالية للمخزون',
        'value': '\$48,250.00',
        'subtitle': 'متوسط هامش الربح 2: 64.2%',
        'color': AppColors.primaryAccent,
      },
      {
        'icon': Icons.shopping_cart,
        'title': 'منتج الكمية يؤهلها لإضافتها',
        'value': '2',
        'subtitle': 'جاهزة قيد التنبيه فى المخزون',
        'color': AppColors.error,
      },
      {
        'icon': Icons.warning,
        'title': 'المنتجات التي تحتاج لجودة',
        'value': '5',
        'subtitle': 'يطالب بإصدار أمر ترويج',
        'color': AppColors.warning,
      },
      {
        'icon': Icons.local_shipping,
        'title': 'المنتجات الجديدة',
        'value': '84',
        'subtitle': 'مرنوع على 6 فئات قادرة',
        'color': AppColors.info,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = isMobile ? 2 : 4;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: isMobile ? 12 : 16,
            mainAxisSpacing: isMobile ? 12 : 16,
            childAspectRatio: isMobile ? 1.1 : 1.3,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final stat = stats[index];
            return _buildStatCard(
              stat['icon'] as IconData,
              stat['title'] as String,
              stat['value'] as String,
              stat['subtitle'] as String,
              stat['color'] as Color,
              isMobile,
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(
    IconData icon,
    String title,
    String value,
    String subtitle,
    Color color,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: isMobile ? 20 : 24),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: (isMobile ? AppTextStyles.bodySmall : AppTextStyles.bodyMedium).copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: (isMobile ? AppTextStyles.titleLarge : AppTextStyles.headlineSmall).copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersAndSearch(BuildContext context, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          if (isMobile) ...[
            TextField(
              decoration: InputDecoration(
                hintText: 'بحث بالاسم الرمز الكودى أو SKU...',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _filterCategory,
                    decoration: InputDecoration(
                      labelText: 'حالة المخزون',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('الكل')),
                      DropdownMenuItem(value: 'in-stock', child: Text('متوفر')),
                      DropdownMenuItem(value: 'low-stock', child: Text('قليل')),
                      DropdownMenuItem(value: 'out-of-stock', child: Text('نفذ')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterStatus = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _filterCategory,
                    decoration: InputDecoration(
                      labelText: 'الفئة',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل')),
                      DropdownMenuItem(value: 'watches', child: Text('ساعات')),
                      DropdownMenuItem(value: 'bags', child: Text('حقائب')),
                      DropdownMenuItem(value: 'wallets', child: Text('محافظ')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterCategory = value;
                      });
                    },
                  ),
                ),
              ],
            ),
          ] else
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.view_list),
                  onPressed: () {},
                ),
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () {},
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    value: null,
                    decoration: InputDecoration(
                      labelText: 'الإجراء الأخير (إضافي)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'all', child: Text('الكل')),
                      DropdownMenuItem(value: 'recent', child: Text('الأحدث')),
                    ],
                    onChanged: (value) {},
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    value: _filterStatus,
                    decoration: InputDecoration(
                      labelText: 'حالة المخزون التنبيه',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل')),
                      DropdownMenuItem(value: 'in-stock', child: Text('متوفر')),
                      DropdownMenuItem(value: 'low-stock', child: Text('قليل')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterStatus = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                SizedBox(
                  width: 200,
                  child: DropdownButtonFormField<String>(
                    value: _filterCategory,
                    decoration: InputDecoration(
                      labelText: 'فئات أنماط الاستخدام',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('الكل')),
                      DropdownMenuItem(value: 'watches', child: Text('ساعات')),
                      DropdownMenuItem(value: 'bags', child: Text('حقائب')),
                    ],
                    onChanged: (value) {
                      setState(() {
                        _filterCategory = value;
                      });
                    },
                  ),
                ),
                const Spacer(),
                SizedBox(
                  width: 300,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'بحث بالاسم الرمز الكودى أو SKU...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProductsTable(BuildContext context, bool isMobile) {
    final products = _getSampleProducts();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          if (isMobile)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: products.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return _buildMobileProductCard(products[index]);
              },
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(AppColors.primaryLight),
                columnSpacing: 24,
                columns: const [
                  DataColumn(label: Text('')),
                  DataColumn(label: Text('الصورة والاسم والتصنيف')),
                  DataColumn(label: Text('سعر البيع')),
                  DataColumn(label: Text('تكلفة الشراء')),
                  DataColumn(label: Text('هامش الربح')),
                  DataColumn(label: Text('الفئة')),
                  DataColumn(label: Text('حالة المخزون')),
                ],
                rows: products.map((product) {
                  return DataRow(
                    cells: [
                      DataCell(Checkbox(value: false, onChanged: (value) {})),
                      DataCell(
                        Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(product['image']!),
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  product['name']!,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  product['sku']!,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      DataCell(Text('\$${product['price']}')),
                      DataCell(Text('\$${product['cost']}')),
                      DataCell(Text(
                        '${product['margin']}%',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: double.parse(product['margin']!) > 60
                              ? AppColors.success
                              : AppColors.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                      DataCell(_buildCategoryBadge(product['category']!)),
                      DataCell(_buildStockIndicator(
                        product['stock']!,
                        int.parse(product['stockQty']!),
                      )),
                    ],
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMobileProductCard(Map<String, String> product) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Checkbox(value: false, onChanged: (value) {}),
          const SizedBox(width: 12),
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                image: NetworkImage(product['image']!),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product['name']!,
                  style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  product['sku']!,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$${product['price']}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    _buildCategoryBadge(product['category']!),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBadge(String category) {
    final categoryMap = {
      'ساعات': {'color': AppColors.primaryAccent, 'label': 'ساعات'},
      'حقائب': {'color': AppColors.warning, 'label': 'حقائب'},
      'أحزمة': {'color': AppColors.info, 'label': 'أحزمة'},
      'محافظ': {'color': AppColors.success, 'label': 'محافظ'},
    };

    final data = categoryMap[category] ?? {'color': AppColors.textSecondary, 'label': category};

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (data['color'] as Color).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        data['label'] as String,
        style: AppTextStyles.bodySmall.copyWith(
          color: data['color'] as Color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildStockIndicator(String status, int quantity) {
    Color color;
    String label;

    switch (status) {
      case 'in-stock':
        color = AppColors.success;
        label = 'لا متاحة';
        break;
      case 'low-stock':
        color = AppColors.warning;
        label = 'محدود';
        break;
      case 'out':
        color = AppColors.error;
        label = '0 متاح';
        break;
      default:
        color = AppColors.textSecondary;
        label = status;
    }

    return Row(
      children: [
        Container(
          width: 80,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.borderLight,
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerRight,
            widthFactor: status == 'out' ? 0 : (status == 'low-stock' ? 0.3 : 0.8),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  List<Map<String, String>> _getSampleProducts() {
    return [
      {
        'name': 'ساعة كرونو أوتوماتيك المتعدد...',
        'sku': 'WAT-CHR-01',
        'image': 'https://images.unsplash.com/photo-1524805444758-089113d48a6d?w=300',
        'price': '320.00',
        'cost': '110.00',
        'margin': '65.6',
        'category': 'ساعات',
        'stock': 'in-stock',
        'stockQty': '42',
      },
      {
        'name': 'حقيبة يد فوت فاكسا الحديثة',
        'sku': 'BAG-VAC-01',
        'image': 'https://images.unsplash.com/photo-1590874103328-eac38a683ce7?w=300',
        'price': '680.00',
        'cost': '240.00',
        'margin': '64.7',
        'category': 'حقائب',
        'stock': 'in-stock',
        'stockQty': '28',
      },
      {
        'name': 'حزام جلدي بثابت باللون',
        'sku': 'BLT-PLG-03',
        'image': 'https://images.unsplash.com/photo-1624222247344-550fb60583aa?w=300',
        'price': '145.00',
        'cost': '48.00',
        'margin': '66.9',
        'category': 'أحزمة',
        'stock': 'in-stock',
        'stockQty': '65',
      },
      {
        'name': 'حامعة بطاقات تاز الزرببيعة',
        'sku': 'WLT-CAR-02',
        'image': 'https://images.unsplash.com/photo-1627123424574-724758594e93?w=300',
        'price': '95.00',
        'cost': '35.00',
        'margin': '63.1',
        'category': 'محافظ',
        'stock': 'low-stock',
        'stockQty': '8',
      },
      {
        'name': 'ساعة موتومايت سراميك اوتوماتيك',
        'sku': 'WAT-CER-09',
        'image': 'https://images.unsplash.com/photo-1579586337278-3befd40fd17a?w=300',
        'price': '540.00',
        'cost': '180.00',
        'margin': '66.7',
        'category': 'ساعات',
        'stock': 'in-stock',
        'stockQty': '15',
      },
      {
        'name': 'حقيبة السفر الكلاسيكية هيريتيلو',
        'sku': 'BAG-HER-04',
        'image': 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=300',
        'price': '490.00',
        'cost': '175.00',
        'margin': '64.3',
        'category': 'حقائب',
        'stock': 'out',
        'stockQty': '0',
      },
    ];
  }
}
