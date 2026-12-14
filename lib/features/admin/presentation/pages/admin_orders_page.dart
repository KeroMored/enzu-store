import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/models/order_model.dart';
import '../../../../data/models/order_line_item_model.dart';
import '../../../../core/utils/price_formatter.dart';

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});

  @override
  State<AdminOrdersPage> createState() => _AdminOrdersPageState();
}

class _AdminOrdersPageState extends State<AdminOrdersPage> {
  String _selectedStatus = 'all';
  final ScrollController _scrollController = ScrollController();
  final List<OrderModel> _orders = [];
  bool _isLoadingMore = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;
  static const int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8) {
      if (!_isLoadingMore && _hasMore) {
        _loadMore();
      }
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    
    setState(() => _isLoadingMore = true);

    try {
      Query query = FirebaseFirestore.instance
          .collection('orders')
          .orderBy('createdAt', descending: true);

      if (_selectedStatus != 'all') {
        query = query.where('status', isEqualTo: _selectedStatus);
      }

      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.limit(_pageSize).get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _hasMore = false;
          _isLoadingMore = false;
        });
        return;
      }

      final newOrders = snapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();

      setState(() {
        _orders.addAll(newOrders);
        _lastDocument = snapshot.docs.last;
        _hasMore = snapshot.docs.length == _pageSize;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() => _isLoadingMore = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل المزيد: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _resetAndLoad() {
    setState(() {
      _orders.clear();
      _lastDocument = null;
      _hasMore = true;
    });
    _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text('إدارة الطلبات', style: AppTextStyles.titleLarge),
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: _buildStatusFilter(),
        ),
      ),
      body: _orders.isEmpty && !_isLoadingMore
          ? FutureBuilder(
              future: _loadMore(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: LoadingAnimationWidget.inkDrop(color: Colors.black, size: 60),
                  );
                }
                
                if (_orders.isEmpty) {
                  return _buildEmptyState();
                }
                
                return _buildOrdersList();
              },
            )
          : _buildOrdersList(),
    );
  }

  Widget _buildOrdersList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: _orders.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == _orders.length) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LoadingAnimationWidget.inkDrop(color: Colors.black, size: 40),
            ),
          );
        }
        
        return _buildOrderCard(_orders[index]);
      },
    );
  }

  Widget _buildStatusFilter() {
    final statuses = [
      {'value': 'all', 'label': 'الكل'},
      {'value': 'pending', 'label': 'قيد الانتظار'},
      {'value': 'processing', 'label': 'قيد المعالجة'},
      {'value': 'completed', 'label': 'مكتمل'},
      {'value': 'cancelled', 'label': 'ملغي'},
    ];

    return Container(
      height: 60,
      color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: statuses.length,
        itemBuilder: (context, index) {
          final status = statuses[index];
          final isSelected = _selectedStatus == status['value'];

          return Padding(
            padding: const EdgeInsets.only(left: 8),
            child: FilterChip(
              label: Text(status['label']!),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedStatus = status['value']!;
                });
                _resetAndLoad();
              },
              backgroundColor: AppColors.surface,
              selectedColor: AppColors.primaryAccent,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 80,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: 16),
          Text(
            'لا توجد طلبات',
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppColors.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getStatusColor(order.status.name).withOpacity(0.3),
          width: 2,
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(16),
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'طلب #${order.orderNumber}',
                    style: AppTextStyles.titleMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.shippingAddress.fullName,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            _buildStatusBadge(order.status.name),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDate(order.createdAt),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                PriceFormatter.formatPriceAsInt(order.total),
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.primaryAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        children: [
          _buildOrderDetails(order),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    final statusInfo = _getStatusInfo(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusInfo['color'].withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusInfo['color']),
      ),
      child: Text(
        statusInfo['label'],
        style: AppTextStyles.labelSmall.copyWith(
          color: statusInfo['color'],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildOrderDetails(OrderModel order) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer Info with Contact Buttons
          _buildDetailSection('معلومات العميل', [
            _buildDetailRow('الاسم', order.shippingAddress.fullName),
            _buildContactRow('الهاتف', order.shippingAddress.phoneNumber),
            _buildDetailRow('المحافظة', order.shippingAddress.governorate),
            _buildDetailRow('العنوان', order.shippingAddress.detailedAddress),
            if (order.customerNotes != null && order.customerNotes!.isNotEmpty)
              _buildDetailRow('ملاحظات العميل', order.customerNotes!),
          ]),
          
          const Divider(height: 32),
          
          // Order Info
          _buildDetailSection('معلومات الطلب', [
            _buildDetailRow('رقم الطلب', order.orderNumber),
            _buildDetailRow('تاريخ الطلب', _formatFullDate(order.createdAt)),
            _buildDetailRow('آخر تحديث', _formatFullDate(order.updatedAt)),
            _buildDetailRow('الحالة', order.statusDisplay),
            _buildDetailRow('طريقة الدفع', order.payment.methodDisplay),
          ]),

          const Divider(height: 32),

          // Order Items
          _buildDetailSection('المنتجات', 
            order.items.map((item) => 
              _buildOrderItem(item)
            ).toList(),
          ),

          const Divider(height: 32),

          // Order Summary
          _buildDetailRow('المجموع الفرعي', PriceFormatter.formatPriceAsInt(order.subtotal)),
          _buildDetailRow('رسوم الشحن', PriceFormatter.formatPriceAsInt(order.shippingFee)),
          if (order.totalDiscount > 0)
            _buildDetailRow('الخصم', '- ${PriceFormatter.formatPriceAsInt(order.totalDiscount)}', isDiscount: true),
          _buildDetailRow('الإجمالي النهائي', PriceFormatter.formatPriceAsInt(order.total), isBold: true),

          const SizedBox(height: 24),

          // Action Buttons
          _buildActionButtons(order),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: isDiscount ? AppColors.error : (isBold ? AppColors.primaryAccent : AppColors.textPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildContactRow(String label, String phoneNumber) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  phoneNumber,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    // WhatsApp Button
                    ElevatedButton.icon(
                      onPressed: () => _openWhatsApp(phoneNumber),
                      icon: const Icon(Icons.chat, size: 18),
                      label: const Text('واتساب'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25D366),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Call Button
                    OutlinedButton.icon(
                      onPressed: () => _makePhoneCall(phoneNumber),
                      icon: const Icon(Icons.call, size: 18),
                      label: const Text('اتصال'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryAccent,
                        side: BorderSide(color: AppColors.primaryAccent),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(OrderLineItemModel item) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          // Product Image
          if (item.imageUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.imageUrl!,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60,
                    height: 60,
                    color: AppColors.border,
                    child: const Icon(Icons.image_not_supported),
                  );
                },
              ),
            ),
          const SizedBox(width: 12),
          
          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productNameAr ?? item.productName,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'الكمية: ${item.quantity}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (item.selectedVariant != null && item.selectedVariant!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.primaryAccent.withOpacity(0.3)),
                      ),
                      child: Text(
                        'اللون: ${item.selectedVariant}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primaryAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (item.discount != null && item.discount! > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'خصم: ${PriceFormatter.formatPriceAsInt(item.discountTotal)}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                PriceFormatter.formatPriceAsInt(item.lineTotal),
                style: AppTextStyles.titleSmall.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryAccent,
                ),
              ),
              if (item.discount != null && item.discount! > 0)
                Text(
                  PriceFormatter.formatPriceAsInt(item.unitPrice + item.discount!),
                  style: AppTextStyles.bodySmall.copyWith(
                    decoration: TextDecoration.lineThrough,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(OrderModel order) {
    return Column(
      children: [
        Row(
          children: [
            if (order.isPending) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _confirmOrder(order),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('تأكيد الطلب'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _cancelOrder(order),
                  icon: const Icon(Icons.cancel),
                  label: const Text('إلغاء'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(color: AppColors.error),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ] else if (order.isConfirmed || order.isPreparing || order.isShipped) ...[
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _completeOrder(order),
                  icon: const Icon(Icons.done_all),
                  label: const Text('تم التسليم'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ] else if (order.isDelivered) ...[
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.success),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle, color: AppColors.success),
                      const SizedBox(width: 8),
                      Text(
                        'تم التسليم بنجاح',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        // Return button for delivered orders
        if (order.isDelivered) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _returnOrder(order),
              icon: const Icon(Icons.keyboard_return),
              label: const Text('إرجاع الطلب'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.warning,
                side: BorderSide(color: AppColors.warning),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmOrder(OrderModel order) async {
    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Update order status to confirmed
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id!)
          .update({
        'status': 'confirmed',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Deduct stock quantities
      final batch = FirebaseFirestore.instance.batch();
      
      for (var item in order.items) {
        final productRef = FirebaseFirestore.instance
            .collection('products')
            .doc(item.productId);
        
        batch.update(productRef, {
          'stock': FieldValue.increment(-item.quantity),
        });
      }

      await batch.commit();

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تأكيد الطلب وخصم الكميات من المخزون'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _completeOrder(OrderModel order) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id!)
          .update({
        'status': 'delivered',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تسليم الطلب بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _cancelOrder(OrderModel order) async {
    try {
      await FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id!)
          .update({
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إلغاء الطلب'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _returnOrder(OrderModel order) async {
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الإرجاع'),
        content: const Text(
          'هل أنت متأكد من إرجاع هذا الطلب؟\n\n'
          'سيتم:\n'
          '• إرجاع جميع المنتجات للمخزون\n'
          '• نقل الطلب لحالة "ملغي"',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.warning,
            ),
            child: const Text('تأكيد الإرجاع'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );

      // Use batch to update order and restore stock
      final batch = FirebaseFirestore.instance.batch();
      
      // Update order status to cancelled
      final orderRef = FirebaseFirestore.instance
          .collection('orders')
          .doc(order.id!);
      
      batch.update(orderRef, {
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
        'adminNotes': 'تم إرجاع الطلب وإرجاع الكميات للمخزون',
      });

      // Restore stock for all items
      for (var item in order.items) {
        final productRef = FirebaseFirestore.instance
            .collection('products')
            .doc(item.productId);
        
        batch.update(productRef, {
          'stock': FieldValue.increment(item.quantity),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إرجاع الطلب وإرجاع المنتجات للمخزون'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        
        // Show error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'processing':
        return AppColors.info;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Map<String, dynamic> _getStatusInfo(String status) {
    switch (status) {
      case 'pending':
        return {'label': 'قيد الانتظار', 'color': AppColors.warning};
      case 'processing':
        return {'label': 'قيد المعالجة', 'color': AppColors.info};
      case 'completed':
        return {'label': 'مكتمل', 'color': AppColors.success};
      case 'cancelled':
        return {'label': 'ملغي', 'color': AppColors.error};
      default:
        return {'label': status, 'color': AppColors.textSecondary};
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} - ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
  
  String _formatFullDate(DateTime date) {
    final months = [
      'يناير', 'فبراير', 'مارس', 'إبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final period = date.hour >= 12 ? 'مساءً' : 'صباحاً';
    
    return '${date.day} ${months[date.month - 1]} ${date.year} - $hour:${date.minute.toString().padLeft(2, '0')} $period';
  }
  
  // Clean and format phone number for WhatsApp/Call
  String _cleanPhoneNumber(String phone) {
    // Remove all spaces, dashes, and special characters
    String cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    
    // If number starts with 0, replace with country code
    if (cleaned.startsWith('0')) {
      cleaned = '20${cleaned.substring(1)}';
    }
    
    // If number doesn't start with country code, add it
    if (!cleaned.startsWith('20')) {
      cleaned = '20$cleaned';
    }
    
    return cleaned;
  }
  
  Future<void> _openWhatsApp(String phoneNumber) async {
    try {
      final cleanedNumber = _cleanPhoneNumber(phoneNumber);
      final url = Uri.parse('https://wa.me/$cleanedNumber');
      
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا يمكن فتح واتساب'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
  
  Future<void> _makePhoneCall(String phoneNumber) async {
    try {
      final cleanedNumber = _cleanPhoneNumber(phoneNumber);
      final url = Uri.parse('tel:+$cleanedNumber');
      
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا يمكن فتح تطبيق الاتصال'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}

