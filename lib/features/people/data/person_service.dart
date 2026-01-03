import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:talent_directory/features/people/domain/attribute_model.dart';

import '../domain/person_model.dart';

class PersonService {
  late Isar isar;

  // Initialize the database
  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([PersonSchema], directory: dir.path);
  }

  // CREATE / UPDATE
  Future<void> savePerson(Person person) async {
    await isar.writeTxn(() async {
      await isar.persons.put(person);
    });
  }

  // READ - Get persons by category (Star, Model, JAV)
  Future<List<Person>> getpersonsByCategory(String category) async {
    return await isar.persons
        .filter()
        .categoryEqualTo(category, caseSensitive: false)
        .findAll();
  }

  // DELETE
  Future<void> deletePerson(Id id) async {
    await isar.writeTxn(() async {
      await isar.persons.delete(id);
    });
  }

  // SEARCH & FILTER logic for "Better Search" requirement
  Future<List<Person>> searchpersons({
    required String category,
    String? query,
    String? ethnicity,
    String? nationality,
    String? bodyType,
  }) async {
    var filter = isar.persons.filter().categoryEqualTo(category);

    if (query != null && query.isNotEmpty) {
      filter = filter.group(
        (q) => q
            .nameContains(query, caseSensitive: false)
            .or()
            .altNamesElementContains(query, caseSensitive: false),
      );
    }

    if (ethnicity != null) filter = filter.ethnicityEqualTo(ethnicity);
    if (nationality != null) filter = filter.nationalityEqualTo(nationality);
    if (bodyType != null) filter = filter.bodyTypeEqualTo(bodyType);

    return await filter.findAll();
  }

  // Add to PersonService class
  Future<List<String>> getAttributes(String type) async {
    final results = await isar.attributes
        .filter()
        .typeEqualTo(type, caseSensitive: false)
        .findAll();
    return results.map((e) => e.name).toList();
  }

  Future<void> addAttribute(String name, String type) async {
    final attr = Attribute()
      ..name = name
      ..type = type;
    await isar.writeTxn(() => isar.attributes.put(attr));
  }

  Future<void> deleteAttribute(String name, String type) async {
    await isar.writeTxn(
      () => isar.attributes
          .filter()
          .nameEqualTo(name)
          .and()
          .typeEqualTo(type)
          .deleteAll(),
    );
  }
}
