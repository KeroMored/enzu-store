import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../data/repositories/game_repository.dart';
import '../../../../data/repositories/coupon_repository.dart';
import '../../../../data/models/game_attempts_model.dart';
import '../../../../data/models/coupon_model.dart';

class GamesHubPage extends StatelessWidget {
  const GamesHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameRepo = context.read<GameRepository>();
    final couponRepo = context.read<CouponRepository>();

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: StreamBuilder<GameAttemptsModel>(
        stream: gameRepo.watchTodayAttempts(),
        builder: (context, snapshot) {
          final attempts = snapshot.data;
          final remainingAttempts = attempts?.remainingAttempts ?? 3;
          final hasWon = attempts?.hasWon ?? false;

          return CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 220,
                floating: false,
                pinned: true,
                backgroundColor: const Color(0xFF16213E),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  title: const Text(
                    '🎮 الألعاب والجوائز',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF16213E),
                          const Color(0xFF0F3460),
                          Colors.purple.shade900,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 60, bottom: 16),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.emoji_events,
                              size: 50,
                              color: Colors.amber,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              hasWon ? 'مبروك! لقد فزت اليوم 🎉' : 'العب واكسب جوائز!',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Active Coupons Section
              SliverToBoxAdapter(
                child: FutureBuilder<List<CouponModel>>(
                  future: couponRepo.getActiveCoupons(),
                  builder: (context, couponSnapshot) {
                    if (couponSnapshot.hasData && couponSnapshot.data!.isNotEmpty) {
                      return Container(
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.green.shade700, Colors.green.shade900],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.card_giftcard, color: Colors.white, size: 28),
                                SizedBox(width: 12),
                                Text(
                                  '🎉 كوبوناتك الفعالة',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...couponSnapshot.data!.map((coupon) => _buildCouponCard(context, coupon)),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),

              // Attempts Counter
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: hasWon
                          ? [Colors.green.shade700, Colors.green.shade900]
                          : remainingAttempts <= 0
                              ? [Colors.red.shade700, Colors.red.shade900]
                              : [Colors.amber.shade700, Colors.orange.shade600],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: (hasWon
                                ? Colors.green
                                : remainingAttempts <= 0
                                    ? Colors.red
                                    : Colors.amber)
                            .withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        hasWon
                            ? Icons.emoji_events
                            : remainingAttempts <= 0
                                ? Icons.lock_clock
                                : Icons.casino,
                        color: Colors.white,
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasWon
                                ? 'فزت اليوم! 🎉'
                                : remainingAttempts <= 0
                                    ? 'انتهت المحاولات'
                                    : 'المحاولات المتبقية اليوم',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            hasWon
                                ? 'مبروك! 🎊'
                                : remainingAttempts <= 0
                                    ? 'جرب بكره! ⏰'
                                    : '$remainingAttempts / 3',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // How it works
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '📖 كيف تلعب؟',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoCard(
                        icon: Icons.looks_3,
                        title: '3 محاولات يومياً',
                        description: 'لديك 3 محاولات مشتركة بين كل الألعاب',
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.gamepad,
                        title: 'اختر لعبتك المفضلة',
                        description: 'العب XO، السبينر، أو خربش واكسب',
                        color: Colors.purple,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.card_giftcard,
                        title: 'اكسب جوائز فورية',
                        description: 'كل فوز يمنحك كوبون خصم لمدة 20 دقيقة',
                        color: Colors.green,
                      ),
                      const SizedBox(height: 12),
                      _buildInfoCard(
                        icon: Icons.content_copy,
                        title: 'انسخ الكوبون',
                        description: 'لا تنسى نسخ الكوبون واستخدامه في الشراء',
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 32)),

              // Games Title
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    '🎯 اختر لعبتك',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Games Grid with loading check
              snapshot.hasData
                  ? SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.5,
                        ),
                        delegate: SliverChildListDelegate([
                          _GameCard(
                            title: 'XO - إكس أو',
                            description: 'العب ضد الكمبيوتر واربح',
                            icon: '❌⭕',
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade600, Colors.blue.shade800],
                            ),
                            onTap: remainingAttempts > 0 && !hasWon
                                ? () => context.push('/game/xo')
                                : null,
                          ),
                          _GameCard(
                            title: 'السبينر - العجلة الدوارة',
                            description: 'لف العجلة واكسب جائزتك',
                            icon: '🎡',
                            gradient: LinearGradient(
                              colors: [Colors.purple.shade600, Colors.purple.shade800],
                            ),
                            onTap: remainingAttempts > 0 && !hasWon
                                ? () => context.push('/game/spinner')
                                : null,
                          ),
                          _GameCard(
                            title: 'خربش واكسب',
                            description: 'افتح 3 صناديق واكسب نفس الجائزة',
                            icon: '🎁',
                            gradient: LinearGradient(
                              colors: [Colors.green.shade600, Colors.green.shade800],
                            ),
                            onTap: remainingAttempts > 0 && !hasWon
                                ? () => context.push('/game/scratch')
                                : null,
                          ),
                        ]),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1,
                          mainAxisSpacing: 16,
                          childAspectRatio: 2.5,
                        ),
                        delegate: SliverChildListDelegate([
                          _buildGameShimmer(),
                          _buildGameShimmer(),
                          _buildGameShimmer(),
                        ]),
                      ),
                    ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),

              // Available Prizes
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    '🏆 الجوائز المتاحة',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Prizes List
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _PrizeCard(icon: '🚚', title: 'شحن مجاني'),
                    _PrizeCard(icon: '💰', title: 'خصم 30 جنيه'),
                    _PrizeCard(icon: '💸', title: 'خصم 40 جنيه'),
                    _PrizeCard(icon: '💵', title: 'خصم 50 جنيه'),
                    _PrizeCard(icon: '💴', title: 'خصم 60 جنيه'),
                    _PrizeCard(icon: '🎁', title: 'خصم 75 جنيه (للطلبات فوق 1000ج)'),
                    _PrizeCard(icon: '📊', title: 'خصم 5%'),
                    _PrizeCard(icon: '📈', title: 'خصم 8%'),
                  ]),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCouponCard(BuildContext context, CouponModel coupon) {
    final now = DateTime.now();
    final remaining = coupon.expiryAt.difference(now);
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes.remainder(60);
    
    String rewardText;
    switch (coupon.type) {
      case CouponType.freeShipping:
        rewardText = '🚚 شحن مجاني';
        break;
      case CouponType.discount30Fixed:
        rewardText = '💰 خصم 30 جنيه';
        break;
      case CouponType.discount40Fixed:
        rewardText = '💸 خصم 40 جنيه';
        break;
      case CouponType.discount50Fixed:
        rewardText = '💵 خصم 50 جنيه';
        break;
      case CouponType.discount60Fixed:
        rewardText = '💴 خصم 60 جنيه';
        break;
      case CouponType.discount75Fixed:
        rewardText = '🎁 خصم 75 جنيه (للطلبات فوق 1000ج)';
        break;
      case CouponType.discount5Percent:
        rewardText = '📊 خصم 5%';
        break;
      case CouponType.discount8Percent:
        rewardText = '📈 خصم 8%';
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  rewardText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                'باقي ${hours}س ${minutes}د',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    coupon.code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: coupon.code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('تم نسخ الكوبون! ✓'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, color: Colors.white),
                tooltip: 'نسخ الكوبون',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  final String title;
  final String description;
  final String icon;
  final Gradient gradient;
  final VoidCallback? onTap;

  const _GameCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.gradient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onTap == null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: isDisabled
              ? LinearGradient(
                  colors: [Colors.grey.shade700, Colors.grey.shade800],
                )
              : gradient,
          borderRadius: BorderRadius.circular(16),
          boxShadow: isDisabled
              ? []
              : [
                  BoxShadow(
                    color: gradient.colors.first.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Stack(
          children: [
            // Content - توسيط المحتوى
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon - تصغير الأيقونة
                  Text(
                    icon,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(width: 16),
                  // Text
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Arrow
                  Icon(
                    Icons.arrow_forward_ios,
                    color: isDisabled ? Colors.white38 : Colors.white,
                    size: 20,
                  ),
                ],
              ),
            ),
            // Disabled overlay
            if (isDisabled)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PrizeCard extends StatelessWidget {
  final String icon;
  final String title;

  const _PrizeCard({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

  Widget _buildGameShimmer() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.grey.shade800, Colors.grey.shade900],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Icon shimmer
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 20),
            // Text shimmer
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 20,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 80,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.white.withOpacity(0.2),
            ),
          ],
        ),
      ),
    );
  }
