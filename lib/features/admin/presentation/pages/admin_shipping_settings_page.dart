import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/repositories/shipping_repository.dart';
import '../../../../data/models/shipping_zone_model.dart';
import '../widgets/admin_layout.dart';

class AdminShippingSettingsPage extends StatefulWidget {
  const AdminShippingSettingsPage({super.key});

  @override
  State<AdminShippingSettingsPage> createState() =>
      _AdminShippingSettingsPageState();
}

class _AdminShippingSettingsPageState extends State<AdminShippingSettingsPage> {
  final ShippingRepository _shippingRepo = ShippingRepository();
  List<ShippingZoneModel> _zones = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadZones();
  }

  Future<void> _loadZones() async {
    setState(() => _isLoading = true);
    try {
      final zones = await _shippingRepo.getAllZones();
      setState(() {
        _zones = zones;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل تحميل مناطق الشحن: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _initializeDefaultZones() async {
    setState(() => _isLoading = true);
    try {
      await _shippingRepo.initializeDefaultZones();
      await _loadZones();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء المناطق الافتراضية بنجاح'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('فشل إنشاء المناطق: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'إعدادات الشحن',
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          title: Text(
            'إعدادات الشحن',
            style: AppTextStyles.headlineMedium,
          ),
          actions: [
            if (_zones.isEmpty)
              TextButton.icon(
                onPressed: _initializeDefaultZones,
                icon: const Icon(Icons.add_location, color: AppColors.primaryAccent),
                label: Text(
                  'إنشاء مناطق افتراضية',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
            IconButton(
              onPressed: _loadZones,
              icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
              tooltip: 'تحديث',
            ),
            const SizedBox(width: AppSpacing.md),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _zones.isEmpty
                ? _buildEmptyState()
                : _buildZonesList(),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showZoneDialog(),
          backgroundColor: AppColors.primaryAccent,
          icon: const Icon(Icons.add, color: Colors.white),
          label: Text(
            'إضافة منطقة',
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_shipping_outlined,
            size: 100,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'لا توجد مناطق شحن',
            style: AppTextStyles.headlineSmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'قم بإنشاء المناطق الافتراضية أو أضف منطقة جديدة',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textDisabled,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),
          ElevatedButton.icon(
            onPressed: _initializeDefaultZones,
            icon: const Icon(Icons.add_location),
            label: const Text('إنشاء المناطق الافتراضية'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZonesList() {
    // Get all assigned governorates
    final assignedGovernorates = <String>{};
    for (var zone in _zones) {
      assignedGovernorates.addAll(zone.governorates);
    }
    
    // Get unassigned governorates
    final unassignedGovernorates = EgyptGovernorates.all
        .where((gov) => !assignedGovernorates.contains(gov))
        .toList();

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: _zones.length + (unassignedGovernorates.isNotEmpty ? 1 : 0),
      itemBuilder: (context, index) {
        // Show unassigned governorates section first
        if (index == 0 && unassignedGovernorates.isNotEmpty) {
          return Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            color: AppColors.warningLight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.warning,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'مناطق غير محددة',
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.warning,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showZoneDialog(
                          preSelectedGovernorates: unassignedGovernorates,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('إضافة منطقة'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'المحافظات التالية لا يوجد لها سعر شحن محدد:',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: unassignedGovernorates.map((gov) {
                      return Chip(
                        label: Text(gov),
                        backgroundColor: Colors.white,
                        side: BorderSide(color: AppColors.warning.withOpacity(0.5)),
                        labelStyle: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.warning,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        }
        
        // Adjust index for zones
        final zoneIndex = unassignedGovernorates.isNotEmpty ? index - 1 : index;
        final zone = _zones[zoneIndex];
        
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: ListTile(
            contentPadding: const EdgeInsets.all(AppSpacing.md),
            leading: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: zone.isActive
                    ? AppColors.primaryLight
                    : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.location_on,
                color: zone.isActive
                    ? AppColors.primaryAccent
                    : AppColors.textDisabled,
              ),
            ),
            title: Text(
              zone.zoneName,
              style: AppTextStyles.titleMedium,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'سعر الشحن: ${zone.shippingFee} جنيه',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.primaryAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'المحافظات: ${zone.governorates.join(', ')}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: zone.isActive
                            ? AppColors.successLight
                            : AppColors.errorLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        zone.isActive ? 'مفعّل' : 'غير مفعّل',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: zone.isActive
                              ? AppColors.success
                              : AppColors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => _showZoneDialog(zone: zone),
                  icon: const Icon(Icons.edit, color: AppColors.primaryAccent),
                  tooltip: 'تعديل',
                ),
                IconButton(
                  onPressed: () => _deleteZone(zone),
                  icon: const Icon(Icons.delete, color: AppColors.error),
                  tooltip: 'حذف',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showZoneDialog({ShippingZoneModel? zone, List<String>? preSelectedGovernorates}) async {
    final isEdit = zone != null;
    final nameController = TextEditingController(text: zone?.zoneName ?? '');
    final feeController = TextEditingController(
      text: zone?.shippingFee.toString() ?? '',
    );
    List<String> selectedGovernorates = preSelectedGovernorates ?? zone?.governorates.toList() ?? [];
    bool isActive = zone?.isActive ?? true;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(
            isEdit ? 'تعديل منطقة الشحن' : 'إضافة منطقة شحن',
            style: AppTextStyles.headlineSmall,
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 500,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'اسم المنطقة',
                      hintText: 'مثال: محافظات قريبة',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: feeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'سعر الشحن (جنيه)',
                      hintText: '50',
                      border: OutlineInputBorder(),
                      suffixText: 'ج',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SwitchListTile(
                    title: const Text('تفعيل المنطقة'),
                    value: isActive,
                    onChanged: (value) {
                      setDialogState(() => isActive = value);
                    },
                    activeColor: AppColors.primaryAccent,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'اختر المحافظات:',
                    style: AppTextStyles.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: EgyptGovernorates.all.length,
                      itemBuilder: (context, index) {
                        final gov = EgyptGovernorates.all[index];
                        final isSelected = selectedGovernorates.contains(gov);
                        return CheckboxListTile(
                          title: Text(gov),
                          value: isSelected,
                          activeColor: AppColors.primaryAccent,
                          onChanged: (value) {
                            setDialogState(() {
                              if (value == true) {
                                selectedGovernorates.add(gov);
                              } else {
                                selectedGovernorates.remove(gov);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                  if (selectedGovernorates.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'المحافظات المختارة: ${selectedGovernorates.length}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty ||
                    feeController.text.isEmpty ||
                    selectedGovernorates.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('يرجى ملء جميع الحقول واختيار محافظة واحدة على الأقل'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                  return;
                }

                final now = DateTime.now();
                final newZone = ShippingZoneModel(
                  id: zone?.id ??
                      'zone_${now.millisecondsSinceEpoch}',
                  zoneName: nameController.text,
                  governorates: selectedGovernorates,
                  shippingFee: double.parse(feeController.text),
                  isActive: isActive,
                  createdAt: zone?.createdAt ?? now,
                  updatedAt: now,
                );

                try {
                  await _shippingRepo.saveZone(newZone);
                  Navigator.pop(context);
                  await _loadZones();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isEdit
                              ? 'تم تحديث المنطقة بنجاح'
                              : 'تم إضافة المنطقة بنجاح',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('فشل حفظ المنطقة: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
              ),
              child: Text(isEdit ? 'تحديث' : 'إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteZone(ShippingZoneModel zone) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل تريد حذف منطقة "${zone.zoneName}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('حذف'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _shippingRepo.deleteZone(zone.id);
        await _loadZones();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حذف المنطقة بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('فشل حذف المنطقة: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
}
