import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/controller_dialog.dart';
import '../../../../core/widgets/design_components.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../settings/presentation/bloc/settings_event.dart';
import '../../../settings/presentation/bloc/settings_state.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Auth screen redesigned in the clean cream/teal EdTech style:
/// - No bottom navigation.
/// - Centered MicroStep logo & tagline «Учитесь по 5 минут в день».
/// - White rounded form card with top capsule toggle «Вход | Регистрация»,
///   password visibility toggle, right-aligned «Забыли пароль?», full-width
///   teal pill submit button.
/// - Below card: «или» divider, outlined pill «Войти как гость» button, and
///   compact guest hint caption.
class AuthPage extends StatefulWidget {
  const AuthPage({
    super.key,
    this.returnOnAuthSuccess = false,
    this.initialRegisterMode = false,
  });

  /// When opened modally from guest mode, pops with `true` after successful
  /// sign-in/registration so the caller returns to the previous screen.
  final bool returnOnAuthSuccess;
  final bool initialRegisterMode;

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

  late bool _isRegisterMode;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _isRegisterMode = widget.initialRegisterMode;
  }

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

    final body = Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: -60,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -50,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                color: colors.warningAmber.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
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
                            // Top Bar: optional close/back button + language switcher
                            Row(
                              children: [
                                if (widget.returnOnAuthSuccess)
                                  HeaderIconActionButton(
                                    icon: Icons.close_rounded,
                                    tooltip: l10n.commonCancel,
                                    onPressed: () {
                                      if (!isBusy) {
                                        Navigator.of(context).pop(false);
                                      }
                                    },
                                  )
                                else
                                  const SizedBox(width: 44),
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
                                          color: theme.colorScheme.surface,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          border: Border.all(
                                            color: colors.cardBorder,
                                          ),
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
                            const SizedBox(height: 8),
                            // Centered branding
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
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.authTagline,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface
                                    .withValues(alpha: 0.68),
                              ),
                            ),
                            const SizedBox(height: 20),
                            // Rounded Form Card
                            Card(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                                side: BorderSide(color: colors.cardBorder),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    MicrostepSegmentedBar<bool>(
                                      selectedValue: _isRegisterMode,
                                      options: [
                                        MicrostepSegmentOption(
                                          value: false,
                                          label: l10n.authLoginTab,
                                        ),
                                        MicrostepSegmentOption(
                                          value: true,
                                          label: l10n.authRegisterTab,
                                        ),
                                      ],
                                      onChanged: isBusy
                                          ? (_) {}
                                          : (mode) => _toggleMode(mode),
                                    ),
                                    const SizedBox(height: 18),
                                    AnimatedSize(
                                      duration: AppMotion.resolve(
                                        context,
                                        AppMotion.standard,
                                      ),
                                      curve: AppMotion.curve,
                                      alignment: Alignment.topCenter,
                                      child: state.errorMessage != null
                                          ? Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 14,
                                              ),
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(12),
                                                decoration: BoxDecoration(
                                                  color: theme.colorScheme.error
                                                      .withValues(alpha: 0.10),
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                ),
                                                child: Text(
                                                  state.errorMessage!,
                                                  style: theme
                                                      .textTheme.bodySmall
                                                      ?.copyWith(
                                                    color:
                                                        theme.colorScheme.error,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                    if (state.infoMessage != null) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: colors.success
                                              .withValues(alpha: 0.10),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              state.debugResetToken != null
                                                  ? '${state.infoMessage!}\nToken: ${state.debugResetToken}'
                                                  : state.infoMessage!,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: colors.success,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (state.debugResetToken !=
                                                null) ...[
                                              const SizedBox(height: 6),
                                              TextButton(
                                                onPressed: () =>
                                                    _showForgotPasswordDialog(
                                                  prefillToken:
                                                      state.debugResetToken,
                                                ),
                                                child: Text(
                                                  l10n.authResetPasswordButton,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 14),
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
                                              padding: const EdgeInsets.only(
                                                bottom: 12,
                                              ),
                                              child: TextFormField(
                                                controller:
                                                    _displayNameController,
                                                enabled: !isBusy,
                                                textInputAction:
                                                    TextInputAction.next,
                                                decoration: InputDecoration(
                                                  labelText: l10n
                                                      .authDisplayNameLabel,
                                                  prefixIcon: const Icon(
                                                    Icons.badge_outlined,
                                                  ),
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
                                            !_usernamePattern
                                                .hasMatch(trimmed)) {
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
                                        keyboardType:
                                            TextInputType.emailAddress,
                                        textInputAction: TextInputAction.next,
                                        decoration: InputDecoration(
                                          labelText:
                                              l10n.authEmailOptionalLabel,
                                          prefixIcon:
                                              const Icon(Icons.email_outlined),
                                        ),
                                        validator: (val) {
                                          final trimmed = val?.trim() ?? '';
                                          if (trimmed.isEmpty) return null;
                                          if (!trimmed.contains('@') ||
                                              !trimmed
                                                  .split('@')
                                                  .last
                                                  .contains('.')) {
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
                                      onFieldSubmitted: _isRegisterMode
                                          ? null
                                          : (_) => _submit(),
                                      decoration: InputDecoration(
                                        labelText: l10n.authPasswordLabel,
                                        prefixIcon:
                                            const Icon(Icons.lock_outline),
                                        suffixIcon: IconButton(
                                          onPressed: () => setState(
                                            () => _obscurePassword =
                                                !_obscurePassword,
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
                                          labelText:
                                              l10n.authConfirmPasswordLabel,
                                          prefixIcon: const Icon(
                                            Icons.lock_reset_outlined,
                                          ),
                                          suffixIcon: IconButton(
                                            onPressed: () => setState(
                                              () => _obscureConfirmPassword =
                                                  !_obscureConfirmPassword,
                                            ),
                                            icon: Icon(
                                              _obscureConfirmPassword
                                                  ? Icons.visibility_outlined
                                                  : Icons
                                                      .visibility_off_outlined,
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
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: isBusy
                                              ? null
                                              : () =>
                                                  _showForgotPasswordDialog(),
                                          child: Text(l10n.authForgotPassword),
                                        ),
                                      ),
                                    ] else
                                      const SizedBox(height: 18),
                                    FilledButton(
                                      onPressed: isBusy ? null : _submit,
                                      child: isBusy
                                          ? SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color:
                                                    theme.colorScheme.onPrimary,
                                              ),
                                            )
                                          : Text(
                                              _isRegisterMode
                                                  ? l10n.authRegisterButton
                                                  : l10n.authLoginButton,
                                            ),
                                    ),
                                    if (_isRegisterMode) ...[
                                      const SizedBox(height: 10),
                                      Text(
                                        l10n.authTermsNotice,
                                        textAlign: TextAlign.center,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurface
                                              .withValues(alpha: 0.6),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (!widget.returnOnAuthSuccess) ...[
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
                              const SizedBox(height: 14),
                              OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.surface,
                                ),
                                onPressed: isBusy
                                    ? null
                                    : () => context
                                        .read<AuthBloc>()
                                        .add(const AuthGuestLoginRequested()),
                                icon: const Icon(Icons.person_outline_rounded),
                                label: Text(l10n.authContinueAsGuest),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.authGuestHint,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.58),
                                  fontSize: 12,
                                ),
                              ),
                            ],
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

    if (!widget.returnOnAuthSuccess) return body;

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) => !prev.isRegisteredUser && curr.isRegisteredUser,
      listener: (context, _) {
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      },
      child: body,
    );
  }
}
