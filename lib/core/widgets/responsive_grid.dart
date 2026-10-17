import 'package:flutter/material.dart';

/// Two columns on wide screens (Flutter Web dashboards), one on phones.
class ResponsiveGrid extends StatelessWidget {
  const ResponsiveGrid({
    super.key,
    required this.children,
    this.breakpoint = 900,
  });

  final List<Widget> children;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth < breakpoint) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in children)
                Padding(padding: const EdgeInsets.only(bottom: 12), child: w),
            ],
          );
        }
        final width = (c.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final w in children) SizedBox(width: width, child: w),
          ],
        );
      },
    );
  }
}
