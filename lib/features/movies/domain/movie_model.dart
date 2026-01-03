import 'package:isar/isar.dart';

import '../../people/domain/person_model.dart'; // Import this!

part 'movie_model.g.dart';

@collection
class Movie {
  Id id = Isar.autoIncrement;

  @Index(unique: true, caseSensitive: false)
  late String title;

  String? category;

  DateTime? releaseDate;

  late List<String> links = [];

  // "to" must exactly match the variable name "movies" in the Person class
  // @Backlink(to: "movies")
  final cast = IsarLinks<Person>();
}
