import 'package:flutter/material.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class WordController extends ChangeNotifier {
  final Box<WordModel> _wordBox;
  
  List<WordModel> _allWords = [];
  List<WordModel> _searchResults = [];
  bool _isSearching = false;

  WordController(this._wordBox) {
    _loadWords();
  }

  List<WordModel> get allWords => _isSearching ? _searchResults : _allWords;
  List<WordModel> get satWords => _allWords.where((w) => w.listName == 'SAT').toList();
  List<WordModel> get shsatWords => _allWords.where((w) => w.listName == 'SHSAT').toList();
  List<WordModel> get customWords => _allWords.where((w) => w.isCustom).toList();

  void _loadWords() {
    _allWords = _wordBox.values.toList();
    notifyListeners();
  }

  void searchWords(String query) {
    if (query.isEmpty) {
      _isSearching = false;
      _searchResults = [];
    } else {
      _isSearching = true;
      _searchResults = _allWords
          .where((word) => word.word.toLowerCase().startsWith(query.toLowerCase()))
          .toList();
    }
    notifyListeners();
  }

  Future<void> addCustomWord(WordModel word) async {
    await _wordBox.add(word);
    _loadWords();
  }

  Future<void> updateWord(WordModel word) async {
    await word.save();
    _loadWords();
  }

  Future<void> deleteWord(WordModel word) async {
    await word.delete();
    _loadWords();
  }
}
