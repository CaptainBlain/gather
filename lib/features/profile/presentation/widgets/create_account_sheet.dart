import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.dart';
import '../../application/profile_providers.dart';
import '../../domain/account.dart';

Future<void> showCreateAccountSheet(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const CreateAccountSheet(),
    );

/// Collects an email and password and links them to the guest account.
class CreateAccountSheet extends ConsumerStatefulWidget {
  const CreateAccountSheet({super.key});

  /// Firebase accepts six characters; asking for eight is kinder to members.
  static const minPasswordLength = 8;

  @override
  ConsumerState<CreateAccountSheet> createState() => _CreateAccountSheetState();
}

class _CreateAccountSheetState extends ConsumerState<CreateAccountSheet> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  static String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return valid ? null : 'Enter an email address, like name@example.com';
  }

  static String? _validatePassword(String? value) =>
      (value ?? '').length >= CreateAccountSheet.minPasswordLength
      ? null
      : 'Use at least ${CreateAccountSheet.minPasswordLength} characters';

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref
          .read(accountRepositoryProvider)
          .createAccount(email: _email.text, password: _password.text);
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account created. Your bookings are saved.'),
        ),
      );
    } on AccountException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Insets.xl,
        0,
        Insets.xl,
        Insets.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Create an account', style: context.text.headlineMedium),
            const SizedBox(height: Insets.xs),
            Text(
              'Your bookings and interests come with you.',
              style: context.text.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Insets.xl),
            TextFormField(
              controller: _email,
              enabled: !_submitting,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              textInputAction: TextInputAction.next,
              autocorrect: false,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: _validateEmail,
            ),
            const SizedBox(height: Insets.md),
            TextFormField(
              controller: _password,
              enabled: !_submitting,
              obscureText: _obscure,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Password',
                helperText:
                    'At least ${CreateAccountSheet.minPasswordLength} characters',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: _obscure ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: _validatePassword,
            ),
            AnimatedSwitcher(
              duration: Motion.medium,
              child: _error == null
                  ? const SizedBox(key: ValueKey('no-error'), height: Insets.xl)
                  : Padding(
                      key: ValueKey(_error),
                      padding: const EdgeInsets.symmetric(vertical: Insets.md),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: context.text.bodyMedium?.copyWith(
                            color: colors.error,
                          ),
                        ),
                      ),
                    ),
            ),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: AnimatedSwitcher(
                duration: Motion.fast,
                child: _submitting
                    ? SizedBox.square(
                        key: const ValueKey('busy'),
                        dimension: Sizes.iconMd,
                        child: CircularProgressIndicator(
                          strokeWidth: Insets.xxs,
                          color: colors.onSurfaceVariant,
                          semanticsLabel: 'Creating your account',
                        ),
                      )
                    : const Text('Create account', key: ValueKey('label')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
