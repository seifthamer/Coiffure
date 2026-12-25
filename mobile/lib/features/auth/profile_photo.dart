import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/network/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/person_avatar.dart';
import '../../core/widgets/sb_toast.dart';
import 'auth_controller.dart';
import 'auth_repository.dart';

/// Camera button over a round profile photo.
class ProfilePhotoButton extends StatelessWidget {
  const ProfilePhotoButton({
    required this.name,
    required this.onTap,
    this.avatarUrl,
    this.radius = 36,
    super.key,
  });

  final String name;
  final String? avatarUrl;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.serviceTakePhoto,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PersonAvatar(name: name, imageUrl: avatarUrl, radius: radius),
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.brass,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface, width: 2),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Icon(
                    Icons.photo_camera_rounded,
                    size: 16,
                    color: colors.bone,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> takeProfilePhoto(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  try {
    final shot = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 960,
      maxHeight: 960,
      imageQuality: 80,
    );
    if (shot == null || !context.mounted) return;
    final bytes = await shot.readAsBytes();
    if (bytes.isEmpty || !context.mounted) return;
    final user = await ref.read(authRepositoryProvider).uploadAvatar(bytes);
    await ref.read(authControllerProvider.notifier).replaceUser(user);
  } on PlatformException {
    if (!context.mounted) return;
    showSbToast(context, l10n.chatCameraDenied, kind: SbToastKind.error);
  } on ApiException catch (error) {
    if (!context.mounted) return;
    showSbToast(context, apiErrorText(l10n, error), kind: SbToastKind.error);
  }
}
