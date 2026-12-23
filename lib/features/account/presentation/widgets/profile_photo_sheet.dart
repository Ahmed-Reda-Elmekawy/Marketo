import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';

/// Opens the profile photo sheet (frame 27). Returns the picked path, `''`
/// when the shopper removes the photo, or null when dismissed.
Future<String?> showProfilePhotoSheet(
  BuildContext context, {
  String currentPath = '',
}) {
  return showAppSheet<String>(
    context: context,
    builder: (BuildContext sheetContext) {
      return _PhotoSheet(currentPath: currentPath);
    },
  );
}

class _PhotoSheet extends StatefulWidget {
  const _PhotoSheet({required this.currentPath});

  final String currentPath;

  @override
  State<_PhotoSheet> createState() => _PhotoSheetState();
}

class _PhotoSheetState extends State<_PhotoSheet> {
  bool _picking = false;

  Future<void> _pick(ImageSource source, AppLocalizations l10n) async {
    if (_picking) {
      return;
    }
    setState(() => _picking = true);
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (!mounted) {
        return;
      }
      if (file != null) {
        Navigator.of(context).pop(file.path);
      } else {
        setState(() => _picking = false);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() => _picking = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.t('account.photoFailed'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool hasPhoto = widget.currentPath.isNotEmpty;
    final bool exists = hasPhoto && File(widget.currentPath).existsSync();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            children: <Widget>[
              Container(
                width: 62,
                height: 62,
                decoration: const BoxDecoration(
                  color: AppColors.accentTint,
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: exists
                    ? Image.file(File(widget.currentPath), fit: BoxFit.cover)
                    : const Icon(
                        Icons.person_rounded,
                        size: 34,
                        color: AppColors.accent,
                      ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.t('account.photoSheetTitle'),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.t('account.photoSheetBody'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        SheetRow(
          title: l10n.t('account.camera'),
          subtitle: l10n.t('account.cameraHint'),
          leading: const IconTile(
            icon: Icons.photo_camera_outlined,
            fill: AppColors.accentTint,
            color: AppColors.accent,
          ),
          onTap: () => _pick(ImageSource.camera, l10n),
        ),
        SheetRow(
          title: l10n.t('account.gallery'),
          subtitle: l10n.t('account.galleryHint'),
          leading: const IconTile(icon: Icons.image_outlined),
          onTap: () => _pick(ImageSource.gallery, l10n),
        ),
        SheetRow(
          title: l10n.t('account.removePhoto'),
          subtitle: l10n.t('account.removePhotoHint'),
          danger: true,
          leading: IconTile(
            icon: Icons.delete_outline_rounded,
            fill: hasPhoto ? AppColors.errorTint : AppColors.soft,
            color: hasPhoto ? AppColors.error : AppColors.subtle,
          ),
          trailing: null,
          onTap: hasPhoto && !_picking
              ? () => Navigator.of(context).pop('')
              : null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SecondaryButton(
            label: l10n.t('common.cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}
