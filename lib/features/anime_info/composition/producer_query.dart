import 'package:anime_flow/features/anime_info/data/repositories/anime_info_repository.dart';
import 'package:anime_flow/shared/models/bangumi/producers_item.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef ProducerQuery = Future<ProducersItem> Function(int offset);

final producerQueryProvider = Provider.autoDispose.family<ProducerQuery, int>(
  (ref, subjectId) {
    final repository = ref.watch(animeInfoRepositoryProvider.notifier);
    final token = CancelToken();
    ref.onDispose(() => token.cancel());
    return (offset) => repository.getProducers(
          subjectId,
          limit: 10,
          offset: offset,
          cancelToken: token,
        );
  },
);
