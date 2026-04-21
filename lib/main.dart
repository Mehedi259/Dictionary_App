import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:dictionary_app/models/word_model.dart';
import 'package:dictionary_app/controllers/word_controller.dart';
import 'package:dictionary_app/controllers/profile_controller.dart';
import 'package:dictionary_app/controllers/navigation_controller.dart';
import 'package:dictionary_app/ui/themes/app_theme.dart';
import 'package:dictionary_app/data/seed_words.dart';
import 'package:dictionary_app/ui/screens/navigation/main_nav_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(WordModelAdapter());

  final wordBox = await Hive.openBox<WordModel>('words');

  // Seed initial data if empty or if upgrading from old seed (< 20 words)
  if (wordBox.isEmpty || wordBox.length < 20) {
    await wordBox.clear();
    for (final word in SeedWords.all) {
      await wordBox.add(word);
    }
  }

  // Load profile (handles streak logic internally)
  final profileController = ProfileController();
  await profileController.loadProfile();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WordController(wordBox)),
        ChangeNotifierProvider.value(value: profileController),
        ChangeNotifierProvider(create: (_) => NavigationController()),
      ],
      child: const VocabLearnApp(),
    ),
  );
}

class VocabLearnApp extends StatelessWidget {
  const VocabLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vocab Learn',
      theme: AppTheme.lightTheme,
      home: const MainNavShell(),
      debugShowCheckedModeBanner: false,
    );
  }
}
