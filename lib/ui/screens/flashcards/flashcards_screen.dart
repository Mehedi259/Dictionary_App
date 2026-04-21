import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/controllers/profile_controller.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';
import 'dart:math' as math;

enum FlashcardFilter { all, sat, shsat, custom }

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> with TickerProviderStateMixin {
  FlashcardFilter _filter = FlashcardFilter.all;
  int _currentIndex = 0;
  bool _isFlipped = false;
  int _mastered = 0;
  int _skipped = 0;

  late AnimationController _flipController;
  late AnimationController _headerController;
  late Animation<double> _flipAnim;
  late Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _flipAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _flipController, curve: Curves.easeInOutCubic),
    );
    _headerFade = CurvedAnimation(parent: _headerController, curve: Curves.easeOut);
    _headerController.forward();
  }

  @override
  void dispose() {
    _flipController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  // ──────────────── Data ────────────────
  List<WordModel> _getFilteredWords(WordController controller) {
    switch (_filter) {
      case FlashcardFilter.sat:
        return controller.satWords;
      case FlashcardFilter.shsat:
        return controller.shsatWords;
      case FlashcardFilter.custom:
        return controller.customWords;
      case FlashcardFilter.all:
        return controller.allWords;
    }
  }

  // ──────────────── Actions ────────────────
  void _flipCard() {
    if (_flipController.isAnimating) return;
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _resetCard() {
    _flipController.reset();
    setState(() => _isFlipped = false);
  }

  void _goToNext(int total) {
    if (_currentIndex >= total - 1) return;
    _resetCard();
    setState(() => _currentIndex++);
  }

  void _goToPrev() {
    if (_currentIndex <= 0) return;
    _resetCard();
    setState(() => _currentIndex--);
  }

  /// Mark current word as mastered — updates ProfileController
  void _markMastered(int total) {
    context.read<ProfileController>().markWordLearned(); // ← updates daily goal + streak
    setState(() => _mastered++);
    if (_currentIndex < total - 1) {
      _goToNext(total);
    } else {
      _resetCard();
      setState(() => _currentIndex = total); // triggers session complete
    }
  }

  void _markSkipped(int total) {
    setState(() => _skipped++);
    if (_currentIndex < total - 1) {
      _goToNext(total);
    } else {
      _resetCard();
      setState(() => _currentIndex = total);
    }
  }

  void _resetSession() {
    _resetCard();
    setState(() {
      _currentIndex = 0;
      _mastered = 0;
      _skipped = 0;
    });
  }

  void _changeFilter(FlashcardFilter f) {
    if (_filter == f) return;
    _resetCard();
    setState(() {
      _filter = f;
      _currentIndex = 0;
      _mastered = 0;
      _skipped = 0;
    });
  }

  // ──────────────── Build ────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Consumer<WordController>(
          builder: (context, controller, _) {
            final words = _getFilteredWords(controller);
            final isDone = words.isNotEmpty && _currentIndex >= words.length;

            return Column(
              children: [
                _buildHeader(words.length),
                _buildFilterBar(),
                Expanded(
                  child: words.isEmpty
                      ? _buildEmptyState()
                      : isDone
                          ? _buildSessionComplete(words.length)
                          : Column(
                              children: [
                                _buildProgressBar(words.length),
                                Expanded(child: _buildCardArea(words[_currentIndex])),
                                _buildHint(),
                                _buildActionButtons(words.length),
                                const SizedBox(height: 20),
                              ],
                            ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ──────────────── Header ────────────────
  Widget _buildHeader(int total) {
    return FadeTransition(
      opacity: _headerFade,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Flashcards', style: Theme.of(context).textTheme.displayMedium),
                Text(
                  '$total card${total != 1 ? 's' : ''} available',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            Row(
              children: [
                _StatsChip(label: '✅ $_mastered', color: AppTheme.accentGreen),
                const SizedBox(width: 8),
                _StatsChip(label: '⏭️ $_skipped', color: AppTheme.textSecondary),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────── Filter Bar ────────────────
  Widget _buildFilterBar() {
    final filters = [
      (FlashcardFilter.all, 'All'),
      (FlashcardFilter.sat, 'SAT'),
      (FlashcardFilter.shsat, 'SHSAT'),
      (FlashcardFilter.custom, 'Mine'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isSelected = _filter == f.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => _changeFilter(f.$1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.primaryColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 5,
                            )
                          ],
                  ),
                  child: Text(
                    f.$2,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.textSecondary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ──────────────── Progress Bar ────────────────
  Widget _buildProgressBar(int total) {
    final progress = total > 0 ? (_currentIndex / total).clamp(0.0, 1.0) : 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Card ${_currentIndex + 1} of $total',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 6,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ──────────────── Card Area (3D flip) ────────────────
  Widget _buildCardArea(WordModel word) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: GestureDetector(
        onTap: _flipCard,
        child: AnimatedBuilder(
          animation: _flipAnim,
          builder: (context, child) {
            final angle = _flipAnim.value * math.pi;
            final showingFront = angle <= math.pi / 2;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: showingFront
                  ? _CardFace(
                      key: const ValueKey('front'),
                      topLabel: 'WORD',
                      mainText: word.word,
                      subText: word.partOfSpeech,
                      isBack: false,
                    )
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _CardFace(
                        key: const ValueKey('back'),
                        topLabel: 'MEANING',
                        mainText: word.meaning,
                        subText: word.childFriendlyMeaning,
                        isBack: true,
                        bottomText: word.exampleSentence,
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  // ──────────────── Hint ────────────────
  Widget _buildHint() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedOpacity(
        opacity: _isFlipped ? 0 : 1,
        duration: const Duration(milliseconds: 200),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.touch_app_rounded, size: 14, color: AppTheme.textSecondary),
            SizedBox(width: 4),
            Text(
              'Tap card to reveal meaning',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────── Action Buttons ────────────────
  Widget _buildActionButtons(int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          _CircleBtn(
            icon: Icons.arrow_back_ios_rounded,
            color: AppTheme.textSecondary,
            onTap: _goToPrev,
            enabled: _currentIndex > 0,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionBtn(
              label: 'Skip',
              icon: Icons.skip_next_rounded,
              color: AppTheme.textSecondary,
              onTap: () => _markSkipped(total),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ActionBtn(
              label: 'Got it! ✓',
              icon: Icons.check_rounded,
              color: AppTheme.accentGreen,
              onTap: () => _markMastered(total),
            ),
          ),
          const SizedBox(width: 10),
          _CircleBtn(
            icon: Icons.arrow_forward_ios_rounded,
            color: AppTheme.primaryColor,
            onTap: () => _goToNext(total),
            enabled: _currentIndex < total - 1,
          ),
        ],
      ),
    );
  }

  // ──────────────── Empty State ────────────────
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (context, v, child) => Transform.scale(scale: v, child: child),
            child: Icon(Icons.style_outlined, size: 90,
                color: AppTheme.textSecondary.withValues(alpha: 0.3)),
          ),
          const SizedBox(height: 20),
          const Text(
            'No cards in this category.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try another filter or add words.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }

  // ──────────────── Session Complete ────────────────
  Widget _buildSessionComplete(int total) {
    final accuracy = total > 0 ? ((_mastered / total) * 100).round() : 0;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: 1.0),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutBack,
              builder: (context, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryColor.withValues(alpha: 0.4),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Icon(Icons.emoji_events_rounded, size: 64, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Session Complete! 🎉',
              style: Theme.of(context).textTheme.displayMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'Accuracy: $accuracy%',
              style: const TextStyle(
                  fontSize: 16, color: AppTheme.accentGreen, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _resultRow('✅ Mastered', _mastered, AppTheme.accentGreen),
            _resultRow('⏭️ Skipped', _skipped, AppTheme.textSecondary),
            _resultRow('📚 Total Cards', total, AppTheme.primaryColor),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _resetSession,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Study Again'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultRow(String label, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 15, color: AppTheme.textSecondary)),
          Text(
            '$count',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

// ──────────────── Card Face Widget ────────────────
class _CardFace extends StatelessWidget {
  final String topLabel;
  final String mainText;
  final String subText;
  final bool isBack;
  final String? bottomText;

  const _CardFace({
    super.key,
    required this.topLabel,
    required this.mainText,
    required this.subText,
    required this.isBack,
    this.bottomText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: isBack ? AppTheme.flashcardGradient : null,
        color: isBack ? null : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: isBack
                ? AppTheme.primaryColor.withValues(alpha: 0.4)
                : Colors.black.withValues(alpha: 0.08),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
        border: isBack ? null : Border.all(color: Colors.grey.shade100, width: 2),
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -24,
            right: -24,
            child: _DecoCircle(
              size: 120,
              color: isBack
                  ? Colors.white.withValues(alpha: 0.08)
                  : AppTheme.primaryColor.withValues(alpha: 0.04),
            ),
          ),
          Positioned(
            bottom: -32,
            left: -32,
            child: _DecoCircle(
              size: 150,
              color: isBack
                  ? Colors.white.withValues(alpha: 0.05)
                  : AppTheme.secondaryColor.withValues(alpha: 0.04),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top bar
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isBack
                            ? Colors.white.withValues(alpha: 0.2)
                            : AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        topLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                          color: isBack ? Colors.white70 : AppTheme.primaryColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.touch_app_rounded,
                      size: 16,
                      color: isBack
                          ? Colors.white38
                          : AppTheme.textSecondary.withValues(alpha: 0.35),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Tap to flip',
                      style: TextStyle(
                        fontSize: 11,
                        color: isBack
                            ? Colors.white38
                            : AppTheme.textSecondary.withValues(alpha: 0.35),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                // Main word/meaning
                Text(
                  mainText,
                  style: TextStyle(
                    fontSize: isBack ? 20 : 38,
                    fontWeight: FontWeight.bold,
                    color: isBack ? Colors.white : AppTheme.textPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                // Sub text (part of speech / child-friendly)
                Text(
                  subText,
                  style: TextStyle(
                    fontSize: 14,
                    color: isBack ? Colors.white70 : AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
                // Example sentence (back only)
                if (isBack && bottomText != null && bottomText!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '"$bottomText"',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DecoCircle extends StatelessWidget {
  final double size;
  final Color color;
  const _DecoCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

// ──────────────── Helper Widgets ────────────────
class _StatsChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatsChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}

class _CircleBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool enabled;

  const _CircleBtn({
    required this.icon,
    required this.color,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: (enabled ? color : Colors.grey).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: enabled ? color : Colors.grey,
          size: 18,
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
