import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/event_category.dart';

/// Horizontally scrolling category chips with an "All" option first.
class CategoryFilterBar extends StatelessWidget {
  const CategoryFilterBar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final EventCategory? selected;
  final ValueChanged<EventCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <EventCategory?>[null, ...EventCategory.values];
    return SizedBox(
      height: Sizes.stepper,
      child: ListView.separated(
        padding: Insets.screen,
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: Insets.sm),
        itemBuilder: (context, index) {
          final category = options[index];
          final isSelected = category == selected;
          final foreground = isSelected
              ? context.colors.onInverseSurface
              : context.colors.onSurface;
          return Center(
            child: ChoiceChip(
              selected: isSelected,
              onSelected: (_) => onSelected(category),
              avatar: category == null
                  ? null
                  : Icon(category.icon, size: Sizes.iconSm, color: foreground),
              label: Text(category?.label ?? 'All'),
              labelStyle: context.text.labelLarge?.copyWith(color: foreground),
            ),
          );
        },
      ),
    );
  }
}
