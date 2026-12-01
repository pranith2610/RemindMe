import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class RemindMeLogo extends StatelessWidget {
  const RemindMeLogo({super.key, this.size = 26});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size + 8,
          height: size + 8,
          decoration: BoxDecoration(
            color: RemindMeColors.steelBlueDeep,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: RemindMeColors.steelBlue, width: 1.2),
          ),
          child: Icon(
            Icons.check_circle_outline,
            color: RemindMeColors.steelBlue,
            size: size * 0.78,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'RemindMe',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }
}

class RemindMeProgressBar extends StatelessWidget {
  const RemindMeProgressBar({
    super.key,
    required this.value,
    this.height = 8,
  });

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: LinearProgressIndicator(
        value: clamped,
        minHeight: height,
        backgroundColor: RemindMeColors.surfaceElevated,
        valueColor: const AlwaysStoppedAnimation(RemindMeColors.steelBlue),
      ),
    );
  }
}

class RemindMeProgressCard extends StatelessWidget {
  const RemindMeProgressCard({
    super.key,
    required this.title,
    required this.completed,
    required this.total,
  });

  final String title;
  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : completed / total;
    final pct = (ratio * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$completed / $total',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text(
                  '$pct%',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: RemindMeColors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            RemindMeProgressBar(value: ratio, height: 8),
          ],
        ),
      ),
    );
  }
}

class RemindMeResponsiveBody extends StatelessWidget {
  const RemindMeResponsiveBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: child,
      ),
    );
  }
}
