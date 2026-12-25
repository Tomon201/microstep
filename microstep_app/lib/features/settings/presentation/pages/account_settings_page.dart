import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/adaptive_scaffold.dart';
import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/image_upload_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../sync_and_media/domain/entities/sync_media_entities.dart';

enum _AccountPendingAction { none, profile, password }

class AccountSettingsPage extends StatefulWidget {
  const AccountSettingsPage({super.key});

  @override
  State<AccountSettingsPage> createState() => _AccountSettingsPageState();
}

class _AccountSettingsPageState extends State<AccountSettingsPage> {
  static final RegExp _usernamePattern = RegExp(r'^[a-zA-Z0-9_.-]+$');

  final _profileFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  late final TextEditingController _displayNameCtrl;
  late final TextEditingController _usernameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _bioCtrl;

  final _currentPasswordCtrl = TextEditingController();
  final _newPasswordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  String? _avatarUrl;
  bool _avatarCleared = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  _AccountPendingAction _pendingAction = _AccountPendingAction.none;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthBloc>().state.user;
    _displayNameCtrl = TextEditingController(text: user?.displayName ?? '');
    _usernameCtrl = TextEditingController(text: user?.username ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _bioCtrl = TextEditingController(text: user?.bio ?? '');
    _avatarUrl = user?.avatarUrl;
  }

  @override
  void dispose() {
    _displayNameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _bioCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _newPasswordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  void _syncProfileFields(UserEntity user) {
    _displayNameCtrl.text = user.displayName;
    _usernameCtrl.text = user.username;
    _emailCtrl.text = user.email ?? '';
    _bioCtrl.text = user.bio;
    setState(() {
      _avatarUrl = user.avatarUrl;
      _avatarCleared = false;
    });
  }

  void _saveProfile(UserEntity user) {
    if (!(_profileFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final hadEmail = user.email != null && user.email!.trim().isNotEmpty;
    final emailText = _emailCtrl.text.trim();
    final hadAvatar = user.avatarUrl != null && user.avatarUrl!.isNotEmpty;

    setState(() => _pendingAction = _AccountPendingAction.profile);
    context.read<AuthBloc>().add(
          AuthAccountUpdateSubmitted(
            displayName: _displayNameCtrl.text.trim(),
            username: _usernameCtrl.text.trim(),
            email: emailText.isEmpty ? null : emailText,
            clearEmail: emailText.isEmpty && hadEmail,
            bio: _bioCtrl.text.trim(),
            avatarUrl: _avatarUrl,
            clearAvatar: _avatarCleared && hadAvatar,
          ),
        );
  }

  void _changePassword() {
    if (!(_passwordFormKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    setState(() => _pendingAction = _AccountPendingAction.password);
    context.read<AuthBloc>().add(
          AuthChangePasswordSubmitted(
            currentPassword: _currentPasswordCtrl.text,
            newPassword: _newPasswordCtrl.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          prev.actionCounter != curr.actionCounter ||
          (curr.errorMessage != null && curr.errorMessage != prev.errorMessage),
      listener: (context, state) {
        if (state.errorMessage != null) {
          setState(() => _pendingAction = _AccountPendingAction.none);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
          return;
        }
        if (state.infoCode == 'account_updated') {
          setState(() => _pendingAction = _AccountPendingAction.none);
          if (state.user != null) {
            _syncProfileFields(state.user!);
          }
          FocusScope.of(context).unfocus();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.profileUpdatedSuccess)),
          );
        } else if (state.infoCode == 'password_changed') {
          setState(() => _pendingAction = _AccountPendingAction.none);
          _currentPasswordCtrl.clear();
          _newPasswordCtrl.clear();
          _confirmPasswordCtrl.clear();
          _passwordFormKey.currentState?.reset();
          FocusScope.of(context).unfocus();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.accountPasswordChangedSuccess)),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.accountSettingsTitle)),
        body: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, authState) {
            final user = authState.user;
            if (user == null) {
              return const SizedBox.shrink();
            }

            final isBusy = authState.isActionInProgress;
            final isSavingProfile =
                isBusy && _pendingAction == _AccountPendingAction.profile;
            final isChangingPassword =
                isBusy && _pendingAction == _AccountPendingAction.password;
            final hasAvatar =
                _avatarUrl != null && _avatarUrl!.trim().isNotEmpty;
            final previewInitial = _displayNameCtrl.text.trim().isNotEmpty
                ? _displayNameCtrl.text.trim()[0].toUpperCase()
                : (user.displayName.isNotEmpty
                    ? user.displayName[0].toUpperCase()
                    : '?');

            return SingleChildScrollView(
              child: AdaptiveContentContainer(
                maxWidth: 720,
                child: StaggeredColumn(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Card 1: Personal Info
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: colors.cardBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _profileFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.accountPersonalInfoSection,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Center(
                                child: CircleAvatar(
                                  radius: 40,
                                  backgroundColor: theme.colorScheme.primary
                                      .withValues(alpha: 0.14),
                                  child: AppAnimatedSwitch(
                                    duration: AppMotion.stateSwitch,
                                    scaleBegin: 0.9,
                                    child: hasAvatar
                                        ? ClipOval(
                                            key: ValueKey<String>(_avatarUrl!),
                                            child: Image.network(
                                              _avatarUrl!,
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => Text(
                                                previewInitial,
                                                style: theme
                                                    .textTheme.headlineSmall
                                                    ?.copyWith(
                                                  color:
                                                      theme.colorScheme.primary,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          )
                                        : Text(
                                            previewInitial,
                                            key: ValueKey<String>(
                                              'init_$previewInitial',
                                            ),
                                            style: theme.textTheme.headlineSmall
                                                ?.copyWith(
                                              color: theme.colorScheme.primary,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              ImageUploadField(
                                imageUrl: _avatarUrl,
                                folder: MediaUploadFolder.avatars,
                                compact: true,
                                label: l10n.profileAvatarSectionLabel,
                                onChanged: (url) {
                                  setState(() {
                                    _avatarUrl = url;
                                    _avatarCleared = url == null;
                                  });
                                },
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                controller: _displayNameCtrl,
                                maxLength: 100,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.profileDisplayNameLabel,
                                  prefixIcon:
                                      const Icon(Icons.person_outline_rounded),
                                ),
                                onChanged: (_) => setState(() {}),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return l10n.authFieldRequired;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _usernameCtrl,
                                maxLength: 64,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                decoration: InputDecoration(
                                  labelText: l10n.authUsernameLabel,
                                  prefixIcon:
                                      const Icon(Icons.alternate_email_rounded),
                                ),
                                validator: (val) {
                                  final cleaned = val?.trim() ?? '';
                                  if (cleaned.isEmpty) {
                                    return l10n.authFieldRequired;
                                  }
                                  if (cleaned.length < 3) {
                                    return l10n.accountUsernameTooShort;
                                  }
                                  if (!_usernamePattern.hasMatch(cleaned)) {
                                    return l10n.authUsernameInvalidFormat;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _emailCtrl,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autocorrect: false,
                                decoration: InputDecoration(
                                  labelText: l10n.accountEmailOptionalLabel,
                                  prefixIcon: const Icon(Icons.email_outlined),
                                ),
                                validator: (val) {
                                  final cleaned = val?.trim() ?? '';
                                  if (cleaned.isEmpty) return null;
                                  if (!cleaned.contains('@') ||
                                      !cleaned.split('@').last.contains('.')) {
                                    return l10n.authInvalidEmailFormat;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 10),
                              TextFormField(
                                controller: _bioCtrl,
                                maxLength: 1000,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  labelText: l10n.profileBioLabel,
                                  alignLabelWithHint: true,
                                  prefixIcon: const Padding(
                                    padding: EdgeInsets.only(bottom: 36),
                                    child: Icon(Icons.notes_rounded),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                onPressed: isBusy
                                    ? null
                                    : () => _saveProfile(user),
                                child: isSavingProfile
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                      )
                                    : Text(l10n.accountSaveProfileButton),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Card 2: Security & Password
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(color: colors.cardBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _passwordFormKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                l10n.accountSecuritySection,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.accountPasswordSectionSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.68),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                controller: _currentPasswordCtrl,
                                obscureText: _obscureCurrentPassword,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.accountCurrentPasswordLabel,
                                  prefixIcon:
                                      const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscureCurrentPassword =
                                          !_obscureCurrentPassword,
                                    ),
                                    icon: Icon(
                                      _obscureCurrentPassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.isEmpty) {
                                    return l10n.authFieldRequired;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _newPasswordCtrl,
                                obscureText: _obscureNewPassword,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.authNewPasswordLabel,
                                  prefixIcon:
                                      const Icon(Icons.password_rounded),
                                  suffixIcon: IconButton(
                                    onPressed: () => setState(
                                      () => _obscureNewPassword =
                                          !_obscureNewPassword,
                                    ),
                                    icon: Icon(
                                      _obscureNewPassword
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
                                  if (val == _currentPasswordCtrl.text) {
                                    return l10n.accountPasswordSameAsCurrent;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _confirmPasswordCtrl,
                                obscureText: _obscureConfirmPassword,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  labelText: l10n.authConfirmPasswordLabel,
                                  prefixIcon:
                                      const Icon(Icons.verified_user_outlined),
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
                                  if (val != _newPasswordCtrl.text) {
                                    return l10n.authPasswordsDoNotMatch;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              FilledButton.tonal(
                                onPressed: isBusy ? null : _changePassword,
                                child: isChangingPassword
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: theme.colorScheme.primary,
                                        ),
                                      )
                                    : Text(l10n.accountChangePasswordButton),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
