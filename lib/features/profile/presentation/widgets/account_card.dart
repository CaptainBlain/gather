import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/pills.dart';
import '../../application/profile_providers.dart';
import 'create_account_sheet.dart';

/// Shows whether the member is a guest, with a way to create an account.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider).value;
    if (account == null) return const SizedBox.shrink();
    final colors = context.colors;

    return AnimatedSwitcher(
      duration: Motion.medium,
      child: account.isGuest
          ? Container(
              key: const ValueKey('guest'),
              padding: const EdgeInsets.all(Insets.xl),
              decoration: BoxDecoration(
                color: colors.tertiaryContainer,
                borderRadius: Radii.lgAll,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You are browsing as a guest',
                    style: context.text.titleMedium?.copyWith(
                      color: colors.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: Insets.xs),
                  Text(
                    'Create an account to keep your bookings on any device. '
                    'Everything you have booked so far comes with you.',
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: Insets.lg),
                  FilledButton(
                    onPressed: () => showCreateAccountSheet(context),
                    child: const Text('Create an account'),
                  ),
                ],
              ),
            )
          : Container(
              key: const ValueKey('registered'),
              padding: const EdgeInsets.all(Insets.lg),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLowest,
                borderRadius: Radii.lgAll,
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.mail_outline_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: Insets.lg),
                  Expanded(
                    child: Text(
                      account.email!,
                      style: context.text.titleSmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: Insets.sm),
                  Pill(
                    label: 'Signed in',
                    icon: Icons.check_circle_rounded,
                    background: context.palette.successContainer,
                    foreground: context.palette.onSuccessContainer,
                  ),
                ],
              ),
            ),
    );
  }
}
