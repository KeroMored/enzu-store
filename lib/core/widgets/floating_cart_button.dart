import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../data/repositories/cart_repository.dart';

class FloatingCartButton extends StatelessWidget {
  const FloatingCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cartRepo = context.watch<CartRepository>();
    final itemCount = cartRepo.itemCount;

    // Don't show button if cart is empty
    if (itemCount == 0) {
      return const SizedBox.shrink();
    }

    return Positioned(
      bottom: 40, // Above WhatsApp button
      right: 20,
      child: FloatingActionButton(
        onPressed: () => context.go('/checkout'),
        backgroundColor: AppColors.primaryAccent,
        elevation: 4,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const Icon(Icons.shopping_cart, color: Colors.white, size: 24),
            // Badge with count
            Positioned(
              right: -8,
              top: -8,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                constraints: const BoxConstraints(
                  minWidth: 20,
                  minHeight: 20,
                ),
                child: Text(
                  '$itemCount',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
        
      ),
    );
  }
}
