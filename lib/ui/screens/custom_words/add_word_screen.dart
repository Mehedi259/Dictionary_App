import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';

class AddWordScreen extends StatefulWidget {
  final WordModel? wordToEdit;
  const AddWordScreen({super.key, this.wordToEdit});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _wordCtrl;
  late TextEditingController _meaningCtrl;
  late TextEditingController _posCtrl;
  late TextEditingController _exampleCtrl;
  late TextEditingController _childCtrl;
  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  bool get _isEditing => widget.wordToEdit != null;

  @override
  void initState() {
    super.initState();
    final w = widget.wordToEdit;
    _wordCtrl = TextEditingController(text: w?.word ?? '');
    _meaningCtrl = TextEditingController(text: w?.meaning ?? '');
    _posCtrl = TextEditingController(text: w?.partOfSpeech ?? '');
    _exampleCtrl = TextEditingController(text: w?.exampleSentence ?? '');
    _childCtrl = TextEditingController(text: w?.childFriendlyMeaning ?? '');

    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _wordCtrl.dispose();
    _meaningCtrl.dispose();
    _posCtrl.dispose();
    _exampleCtrl.dispose();
    _childCtrl.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final controller = context.read<WordController>();

    if (_isEditing) {
      // Update existing word
      final updated = WordModel(
        word: _wordCtrl.text.trim(),
        meaning: _meaningCtrl.text.trim(),
        partOfSpeech: _posCtrl.text.trim(),
        exampleSentence: _exampleCtrl.text.trim().isEmpty ? null : _exampleCtrl.text.trim(),
        childFriendlyMeaning: _childCtrl.text.trim(),
        isCustom: widget.wordToEdit!.isCustom,
        listName: widget.wordToEdit!.listName,
      );
      // Save with same Hive key
      if (widget.wordToEdit!.isInBox) {
        widget.wordToEdit!.word; // ensure open
        await controller.updateWordModel(widget.wordToEdit!, updated);
      }
    } else {
      final newWord = WordModel(
        word: _wordCtrl.text.trim(),
        meaning: _meaningCtrl.text.trim(),
        partOfSpeech: _posCtrl.text.trim(),
        exampleSentence: _exampleCtrl.text.trim().isEmpty ? null : _exampleCtrl.text.trim(),
        childFriendlyMeaning: _childCtrl.text.trim(),
        isCustom: true,
        listName: 'Custom',
      );
      await controller.addCustomWord(newWord);
    }

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Word' : 'Add Custom Word'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnim,
        child: SlideTransition(
          position: _slideAnim,
          child: Form(
            key: _formKey,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header Banner
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.add_circle_outline_rounded, color: Colors.white, size: 32),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _isEditing ? 'Update Word' : 'Create New Word',
                                      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                    ),
                                    const Text('Fill in the details below', style: TextStyle(color: Colors.white70, fontSize: 13)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildField(
                          controller: _wordCtrl,
                          label: 'Word',
                          icon: Icons.spellcheck_rounded,
                          validator: (v) => v!.trim().isEmpty ? 'Word is required' : null,
                          textCapitalization: TextCapitalization.words,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          controller: _meaningCtrl,
                          label: 'Meaning / Definition',
                          icon: Icons.menu_book_rounded,
                          maxLines: 3,
                          validator: (v) => v!.trim().isEmpty ? 'Meaning is required' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          controller: _posCtrl,
                          label: 'Part of Speech',
                          icon: Icons.label_outline_rounded,
                          hint: 'e.g. Noun, Verb, Adjective...',
                          validator: (v) => v!.trim().isEmpty ? 'Part of speech is required' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          controller: _exampleCtrl,
                          label: 'Example Sentence (Optional)',
                          icon: Icons.format_quote_rounded,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          controller: _childCtrl,
                          label: 'Child-Friendly Meaning',
                          icon: Icons.child_care_rounded,
                          maxLines: 2,
                          hint: 'Simple explanation for kids...',
                          validator: (v) => v!.trim().isEmpty ? 'Child-friendly meaning is required' : null,
                        ),
                        const SizedBox(height: 32),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : SizedBox(
                                  height: 56,
                                  child: ElevatedButton.icon(
                                    onPressed: _save,
                                    icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                                    label: Text(_isEditing ? 'Save Changes' : 'Add Word'),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      builder: (_, v, child) => Opacity(opacity: v, child: child),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: validator,
        textCapitalization: textCapitalization,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: AppTheme.primaryColor.withValues(alpha: 0.7), size: 20),
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }
}
