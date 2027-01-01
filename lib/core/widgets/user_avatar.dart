import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The shopper's circular avatar, shared by Profile, the drawer header and
/// the profile-photo sheet.
///
/// An uploaded photo fills the circle (cover, centered). With no uploaded
/// photo — or when the stored file is missing or unreadable — the default
/// person icon shows on the tinted circle instead. Initials are never used
/// as a fallback, and guests get the same default icon.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.avatarPath = '',
    this.size = 56,
    this.showCameraBadge = false,
    this.semanticLabel,
  });

  /// Local path of the uploaded photo, or empty when none was uploaded.
  final String avatarPath;
  final double size;

  /// Small camera badge on the start-bottom corner, marking the avatar as
  /// editable (Profile only; display-only surfaces leave it off).
  final bool showCameraBadge;
  final String? semanticLabel;

  bool get _hasPhoto =>
      avatarPath.isNotEmpty && File(avatarPath).existsSync();

  Widget _defaultIcon() {
    return Icon(
      Icons.person_rounded,
      size: size * 0.54,
      color: AppColors.accent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Widget avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.accentTint,
        shape: BoxShape.circle,
      ),
      clipBehavior: Clip.antiAlias,
      child: _hasPhoto
          ? Image.file(
              File(avatarPath),
              fit: BoxFit.cover,
              // A corrupt or unreadable file falls back to the default
              // icon instead of a broken-image box.
              errorBuilder: (
                BuildContext context,
                Object error,
                StackTrace? stackTrace,
              ) =>
                  _defaultIcon(),
            )
          : _defaultIcon(),
    );

    final Widget content = showCameraBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              avatar,
              PositionedDirectional(
                bottom: -2,
                start: -2,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (semanticLabel == null) {
      return content;
    }
    return Semantics(
      image: true,
      label: semanticLabel,
      child: content,
    );
  }
}
