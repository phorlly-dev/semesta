import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/components/layout/sameple_header.dart';
import 'package:semesta/src/widgets/extra/direction_x.dart';
import 'package:semesta/src/widgets/extra/direction_y.dart';

class CardSkeleton extends StatelessWidget {
  const CardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final color = context.divider.withValues(alpha: .15);
    return DirectionY(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      spacing: 12,
      crossAlignment: CrossAxisAlignment.start,
      children: [
        _HeaderSkeleton(color),
        _ContentSkeleton(color),
        _FooterSkeleton(color),
      ],
    );
  }
}

class _HeaderSkeleton extends StatelessWidget {
  final Color _color;
  const _HeaderSkeleton(this._color);

  @override
  Widget build(BuildContext _) => SamepleHeader(
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
    ),
    children: [
      Container(height: 12, width: 120, color: _color),
      const SizedBox(height: 6),
      Container(height: 10, width: 80, color: _color),
    ],
  );
}

class _ContentSkeleton extends StatelessWidget {
  final Color _color;
  const _ContentSkeleton(this._color);

  @override
  Widget build(BuildContext _) => DirectionY(
    children: [
      Container(height: 14, width: double.infinity, color: _color),
      const SizedBox(height: 8),

      Container(height: 14, width: double.infinity, color: _color),
      const SizedBox(height: 8),

      Container(height: 14, width: 200, color: _color),
      const SizedBox(height: 12),

      // media placeholder
      Container(
        height: 220,
        width: double.infinity,
        decoration: BoxDecoration(
          color: _color,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ],
  );
}

class _FooterSkeleton extends StatelessWidget {
  final Color _color;
  const _FooterSkeleton(this._color);

  @override
  Widget build(BuildContext _) => DirectionX(
    padding: const EdgeInsets.only(right: 16),
    children: List.generate(
      4,
      (_) => Container(width: 36, height: 12, color: _color),
    ),
  );
}
