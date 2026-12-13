import 'dart:async';

import 'package:anime_flow/features/anime_info/composition/producer_query.dart';
import 'package:anime_flow/shared/models/bangumi/producers_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ProducersStatus { loading, ready, failed, complete }

class ProducersState {
  // 每次请求以独立的状态实例标识，避免旧请求覆盖重建后的列表。
  ProducersState({
    this.items = const [],
    this.total,
    required this.status,
  });

  final List<StaffData> items;
  final int? total;
  final ProducersStatus status;

  bool get hasMore => status != ProducersStatus.complete;

  ProducersState withStatus(ProducersStatus status) =>
      ProducersState(items: items, total: total, status: status);
}

final producersListProvider = NotifierProvider.autoDispose
    .family<ProducersList, ProducersState, int>(ProducersList.new);

class ProducersList extends Notifier<ProducersState> {
  ProducersList(this.subjectId);

  final int subjectId;

  @override
  ProducersState build() {
    ref.watch(producerQueryProvider(subjectId));
    final initial = ProducersState(status: ProducersStatus.loading);
    unawaited(Future.microtask(() => _fetch(initial)));
    return initial;
  }

  void onEndVisible() {
    if (state.status != ProducersStatus.ready) return;
    final current = state;
    unawaited(Future.microtask(() async {
      if (ref.mounted && identical(state, current)) await loadMore();
    }));
  }

  Future<void> loadMore() async {
    if (!ref.mounted ||
        !state.hasMore ||
        state.status == ProducersStatus.loading) {
      return;
    }
    state = state.withStatus(ProducersStatus.loading);
    await _fetch(state);
  }

  Future<void> _fetch(ProducersState loading) async {
    if (!ref.mounted || !identical(state, loading)) return;
    try {
      final query = ref.read(producerQueryProvider(subjectId));
      final page = await query(loading.items.length);
      if (!ref.mounted || !identical(state, loading)) return;
      final items =
          List<StaffData>.unmodifiable([...loading.items, ...page.data]);
      state = ProducersState(
        items: items,
        total: page.total,
        status: page.data.isEmpty || items.length >= page.total
            ? ProducersStatus.complete
            : ProducersStatus.ready,
      );
    } catch (_) {
      if (ref.mounted && identical(state, loading)) {
        state = loading.withStatus(ProducersStatus.failed);
      }
    }
  }
}
