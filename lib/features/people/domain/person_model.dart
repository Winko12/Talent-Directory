import 'package:isar/isar.dart';
import 'package:talent_directory/features/movies/domain/movie_model.dart';

part 'person_model.g.dart';

@collection
class Person {
  Id id = Isar.autoIncrement;

  // Requirement: Unique names (case insensitive)
  @Index(unique: true, caseSensitive: false)
  late String name;

  // Requirement: One or more alternative names
  late List<String> altNames;
  late List<String> links;

  late DateTime dob;
  late String nationality;
  late String ethnicity;
  late String bodyType;

  // Requirement: Tabs (star, model, jav)
  @Index()
  late String category;

  @Backlink(to: 'cast')
  final movies = IsarLinks<Movie>();
  // Requirement: Readability (Show Age instead of DOB)
  int get age {
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month ||
        (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age;
  }
}
