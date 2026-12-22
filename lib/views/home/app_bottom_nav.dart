import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.controller,
    required this.onSelected,
  });

  final PageController controller;
  final ValueChanged<int> onSelected;

  static const _items = [
    (icon: Icons.home_rounded, label: 'Home'),
    (icon: Icons.call_rounded, label: 'Calls'),
    (icon: Icons.person_rounded, label: 'Profile'),
  ];

  static const double _size = 52;
  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final width = _items.length * _size + (_items.length - 1) * _gap;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Center(
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: context.hallo.navBar,
              borderRadius: BorderRadius.circular(999),
            ),
            child: SizedBox(
              width: width,
              height: _size,
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final page = controller.hasClients &&
                          controller.page != null
                      ? controller.page!
                      : controller.initialPage.toDouble();
                  final current = page.round();

                  return Stack(
                    children: [
                      // The green circle follows the page scroll position.
                      Transform.translate(
                        offset: Offset(page * (_size + _gap), 0),
                        child: Container(
                          width: _size,
                          height: _size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: context.hallo.navActive,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < _items.length; i++) ...[
                            if (i > 0) const SizedBox(width: _gap),
                            _NavItem(
                              icon: _items[i].icon,
                              label: _items[i].label,
                              selected: i == current,
                              onTap: () => onSelected(i),
                            ),
                          ],
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: InkResponse(
          onTap: onTap,
          radius: 32,
          child: SizedBox(
            width: AppBottomNav._size,
            height: AppBottomNav._size,
            child: Icon(icon, color: context.hallo.navIcon, size: 24),
          ),
        ),
      ),
    );
  }
}