import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';
import '../../../settings/presentation/bloc/settings_state.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Auth screen styled after the v11 `photo_9` mockups:
/// - Strict MicroStep branding, soft organic corner accents.
/// - Top bar with back button (in Register mode) and compact RU/KK/EN switcher.
/// - Login mode: username/email, password with visibility toggle, Forgot Password,
///   guest entry (`Войти как гость`), and switch to Register.
/// - Register mode: display name, username regex check, optional email validation,
///   password & confirm password, terms notice, and switch to Login.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static final _usernamePattern = RegExp(r'^[a-zA-Z0-9_.-]{3,64}$');

  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isRegisterMode = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _displayNameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _toggleMode(bool registerMode) {
    setState(() {
      _isRegisterMode = registerMode;
      _formKey.currentState?.reset();
    });
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bloc = context.read<AuthBloc>();
    if (_isRegisterMode) {
      final displayName = _displayNameController.text.trim();
      final email = _emailController.text.trim();
      bloc.add(
        AuthRegisterSubmitted(
          username: _usernameController.text.trim(),
          password: _passwordController.text,
          displayName: displayName.isEmpty ? null : displayName,
          email: email.isEmpty ? null : email,
        ),
      );
    } else {
      bloc.add(
        AuthLoginSubmitted(
          username: _usernameController.text.trim(),
          password: _passwordController.text,
        ),
      );
    }
  }

  Future<void> _showForgotPasswordDialog({String? prefillToken}) async {
    final l10n = AppLocalizations.of(context);
    final emailCtrl = TextEditingController();
    final tokenCtrl = TextEditingController(text: prefillToken ?? '');
    final newPassCtrl = TextEditingController();
    var stepReset = prefillToken != null && prefillToken.isNotEmpty;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [emailCtrl, tokenCtrl, newPassCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.authResetPasswordTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.authPasswordResetHint,
                  style: Theme.of(dialogCtx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (!stepReset)
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: l10n.authEmailLabel),
                  )
                else ...[
                  TextField(
                    controller: tokenCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.authResetTokenLabel,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: newPassCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: l10n.authNewPasswordLabel,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () {
                if (!stepReset) {
                  final email = emailCtrl.text.trim();
                  if (email.isEmpty) return;
                  context.read<AuthBloc>().add(
                        AuthForgotPasswordSubmitted(email),
                      );
                  setDialogState(() => stepReset = true);
                } else {
                  final token = tokenCtrl.text.trim();
                  final newPass = newPassCtrl.text;
                  if (token.isEmpty || newPass.length < 6) return;
                  context.read<AuthBloc>().add(
                        AuthResetPasswordSubmitted(
                          resetToken: token,
                          newPassword: newPass,
                        ),
                      );
                  Navigator.of(dialogCtx).pop();
                }
              },
              child: Text(
                stepReset
                    ? l10n.authResetPasswordButton
                    : l10n.authSendResetToken,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -50,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.06),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isBusy = state.status == AuthStatus.loading ||
                          state.isActionInProgress;

                      return Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Bar: Back button in Register mode + Language switcher
                            Row(
                              children: [
                                if (_isRegisterMode)
                                  IconButton.filledTonal(
                                    onPressed: isBusy
                                        ? null
                                        : () => _toggleMode(false),
                                    icon: const Icon(Icons.arrow_back_rounded),
                                  )
                                else
                                  const SizedBox(width: 40),
                                const Spacer(),
                                BlocBuilder<SettingsBloc, SettingsState>(
                                  buildWhen: (p, c) =>
                                      p.settings.localeCode !=
                                      c.settings.localeCode,
                                  builder: (context, settingsState) {
                                    final current =
                                        settingsState.settings.localeCode;
                                    return PopupMenuButton<String>(
                                      initialValue: current,
                                      onSelected: (code) => context
                                          .read<SettingsBloc>()
                                          .add(SettingsLocaleChanged(code)),
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(
                                          value: 'ru',
                                          child: Text('Русский'),
                                        ),
                                        PopupMenuItem(
                                          value: 'kk',
                                          child: Text('Қазақша'),
                                        ),
                                        PopupMenuItem(
                                          value: 'en',
                                          child: Text('English'),
                                        ),
                                      ],
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.surfaceMuted,
                                          borderRadius:
                                              BorderRadius.circular(18),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.language_rounded,
                                              size: 16,
                                              color: theme.colorScheme.primary,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              current.toUpperCase(),
                                              style: theme.textTheme.labelMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            AnimatedSize(
                              duration: AppMotion.resolve(
                                context,
                                AppMotion.standard,
                              ),
                              curve: AppMotion.curve,
                              alignment: Alignment.topCenter,
                              child: !_isRegisterMode
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Center(
                                          child: Container(
                                            width: 64,
                                            height: 64,
                                            decoration: BoxDecoration(
                                              color: theme.colorScheme.primary
                                                  .withValues(alpha: 0.14),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.menu_book_rounded,
                                              size: 32,
                                              color: theme.colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          l10n.appTitle,
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.headlineMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: theme.colorScheme.primary,
                                            letterSpacing: -0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 22),
                                      ],
                                    )
                                  : const SizedBox(height: 8),
                            ),
                            AnimatedSwitcher(
                              duration: AppMotion.resolve(
                                context,
                                AppMotion.standard,
                              ),
                              switchInCurve: AppMotion.curve,
                              child: Column(
                                key: ValueKey<bool>(_isRegisterMode),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    _isRegisterMode
                                        ? l10n.authRegisterHeading
                                        : l10n.authLoginHeading,
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _isRegisterMode
                                        ? l10n.authRegisterSubtitle
                                        : l10n.authLoginSubtitle,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.68),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            AnimatedSize(
                              duration: AppMotion.resolve(
                                context,
                                AppMotion.standard,
                              ),
                              curve: AppMotion.curve,
                              alignment: Alignment.topCenter,
                              child: state.errorMessage != null
                                  ? Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.error
                                              .withValues(alpha: 0.10),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Text(
                                          state.errorMessage!,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: theme.colorScheme.error,
                                          ),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            if (state.infoMessage != null) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: colors.success.withValues(alpha: 0.10),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      state.debugResetToken != null
                                          ? '${state.infoMessage!}\nToken: ${state.debugResetToken}'
                                          : state.infoMessage!,
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color: colors.success,
                                      ),
                                    ),
                                    if (state.debugResetToken != null) ...[
                                      const SizedBox(height: 8),
                                      TextButton(
                                        onPressed: () =>
                                            _showForgotPasswordDialog(
                                          prefillToken: state.debugResetToken,
                                        ),
                                        child: Text(l10n.authResetPasswordButton),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                            ],
                            AnimatedSize(
                              duration: AppMotion.resolve(
                                context,
                                AppMotion.standard,
                              ),
                              curve: AppMotion.curve,
                              alignment: Alignment.topCenter,
                              child: _isRegisterMode
                                  ? Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: TextFormField(
                                        controller: _displayNameController,
                                        enabled: !isBusy,
                                        textInputAction: TextInputAction.next,
                                        decoration: InputDecoration(
                                          labelText: l10n.authDisplayNameLabel,
                                          prefixIcon:
                                              const Icon(Icons.badge_outlined),
                                        ),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                            ),
                            TextFormField(
                              controller: _usernameController,
                              enabled: !isBusy,
                              keyboardType: _isRegisterMode
                                  ? TextInputType.text
                                  : TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: _isRegisterMode
                                    ? l10n.authUsernameLabel
                                    : l10n.authLoginOrEmailLabel,
                                prefixIcon: Icon(
                                  _isRegisterMode
                                      ? Icons.person_outline_rounded
                                      : Icons.mail_outline_rounded,
                                ),
                              ),
                              validator: (val) {
                                final trimmed = val?.trim() ?? '';
                                if (trimmed.isEmpty) {
                                  return l10n.authFieldRequired;
                                }
                                if (_isRegisterMode &&
                                    !_usernamePattern.hasMatch(trimmed)) {
                                  return l10n.authUsernameInvalidFormat;
                                }
                                return null;
                              },
                            ),
                            if (_isRegisterMode) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _emailController,
                                enabled: !isBusy,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.authEmailOptionalLabel,
                                  prefixIcon:
                                      const Icon(Icons.email_outlined),
                                ),
                                validator: (val) {
                                  final trimmed = val?.trim() ?? '';
                                  if (trimmed.isEmpty) return null;
                                  if (!trimmed.contains('@') ||
                                      !trimmed.split('@').last.contains('.')) {
                                    return l10n.authInvalidEmailFormat;
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _passwordController,
                              enabled: !isBusy,
                              obscureText: _obscurePassword,
                              textInputAction: _isRegisterMode
                                  ? TextInputAction.next
                                  : TextInputAction.done,
                              onFieldSubmitted:
                                  _isRegisterMode ? null : (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.authPasswordLabel,
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () =>
                                        _obscurePassword = !_obscurePassword,
                                  ),
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return l10n.authFieldRequired;
                                }
                                if (val.length < 6) {
                                  return l10n.authPasswordTooShort;
                                }
                                return null;
                              },
                            ),
                            if (_isRegisterMode) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _confirmPasswordController,
                                enabled: !isBusy,
                                obscureText: _obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  labelText: l10n.authConfirmPasswordLabel,
                                  prefixIcon:
                                      const Icon(Icons.lock_reset_outlined),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscureConfirmPassword =
                                          !_obscureConfirmPassword,
                                    ),
                                    icon: Icon(
                                      _obscureConfirmPassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return l10n.authFieldRequired;
                                  }
                                  if (val != _passwordController.text) {
                                    return l10n.authPasswordsDoNotMatch;
                                  }
                                  return null;
                                },
                              ),
                            ],
                            if (!_isRegisterMode) ...[
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: isBusy
                                      ? null
                                      : () => _showForgotPasswordDialog(),
                                  child: Text(l10n.authForgotPassword),
                                ),
                              ),
                            ] else
                              const SizedBox(height: 20),
                            FilledButton(
                              onPressed: isBusy ? null : _submit,
                              child: isBusy
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: theme.colorScheme.onPrimary,
                                      ),
                                    )
                                  : Text(
                                      _isRegisterMode
                                          ? l10n.authRegisterButton
                                          : l10n.authLoginButton,
                                    ),
                            ),
                            if (_isRegisterMode) ...[
                              const SizedBox(height: 12),
                              Text(
                                l10n.authTermsNotice,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.62),
                                ),
                              ),
                            ] else ...[
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Expanded(
                                    child: Divider(color: colors.cardBorder),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Text(
                                      l10n.authOrDivider,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(color: colors.cardBorder),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: isBusy
                                    ? null
                                    : () => context
                                        .read<AuthBloc>()
                                        .add(const AuthGuestLoginRequested()),
                                icon: const Icon(Icons.person_outline_rounded),
                                label: Text(l10n.authContinueAsGuest),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  _isRegisterMode
                                      ? l10n.authHaveAccountPrompt
                                      : l10n.authNoAccountPrompt,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.7),
                                  ),
                                ),
                                TextButton(
                                  onPressed: isBusy
                                      ? null
                                      : () => _toggleMode(!_isRegisterMode),
                                  child: Text(
                                    _isRegisterMode
                                        ? l10n.authSwitchToLogin
                                        : l10n.authSwitchToRegister,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
