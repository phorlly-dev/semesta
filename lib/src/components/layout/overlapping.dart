import 'package:flutter/material.dart';
import 'package:semesta/src/components/layout/stacked_overlap.dart';
import 'package:semesta/src/widgets/extra/block_overlay.dart';

class Overlapping extends StatelessWidget {
  final bool loading;
  final Widget child;
  final String message;
  const Overlapping({
    super.key,
    this.loading = false,
    this.message = 'Saving',
    required this.child,
  });

  @override
  Widget build(BuildContext _) => StackedOverlap(
    firstChild: child,
    nextChild: loading ? BlockOverlay(message) : null,
  );
}
