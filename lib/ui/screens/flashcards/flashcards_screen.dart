import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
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
  late AnimationController _pageController;
  late Animation<double> _flipAnim;
  late AnimationController _headerController;
  late Animation<double> _headerFade;

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _pageController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _headerController = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

    _flipAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _flipController, curve: Curves.easeInOutCubic));
    _headerFade = CurvedAnimation(parent: _headerController, curve: Curves.easeOut);

    _headerController.forward();
  }

  @override
  void dispose() {
    _flipController.dispose();
    _pageController.dispose();
    _headerController.dispose();
    super.dispose();
  }

  List<WordModel> _getFilteredWords(WordController controller) {
    switch (_filter) {
      case FlashcardFilter.sat: return controller.satWords;
      case FlashcardFilter.shsat: return controller.shsatWords;
      case FlashcardFilter.custom: return controller.customWords;
      case FlashcardFilter.all: return controller.allWords;
    }
  }

  void _flipCard() {
    if (_flipController.isAnimating) return;
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() => _isFlipped = !_isFlipped);
  }

  void _nextCard(int total) async {
    if (_currentIndex >= total - 1) return;
    _pageController.reset();
    setState(() {
      _currentIndex++;
      _isFlipped = false;
    });
    _flipController.reset();
    _pageController.forward();
  }

  void _prevCard() async {
    if (_currentIndex <= 0) return;
    _pageController.reset();
    setState(() {
      _currentIndex--;
      _isFlipped = false;
    });
    _flipController.reset();
    _pageController.forward();
  }

  void _markMastered(int total) {
    setState(() => _mastered++);
    _nextCard(total);
  }

  void _markSkipped(int total) {
    setState(() => _skipped++);
    _nextCard(total);
  }

  void _resetSession() {
    setState(() {
      _currentIndex = 0;
      _isFlipped = false;
      _mastered = 0;
      _skipped = 0;
    });
    _flipController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Consumer<WordController>(
          builder: (context, controller, _) {
            final words = _getFilteredWords(controller);

            return Column(
              children: [
                _buildHeader(words.length),
                _buildFilterChips(),
                Expanded(
                  child: words.isEmpty
                      ? _buildEmptyState()
                      : _currentIndex >= words.length
                          ? _buildSessionComplete(words.length)
                          : Column(
                              children: [
                                _buildProgressBar(words.length),
                                Expanded(child: _buildCardArea(words[_currentIndex])),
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
                Text('$total card${total != 1 ? 's' : ''} available', style: Theme.of(context).textTheme.bodyMedium),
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

  Widget _buildFilterChips() {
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
                onTap: () {
                  setState(() {
                    _filter = f.$1;
                    _currentIndex = 0;
                    _isFlipped = false;
                    _mastered = 0;
                    _skipped = 0;
                  });
                  _flipController.reset();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                  decoration: BoxDecoration(
                    gradient: isSelected ? AppTheme.primaryGradient : null,
                    color: isSelected ? null : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isSelected
                        ? [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))]
                        : [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5)],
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
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(color: AppTheme.primaryColor, fontSize: 13, fontWeight: FontWeight.bold),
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

  Widget _buildCardArea(WordModel word) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: GestureDetector(
        onTap: _flipCard,
        child: AnimatedBuilder(
          animation: _flipAnim,
          builder: (context, child) {
            final angle = _flipAnim.value * math.pi;
            final isShowingFront = angle <= math.pi / 2;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(angle),
              child: isShowingFront
                  ? _CardFace(
                      key: const ValueKey('front'),
                      word: word.word,
                      partOfSpeech: word.partOfSpeech,
                      isBack: false,
                    )
                  : Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()..rotateY(math.pi),
                      child: _CardFace(
                        key: const ValueKey('back'),
                        word: word.meaning,
                        partOfSpeech: word.childFriendlyMeaning,
                        isBack: true,
                        exampleSentence: word.exampleSentence,
                      ),
                    ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionButtons(int total) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          // Prev
          _buildCircleButton(
            icon: Icons.arrow_back_ios_rounded,
            onTap: _prevCard,
            color: AppTheme.textSecondary,
          ),
          const SizedBox(width: 12),
          // Skip
          Expanded(
            child: _buildActionBtn(
              label: 'Skip',
              icon: Icons.skip_next_rounded,
              color: AppTheme.textSecondary,
              onTap: () => _markSkipped(total),
            ),
          ),
          const SizedBox(width: 12),
          // Mastered
          Expanded(
            child: _buildActionBtn(
              label: 'Got it! ✓',
              icon: Icons.check_rounded,
              color: AppTheme.accentGreen,
              onTap: () => _markMastered(total),
            ),
          ),
          const SizedBox(width: 12),
          // Next
          _buildCircleButton(
            icon: Icons.arrow_forward_ios_rounded,
            onTap: () => _nextCard(total),
            color: AppTheme.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildCircleButton({required IconData icon, required VoidCallback onTap, required Color color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  Widget _buildActionBtn({required String label, required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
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
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutBack,
            builder: (c, v, child) => Transform.scale(scale: v, child: child),
            child: const Icon(Icons.style_outlined, size: 100, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          const Text('No cards in this category.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 16)),
        ],
      ),
    );
  }

  Widget _buildSessionComplete(int total) {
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
              builder: (c, v, child) => Transform.scale(scale: v, child: child),
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppTheme.primaryColor.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: const Icon(Icons.emoji_events_rounded, size: 64, color: Colors.white),
              ),
            ),
            const SizedBox(height: 24),
            Text('Session Complete! 🎉', style: Theme.of(context).textTheme.displayMedium),
            const SizedBox(height: 12),
            _buildResultRow('✅ Mastered', _mastered),
            _buildResultRow('⏭️ Skipped', _skipped),
            _buildResultRow('📚 Total', total),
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

  Widget _buildResultRow(String label, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16, color: AppTheme.textSecondary)),
          Text('$count', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  final String word;
  final String partOfSpeech;
  final bool isBack;
  final String? exampleSentence;

  const _CardFace({
    super.key,
    required this.word,
    required this.partOfSpeech,
    required this.isBack,
    this.exampleSentence,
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
          // Corner decoration
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isBack ? Colors.white.withValues(alpha: 0.08) : AppTheme.primaryColor.withValues(alpha: 0.04),
              ),
            ),
          ),
          Positioned(
            bottom: -30,
            left: -30,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isBack ? Colors.white.withValues(alpha: 0.05) : AppTheme.secondaryColor.withValues(alpha: 0.04),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isBack ? Colors.white.withValues(alpha: 0.2) : AppTheme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isBack ? 'MEANING' : 'WORD',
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
                      size: 18,
                      color: isBack ? Colors.white38 : AppTheme.textSecondary.withValues(alpha: 0.4),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Tap to flip',
                      style: TextStyle(
                        fontSize: 11,
                        color: isBack ? Colors.white38 : AppTheme.textSecondary.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(
                  word,
                  style: TextStyle(
                    fontSize: isBack ? 22 : 38,
                    fontWeight: FontWeight.bold,
                    color: isBack ? Colors.white : AppTheme.textPrimary,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  partOfSpeech,
                  style: TextStyle(
                    fontSize: 14,
                    color: isBack ? Colors.white70 : AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (isBack && exampleSentence != null && exampleSentence!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '"$exampleSentence"',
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
        style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
