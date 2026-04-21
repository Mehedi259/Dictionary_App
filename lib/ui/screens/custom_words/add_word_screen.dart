import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  State<AddWordScreen> createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _wordController = TextEditingController();
  final _meaningController = TextEditingController();
  final _partOfSpeechController = TextEditingController();
  final _exampleController = TextEditingController();
  final _childFriendlyController = TextEditingController();

  @override
  void dispose() {
    _wordController.dispose();
    _meaningController.dispose();
    _partOfSpeechController.dispose();
    _exampleController.dispose();
    _childFriendlyController.dispose();
    super.dispose();
  }

  void _saveWord() {
    if (_formKey.currentState!.validate()) {
      final newWord = WordModel(
        word: _wordController.text,
        meaning: _meaningController.text,
        partOfSpeech: _partOfSpeechController.text,
        exampleSentence: _exampleController.text.isEmpty ? null : _exampleController.text,
        childFriendlyMeaning: _childFriendlyController.text,
        isCustom: true,
        listName: 'Custom',
      );

      context.read<WordController>().addCustomWord(newWord);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Add Custom Word'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTextField(
                controller: _wordController,
                label: 'Word',
                validator: (value) => value!.isEmpty ? 'Please enter a word' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _meaningController,
                label: 'Meaning',
                maxLines: 3,
                validator: (value) => value!.isEmpty ? 'Please enter a meaning' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _partOfSpeechController,
                label: 'Part of Speech',
                hint: 'e.g., Noun, Verb, Adjective',
                validator: (value) => value!.isEmpty ? 'Please enter part of speech' : null,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _exampleController,
                label: 'Example Sentence (Optional)',
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _childFriendlyController,
                label: 'Child-Friendly Meaning',
                maxLines: 2,
                validator: (value) => value!.isEmpty ? 'Please enter a simple meaning' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveWord,
                child: const Text('Save Word'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}
