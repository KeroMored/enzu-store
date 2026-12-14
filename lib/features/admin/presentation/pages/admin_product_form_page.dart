import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/optimized_image.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/models/product_model.dart';

// Available colors with their hex values
const Map<String, Color> availableColors = {
  'أسود': Color(0xFF000000),
  'بني': Color(0xFF8B4513),
  'هافان': Color(0xFFD2691E),
  'ذهبي': Color(0xFFFFD700),
  'فضي': Color(0xFFC0C0C0),
  'كحلي': Color(0xFF000080),
  'أبيض': Color(0xFFFFFFFF),
  'رمادي': Color(0xFF808080),
  'بيج': Color(0xFFF5F5DC),
  'أحمر': Color(0xFFFF0000),
  'أزرق': Color(0xFF0000FF),
  'أخضر': Color(0xFF008000),
};

class AdminProductFormPage extends StatefulWidget {
  final ProductModel? product;

  const AdminProductFormPage({super.key, this.product});

  @override
  State<AdminProductFormPage> createState() => _AdminProductFormPageState();
}

class _AdminProductFormPageState extends State<AdminProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameArController = TextEditingController();
  final _descriptionArController = TextEditingController();
  final _priceController = TextEditingController();
  final _purchasePriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _stockQuantityController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _sizeController = TextEditingController();
  
  String _selectedCategory = 'watches';
  bool _inStock = true;
  bool _isLoading = false;
  final List<String> _imageUrls = [];
  final ImagePicker _picker = ImagePicker();
  
  // Sizes and Colors
  bool _hasSizes = false;
  bool _hasColors = false;
  final List<String> _selectedSizes = [];
  final List<String> _selectedColors = [];
  
  // Special Offer
  bool _isSpecialOffer = false;
  final _originalPriceController = TextEditingController();
  String? _selectedOfferBadge;
  final List<String> _offerBadges = ['SALE', 'OFFER', 'خصم', 'عرض خاص'];
  
  // Badge control
  bool _isBestSeller = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameArController.text = widget.product!.nameAr;
      _descriptionArController.text = widget.product!.descriptionAr;
      _priceController.text = widget.product!.price.toString();
      
      // سعر التكلفة محفوظ في product_costs وليس في مستند المنتج العام
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadCostPrice());
      
      _stockController.text = widget.product!.stock.toString();
      _stockQuantityController.text = (widget.product!.stockQuantity ?? widget.product!.stock).toString();
      _selectedCategory = widget.product!.category;
      _inStock = widget.product!.isInStock;
      _imageUrls.addAll(widget.product!.images);
      
      // Load sizes and colors
      if (widget.product!.availableSizes.isNotEmpty) {
        _hasSizes = true;
        _selectedSizes.addAll(widget.product!.availableSizes);
      }
      if (widget.product!.availableColors.isNotEmpty) {
        _hasColors = true;
        _selectedColors.addAll(widget.product!.availableColors);
      }
      
      // Load special offer data
      _isSpecialOffer = widget.product!.isSpecialOffer;
      if (widget.product!.originalPrice != null) {
        _originalPriceController.text = widget.product!.originalPrice.toString();
      }
      _selectedOfferBadge = widget.product!.offerBadge;
      _isBestSeller = widget.product!.isBestSeller;
    }
  }

  /// سعر التكلفة في مجموعة منفصلة (product_costs) للمشرف فقط
  Future<void> _loadCostPrice() async {
    final productId = widget.product?.id;
    if (productId == null || productId.isEmpty || !mounted) return;
    try {
      final cost =
          await context.read<ProductRepository>().getProductCost(productId);
      if (cost != null && cost > 0 && mounted) {
        setState(() => _purchasePriceController.text = cost.toString());
      }
    } catch (e) {
      print('⚠️ Failed to load cost price: $e');
    }
  }

  @override
  void dispose() {
    _nameArController.dispose();
    _descriptionArController.dispose();
    _priceController.dispose();
    _purchasePriceController.dispose();
    _stockController.dispose();
    _stockQuantityController.dispose();
    _imageUrlController.dispose();
    _sizeController.dispose();
    _originalPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.product != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: Text(
          isEdit ? 'تعديل المنتج' : 'إضافة منتج جديد',
          style: AppTextStyles.titleLarge,
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // Arabic Name
            TextFormField(
              controller: _nameArController,
              decoration: const InputDecoration(
                labelText: 'اسم المنتج *',
                hintText: 'مثال: ساعة ذهبية فاخرة',
                prefixIcon: Icon(Icons.label),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال اسم المنتج';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Arabic Description
            TextFormField(
              controller: _descriptionArController,
              decoration: const InputDecoration(
                labelText: 'وصف المنتج *',
                hintText: 'أدخل وصف المنتج بالتفصيل...',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 4,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال وصف المنتج';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Price
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'السعر (ج.م) *',
                hintText: '0.00',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال السعر';
                }
                if (double.tryParse(value) == null) {
                  return 'الرجاء إدخال سعر صحيح';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Purchase Price
            TextFormField(
              controller: _purchasePriceController,
              decoration: InputDecoration(
                labelText: 'سعر الشراء (ج.م)',
                hintText: '0.00',
                prefixIcon: const Icon(Icons.shopping_cart),
                border: const OutlineInputBorder(),
                helperText: 'سعر شراء المنتج من المورد (اختياري)',
                helperStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
              ],
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (double.tryParse(value) == null) {
                    return 'الرجاء إدخال سعر صحيح';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Stock
            TextFormField(
              controller: _stockController,
              decoration: const InputDecoration(
                labelText: 'الكمية المتوفرة *',
                hintText: '0',
                prefixIcon: Icon(Icons.inventory),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال الكمية';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Stock Quantity (new field)
            TextFormField(
              controller: _stockQuantityController,
              decoration: InputDecoration(
                labelText: 'كمية المخزون الفعلية',
                hintText: '0',
                prefixIcon: const Icon(Icons.inventory_2),
                border: const OutlineInputBorder(),
                helperText: 'الكمية الفعلية في المخزون (اختياري)',
                helperStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (int.tryParse(value) == null) {
                    return 'الرجاء إدخال رقم صحيح';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // Category Dropdown
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'الفئة *',
                prefixIcon: Icon(Icons.category),
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'watches', child: Text('ساعات')),
                DropdownMenuItem(value: 'belts', child: Text('أحزمة')),
                DropdownMenuItem(value: 'wallets', child: Text('محافظ')),
                DropdownMenuItem(value: 'bags', child: Text('حقائب')),
                DropdownMenuItem(value: 'clothing', child: Text('ملابس')),
                DropdownMenuItem(value: 'offers', child: Text('عروض')),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedCategory = value);
                }
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // In Stock Switch
            SwitchListTile(
              title: const Text('متوفر في المخزون'),
              value: _inStock,
              onChanged: (value) => setState(() => _inStock = value),
              activeColor: AppColors.primaryAccent,
            ),
            const Divider(height: 32),

            // ==================== Sizes Section ====================
            SwitchListTile(
              title: const Text('المنتج له مقاسات'),
              subtitle: _hasSizes && _selectedSizes.isNotEmpty
                  ? Text('${_selectedSizes.length} مقاس محدد')
                  : null,
              value: _hasSizes,
              onChanged: (value) => setState(() => _hasSizes = value),
              activeColor: AppColors.primaryAccent,
            ),
            
            if (_hasSizes) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('المقاسات المحددة', style: AppTextStyles.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    
                    // Selected sizes chips
                    if (_selectedSizes.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _selectedSizes.map((size) {
                          return Chip(
                            label: Text(size),
                            onDeleted: () {
                              setState(() => _selectedSizes.remove(size));
                            },
                            deleteIcon: const Icon(Icons.close, size: 18),
                          );
                        }).toList(),
                      ),
                    
                    const SizedBox(height: AppSpacing.md),
                    
                    // Add size input
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _sizeController,
                            decoration: const InputDecoration(
                              labelText: 'أضف مقاس',
                              hintText: 'مثال: صغير، متوسط، كبير',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () {
                            if (_sizeController.text.isNotEmpty) {
                              setState(() {
                                _selectedSizes.add(_sizeController.text);
                                _sizeController.clear();
                              });
                            }
                          },
                          icon: const Icon(Icons.add_circle, size: 32),
                          color: AppColors.primaryAccent,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.md),

            // ==================== Colors Section ====================
            SwitchListTile(
              title: const Text('المنتج له ألوان'),
              subtitle: _hasColors && _selectedColors.isNotEmpty
                  ? Text('${_selectedColors.length} لون محدد')
                  : null,
              value: _hasColors,
              onChanged: (value) => setState(() => _hasColors = value),
              activeColor: AppColors.primaryAccent,
            ),
            
            if (_hasColors) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الألوان المتاحة', style: AppTextStyles.titleSmall),
                    const SizedBox(height: AppSpacing.md),
                    
                    // Selected colors chips
                    if (_selectedColors.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _selectedColors.map((colorName) {
                          final color = availableColors[colorName] ?? Colors.grey;
                          return Chip(
                            avatar: CircleAvatar(
                              backgroundColor: color,
                              child: color.computeLuminance() > 0.5
                                  ? const Icon(Icons.check, size: 16, color: Colors.black)
                                  : const Icon(Icons.check, size: 16, color: Colors.white),
                            ),
                            label: Text(colorName),
                            onDeleted: () {
                              setState(() => _selectedColors.remove(colorName));
                            },
                            deleteIcon: const Icon(Icons.close, size: 18),
                          );
                        }).toList(),
                      ),
                    
                    const SizedBox(height: AppSpacing.md),
                    Text('اختر الألوان:', style: AppTextStyles.bodyMedium),
                    const SizedBox(height: AppSpacing.sm),
                    
                    // Available colors grid
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: availableColors.entries.map((entry) {
                        final isSelected = _selectedColors.contains(entry.key);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (isSelected) {
                                _selectedColors.remove(entry.key);
                              } else {
                                _selectedColors.add(entry.key);
                              }
                            });
                          },
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: entry.value,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: isSelected ? AppColors.primaryAccent : AppColors.border,
                                    width: isSelected ? 3 : 1,
                                  ),
                                  boxShadow: isSelected ? [
                                    BoxShadow(
                                      color: AppColors.primaryAccent.withOpacity(0.3),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                  ] : null,
                                ),
                                child: isSelected
                                    ? Icon(
                                        Icons.check,
                                        color: entry.value.computeLuminance() > 0.5
                                            ? Colors.black
                                            : Colors.white,
                                        size: 24,
                                      )
                                    : null,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.key,
                                style: AppTextStyles.labelSmall.copyWith(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),

            // ==================== Images Section ====================
            Text('صور المنتج', style: AppTextStyles.titleMedium),
            const SizedBox(height: 4),
            Text(
              'يمكنك إضافة عدة صور للمنتج - الصورة الأولى ستكون الصورة الرئيسية',
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            
            // Image URL input
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(
                      labelText: 'رابط الصورة',
                      hintText: 'https://example.com/image.jpg',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    if (_imageUrlController.text.isNotEmpty) {
                      setState(() {
                        _imageUrls.add(_imageUrlController.text);
                        _imageUrlController.clear();
                      });
                    }
                  },
                  icon: const Icon(Icons.add_circle, size: 32),
                  color: AppColors.primaryAccent,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            
            // Upload from device button
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _pickAndUploadImage,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_photo_alternate),
              label: Text(_isLoading ? 'جارٍ رفع الصور...' : 'اختر صور متعددة من الجهاز'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            
            // Display selected images
            if (_imageUrls.isNotEmpty)
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _imageUrls.length,
                  itemBuilder: (context, index) {
                    return Container(
                      width: 120,
                      margin: const EdgeInsets.only(left: 8),
                      child: Stack(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: OptimizedImage(
                                imageUrl: _imageUrls[index],
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorWidget: Container(
                                  color: AppColors.primaryLight,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.broken_image_outlined,
                                        color: AppColors.error,
                                        size: 40,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'خطأ',
                                        style: AppTextStyles.bodySmall.copyWith(
                                          color: AppColors.error,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 4,
                            left: 4,
                            child: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                setState(() => _imageUrls.removeAt(index));
                              },
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.white,
                                padding: const EdgeInsets.all(4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: AppSpacing.xl),
            
            // ==================== Special Offer Section ====================
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.goldLight.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.local_offer, color: AppColors.gold),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'عرض خاص',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  
                  // Special Offer Switch
                  SwitchListTile(
                    title: Text(
                      'هذا المنتج عرض خاص',
                      style: AppTextStyles.bodyMedium,
                    ),
                    subtitle: Text(
                      'سيتم عرض المنتج بشكل مميز مع badge العرض',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    value: _isSpecialOffer,
                    onChanged: (value) {
                      setState(() => _isSpecialOffer = value);
                    },
                    activeColor: AppColors.gold,
                    contentPadding: EdgeInsets.zero,
                  ),
                  
                  // Show fields only if special offer is enabled
                  if (_isSpecialOffer) ...[
                    const SizedBox(height: AppSpacing.lg),
                    
                    // Original Price
                    TextFormField(
                      controller: _originalPriceController,
                      decoration: InputDecoration(
                        labelText: 'السعر الأصلي (قبل الخصم) *',
                        hintText: 'مثال: 500',
                        prefixIcon: Icon(Icons.attach_money, color: AppColors.gold),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      validator: (value) {
                        if (_isSpecialOffer && (value == null || value.isEmpty)) {
                          return 'الرجاء إدخال السعر الأصلي';
                        }
                        if (_isSpecialOffer && value != null && value.isNotEmpty) {
                          final originalPrice = double.tryParse(value);
                          final currentPrice = double.tryParse(_priceController.text);
                          if (originalPrice != null && currentPrice != null && originalPrice <= currentPrice) {
                            return 'السعر الأصلي يجب أن يكون أكبر من السعر الحالي';
                          }
                        }
                        return null;
                      },
                    ),
                    
                    const SizedBox(height: AppSpacing.lg),
                    
                    // Offer Badge Dropdown (OPTIONAL)
                    DropdownButtonFormField<String>(
                      value: _selectedOfferBadge,
                      decoration: InputDecoration(
                        labelText: 'شارة العرض (اختياري)',
                        hintText: 'اختر شارة أو اترك فارغ',
                        prefixIcon: Icon(Icons.label, color: AppColors.gold),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        helperText: 'يمكنك ترك هذا الحقل فارغاً إذا لم ترد عرض شارة',
                        helperStyle: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('بدون شارة'),
                        ),
                        ..._offerBadges.map((badge) {
                          return DropdownMenuItem(
                            value: badge,
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.gold,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    badge,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(badge),
                              ],
                            ),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedOfferBadge = value);
                      },
                      // No validator - it's optional now
                    ),
                    
                    const SizedBox(height: AppSpacing.md),
                    
                    // Discount Preview
                    if (_originalPriceController.text.isNotEmpty && _priceController.text.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: AppColors.gold, size: 20),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Builder(
                                builder: (context) {
                                  final original = double.tryParse(_originalPriceController.text);
                                  final current = double.tryParse(_priceController.text);
                                  if (original != null && current != null && original > current) {
                                    final discount = ((original - current) / original * 100).round();
                                    return Text(
                                      'نسبة الخصم: $discount% | التوفير: ${(original - current).toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.gold,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    );
                                  }
                                  return Text(
                                    'أدخل السعر الأصلي والسعر الحالي لحساب الخصم',
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),
            
            // ==================== Best Seller Badge Control ====================
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4E6), // Light orange background
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFF6B35).withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF6B35),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Text(
                              '🔥',
                              style: TextStyle(fontSize: 12),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Best Seller',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'الأكثر مبيعاً',
                        style: AppTextStyles.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFFF6B35),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  
                  SwitchListTile(
                    title: Text(
                      'عرض علامة Best Seller على المنتج',
                      style: AppTextStyles.bodyMedium,
                    ),
                    subtitle: Text(
                      'ستظهر علامة "🔥 Best Seller" في الزاوية اليمنى العليا من كارد المنتج',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    value: _isBestSeller,
                    onChanged: (value) {
                      setState(() => _isBestSeller = value);
                    },
                    activeColor: const Color(0xFFFF6B35),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveProduct,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                isEdit ? 'تحديث المنتج' : 'إضافة المنتج',
                style: AppTextStyles.buttonLarge.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadImage() async {
    try {
      // Pick MULTIPLE images instead of single image
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920, // Limit max width for web performance
        maxHeight: 1920,
        imageQuality: 85, // Good quality with reasonable file size
      );
      
      if (images.isEmpty) return;
      
      setState(() => _isLoading = true);
      
      final storageService = context.read<StorageService>();
      int successCount = 0;
      int failCount = 0;
      
      // Upload each image
      for (final image in images) {
        try {
          // Read image bytes
          final Uint8List imageBytes = await image.readAsBytes();
          
          // Show file size for debugging
          final fileSizeInMB = (imageBytes.length / (1024 * 1024)).toStringAsFixed(2);
          print('📸 Image size: $fileSizeInMB MB');
          print('📸 Image name: ${image.name}');
          
          // Upload to Firebase Storage
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          
          print('⏳ Starting upload to Firebase Storage...');
          
          final downloadUrl = await storageService.uploadImage(
            imageData: imageBytes,
            path: 'products',
            fileName: '${timestamp}_${image.name}',
          );

          print('✅ Upload complete! URL: $downloadUrl');

          // Add to list
          _imageUrls.add(downloadUrl);
          successCount++;
          
          // Small delay between uploads to avoid overwhelming Firebase
          await Future.delayed(const Duration(milliseconds: 300));
          
        } catch (e) {
          print('❌ Error uploading ${image.name}: $e');
          failCount++;
        }
      }

      setState(() => _isLoading = false);

      if (mounted) {
        String message;
        Color backgroundColor;
        
        if (failCount == 0) {
          message = 'تم رفع ${successCount} صورة بنجاح ✓';
          backgroundColor = AppColors.success;
        } else if (successCount > 0) {
          message = 'تم رفع ${successCount} صورة، فشل رفع ${failCount} صورة';
          backgroundColor = Colors.orange;
        } else {
          message = 'فشل رفع جميع الصور';
          backgroundColor = AppColors.error;
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: backgroundColor,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Error picking images: $e');
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في اختيار الصور: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (_imageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الرجاء إضافة صورة واحدة على الأقل'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final productRepository = context.read<ProductRepository>();
      
      final product = ProductModel(
        id: widget.product?.id ?? '',
        name: _nameArController.text, // Using Arabic as English too for now
        nameAr: _nameArController.text,
        description: _descriptionArController.text,
        descriptionAr: _descriptionArController.text,
        price: double.parse(_priceController.text),
        costPrice: _purchasePriceController.text.isNotEmpty
            ? double.parse(_purchasePriceController.text)
            : null,
        category: _selectedCategory,
        images: _imageUrls,
        stock: int.parse(_stockController.text),
        stockQuantity: _stockQuantityController.text.isNotEmpty
            ? int.parse(_stockQuantityController.text)
            : int.parse(_stockController.text), // Use stock as default
        isActive: _inStock,
        createdAt: widget.product?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        availableSizes: _hasSizes ? _selectedSizes : [],
        availableColors: _hasColors ? _selectedColors : [],
        isSpecialOffer: _isSpecialOffer,
        originalPrice: _isSpecialOffer && _originalPriceController.text.isNotEmpty
            ? double.parse(_originalPriceController.text)
            : null,
        offerBadge: _isSpecialOffer ? _selectedOfferBadge : null,
        isBestSeller: _isBestSeller,
      );

      if (widget.product != null) {
        await productRepository.updateProduct(product);
      } else {
        await productRepository.createProduct(product);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.product != null
                  ? 'تم تحديث المنتج بنجاح'
                  : 'تم إضافة المنتج بنجاح',
            ),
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
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
