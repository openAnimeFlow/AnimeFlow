import 'package:anime_flow/features/anime_info/data/repositories/anime_info_repository.dart';
import 'package:anime_flow/shared/models/bangumi/actor_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef CharactersQuery = Future<CharactersItem> Function(
  int subjectId, {
  required int limit,
  required int offset,
  int? type,
  CancelToken? cancelToken,
  bool forceRefresh,
});

final charactersQueryProvider = Provider<CharactersQuery>(
  (ref) => ref.watch(animeInfoRepositoryProvider.notifier).getCharacters,
);
