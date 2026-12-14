import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/repositories/game_repository.dart';
import '../../../../data/models/coupon_model.dart';
import '../widgets/gift_box_animation.dart';

class XOGamePage extends StatefulWidget {
  final GameRepository gameRepository;

  const XOGamePage({
    super.key,
    required this.gameRepository,
  });

  @override
  State<XOGamePage> createState() => _XOGamePageState();
}

class _XOGamePageState extends State<XOGamePage> {
  late List<String> _board;
  late bool _isPlayerTurn;
  bool _gameOver = false;
  String? _winner;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _checkIfAlreadyWon();
  }

  Future<void> _checkIfAlreadyWon() async {
    final attempts = await widget.gameRepository.getTodayAttempts();
    
    // Check if already won OR no attempts left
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
      _resetGame();
    }
  }

  @override
  void dispose() {
    // No need to do anything here - attempt already counted
    super.dispose();
  }

  void _resetGame() {
    setState(() {
      _board = List.filled(9, '');
      _isPlayerTurn = true;
      _gameOver = false;
      _winner = null;
      _isProcessing = false;
    });
  }

  /// Make a move
  void _makeMove(int index) {
    if (_gameOver || _board[index].isNotEmpty || !_isPlayerTurn || _isProcessing) {
      return;
    }

    setState(() {
      _board[index] = 'X'; // Player is X
      _isPlayerTurn = false;
      _isProcessing = true;
    });

    // Check if player won
    if (_checkWinner('X')) {
      _handleWin();
      return;
    }

    // Check if draw
    if (_isBoardFull()) {
      _handleDraw();
      return;
    }

    // AI turn
    Future.delayed(const Duration(milliseconds: 500), () {
      _aiMove();
    });
  }

  /// AI makes a move
  void _aiMove() {
    print('🤖 AI is making a move...');
    if (_gameOver || !mounted) {
      print('⚠️ Game already over or widget not mounted');
      return;
    }

    int move = _getAIMove();
    print('🤖 AI chose position $move');
    
    setState(() {
      _board[move] = 'O'; // AI is O
    });

    // Check if AI won
    if (_checkWinner('O')) {
      print('🤖 AI won!');
      _handleLoss();
      return;
    }

    // Check if draw
    if (_isBoardFull()) {
      print('🤝 Board is full - draw');
      _handleDraw();
      return;
    }

    // Game continues - player's turn
    print('✅ AI move done - player turn now');
    setState(() {
      _isPlayerTurn = true;
      _isProcessing = false;
    });
  }

  /// Get AI move based on attempt difficulty
  int _getAIMove() {
    // All attempts: 20% perfect, 80% random
    final random = Random();
    final shouldPlayPerfect = random.nextDouble() < 0.20; // 20% perfect

    if (shouldPlayPerfect) {
      // Play perfect move using Minimax
      return _getBestMove();
    } else {
      // Play random valid move
      final emptyIndices = <int>[];
      for (int i = 0; i < 9; i++) {
        if (_board[i] == '') {
          emptyIndices.add(i);
        }
      }
      return emptyIndices[random.nextInt(emptyIndices.length)];
    }
  }

  /// Get best move using Minimax algorithm
  int _getBestMove() {
    int bestScore = -1000;
    int bestMove = 0;

    for (int i = 0; i < 9; i++) {
      if (_board[i].isEmpty) {
        _board[i] = 'O';
        int score = _minimax(0, false);
        _board[i] = '';
        
        if (score > bestScore) {
          bestScore = score;
          bestMove = i;
        }
      }
    }

    return bestMove;
  }

  /// Minimax algorithm
  int _minimax(int depth, bool isMaximizing) {
    if (_checkWinner('O')) return 10 - depth;
    if (_checkWinner('X')) return depth - 10;
    if (_isBoardFull()) return 0;

    if (isMaximizing) {
      int bestScore = -1000;
      for (int i = 0; i < 9; i++) {
        if (_board[i].isEmpty) {
          _board[i] = 'O';
          int score = _minimax(depth + 1, false);
          _board[i] = '';
          bestScore = max(score, bestScore);
        }
      }
      return bestScore;
    } else {
      int bestScore = 1000;
      for (int i = 0; i < 9; i++) {
        if (_board[i].isEmpty) {
          _board[i] = 'X';
          int score = _minimax(depth + 1, true);
          _board[i] = '';
          bestScore = min(score, bestScore);
        }
      }
      return bestScore;
    }
  }

  /// Check if player/AI won
  bool _checkWinner(String player) {
    // Check rows
    for (int i = 0; i < 9; i += 3) {
      if (_board[i] == player &&
          _board[i + 1] == player &&
          _board[i + 2] == player) {
        return true;
      }
    }

    // Check columns
    for (int i = 0; i < 3; i++) {
      if (_board[i] == player &&
          _board[i + 3] == player &&
          _board[i + 6] == player) {
        return true;
      }
    }

    // Check diagonals
    if (_board[0] == player && _board[4] == player && _board[8] == player) {
      return true;
    }
    if (_board[2] == player && _board[4] == player && _board[6] == player) {
      return true;
    }

    return false;
  }

  /// Check if board is full
  bool _isBoardFull() {
    return !_board.contains('');
  }

  /// Handle player win
  void _handleWin() {
    print('🎉 Player WON!');
    setState(() {
      _gameOver = true;
      _winner = 'player';
      _isProcessing = false;
    });
    _showWinDialog();
  }

  /// Handle player loss
  void _handleLoss() {
    print('😔 Player LOST!');
    setState(() {
      _gameOver = true;
      _winner = 'ai';
      _isProcessing = false;
    });
    _showLossDialog();
  }

  /// Handle draw
  void _handleDraw() {
    print('🤝 Game DRAW!');
    setState(() {
      _gameOver = true;
      _winner = 'draw';
      _isProcessing = false;
    });
    _showDrawDialog();
  }

  /// Show win dialog with gift box animation
  void _showWinDialog() async {
    // Record win and get coupon - for XO, we pick a random prize since it's skill-based
    final coupon = await widget.gameRepository.recordWin();

    if (!mounted || coupon == null) return;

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
                child: const Text('نسخ الكوبون', style: TextStyle(color: Colors.white)),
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

  /// Show loss dialog
  void _showLossDialog() async {
    await widget.gameRepository.recordLoss();

    if (!mounted) return;

    final remainingAttempts = await widget.gameRepository.getRemainingAttempts();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(
          'للأسف! 😔',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'خسرت هذه المرة، حاول مرة أخرى!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            if (remainingAttempts > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'متبقي لك $remainingAttempts محاولات اليوم',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'انتهت محاولاتك اليوم\nعود غداً للعب مرة أخرى! 🎮',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.error),
                ),
              ),
          ],
        ),
        actions: [
          if (remainingAttempts > 0)
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.go('/');
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('اذهب للمتجر', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _resetGame();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('حاول مرة أخرى', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('اذهب للمتجر', style: TextStyle(fontSize: 16)),
              ),
            ),
        ],
      ),
    );
  }

  /// Show draw dialog
  void _showDrawDialog() async {
    await widget.gameRepository.recordLoss();

    if (!mounted) return;

    final remainingAttempts = await widget.gameRepository.getRemainingAttempts();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text(
          'تعادل! 🤝',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'اللعبة انتهت بالتعادل',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            if (remainingAttempts > 0)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryAccent.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'متبقي لك $remainingAttempts محاولات اليوم',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.primaryAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'انتهت محاولاتك اليوم\nعود غداً للعب مرة أخرى! 🎮',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.error),
                ),
              ),
          ],
        ),
        actions: [
          if (remainingAttempts > 0)
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      context.go('/');
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('اذهب للمتجر', style: TextStyle(fontSize: 16)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _resetGame();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('حاول مرة أخرى', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('اذهب للمتجر', style: TextStyle(fontSize: 16)),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text(
          'لعبة XO',
          style: AppTextStyles.titleLarge,
        ),
        centerTitle: true,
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
        child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 16),

              // Game board
              Container(
                constraints: const BoxConstraints(maxWidth: 350),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      return _buildCell(index);
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Status text
              if (_isProcessing)
                const Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('جاري التفكير...', style: TextStyle(fontSize: 14)),
                  ],
                )
              else if (!_gameOver)
                Text(
                  _isPlayerTurn ? 'دورك! (X)' : 'دور الكمبيوتر... (O)',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildCell(int index) {
    return GestureDetector(
      onTap: () => _makeMove(index),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.border,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Text(
            _board[index],
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: _board[index] == 'X'
                  ? AppColors.primaryAccent
                  : AppColors.error,
            ),
          ),
        ),
      ),
    );
  }
}
