import 'package:flutter/material.dart';
import 'package:semesta/app/controllers/highlight_controller.dart';
import 'package:semesta/public/extensions/context_extension.dart';
import 'package:semesta/src/widgets/extra/d_x.dart';
import 'package:semesta/src/widgets/extra/icon_menu.dart';

class SearchProps extends StatelessWidget {
  final HighlightController? input;
  final ValueChanged<String>? onChanged, onSubmit;
  const SearchProps({super.key, this.onChanged, this.onSubmit, this.input});

  @override
  Widget build(BuildContext context) => Container(
    height: 42,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.grey.shade200,
      borderRadius: BorderRadius.circular(16),
    ),
    child: DX(
      crossAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.search, size: 20, color: context.outline),

        const SizedBox(width: 4),
        Expanded(
          child: TextField(
            autofocus: true,
            controller: input,
            onChanged: onChanged,
            onSubmitted: onSubmit,
            decoration: const InputDecoration(
              hintText: 'Search',
              border: InputBorder.none,
              isCollapsed: true,
            ),
          ),
        ),

        const Spacer(),
        IconMenu(
          icon: Icons.tune,
          color: context.outline,
          onClick: () => showMenu(
            context: context,
            color: context.scaffold,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(8),
            ),
            menuPadding: EdgeInsets.zero,
            position: const RelativeRect.fromLTRB(100, 50, 26, 0),
            items: [
              PopupMenuItem(child: _labelItem('After date', Icons.update)),
              PopupMenuItem(child: _labelItem('Before date', Icons.history)),
              PopupMenuItem(
                child: _labelItem('From profile', Icons.person_outline),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _labelItem(String label, IconData icon) => DX(
    crossAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(child: Text(label)),
      Icon(icon),
    ],
  );
}
