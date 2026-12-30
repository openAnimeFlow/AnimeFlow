import 'dart:convert';

import 'package:file_picker/file_picker.dart';

Future<String?> pickJsonFile(String dialogTitle) async {
  final file = await FilePicker.pickFile(
    dialogTitle: dialogTitle,
    type: FileType.custom,
    allowedExtensions: const ['json'],
  );
  if (file == null) return null;
  return utf8.decode(await file.readAsBytes());
}
