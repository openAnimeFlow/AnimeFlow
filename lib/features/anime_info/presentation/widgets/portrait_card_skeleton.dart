import 'package:anime_flow/shared/widgets/card_skeleton.dart';
import 'package:material_ui/material_ui.dart';

class PortraitCardSkeleton extends StatelessWidget {
  const PortraitCardSkeleton({super.key, this.index = 0});

  final int index;

  @override
  Widget build(BuildContext context) {
    final variant = index % 3;
    final (nameWidth, positionWidth) = switch (variant) {
      1 => (0.78, 0.5),
      2 => (0.64, 0.72),
      _ => (0.52, 0.3),
    };

    Widget line(double width, double height) => FractionallySizedBox(
          widthFactor: width,
          child: SizedBox(
            height: height,
            child: const CardSkeleton(borderRadius: 4),
          ),
        );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          width: 110,
          height: 160,
          child: CardSkeleton(borderRadius: 10),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              const SizedBox.shrink(),
              line(nameWidth, 20),
              if (variant == 1) line(0.45, 10),
              line(positionWidth, 16),
              if (variant == 2) ...[line(0.9, 10), line(0.6, 10)],
            ],
          ),
        ),
      ],
    );
  }
}
