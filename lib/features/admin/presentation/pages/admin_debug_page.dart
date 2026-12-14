import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../data/repositories/user_repository.dart';
import '../widgets/admin_layout.dart';

class AdminDebugPage extends StatefulWidget {
  const AdminDebugPage({super.key});

  @override
  State<AdminDebugPage> createState() => _AdminDebugPageState();
}

class _AdminDebugPageState extends State<AdminDebugPage> {
  Map<String, dynamic>? _authData;
  Map<String, dynamic>? _firestoreData;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDebugInfo();
  }

  Future<void> _loadDebugInfo() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authService = context.read<AuthService>();
      final userRepository = context.read<UserRepository>();
      
      final currentUser = authService.currentUser;
      
      if (currentUser == null) {
        setState(() {
          _error = 'لا يوجد مستخدم مسجل دخول';
          _isLoading = false;
        });
        return;
      }

      // Auth data
      _authData = {
        'uid': currentUser.uid,
        'email': currentUser.email,
        'displayName': currentUser.displayName,
        'photoURL': currentUser.photoURL,
        'emailVerified': currentUser.emailVerified,
      };

      // Firestore data
      try {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUser.uid)
            .get();

        if (userDoc.exists) {
          _firestoreData = userDoc.data();
        } else {
          _firestoreData = {'error': 'المستخدم غير موجود في Firestore'};
        }
      } catch (e) {
        _firestoreData = {'error': 'خطأ في قراءة Firestore: $e'};
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'خطأ: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testCreateProduct() async {
    try {
      final result = await FirebaseFirestore.instance.collection('products').add({
        'name': 'Test Product ${DateTime.now().millisecondsSinceEpoch}',
        'nameAr': 'منتج تجريبي ${DateTime.now().millisecondsSinceEpoch}',
        'description': 'Test description',
        'descriptionAr': 'وصف تجريبي',
        'price': 100.0,
        'costPrice': 50.0,
        'category': 'test',
        'images': [],
        'stock': 10,
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'availableSizes': [],
        'availableColors': [],
        'isSpecialOffer': false,
        'isBestSeller': false,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ تم إنشاء منتج تجريبي: ${result.id}'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ فشل إنشاء المنتج: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  Future<void> _makeUserAdmin() async {
    try {
      final authService = context.read<AuthService>();
      final currentUser = authService.currentUser;
      
      if (currentUser == null) {
        throw 'لا يوجد مستخدم مسجل دخول';
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .set({
        'email': currentUser.email,
        'displayName': currentUser.displayName ?? '',
        'photoUrl': currentUser.photoURL ?? '',
        'role': 'admin',
        'isActive': true,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      }, SetOptions(merge: true));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ تم تحديث المستخدم إلى admin'),
            backgroundColor: AppColors.success,
          ),
        );
        _loadDebugInfo(); // Reload
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ فشل التحديث: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'تشخيص الصلاحيات',
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    _buildErrorCard(_error!),
                  
                  if (_authData != null)
                    _buildAuthCard(),
                  
                  const SizedBox(height: AppSpacing.lg),
                  
                  if (_firestoreData != null)
                    _buildFirestoreCard(),
                  
                  const SizedBox(height: AppSpacing.lg),
                  
                  _buildActionsCard(),
                  
                  const SizedBox(height: AppSpacing.lg),
                  
                  _buildInstructionsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildErrorCard(String error) {
    return Card(
      color: AppColors.error.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.error, color: AppColors.error),
                const SizedBox(width: AppSpacing.sm),
                Text('خطأ', style: AppTextStyles.titleLarge.copyWith(color: AppColors.error)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(error, style: AppTextStyles.bodyLarge),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthCard() {
    final isAdmin = _firestoreData?['role'] == 'admin';
    final isActive = _firestoreData?['isActive'] == true;
    final hasPermission = isAdmin && isActive;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasPermission ? Icons.check_circle : Icons.error,
                  color: hasPermission ? AppColors.success : AppColors.error,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('معلومات المصادقة (Authentication)', style: AppTextStyles.titleLarge),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            ..._authData!.entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      '${entry.key}:',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      '${entry.value}',
                      style: AppTextStyles.bodyMedium,
                    ),
                  ),
                  if (entry.key == 'uid')
                    IconButton(
                      icon: const Icon(Icons.copy, size: 16),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: entry.value.toString()));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('تم نسخ UID')),
                        );
                      },
                    ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildFirestoreCard() {
    final hasError = _firestoreData!.containsKey('error');
    final role = _firestoreData!['role'];
    final isActive = _firestoreData!['isActive'];
    final isAdmin = role == 'admin';
    final hasFullAccess = isAdmin && isActive == true;

    return Card(
      color: hasError
          ? AppColors.error.withOpacity(0.1)
          : hasFullAccess
              ? AppColors.success.withOpacity(0.1)
              : AppColors.warning.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  hasError
                      ? Icons.error
                      : hasFullAccess
                          ? Icons.check_circle
                          : Icons.warning,
                  color: hasError
                      ? AppColors.error
                      : hasFullAccess
                          ? AppColors.success
                          : AppColors.warning,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text('معلومات Firestore', style: AppTextStyles.titleLarge),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            ..._firestoreData!.entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      '${entry.key}:',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Expanded(
                    child: SelectableText(
                      '${entry.value}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: entry.key == 'error' ? AppColors.error : null,
                      ),
                    ),
                  ),
                ],
              ),
            )),
            const Divider(height: AppSpacing.lg),
            _buildStatusRow('الدور (role)', role?.toString() ?? 'غير محدد', isAdmin),
            _buildStatusRow('نشط (isActive)', isActive?.toString() ?? 'غير محدد', isActive == true),
            _buildStatusRow('صلاحيات كاملة', hasFullAccess ? 'نعم' : 'لا', hasFullAccess),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, bool isGood) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            isGood ? Icons.check_circle : Icons.cancel,
            color: isGood ? AppColors.success : AppColors.error,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(width: AppSpacing.sm),
          Text('←', style: AppTextStyles.bodyMedium),
          const SizedBox(width: AppSpacing.sm),
          Text(value, style: AppTextStyles.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('إجراءات التشخيص', style: AppTextStyles.titleLarge),
            const Divider(height: AppSpacing.lg),
            
            ElevatedButton.icon(
              onPressed: _loadDebugInfo,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة تحميل البيانات'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
            
            const SizedBox(height: AppSpacing.md),
            
            ElevatedButton.icon(
              onPressed: _makeUserAdmin,
              icon: const Icon(Icons.admin_panel_settings),
              label: const Text('جعل المستخدم الحالي Admin'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: AppColors.warning,
              ),
            ),
            
            const SizedBox(height: AppSpacing.md),
            
            ElevatedButton.icon(
              onPressed: _testCreateProduct,
              icon: const Icon(Icons.add_box),
              label: const Text('اختبار إنشاء منتج تجريبي'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                backgroundColor: AppColors.success,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionsCard() {
    return Card(
      color: AppColors.primaryAccent.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('📋 التعليمات', style: AppTextStyles.titleLarge),
            const Divider(height: AppSpacing.lg),
            Text(
              '1. تأكد من أن role = "admin" و isActive = true\n'
              '2. إذا لم يكن كذلك، اضغط على "جعل المستخدم الحالي Admin"\n'
              '3. بعد ذلك، اضغط "اختبار إنشاء منتج تجريبي"\n'
              '4. إذا نجح الاختبار، يمكنك الآن إضافة المنتجات بشكل طبيعي\n'
              '5. إذا فشل، تحقق من Firebase Console مباشرة',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '🔗 روابط مفيدة:',
              style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '• Firebase Console: console.firebase.google.com\n'
              '• Firestore Users: /firestore/data/users\n'
              '• Security Rules: /firestore/rules',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
