import 'package:anime_flow/features/settings/domain/font_import_repository.dart';
import 'package:anime_flow/features/settings/data/local_font_import.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final fontImportRepositoryProvider =
    Provider<FontImportRepository>((ref) => LocalFontImport());
