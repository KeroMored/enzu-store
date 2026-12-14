import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../data/repositories/game_repository.dart';
import '../../../../data/models/coupon_model.dart';

class ScratchGamePage extends StatefulWidget {
  const ScratchGamePage({super.key});

  @override
  State<ScratchGamePage> createState() => _ScratchGamePageState();
}

class _ScratchGamePageState extends State<ScratchGamePage> {
  final List<String> _boxRewards = [];
  final List<bool> _revealed = List.generate(9, (index) => false);
  final List<int> _selectedIndices = [];
  bool _isGameOver = false;
  bool _attemptRecorded = false;
  bool _isCheckingResult = false; // ✨ Loading state
  CouponModel? _wonCoupon;

  final prizes = [
    '🚚 شحن مجاني',
    '💰 خصم 30ج',
    '💸 خصم 40ج',
    '💵 خصم 50ج',
    '💎 خصم 75ج',
    '📊 خصم 5%',
    '📈 خصم 8%',
    '❌ لا شيء',
  ];

  @override
  void initState() {
    super.initState();
    _checkIfAlreadyWon();
  }

  Future<void> _checkIfAlreadyWon() async {
    final gameRepo = context.read<GameRepository>();
    final attempts = await gameRepo.getTodayAttempts();
    
    // Check if won OR no attempts left
    if (attempts.hasWon || attempts.remainingAttempts <= 0) {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (attempts.remainingAttempts <= 0 && !attempts.hasWon) {
            // Show message: no attempts left
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('⏰ انتهت محاولاتك اليوم! عود غداً للعب مرة أخرى'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          }
          Navigator.of(context).pop();
        });
      }
    } else {
      _initializeBoxes();
      _recordAttempt();
    }
  }

  Future<void> _recordAttempt() async {
    if (!_attemptRecorded) {
      final gameRepo = context.read<GameRepository>();
      // ✨ لا تخصم هنا - سنخصم فقط عند الخسارة في _checkResult
      _attemptRecorded = true;
    }
  }

  void _initializeBoxes() {
    _boxRewards.clear();
    
    final random = Random();
    
    // Pick a winning prize (not "لا شيء")
    final winningPrizes = prizes.where((p) => p != '❌ لا شيء').toList();
    final winningPrize = winningPrizes[random.nextInt(winningPrizes.length)];
    
    // Add 3 winning prizes
    _boxRewards.add(winningPrize);
    _boxRewards.add(winningPrize);
    _boxRewards.add(winningPrize);
    
    // Fill remaining 6 boxes with random prizes
    for (int i = 0; i < 6; i++) {
      _boxRewards.add(prizes[random.nextInt(prizes.length)]);
    }
    
    // Shuffle all boxes
    _boxRewards.shuffle();
  }

  Future<void> _selectBox(int index) async {
    if (_revealed[index] || _isGameOver || _selectedIndices.length >= 3) {
      return;
    }

    setState(() {
      _revealed[index] = true;
      _selectedIndices.add(index);
    });

    // Check if 3 boxes selected
    if (_selectedIndices.length == 3) {
      _checkResult();
    }
  }

  Future<void> _checkResult() async {
    // Get selected rewards
    final selectedRewards = _selectedIndices.map((i) => _boxRewards[i]).toList();
    
    // Check if all 3 are the same AND not "لا شيء"
    final firstReward = selectedRewards[0];
    final allSame = selectedRewards.every((r) => r == firstReward);
    final isWin = allSame && firstReward != '❌ لا شيء';

    // ✨ Show loading dialog
    setState(() {
      _isCheckingResult = true;
    });
    
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            color: Color(0xFF16213E),
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.white),
                  SizedBox(height: 16),
                  Text(
                    'جاري التحقق من النتيجة...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Wait a moment for suspense
    await Future.delayed(const Duration(seconds: 2));

    // Close loading dialog
    if (mounted) {
      Navigator.of(context).pop();
    }

    setState(() {
      _isGameOver = true;
      _isCheckingResult = false;
    });

    if (isWin) {
      // Win! Record with the specific prize
      final gameRepo = context.read<GameRepository>();
      final coupon = await gameRepo.recordWinWithPrize(firstReward);
      setState(() {
        _wonCoupon = coupon;
      });
      if (coupon != null && mounted) {
        _showWinDialog(coupon);
      }
    } else {
      // Loss - خصم محاولة واحدة فقط
      final gameRepo = context.read<GameRepository>();
      await gameRepo.recordLoss();
      if (mounted) {
        _showLossDialog();
      }
    }
  }

  void _showWinDialog(CouponModel coupon) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🎉 مبروك! فزت!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'التلاتة متطابقين! 🎊',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade700, Colors.green.shade900],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Text(
                    coupon.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      coupon.code,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'monospace',
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '⚠️ انسخ الكود الآن! صالح لمدة 20 دقيقة فقط',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: coupon.code));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('✅ تم نسخ الكوبون!')),
              );
            },
            child: const Text('نسخ الكوبون'),
          ),
          ElevatedButton(
            onPressed: () => context.go('/'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('العودة للصفحة الرئيسية'),
          ),
        ],
      ),
    );
  }

  void _showLossDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '😔 للأسف!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cancel, color: Colors.red, size: 60),
            SizedBox(height: 16),
            Text(
              'لم تتطابق الثلاثة صناديق!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
        actions: [
          // ✨ زرار "حاول مرة أخرى"
          FutureBuilder(
            future: context.read<GameRepository>().getTodayAttempts(),
            builder: (context, snapshot) {
              final hasMoreAttempts = snapshot.hasData && 
                  snapshot.data!.remainingAttempts > 0 && 
                  !snapshot.data!.hasWon;
              
              if (hasMoreAttempts) {
                return ElevatedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop();
                    // Reset game
                    setState(() {
                      _revealed.fillRange(0, 9, false);
                      _selectedIndices.clear();
                      _isGameOver = false;
                      _attemptRecorded = false;
                    });
                    _initializeBoxes();
                    _recordAttempt();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('حاول مرة أخرى'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('العودة للصفحة الرئيسية'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text(
          '🎁 خربش واكسب',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF16213E),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: WillPopScope(
        onWillPop: () async {
          // Override back button to go to home
          context.go('/');
          return false;
        },
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.green, size: 24),
                      SizedBox(width: 12),
                      Text(
                        'كيف تلعب؟',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInstruction('1. اختر 3 صناديق'),
                  _buildInstruction('2. إذا كانت الثلاثة متطابقين = تفوز!'),
                  _buildInstruction('3. إذا كان واحد مختلف = تخسر'),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Selected count
            Text(
              'اختر ${3 - _selectedIndices.length} صندوق',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 24),

            // Boxes Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1,
              ),
              itemCount: 9,
              itemBuilder: (context, index) {
                return _buildBox(index);
              },
            ),

            const SizedBox(height: 32),

            // Tips
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.amber.shade900.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withOpacity(0.3)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: Colors.amber, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'نصيحة',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'اختر بحذر! لديك 3 محاولات فقط لليوم.',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildBox(int index) {
    final isRevealed = _revealed[index];
    final isSelected = _selectedIndices.contains(index);

    return GestureDetector(
      onTap: () => _selectBox(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: isRevealed
              ? LinearGradient(
                  colors: [Colors.green.shade600, Colors.green.shade800],
                )
              : LinearGradient(
                  colors: [Colors.grey.shade700, Colors.grey.shade900],
                ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.amber : Colors.white24,
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isRevealed
              ? [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Center(
          child: isRevealed
              ? Text(
                  _boxRewards[index],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                )
              : const Icon(
                  Icons.card_giftcard,
                  color: Colors.white38,
                  size: 48,
                ),
        ),
      ),
    );
  }

  Widget _buildInstruction(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
