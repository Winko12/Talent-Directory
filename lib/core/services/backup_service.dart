import 'dart:io';
import 'dart:convert';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../features/people/domain/person_model.dart';

class BackupService {
  final Isar isar;
  BackupService(this.isar);

  // EXPORT to CSV
  Future<void> exportToCSV() async {
    final people = await isar.persons.where().findAll();

    // Define Header
    List<List<dynamic>> rows = [
      [
        "Name",
        "Alt Names",
        "DOB",
        "Nationality",
        "Ethnicity",
        "Body Type",
        "Category",
      ],
    ];

    // Add Data
    for (var p in people) {
      rows.add([
        p.name,
        p.altNames.join(";"), // Use semicolon to avoid CSV conflict
        p.dob.toIso8601String(),
        p.nationality,
        p.ethnicity,
        p.bodyType,
        p.category,
      ]);
    }

    String csvData = const ListToCsvConverter().convert(rows);
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/talent_data.csv');

    await file.writeAsString(csvData);
    await Share.shareXFiles([XFile(file.path)], text: 'Exported Talent Data');
  }

  // IMPORT from CSV
  Future<bool> importFromCSV() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );

    if (result != null) {
      final file = File(result.files.single.path!);
      final input = file.openRead();
      final fields = await input
          .transform(utf8.decoder)
          .transform(const CsvToListConverter())
          .toList();

      // Skip header row
      await isar.writeTxn(() async {
        for (int i = 1; i < fields.length; i++) {
          final row = fields[i];
          final person = Person()
            ..name = row[0].toString()
            ..altNames = row[1].toString().split(";")
            ..dob = DateTime.parse(row[2].toString())
            ..nationality = row[3].toString()
            ..ethnicity = row[4].toString()
            ..bodyType = row[5].toString()
            ..category = row[6].toString();

          await isar.persons.put(person);
        }
      });
      return true;
    }
    return false;
  }
}
