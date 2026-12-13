import 'dart:async';

import 'package:anime_flow/features/anime_info/composition/producer_query.dart';
import 'package:anime_flow/features/anime_info/presentation/providers/producers_provider.dart';
import 'package:anime_flow/shared/models/bangumi/producers_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final provider = producersListProvider(1);

  ProviderContainer setup(ProducerQuery query) {
    final container = ProviderContainer.test(overrides: [
      producerQueryProvider(1).overrideWithValue(query),
    ]);
    container.listen(provider, (_, __) {});
    return container;
  }

  StaffData staff(int id) => StaffData.fromJson({
        'staff': {'id': id, 'name': 'staff$id', 'type': 1, 'comment': 0},
      });

  test('coalesces end signals, retries the same offset and stops at total',
      () async {
    final offsets = <int>[];
    final next = Completer<ProducersItem>();
    final container = setup((offset) async {
      offsets.add(offset);
      if (offset == 0) return ProducersItem(data: [staff(1)], total: 2);
      if (offsets.length == 2) return next.future;
      return ProducersItem(data: [staff(2)], total: 2);
    });
    final controller = container.read(provider.notifier);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(provider).total, 2);
    controller.onEndVisible();
    controller.onEndVisible();
    await Future<void>.delayed(Duration.zero);
    await controller.loadMore();
    expect(offsets, [0, 1]);
    next.completeError(StateError('offline'));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(provider).status, ProducersStatus.failed);
    expect(container.read(provider).items.single.staff.id, 1);
    await controller.loadMore();
    await controller.loadMore();
    expect(offsets, [0, 1, 1]);
    expect(container.read(provider).items.map((item) => item.staff.id), [1, 2]);
    expect(container.read(provider).hasMore, isFalse);
  });

  test('an empty page stops loading even with a larger reported total',
      () async {
    final container = setup((_) async => ProducersItem(data: [], total: 10));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(provider).hasMore, isFalse);
  });
}
