import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/repositories/product_repository.dart';

/// صفحة إضافة عرض مجمع (Bundle)
class AdminBundleProductFormPage extends StatefulWidget {
  const AdminBundleProductFormPage({super.key});

  @override
  State<AdminBundleProductFormPage> createState() => _AdminBundleProductFormPageState();
}

class _AdminBundleProductFormPageState extends State<AdminBundleProductFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameArController = TextEditingController();
  final _descriptionArController = TextEditingController();
  final _priceController = TextEditingController();
  
  final List<ProductModel> _selectedProducts = [];
  final List<String> _imageUrls = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;
  double _calculatedOriginalPrice = 0.0;

  @override
  void dispose() {
    _nameArController.dispose();
    _descriptionArController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _calculateOriginalPrice() {
    double total = 0.0;
    for (final product in _selectedProducts) {
      total += product.price;
    }
    setState(() {
      _calculatedOriginalPrice = total;
    });
  }

  Future<void> _showProductSelectionDialog() async {
    // جلب كل المنتجات (غير Bundle)
    final snapshot = await FirebaseFirestore.instance
        .collection('products')
        .where('isActive', isEqualTo: true)
        .get();

    // Filter out bundles in code (since Firestore query has limitations)
    final allProducts = snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .where((product) => product.isBundle == false) // فقط المنتجات العادية
        .toList();

    if (!mounted) return;
    
    // If no products available
    if (allProducts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا توجد منتجات متاحة. يجب إضافة منتجات عادية أولاً.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('اختر المنتجات للعرض المجمع'),
            content: SizedBox(
              width: double.maxFinite,
              height: 500,
              child: ListView.builder(
                itemCount: allProducts.length,
                itemBuilder: (context, index) {
                  final product = allProducts[index];
                  final isSelected = _selectedProducts.any((p) => p.id == product.id);

                  return CheckboxListTile(
                    value: isSelected,
                    onChanged: (selected) {
                      setDialogState(() {
                        if (selected == true) {
                          _selectedProducts.add(product);
                        } else {
                          _selectedProducts.removeWhere((p) => p.id == product.id);
                        }
                      });
                      setState(() {
                        _calculateOriginalPrice();
                      });
                    },
                    title: Text(product.nameAr),
                    subtitle: Text('${product.price.toStringAsFixed(0)} جنيه'),
                    secondary: product.images.isNotEmpty
                        ? Image.network(
                            product.images.first,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.image),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('إلغاء'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('تم'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _saveBundle() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedProducts.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب اختيار منتجين على الأقل'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_imageUrls.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('يجب إضافة صورة واحدة على الأقل'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final productRepository = context.read<ProductRepository>();
      
      final bundleProductIds = _selectedProducts.map((p) => p.id).toList();
      
      final bundle = ProductModel(
        id: '',
        name: _nameArController.text,
        nameAr: _nameArController.text,
        description: _descriptionArController.text,
        descriptionAr: _descriptionArController.text,
        price: double.parse(_priceController.text), // سعر العرض (بعد الخصم)
        category: 'bundles', // فئة العروض المجمعة
        images: _imageUrls,
        stock: 999, // مخزون كبير (سيتم التحكم به من المنتجات الأصلية)
        isActive: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isSpecialOffer: true, // دائماً عرض خاص
        originalPrice: _calculatedOriginalPrice, // السعر قبل الخصم
        offerBadge: 'عرض مجمع',
        isBundle: true, // ✨ عرض مجمع
        bundleProductIds: bundleProductIds, // ✨ المنتجات في العرض
      );

      await productRepository.createProduct(bundle);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة العرض المجمع بنجاح'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('إضافة عرض مجمع', style: AppTextStyles.titleLarge),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            // اسم العرض
            TextFormField(
              controller: _nameArController,
              decoration: const InputDecoration(
                labelText: 'اسم العرض المجمع *',
                hintText: 'مثال: طقم محفظة + ساعة',
                prefixIcon: Icon(Icons.shopping_bag),
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value == null || value.isEmpty ? 'الحقل مطلوب' : null,
            ),
            const SizedBox(height: AppSpacing.md),

            // الوصف
            TextFormField(
              controller: _descriptionArController,
              decoration: const InputDecoration(
                labelText: 'وصف العرض *',
                hintText: 'اكتب تفاصيل العرض...',
                prefixIcon: Icon(Icons.description),
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: (value) =>
                  value == null || value.isEmpty ? 'الحقل مطلوب' : null,
            ),
            const SizedBox(height: AppSpacing.md),

            // المنتجات المختارة
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'المنتجات في العرض',
                          style: AppTextStyles.titleMedium,
                        ),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: _showProductSelectionDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('اختر منتجات'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (_selectedProducts.isEmpty)
                      const Text(
                        'لم يتم اختيار أي منتجات',
                        style: TextStyle(color: AppColors.textSecondary),
                      )
                    else
                      ..._selectedProducts.map((product) => ListTile(
                            leading: product.images.isNotEmpty
                                ? Image.network(product.images.first,
                                    width: 50, height: 50, fit: BoxFit.cover)
                                : const Icon(Icons.image),
                            title: Text(product.nameAr),
                            subtitle:
                                Text('${product.price.toStringAsFixed(0)} جنيه'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: AppColors.error),
                              onPressed: () {
                                setState(() {
                                  _selectedProducts.remove(product);
                                  _calculateOriginalPrice();
                                });
                              },
                            ),
                          )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // السعر الأصلي (محسوب تلقائياً)
            Card(
              color: AppColors.primaryAccent.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const Icon(Icons.calculate, color: AppColors.primaryAccent),
                    const SizedBox(width: AppSpacing.sm),
                    const Text(
                      'السعر الأصلي (قبل الخصم):',
                      style: AppTextStyles.titleMedium,
                    ),
                    const Spacer(),
                    Text(
                      '${_calculatedOriginalPrice.toStringAsFixed(0)} جنيه',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // سعر العرض (بعد الخصم)
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'سعر العرض (بعد الخصم) *',
                hintText: '0.00',
                prefixIcon: Icon(Icons.local_offer),
                border: OutlineInputBorder(),
                helperText: 'السعر النهائي للعميل',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) return 'الحقل مطلوب';
                if (double.tryParse(value) == null) return 'أدخل رقم صحيح';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),

            // إضافة صور
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('صور العرض *', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    
                    // Upload from device button
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _pickAndUploadImages,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Icon(Icons.upload_file),
                      label: Text(_isLoading ? 'جاري الرفع...' : 'رفع صور من الجهاز'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        minimumSize: const Size(double.infinity, 48),
                      ),
                    ),
                    
                    const SizedBox(height: AppSpacing.sm),
                    
                    // Display uploaded images
                    if (_imageUrls.isNotEmpty) ...[
                      const Text('الصور المرفوعة:', style: AppTextStyles.bodyMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _imageUrls.map((url) {
                          return Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.border),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    url,
                                    width: 100,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(Icons.error, color: AppColors.error),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                top: -8,
                                right: -8,
                                child: IconButton(
                                  icon: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.error,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() => _imageUrls.remove(url));
                                  },
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ] else
                      const Text(
                        'لم يتم رفع أي صور بعد',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // زر الحفظ
            ElevatedButton(
              onPressed: _isLoading ? null : _saveBundle,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(AppSpacing.md),
                minimumSize: const Size(double.infinity, 56),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('حفظ العرض المجمع', style: AppTextStyles.titleMedium),
            ),
          ],
        ),
      ),
    );
  }

  // رفع صور من الجهاز
  Future<void> _pickAndUploadImages() async {
    try {
      // Pick MULTIPLE images
      final List<XFile> images = await _picker.pickMultiImage(
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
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
            path: 'bundles', // مجلد خاص بالعروض المجمعة
            fileName: '${timestamp}_${image.name}',
          );

          print('✅ Upload complete! URL: $downloadUrl');

          // Add to list
          _imageUrls.add(downloadUrl);
          successCount++;
          
          // Small delay between uploads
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
      setState(() => _isLoading = false);
      print('❌ Error picking images: $e');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في اختيار الصور: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
