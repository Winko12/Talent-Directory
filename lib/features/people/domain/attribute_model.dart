import 'package:isar/isar.dart';

part 'attribute_model.g.dart';

@collection
class Attribute {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String name;

  @Index()
  late String type; // 'ethnicity', 'nationality', or 'body_type'

  int index = 0;
}
