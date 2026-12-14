import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../data/repositories/game_repository.dart';
import '../../../../data/models/coupon_model.dart';

class SpinnerGamePage extends HookWidget {
  const SpinnerGamePage({super.key});

  @override
  Widget build(BuildContext context) {
    final gameRepo = context.read<GameRepository>();
    final selected = useState<StreamController<int>>(StreamController<int>());
    final isSpinning = useState(false);
    final hasSpun = useState(false);
    final attemptRecorded = useState(false);
    final hasWon = useState(false);
    final spinCount = useState(0); // Track spin count

    // Check if already won today
    useEffect(() {
      Future.microtask(() async {
        final attempts = await gameRepo.getTodayAttempts();
        
        // Check if won OR no attempts left
        if (attempts.hasWon || attempts.remainingAttempts <= 0) {
          hasWon.value = true;
          // Show message and redirect back
          Future.delayed(Duration.zero, () {
            if (context.mounted) {
              if (attempts.remainingAttempts <= 0 && !attempts.hasWon) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('⏰ انتهت محاولاتك اليوم! عود غداً للعب مرة أخرى'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 3),
                  ),
                );
              }
              Navigator.of(context).pop();
            }
          });
        } else if (!attemptRecorded.value) {
          // Record attempt when entering the game
          await gameRepo.recordLoss();
          attemptRecorded.value = true;
        }
      });
      return null;
    }, []);

    if (hasWon.value) {
      return const Scaffold(
        backgroundColor: Color(0xFF1A1A2E),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    // Prizes - including 60 EGP as DECOY (impossible to win)
    final prizes = [
      '🚚\nشحن مجاني',
      '💰\nخصم 30ج',
      '🔄\nحاول مرة أخرى',
      '💵\nخصم 50ج',
      '💸\nخصم 40ج',
      '📊\nخصم 5%',
      '�\nخصم 60ج', // DECOY - impossible to win
      '📈\nخصم 8%',
      '🎁\nخصم 75ج', // للطلبات فوق 1000ج
    ];

    final colors = [
      Colors.red,
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.yellow.shade700,
      Colors.amber.shade800, // 60 EGP - gold color
      Colors.pink,
      Colors.teal, // 75 EGP
    ];

    Future<void> spin() async {
      if (isSpinning.value) return;

      isSpinning.value = true;
      hasSpun.value = true;
      spinCount.value++;

      try {
        int selectedIndex;
        
        if (spinCount.value == 1) {
          // First spin: Always "Try Again" (index 2)
          selectedIndex = 2;
        } else {
          // Subsequent spins: Weighted random selection
          // Lower probability for expensive prizes (Free Shipping & 60 EGP)
          final random = Random().nextDouble() * 100; // 0-100
          
          if (random < 3) {
            // 3% chance: Free Shipping (index 0) - VERY RARE
            selectedIndex = 0;
          } else if (random < 5) {
            // 2% chance: 60 EGP (index 6) - VERY RARE (but impossible to actually win)
            selectedIndex = 6;
          } else {
            // 95% chance: Other prizes (1, 3, 4, 5, 7, 8)
            final commonIndices = [1, 3, 4, 5, 7, 8];
            selectedIndex = commonIndices[Random().nextInt(commonIndices.length)];
          }
        }

        selected.value.add(selectedIndex);

        // Wait for spin to finish (12 seconds)
        await Future.delayed(const Duration(seconds: 12));

        // Check if "Try Again"
        if (selectedIndex == 2) {
          _showTryAgainDialog(context);
        } else {
          // Win! Record with the actual prize that was selected
          final wonPrize = prizes[selectedIndex];
          final coupon = await gameRepo.recordWinWithPrize(wonPrize);
          if (coupon != null && context.mounted) {
            _showWinDialog(context, coupon);
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('حدث خطأ: $e')),
          );
        }
      } finally {
        isSpinning.value = false;
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        title: const Text(
          '🎡 العجلة الدوارة',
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
                  border: Border.all(color: Colors.purple.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.purple, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'اضغط على "لف العجلة" واكسب جائزتك!',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Fortune Wheel
              SizedBox(
                height: 350,
                child: FortuneWheel(
                  selected: selected.value.stream,
                  animateFirst: false,
                  duration: const Duration(seconds: 12), // 12 seconds
                  indicators: const [
                    FortuneIndicator(
                      alignment: Alignment.topCenter,
                      child: TriangleIndicator(color: Colors.white),
                    ),
                  ],
                  items: [
                    for (int i = 0; i < prizes.length; i++)
                      FortuneItem(
                        child: Text(
                          prizes[i],
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: FortuneItemStyle(
                          color: colors[i],
                          borderColor: Colors.white,
                          borderWidth: 3,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Spin Button
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: isSpinning.value ? null : spin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: Colors.grey,
                  ),
                  child: isSpinning.value
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'العجلة تدور...',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        )
                      : const Text(
                          '🎡 لف العجلة',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                ),
              ),

              if (hasSpun.value && !isSpinning.value) ...[
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => context.go('/'),
                  child: const Text('العودة للصفحة الرئيسية'),
                ),
              ],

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
                      'إذا فزت بكوبون، انسخه فوراً! صلاحيته 20 دقيقة فقط.',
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

  void _showTryAgainDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🔄 حاول مرة أخرى',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'لم تفز هذه المرة! جرب الدوران مرة أخرى.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog only
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
              ),
              child: const Text('حاول مرة أخرى'),
            ),
          ),
        ],
      ),
    );
  }

  void _showWinDialog(BuildContext context, CouponModel coupon) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '🎉 مبروك!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'لقد فزت بـ:',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade700, Colors.orange.shade600],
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: coupon.code));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('✅ تم نسخ الكوبون!')),
                  );
                },
                child: const Text('نسخ الكوبون',style: TextStyle(color: Colors.white),),
              ),
              ElevatedButton(
                onPressed: () => context.go('/'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: const Text('العودة للصفحة الرئيسية'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
