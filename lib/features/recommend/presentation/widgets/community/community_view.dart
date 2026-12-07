import 'dart:math' as math;

import 'package:anime_flow/shared/widgets/bottom_occlusion.dart';
import 'package:anime_flow/app/localization/app_localizations.dart';
import 'package:anime_flow/shared/navigation/app_navigator_provider.dart';
import 'package:anime_flow/core/constants/assets_path_constants.dart';
import 'package:anime_flow/core/constants/layout_constant.dart';
import 'package:anime_flow/core/network/sse/sse_connection_status.dart';
import 'package:anime_flow/features/recommend/presentation/providers/community_provider.dart';
import 'package:anime_flow/shared/models/flow/online_count.dart';
import 'package:anime_flow/shared/models/flow/watching_subject.dart';
import 'package:anime_flow/shared/widgets/subject_card.dart';
import 'package:anime_flow/shared/widgets/top_occlusion.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CommunityView extends ConsumerStatefulWidget {
  const CommunityView({super.key, required this.active});

  final bool active;

  @override
  ConsumerState<CommunityView> createState() => _CommunityPageState();
}

class _CommunityPageState extends ConsumerState<CommunityView>
    with AutomaticKeepAliveClientMixin {
  AsyncValue<List<WatchingSubject>> _watching = const AsyncLoading();
  AsyncValue<OnlineCount> _onlineCount = const AsyncLoading();
  ProviderSubscription<AsyncValue<List<WatchingSubject>>>? _watchingListener;
  ProviderSubscription<AsyncValue<OnlineCount>>? _onlineListener;

  @override
  void initState() {
    super.initState();
    if (widget.active) _listen();
  }

  @override
  void didUpdateWidget(CommunityView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active == widget.active) return;
    if (widget.active) {
      _listen();
    } else {
      _watchingListener?.close();
      _onlineListener?.close();
    }
  }

  void _listen() {
    _watchingListener =
        ref.listenManual(communityWatchingSubjectsProvider, (_, next) {
      if (next.isLoading && _watching.hasValue) return;
      setState(() => _watching = next);
    }, fireImmediately: true);
    _onlineListener = ref.listenManual(communityOnlineCountProvider, (_, next) {
      if (next.isLoading && _onlineCount.hasValue) return;
      setState(() => _onlineCount = next);
    }, fireImmediately: true);
  }

  Future<void> _refresh() async {
    if (!widget.active) return;
    await Future.wait([
      ref.refresh(communityWatchingSubjectsProvider.future),
      ref.refresh(communityOnlineCountProvider.future),
    ]);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final colorScheme = Theme.of(context).colorScheme;
    final topOcclusion = TopOcclusionScope.of(context);

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: SizedBox(
              height: 360,
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white,
                    Colors.white,
                    Colors.transparent,
                  ],
                  stops: [0, 0.62, 1],
                ).createShader(bounds),
                child: SvgPicture.asset(
                  AssetsPathConstants.ambientWaveBackground,
                  alignment: Alignment.topCenter,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    colorScheme.primary.withValues(alpha: 0.42),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          left: false,
          top: false,
          bottom: false,
          child: RefreshIndicator(
            color: colorScheme.primary,
            edgeOffset: topOcclusion,
            displacement: 10,
            onRefresh: _refresh,
            child: _buildContent(context),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subjects = _watching.value ?? const <WatchingSubject>[];
    final isWatchingLoading = _watching.isLoading && !_watching.hasValue;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 600;
        final horizontalPadding = math.max(
          10.0,
          (constraints.maxWidth - LayoutConstant.maxWidth) / 2 + 10,
        );
        final gridWidth = constraints.maxWidth - horizontalPadding * 2;
        final spacing = compact ? 10.0 : 15.0;
        final minCardWidth = compact ? 120.0 : 200.0;
        final crossAxisCount =
            ((gridWidth + spacing) / (minCardWidth + spacing))
                .floor()
                .clamp(3, 7);
        final cardWidth =
            (gridWidth - spacing * (crossAxisCount - 1)) / crossAxisCount;
        final textScaler = MediaQuery.textScalerOf(context);
        final viewerLabelHeight = textScaler.scale(13) * 1.4;
        final footerHeight = viewerLabelHeight + (compact ? 8 : 12);
        return OcclusionAwareCustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                5,
                horizontalPadding,
                5,
              ),
              sliver: SliverToBoxAdapter(
                child: Consumer(builder: _buildHero),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                10,
                horizontalPadding,
                10,
              ),
              sliver: SliverToBoxAdapter(
                child: _buildSectionHeader(context, subjects),
              ),
            ),
            if (isWatchingLoading)
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  8,
                  horizontalPadding,
                  32,
                ),
                sliver: const SliverToBoxAdapter(
                  child: SizedBox(height: 180, child: _LoadingIndicator()),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  8,
                  horizontalPadding,
                  32,
                ),
                sliver: _WatchingSubjectsGrid(
                  subjects: subjects,
                  watchingPeopleLabel: l10n.watchingPeople,
                  animate: !MediaQuery.disableAnimationsOf(context),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: spacing,
                    crossAxisSpacing: spacing,
                    mainAxisExtent: cardWidth * 1.5 + footerHeight,
                  ),
                  emptyCardBuilder: _emptyCommunityCard,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHero(BuildContext context, WidgetRef ref, Widget? _) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(communityConnectionProvider).overall;
    final connectionError = _watching.error ?? _onlineCount.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.communityOnlineTitle,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const Spacer(),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ConnectionIndicator(
                  status: status,
                  l10n: l10n,
                  detail: connectionError?.toString(),
                ),
                if (status == SseConnectionStatus.error)
                  IconButton(
                    tooltip: l10n.communityConnectionRetry,
                    onPressed: _refresh,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          l10n.communityOnlineSubtitle,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.communityOnlineVersionNotice,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 22),
        _onlineCount.when(
          loading: () => _StatsCard(
            count: null,
            totalLabel: l10n.totalOnlineUsers,
            anonymousLabel: l10n.anonymousUsers,
            loggedInLabel: l10n.loggedInUsers,
          ),
          error: (error, __) => _StatsCard.error(
            error: error,
            totalLabel: l10n.totalOnlineUsers,
            anonymousLabel: l10n.anonymousUsers,
            loggedInLabel: l10n.loggedInUsers,
          ),
          data: (count) => _StatsCard(
            count: count,
            totalLabel: l10n.totalOnlineUsers,
            anonymousLabel: l10n.anonymousUsers,
            loggedInLabel: l10n.loggedInUsers,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    List<WatchingSubject> subjects,
  ) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = ColorScheme.of(context);
    final totalWatching =
        subjects.any((subject) => subject.online.onlineUsers == null)
            ? null
            : subjects.fold<int>(
                0,
                (total, subject) => total + subject.online.onlineUsers!,
              );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          l10n.watchingAnimeTitle,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (subjects.isNotEmpty)
          Text(
            l10n.watchingAnimeSummary(subjects.length, totalWatching ?? '--'),
            textAlign: TextAlign.right,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 12,
            ),
          ),
      ],
    );
  }

  Widget _emptyCommunityCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: _onlineCount.when(
        loading: () => const SizedBox(height: 130, child: _LoadingIndicator()),
        error: (_, __) => Column(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              color: colorScheme.outline,
              size: 38,
            ),
            const SizedBox(height: 8),
            Text(
              '在线人数暂时无法获取',
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            OutlinedButton(onPressed: _refresh, child: Text(l10n.retry)),
          ],
        ),
        data: (count) => Row(
          children: [
            SizedBox(
              width: 130,
              height: 110,
              child: Image.asset(AssetsPathConstants.logo),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.noUsersWatchingAnime,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    l10n.communityOnlineSummary(
                      count.onlineUsers ?? '--',
                      count.anonymousUsers ?? '--',
                      count.loggedInUsers ?? '--',
                    ),
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectionIndicator extends StatefulWidget {
  const _ConnectionIndicator({
    required this.status,
    required this.l10n,
    this.detail,
  });

  final SseConnectionStatus status;
  final AppLocalizations l10n;
  final String? detail;

  @override
  State<_ConnectionIndicator> createState() => _ConnectionIndicatorState();
}

class _ConnectionIndicatorState extends State<_ConnectionIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _updateRotation();
  }

  @override
  void didUpdateWidget(covariant _ConnectionIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.status != widget.status) {
      _updateRotation();
    }
  }

  void _updateRotation() {
    switch (widget.status) {
      case SseConnectionStatus.reconnecting:
      case SseConnectionStatus.connecting:
        if (!_rotationController.isAnimating) {
          _rotationController.repeat();
        }
      case SseConnectionStatus.connected:
      case SseConnectionStatus.error:
      case SseConnectionStatus.disconnected:
        _rotationController.stop();
        _rotationController.value = 0;
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (label, color, icon) = switch (widget.status) {
      SseConnectionStatus.connected => (
          widget.l10n.communityConnectionConnected,
          Colors.green,
          const Icon(Icons.wifi_tethering_rounded, size: 15),
        ),
      SseConnectionStatus.reconnecting => (
          widget.l10n.communityConnectionReconnecting,
          colorScheme.tertiary,
          _buildRotatingIcon(colorScheme.tertiary),
        ),
      SseConnectionStatus.error => (
          widget.l10n.communityConnectionError,
          colorScheme.error,
          const Icon(Icons.wifi_off_rounded, size: 15),
        ),
      SseConnectionStatus.disconnected => (
          widget.l10n.communityConnectionDisconnected,
          colorScheme.outline,
          const Icon(Icons.cloud_off_rounded, size: 15),
        ),
      SseConnectionStatus.connecting => (
          widget.l10n.communityConnectionConnecting,
          colorScheme.primary,
          _buildRotatingIcon(colorScheme.primary),
        ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (widget.detail != null && widget.status == SseConnectionStatus.error)
          SizedBox(
            width: 180,
            child: Text(
              widget.detail!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: colorScheme.error,
                fontSize: 10,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRotatingIcon(Color color) {
    return RotationTransition(
      turns: ReverseAnimation(_rotationController),
      child: Icon(Icons.sync_rounded, size: 15, color: color),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({
    required this.count,
    required this.totalLabel,
    required this.anonymousLabel,
    required this.loggedInLabel,
  }) : error = null;

  const _StatsCard.error({
    required this.error,
    required this.totalLabel,
    required this.anonymousLabel,
    required this.loggedInLabel,
  }) : count = null;

  final OnlineCount? count;
  final String totalLabel;
  final String anonymousLabel;
  final String loggedInLabel;
  final Object? error;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (error != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colorScheme.error.withValues(alpha: .45)),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: colorScheme.error),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error.toString(),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      );
    }

    final animate = !MediaQuery.disableAnimationsOf(context);
    final items = [
      (
        Icons.groups_rounded,
        totalLabel,
        count?.onlineUsers,
        colorScheme.primary
      ),
      (
        Icons.visibility_off_rounded,
        anonymousLabel,
        count?.anonymousUsers,
        colorScheme.secondary
      ),
      (
        Icons.person_rounded,
        loggedInLabel,
        count?.loggedInUsers,
        colorScheme.tertiary
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            Expanded(
              child:
                  _buildStatItem(colorScheme, items[index], animate: animate),
            ),
            if (index != items.length - 1)
              Container(
                height: 45,
                width: 1,
                color: colorScheme.outlineVariant,
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(
    ColorScheme colorScheme,
    (IconData, String, int?, Color) item, {
    required bool animate,
  }) {
    final (icon, label, count, color) = item;
    final countText = count?.toString() ?? '--';
    final countStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 20,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final Widget countWidget;
    if (count == null || count < 0 || !animate) {
      countWidget = Text(countText, style: countStyle);
    } else {
      countWidget = Semantics(
        label: countText,
        excludeSemantics: true,
        child: FittedBox(
          alignment: AlignmentDirectional.centerStart,
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            children: [
              for (var index = 0; index < countText.length; index++)
                _RollingDigit(
                  key: ValueKey(countText.length - index - 1),
                  digit: int.parse(countText[index]),
                  count: count,
                  style: countStyle,
                ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withValues(alpha: .20),
            child: Icon(icon, color: color, size: 23),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                countWidget,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RollingDigit extends StatefulWidget {
  const _RollingDigit({
    super.key,
    required this.digit,
    required this.count,
    required this.style,
  });

  final int digit;
  final int count;
  final TextStyle style;

  @override
  State<_RollingDigit> createState() => _RollingDigitState();
}

class _RollingDigitState extends State<_RollingDigit> {
  late int _position = widget.digit;

  @override
  void didUpdateWidget(covariant _RollingDigit oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep the wheel position continuous when it wraps between 9 and 0.
    final delta = widget.digit - oldWidget.digit;
    _position += widget.count >= oldWidget.count ? delta % 10 : -(-delta % 10);
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _position.toDouble()),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      builder: (context, position, _) {
        final digit = position.floor();
        final offset = position - digit;
        return ClipRect(
          child: Stack(
            alignment: Alignment.center,
            children: [
              for (var step = 0; step < 2; step++)
                FractionalTranslation(
                  translation: Offset(0, step - offset),
                  child: Text('${(digit + step) % 10}', style: widget.style),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WatchingSubjectsGrid extends StatefulWidget {
  const _WatchingSubjectsGrid({
    required this.subjects,
    required this.watchingPeopleLabel,
    required this.animate,
    required this.gridDelegate,
    required this.emptyCardBuilder,
  });

  final List<WatchingSubject> subjects;
  final String Function(Object count) watchingPeopleLabel;
  final bool animate;
  final SliverGridDelegate gridDelegate;
  final WidgetBuilder emptyCardBuilder;

  @override
  State<_WatchingSubjectsGrid> createState() => _WatchingSubjectsGridState();
}

class _WatchingSubjectsGridState extends State<_WatchingSubjectsGrid>
    with TickerProviderStateMixin {
  List<_WatchingGridItem> _items = [];

  @override
  void initState() {
    super.initState();
    _syncItems(animate: false);
  }

  @override
  void didUpdateWidget(covariant _WatchingSubjectsGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subjects != widget.subjects ||
        oldWidget.animate != widget.animate) {
      _syncItems(animate: widget.animate);
    }
  }

  void _syncItems({required bool animate}) {
    final previous = {for (final item in _items) item.key: item};
    final occurrences = <int, int>{};
    final next = <_WatchingGridItem>[];

    for (final subject in widget.subjects) {
      final occurrence = occurrences
          .update(subject.subjectId, (index) => index + 1, ifAbsent: () => 0);
      final key = ValueKey((subject.subjectId, occurrence));
      final item = previous.remove(key) ??
          _WatchingGridItem(
            key: key,
            subject: subject,
            controller: AnimationController(
              vsync: this,
              duration: const Duration(milliseconds: 240),
              value: animate ? 0 : 1,
            ),
          );
      item.subject = subject;
      if (!animate) {
        item.controller.value = 1;
      } else if (item.exiting || item.controller.isDismissed) {
        item.controller.forward();
      }
      item.exiting = false;
      next.add(item);
    }

    // Keep outgoing cards in their previous slots until their animation ends.
    for (var index = 0; index < _items.length; index++) {
      final item = _items[index];
      if (!previous.containsKey(item.key)) continue;
      if (!animate) {
        item.exiting = false;
        item.controller.dispose();
        continue;
      }

      next.insert(math.min(index, next.length), item);
      if (item.exiting) continue;
      item.exiting = true;
      item.controller.reverse().then((_) {
        if (!mounted || !item.exiting || !item.controller.isDismissed) return;
        item.exiting = false;
        setState(() => _items.remove(item));
        item.controller.dispose();
      });
    }
    _items = next;
  }

  @override
  void dispose() {
    for (final item in _items) {
      item.controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return SliverToBoxAdapter(child: widget.emptyCardBuilder(context));
    }

    final indices = {
      for (var index = 0; index < _items.length; index++)
        _items[index].key: index,
    };
    return SliverGrid.builder(
      gridDelegate: widget.gridDelegate,
      itemCount: _items.length,
      findChildIndexCallback: (key) => indices[key],
      itemBuilder: (context, index) {
        final item = _items[index];
        final progress =
            item.controller.drive(CurveTween(curve: Curves.easeOutCubic));
        return IgnorePointer(
          key: item.key,
          ignoring: item.exiting,
          child: ExcludeSemantics(
            excluding: item.exiting,
            child: FadeTransition(
              opacity: progress,
              child: ScaleTransition(
                scale: progress.drive(Tween<double>(begin: 0.94, end: 1)),
                child: _WatchingSubjectCard(
                  subject: item.subject,
                  watchingPeopleLabel: widget.watchingPeopleLabel,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WatchingGridItem {
  _WatchingGridItem({
    required this.key,
    required this.subject,
    required this.controller,
  });

  final ValueKey<(int, int)> key;
  final AnimationController controller;
  WatchingSubject subject;
  bool exiting = false;
}

class _WatchingSubjectCard extends StatelessWidget {
  const _WatchingSubjectCard(
      {required this.subject, required this.watchingPeopleLabel});

  final WatchingSubject subject;
  final String Function(Object count) watchingPeopleLabel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final imageUrl = subject.images?.common ?? subject.images?.medium ?? '';
    final onlineUsers = subject.online.onlineUsers;
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => appNavigatorOf(context).openAnimeInfo<void>(
          id: subject.subjectId, name: subject.displayName, image: imageUrl),
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: SubjectCard(
              image: imageUrl,
              title: subject.displayName,
              gaplessResize: true,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    onlineUsers == null
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      watchingPeopleLabel(onlineUsers ?? '--'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
