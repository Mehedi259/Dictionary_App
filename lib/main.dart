import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';
import 'package:dictionary_app/ui/screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  Hive.registerAdapter(WordModelAdapter());
  
  final wordBox = await Hive.openBox<WordModel>('words');

  if (wordBox.isEmpty) {
    // Add some initial mock data
    await wordBox.add(WordModel(
      word: 'abysmal',
      meaning: 'Extremely bad; appalling.',
      partOfSpeech: 'Adjective',
      exampleSentence: 'The quality of her work is abysmal.',
      childFriendlyMeaning: 'Something very very bad.',
      listName: 'SAT',
    ));
    await wordBox.add(WordModel(
      word: 'benevolent',
      meaning: 'Well meaning and kindly.',
      partOfSpeech: 'Adjective',
      exampleSentence: 'He was a benevolent smiled on his face.',
      childFriendlyMeaning: 'Someone who is nice and kind to others.',
      listName: 'SAT',
    ));
    await wordBox.add(WordModel(
      word: 'cacophony',
      meaning: 'A harsh discordant mixture of sounds.',
      partOfSpeech: 'Noun',
      exampleSentence: 'A cacophony of deafening alarm bells.',
      childFriendlyMeaning: 'A lot of loud, annoying noises mixed together.',
      listName: 'SHSAT',
    ));
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WordController(wordBox)),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vocab Learn',
      theme: AppTheme.lightTheme,
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
