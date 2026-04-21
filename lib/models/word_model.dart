import 'package:hive/hive.dart';

part 'word_model.g.dart';

@HiveType(typeId: 0)
class WordModel extends HiveObject {
  @HiveField(0)
  final String word;

  @HiveField(1)
  final String meaning;

  @HiveField(2)
  final String partOfSpeech;

  @HiveField(3)
  final String? exampleSentence;

  @HiveField(4)
  final String childFriendlyMeaning;

  @HiveField(5)
  final String? audioPath;
  
  @HiveField(6)
  final bool isCustom;

  @HiveField(7)
  final String? listName;

  WordModel({
    required this.word,
    required this.meaning,
    required this.partOfSpeech,
    this.exampleSentence,
    required this.childFriendlyMeaning,
    this.audioPath,
    this.isCustom = false,
    this.listName,
  });
}
