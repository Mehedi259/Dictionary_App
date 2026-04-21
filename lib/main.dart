import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/controllers/profile_controller.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';
import 'package:dictionary_app/ui/screens/navigation/main_nav_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(WordModelAdapter());

  final wordBox = await Hive.openBox<WordModel>('words');

  // Seed initial data if empty
  if (wordBox.isEmpty) {
    final seedWords = [
      WordModel(word: 'abysmal', meaning: 'Extremely bad; appalling.', partOfSpeech: 'Adjective', exampleSentence: 'The quality of her work is abysmal.', childFriendlyMeaning: 'Something very very bad.', listName: 'SAT'),
      WordModel(word: 'benevolent', meaning: 'Well meaning and kindly.', partOfSpeech: 'Adjective', exampleSentence: 'He was a benevolent teacher.', childFriendlyMeaning: 'Someone who is nice and kind to others.', listName: 'SAT'),
      WordModel(word: 'cacophony', meaning: 'A harsh discordant mixture of sounds.', partOfSpeech: 'Noun', exampleSentence: 'A cacophony of deafening alarm bells.', childFriendlyMeaning: 'A lot of loud, annoying noises mixed together.', listName: 'SHSAT'),
      WordModel(word: 'diligent', meaning: 'Having or showing care in one\'s work or duties.', partOfSpeech: 'Adjective', exampleSentence: 'She was diligent in completing her assignments.', childFriendlyMeaning: 'Working hard and carefully.', listName: 'SAT'),
      WordModel(word: 'eloquent', meaning: 'Fluent or persuasive in speaking or writing.', partOfSpeech: 'Adjective', exampleSentence: 'He gave an eloquent speech.', childFriendlyMeaning: 'Being really good at talking or writing in a way people like.', listName: 'SAT'),
      WordModel(word: 'frugal', meaning: 'Sparing or economical with money or food.', partOfSpeech: 'Adjective', exampleSentence: 'My frugal grandmother saved every penny.', childFriendlyMeaning: 'Being careful about not wasting money.', listName: 'SHSAT'),
      WordModel(word: 'gregarious', meaning: 'Fond of company; sociable.', partOfSpeech: 'Adjective', exampleSentence: 'She was gregarious and loved parties.', childFriendlyMeaning: 'Someone who loves being with other people.', listName: 'SAT'),
      WordModel(word: 'hypothesis', meaning: 'A proposed explanation made on the basis of limited evidence.', partOfSpeech: 'Noun', exampleSentence: 'Scientists formed a hypothesis about climate change.', childFriendlyMeaning: 'A guess that needs to be tested to see if it is true.', listName: 'SHSAT'),
    ];
    for (final word in seedWords) {
      await wordBox.add(word);
    }
  }

  final profileController = ProfileController();
  await profileController.loadProfile();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WordController(wordBox)),
        ChangeNotifierProvider.value(value: profileController),
      ],
      child: Consumer<ProfileController>(
        builder: (context, profile, child) {
          return MaterialApp(
            title: 'Vocab Learn',
            theme: AppTheme.lightTheme,
            home: const MainNavShell(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    ),
  );
}
