import 'package:anime_flow/shared/models/bangumi/subjects_info_item.dart';
import 'package:material_ui/material_ui.dart';

/// 标签组件（支持展开/收起）
class TagView extends StatefulWidget {
  final List<Tags> tags;
  final FontWeight? fontWeight;
  final FontWeight? numbersWeight;
  final double? numbersSize;
  final double? fontSize;
  final int maxVisibleCount;

  const TagView({
    super.key,
    required this.tags,
    this.fontWeight = FontWeight.bold,
    this.numbersWeight = FontWeight.bold,
    this.numbersSize,
    this.fontSize,
    this.maxVisibleCount = 11,
  });

  @override
  State<TagView> createState() => _TagViewState();
}

class _TagViewState extends State<TagView> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasMore = widget.tags.length > widget.maxVisibleCount;
    final visibleTags =
        _isExpanded ? widget.tags : widget.tags.take(widget.maxVisibleCount).toList();

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ...visibleTags.map(
            (tag) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).dividerColor,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tag.name,
                    style: TextStyle(
                      fontWeight: widget.fontWeight,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${tag.count}',
                    style: TextStyle(
                      fontSize: widget.numbersSize,
                      fontWeight: widget.numbersWeight,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 展开/收起按钮
          if (hasMore)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isExpanded ? '收起' : '+${widget.tags.length - widget.maxVisibleCount}',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 2),
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          size: 14,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
