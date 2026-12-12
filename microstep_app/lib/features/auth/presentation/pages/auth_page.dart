import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Auth screen styled after MicroStep mockups:
/// - Strict MicroStep branding.
/// - Login via username OR email, password with visibility toggle, Forgot Password.
/// - Guest mode quick entry (`Войти как гость`).
/// - Register mode with display name, username regex validation, optional email,
///   password and password confirmation.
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

  Future<void> _showForgotPasswordDialog() async {
    final l10n = AppLocalizations.of(context);
    final emailCtrl = TextEditingController();
    final tokenCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    var stepReset = false;

    await showDialogWithControllers<void>(
      context: context,
      controllers: [emailCtrl, tokenCtrl, newPassCtrl],
      builder: (dialogCtx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.authResetPasswordTitle),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocBuilder<AuthBloc, AuthState>(
                builder: (context, state) {
                  final isBusy =
                      state.status == AuthStatus.loading ||
                      state.isActionInProgress;

                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: TintedIconBadge(
                            icon: Icons.menu_book_rounded,
                            size: 64,
                            iconSize: 34,
                            borderRadius: 20,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.appTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.primary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          _isRegisterMode
                              ? l10n.authRegisterButton
                              : l10n.authLoginTab,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.authSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.68),
                          ),
                        ),
                        const SizedBox(height: 22),
                        if (state.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border:
                                  Border.all(color: theme.colorScheme.error),
                            ),
                            child: Text(
                              state.errorMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (state.infoMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: colors.success),
                            ),
                            child: Text(
                              state.debugResetToken != null
                                  ? '${state.infoMessage!}\nToken: ${state.debugResetToken}'
                                  : state.infoMessage!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.success,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        if (_isRegisterMode) ...[
                          TextFormField(
                            controller: _displayNameController,
                            enabled: !isBusy,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: l10n.authDisplayNameLabel,
                              prefixIcon: const Icon(Icons.badge_outlined),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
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
                            prefixIcon: const Icon(Icons.person_outline),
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
                              prefixIcon: const Icon(Icons.email_outlined),
                            ),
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
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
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
                              prefixIcon: const Icon(Icons.lock_reset_outlined),
                              suffixIcon: IconButton(
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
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
                              onPressed:
                                  isBusy ? null : _showForgotPasswordDialog,
                              child: Text(l10n.authForgotPassword),
                            ),
                          ),
                        ] else
                          const SizedBox(height: 20),
                        FilledButton(
                          onPressed: isBusy ? null : _submit,
                          child: Text(
                            _isRegisterMode
                                ? l10n.authRegisterButton
                                : l10n.authLoginButton,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: Divider(color: colors.cardBorder)),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                l10n.authOrDivider,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            Expanded(child: Divider(color: colors.cardBorder)),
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
                                  : () => setState(() {
                                        _isRegisterMode = !_isRegisterMode;
                                        _formKey.currentState?.reset();
                                      }),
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
    );
  }
}
