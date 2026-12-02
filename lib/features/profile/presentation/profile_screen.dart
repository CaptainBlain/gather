import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_context.dart';
import '../../../core/theme/tokens.dart';
import '../../bookings/application/bookings_providers.dart';
import '../../events/domain/event_category.dart';
import '../application/profile_providers.dart';
import 'widgets/account_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final upcoming = ref.watch(upcomingBookingsProvider).value?.length ?? 0;
    final attended = ref.watch(pastBookingsProvider).value?.length ?? 0;
    final interests = ref.watch(interestsProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Insets.xl,
            Insets.lg,
            Insets.xl,
            Insets.xxl,
          ),
          children: [
            const _ProfileHeader(),
            const SizedBox(height: Insets.lg),
            Row(
              children: [
                _Stat(value: upcoming, label: 'Upcoming'),
                const SizedBox(width: Insets.md),
                _Stat(value: attended, label: 'Attended'),
                const SizedBox(width: Insets.md),
                _Stat(value: interests.length, label: 'Interests'),
              ],
            ),
            const SizedBox(height: Insets.lg),
            const AccountCard(),
            const SizedBox(height: Insets.xxl),
            const _SectionTitle(
              title: 'Interests',
              subtitle: 'We use these to suggest events you might like.',
            ),
            const SizedBox(height: Insets.md),
            Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                for (final category in EventCategory.values)
                  _InterestChip(
                    category: category,
                    selected: interests.contains(category),
                    onTap: () =>
                        ref.read(interestsProvider.notifier).toggle(category),
                  ),
              ],
            ),
            const SizedBox(height: Insets.xxl),
            const _SectionTitle(title: 'Settings'),
            const SizedBox(height: Insets.md),
            const _SettingsCard(),
            const SizedBox(height: Insets.xl),
            Text(
              'Gather 1.0.0. A Brass Lantern Studios showcase.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends ConsumerWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(memberProvider);
    const onBrand = Colors.white;
    return Container(
      padding: const EdgeInsets.all(Insets.xl),
      decoration: BoxDecoration(
        borderRadius: Radii.xlAll,
        boxShadow: context.palette.shadowMd,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.brandGradient,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: Sizes.avatarLg,
            height: Sizes.avatarLg,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: onBrand.withValues(alpha: Opacities.soft),
              border: Border.all(color: onBrand, width: Insets.xs - 1),
            ),
            child: Text(
              member.initials,
              style: context.text.headlineMedium?.copyWith(color: onBrand),
            ),
          ),
          const SizedBox(width: Insets.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    member.name,
                    style: context.text.headlineMedium?.copyWith(
                      color: onBrand,
                    ),
                  ),
                ),
                const SizedBox(height: Insets.xs),
                Text(
                  member.homeCity,
                  style: context.text.titleSmall?.copyWith(color: onBrand),
                ),
                Text(
                  'Member since ${DateFormat('MMMM y').format(member.memberSince)}',
                  style: context.text.bodyMedium?.copyWith(
                    color: onBrand.withValues(alpha: Opacities.high),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        label: '$value $label',
        excludeSemantics: true,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: Insets.lg),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            borderRadius: Radii.lgAll,
            border: Border.all(color: context.colors.outlineVariant),
          ),
          child: Column(
            children: [
              Text('$value', style: context.text.headlineMedium),
              const SizedBox(height: Insets.xxs),
              Text(
                label,
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.text.headlineSmall),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: Insets.xxs),
          Text(
            subtitle!,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}

class _InterestChip extends StatelessWidget {
  const _InterestChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final EventCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? context.colors.onInverseSurface
        : context.colors.onSurface;
    return FilterChip(
      selected: selected,
      onSelected: (_) => onTap(),
      avatar: Icon(
        selected ? Icons.check_rounded : category.icon,
        size: Sizes.iconSm,
        color: foreground,
      ),
      label: Text(category.label),
      labelStyle: context.text.labelLarge?.copyWith(color: foreground),
    );
  }
}

class _SettingsCard extends ConsumerWidget {
  const _SettingsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final notifications = ref.watch(notificationsEnabledProvider);
    final member = ref.watch(memberProvider);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: Radii.lgAll,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.palette_outlined,
                      color: context.colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: Insets.lg),
                    Text('Appearance', style: context.text.titleSmall),
                  ],
                ),
                const SizedBox(height: Insets.md),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('System'),
                        icon: Icon(Icons.brightness_auto_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('Light'),
                        icon: Icon(Icons.light_mode_rounded),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        label: Text('Dark'),
                        icon: Icon(Icons.dark_mode_rounded),
                      ),
                    ],
                    selected: {themeMode},
                    onSelectionChanged: (selection) => ref
                        .read(themeModeProvider.notifier)
                        .set(selection.first),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Event reminders'),
            subtitle: const Text('A nudge the day before you go'),
            value: notifications,
            onChanged: (enabled) => ref
                .read(notificationsEnabledProvider.notifier)
                .set(enabled: enabled),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.location_city_outlined),
            title: const Text('Home city'),
            trailing: Text(
              member.homeCity,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('About Gather'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Gather',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Copyright 2026 Brass Lantern Studios Ltd',
              children: const [
                SizedBox(height: Insets.md),
                Text(
                  'Gather is a showcase app. Events, hosts and venues are '
                  'illustrative and payments run in test mode.',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
