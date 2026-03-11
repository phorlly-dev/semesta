import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/public/utils/sameple_delegate.dart';
import 'package:semesta/src/components/layout/tab_bar.dart';

class TabSliver extends StatelessWidget {
  final AppTabBar _tabBar;
  final bool pinned, floating;
  const TabSliver(
    this._tabBar, {
    super.key,
    this.pinned = true,
    this.floating = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = _tabBar.preferredSize.height;
    return SliverPersistentHeader(
      pinned: pinned,
      floating: floating,
      delegate: SamepleDelegate(
        rebuild: true,
        builder: (_, _, shrink) => Material(
          color: context.card,
          elevation: shrink > 0 ? 2 : 0,
          child: _tabBar,
        ),
        min: size,
        max: size,
      ),
    );
  }
}
