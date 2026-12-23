import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_fields.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../l10n/language_sheet.dart';
import '../../../favourites/presentation/cubit/favourites_cubit.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';
import '../widgets/profile_photo_sheet.dart';

/// My account (frame 26): profile card, stats, the seven menu rows, sign-out
/// and the profile-photo / edit sheets.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> _pickPhoto(BuildContext context, String currentPath) async {
    final String? path = await showProfilePhotoSheet(
      context,
      currentPath: currentPath,
    );
    if (path != null && context.mounted) {
      await context.read<AccountCubit>().setAvatarPath(path);
    }
  }

  Future<void> _editProfile(
    BuildContext context,
    AccountState account,
    AppLocalizations l10n,
  ) async {
    final TextEditingController name =
        TextEditingController(text: account.account?.name ?? '');
    final TextEditingController email =
        TextEditingController(text: account.account?.email ?? '');
    final TextEditingController phone =
        TextEditingController(text: account.account?.phone ?? '');
    await showAppSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SheetTitle(
              title: l10n.t('account.edit'),
              subtitle: l10n.t('account.editHint'),
            ),
            AppTextField(
              controller: name,
              label: l10n.t('account.name'),
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: email,
              label: l10n.t('account.email'),
              ltr: true,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: phone,
              label: l10n.t('account.phone'),
              ltr: true,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: l10n.t('account.save'),
              onPressed: () async {
                await context.read<AccountCubit>().updateProfile(
                      name: name.text,
                      email: email.text,
                      phone: phone.text,
                    );
                if (sheetContext.mounted) {
                  Navigator.of(sheetContext).pop();
                }
              },
            ),
          ],
        ),
      ),
    );
    name.dispose();
    email.dispose();
    phone.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<AccountCubit, AccountState>(
        builder: (BuildContext context, AccountState account) {
          return BlocBuilder<FavouritesCubit, List<String>>(
            builder: (BuildContext context, List<String> favourites) {
              final bool signedIn = account.isSignedIn;
              final String avatar = account.account?.avatarPath ?? '';
              final bool hasAvatar = avatar.isNotEmpty && File(avatar).existsSync();

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          l10n.t('account.title'),
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      CircleIconButton(
                        icon: Icons.settings_outlined,
                        tooltip: l10n.t('account.settings'),
                        onPressed: () => context.push(AppRoutes.settings),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (!signedIn)
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: AppColors.accentTint,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.person_outline_rounded,
                                  size: 30,
                                  color: AppColors.accent,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      l10n.t('account.guest'),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.t('account.guestHint'),
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.muted,
                                        height: 1.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          PrimaryButton(
                            label: l10n.t('account.signIn'),
                            onPressed: () => context.push(AppRoutes.signIn),
                          ),
                          const SizedBox(height: 6),
                          Center(
                            child: TextButton(
                              onPressed: () =>
                                  context.push(AppRoutes.createAccount),
                              child: Text(
                                l10n.t('account.createAccount'),
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: <Widget>[
                          GestureDetector(
                            onTap: () => _pickPhoto(context, avatar),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: <Widget>[
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accentTint,
                                    shape: BoxShape.circle,
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: hasAvatar
                                      ? Image.file(
                                          File(avatar),
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(
                                          Icons.person_rounded,
                                          size: 30,
                                          color: AppColors.accent,
                                        ),
                                ),
                                PositionedDirectional(
                                  bottom: -2,
                                  start: -2,
                                  child: Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: AppColors.ink,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 11,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  account.account?.name ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  (account.account?.email ?? '').isNotEmpty
                                      ? account.account!.email
                                      : (account.account?.phone ?? ''),
                                  textDirection: TextDirection.ltr,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => _editProfile(context, account, l10n),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentTint,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.accentTintBorder,
                                ),
                              ),
                              child: Text(
                                l10n.t('account.edit'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: <Widget>[
                        _Stat(
                          value: l10n.amount(account.orders.length),
                          label: l10n.t('my-account.04'),
                        ),
                        const SizedBox(
                          height: 28,
                          child: VerticalDivider(
                            width: 1,
                            color: AppColors.border,
                          ),
                        ),
                        _Stat(
                          value: l10n.amount(account.addresses.length),
                          label: l10n.t('my-account.05'),
                        ),
                        const SizedBox(
                          height: 28,
                          child: VerticalDivider(
                            width: 1,
                            color: AppColors.border,
                          ),
                        ),
                        _Stat(
                          value: l10n.amount(favourites.length),
                          label: l10n.t('my-account.06'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Column(
                      children: <Widget>[
                        _MenuRow(
                          icon: Icons.receipt_long_outlined,
                          label: l10n.t('account.orders'),
                          onTap: () => context.push(AppRoutes.myOrders),
                        ),
                        _MenuRow(
                          icon: Icons.location_on_outlined,
                          label: l10n.t('account.addresses'),
                          onTap: () => context.push(AppRoutes.addresses),
                        ),
                        _MenuRow(
                          icon: Icons.favorite_border_rounded,
                          label: l10n.t('account.favourites'),
                          onTap: () => context.push(AppRoutes.favourites),
                        ),
                        _MenuRow(
                          icon: Icons.notifications_none_rounded,
                          label: l10n.t('account.notifications'),
                          onTap: () => context.push(AppRoutes.notifications),
                        ),
                        _MenuRow(
                          icon: Icons.translate_rounded,
                          label: l10n.t('account.language'),
                          value: language == 'ar' ? 'العربية' : 'English',
                          onTap: () => showLanguageSheet(context),
                        ),
                        _MenuRow(
                          icon: Icons.settings_outlined,
                          label: l10n.t('account.settings'),
                          onTap: () => context.push(AppRoutes.settings),
                        ),
                        _MenuRow(
                          icon: Icons.help_outline_rounded,
                          label: l10n.t('account.help'),
                          showDivider: false,
                          onTap: () => context.push(AppRoutes.help),
                        ),
                      ],
                    ),
                  ),
                  if (signedIn) ...<Widget>[
                    const SizedBox(height: 12),
                    AppCard(
                      padding: EdgeInsets.zero,
                      child: InkWell(
                        onTap: () async {
                          await context.read<AccountCubit>().signOut();
                          if (context.mounted) {
                            context.go(AppRoutes.signIn);
                          }
                        },
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusCard,
                        ),
                        child: SizedBox(
                          height: 46,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              const Icon(
                                Icons.logout_rounded,
                                size: 17,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.t('account.signOut'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: <Widget>[
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final Widget row = InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: <Widget>[
              IconTile(icon: icon),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (value != null) ...<Widget>[
                Text(
                  value!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 15,
                color: AppColors.subtle,
              ),
            ],
          ),
        ),
      ),
    );
    if (!showDivider) {
      return row;
    }
    return Column(
      children: <Widget>[
        row,
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
        ),
      ],
    );
  }
}
