import 'package:flutter/material.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/components/layout/_page.dart';
import 'package:semesta/src/components/layout/nav_bar_sliver.dart';

class FindContentPage extends StatelessWidget {
  const FindContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      content: CustomScrollView(
        slivers: [
          AppNavBarSliver(
            middle: Text('Search', style: context.texts.titleLarge),
          ),
        ],
      ),
    );
  }
}
