import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_event.dart';
import '../../features/auth/presentation/pages/auth_page.dart';
import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import 'app_motion.dart';

/// Opens [AuthPage] modally for a guest so they can sign in / register and
/// return straight to the screen they came from.
Future<bool> openAuthForGuest(
  BuildContext context, {
  bool initialRegisterMode = false,
}) async {
  context.read<AuthBloc>().add(const AuthErrorCleared());
  final signedIn = await Navigator.of(context).push<bool>(
    AppPageRoute(
      builder: (_) => AuthPage(
        returnOnAuthSuccess: true,
        initialRegisterMode: initialRegisterMode,
      ),
    ),
  );
  return signedIn == true;
}

/// Returns `true` if the current user is a registered (non-guest) account.
/// Otherwise shows a compact rounded auth prompt bottom sheet with Login /
/// Register pill buttons and returns `true` only if authentication succeeded.
Future<bool> requireRegisteredUserOrPrompt(
  BuildContext context, {
  String? reason,
}) async {
  final authState = context.read<AuthBloc>().state;
  if (authState.isRegisteredUser) return true;

  final l10n = AppLocalizations.of(context);
  final theme = Theme.of(context);
  final colors = context.microstepColors;

  final choice = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (sheetCtx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: colors.warningAmber.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: colors.warningAmber,
                  size: 28,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              l10n.guestAuthPromptTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              reason ?? l10n.guestAuthPromptBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(sheetCtx).pop('login'),
              child: Text(l10n.authLoginButton),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(sheetCtx).pop('register'),
              child: Text(l10n.authRegisterButton),
            ),
          ],
        ),
      ),
    ),
  );

  if (choice == null || !context.mounted) return false;
  return openAuthForGuest(
    context,
    initialRegisterMode: choice == 'register',
  );
}
