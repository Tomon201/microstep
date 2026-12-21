import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_motion.dart';
import '../../../../core/widgets/image_upload_field.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../sync_and_media/domain/entities/sync_media_entities.dart';
import '../../domain/entities/profile_entities.dart';
import '../bloc/profile/profile_bloc.dart';
import '../bloc/profile/profile_event.dart';

/// Opens the v11 modal bottom sheet to edit display name, bio, and avatar
/// (including uploading a photo to Cloudinary / device picker or clearing it).
Future<void> showEditProfileSheet(
  BuildContext context,
  ProfileDashboardEntity dashboard,
) {
  final profileBloc = context.read<ProfileBloc>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => BlocProvider<ProfileBloc>.value(
      value: profileBloc,
      child: _EditProfileSheetContent(dashboard: dashboard),
    ),
  );
}

class _EditProfileSheetContent extends StatefulWidget {
  const _EditProfileSheetContent({required this.dashboard});

  final ProfileDashboardEntity dashboard;

  @override
  State<_EditProfileSheetContent> createState() =>
      _EditProfileSheetContentState();
}

class _EditProfileSheetContentState extends State<_EditProfileSheetContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  String? _avatarUrl;
  bool _avatarCleared = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.dashboard.displayName);
    _bioController = TextEditingController(text: widget.dashboard.bio);
    _avatarUrl = widget.dashboard.avatarUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final hadAvatar = widget.dashboard.avatarUrl != null &&
        widget.dashboard.avatarUrl!.isNotEmpty;

    context.read<ProfileBloc>().add(
          ProfileInfoUpdated(
            displayName: _nameController.text.trim(),
            bio: _bioController.text.trim(),
            avatarUrl: _avatarUrl,
            clearAvatar: _avatarCleared && hadAvatar,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final hasAvatar = _avatarUrl != null && _avatarUrl!.trim().isNotEmpty;
    final previewInitial = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()[0].toUpperCase()
        : (widget.dashboard.displayName.isNotEmpty
            ? widget.dashboard.displayName[0].toUpperCase()
            : '?');

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: AnimatedSize(
            duration: AppMotion.resolve(context, AppMotion.standard),
            curve: AppMotion.curve,
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.profileEditTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(
                  child: CircleAvatar(
                    radius: 38,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.14),
                    child: AppAnimatedSwitch(
                      duration: AppMotion.stateSwitch,
                      scaleBegin: 0.9,
                      child: hasAvatar
                          ? ClipOval(
                              key: ValueKey<String>(_avatarUrl!),
                              child: Image.network(
                                _avatarUrl!,
                                width: 76,
                                height: 76,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Text(
                                  previewInitial,
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            )
                          : Text(
                              previewInitial,
                              key: ValueKey<String>('init_$previewInitial'),
                              style: theme.textTheme.headlineSmall?.copyWith(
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
                controller: _nameController,
                maxLength: 100,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.profileDisplayNameLabel,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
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
                controller: _bioController,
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
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(l10n.commonCancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _save,
                      child: Text(l10n.commonSave),
                    ),
                  ),
                ],
              ),
            ],
            ),
          ),
        ),
      ),
    );
  }
}
