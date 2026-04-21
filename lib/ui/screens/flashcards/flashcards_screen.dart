import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key});

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  int _currentIndex = 0;
  bool _isFlipped = false;

  void _nextCard(int listLength) {
    setState(() {
      _currentIndex = (_currentIndex + 1) % listLength;
      _isFlipped = false;
    });
  }

  void _prevCard(int listLength) {
    setState(() {
      _currentIndex = (_currentIndex - 1 + listLength) % listLength;
      _isFlipped = false;
    });
  }

  void _flipCard() {
    setState(() {
      _isFlipped = !_isFlipped;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Flashcards'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<WordController>(
        builder: (context, controller, child) {
          final words = controller.allWords;

          if (words.isEmpty) {
            return const Center(child: Text('No words to study.'));
          }

          final word = words[_currentIndex];

          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Card ${_currentIndex + 1} of ${words.length}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              GestureDetector(
                onTap: _flipCard,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 32),
                  height: 400,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _isFlipped ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isFlipped ? word.meaning : word.word,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: _isFlipped ? 24 : 40,
                              fontWeight: FontWeight.bold,
                              color: _isFlipped ? Colors.white : AppTheme.textPrimary,
                            ),
                          ),
                          if (!_isFlipped) ...[
                            const SizedBox(height: 16),
                            Text(
                              word.partOfSpeech.toUpperCase(),
                              style: TextStyle(
                                fontSize: 14,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => _prevCard(words.length),
                    icon: const Icon(Icons.arrow_back_ios, color: AppTheme.primaryColor),
                    iconSize: 32,
                  ),
                  const SizedBox(width: 48),
                  IconButton(
                    onPressed: () => _nextCard(words.length),
                    icon: const Icon(Icons.arrow_forward_ios, color: AppTheme.primaryColor),
                    iconSize: 32,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
