import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/address.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';

/// Saved addresses (screen 33). Select mode (from Checkout) shows radios and
/// returns with the chosen address selected; manage mode (from Account) opens
/// editing on tap.
class AddressesPage extends StatelessWidget {
  const AddressesPage({this.selectMode = false, super.key});

  final bool selectMode;

  Future<void> _confirmDelete(
    BuildContext context,
    Address address,
    AppLocalizations l10n,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.t('addresses.deleteConfirm')),
        content: Text(l10n.t('addresses.deleteBody')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.t('addresses.delete'),
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<AccountCubit>().deleteAddress(address.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(
                    selectMode ? AppRoutes.checkout : AppRoutes.account,
                  );
                }
              },
              title: l10n.t('addresses.title'),
              trailing: InkWell(
                onTap: () => context.push(AppRoutes.newAddress),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Text(
                    l10n.t('addresses.add'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<AccountCubit, AccountState>(
                builder: (BuildContext context, AccountState state) {
                  final List<Address> addresses = state.addresses;
                  if (addresses.isEmpty) {
                    return EmptyState(
                      icon: Icons.location_on_outlined,
                      title: l10n.t('addresses.empty'),
                      message: l10n.t('addresses.emptyBody'),
                      actionLabel: l10n.t('addresses.first'),
                      onAction: () => context.push(AppRoutes.newAddress),
                    );
                  }
                  final Address? selected = state.selectedAddress;
                  return ListView.separated(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      4,
                      20,
                      selectMode ? 24 : 12,
                    ),
                    itemCount: addresses.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final Address address = addresses[index];
                      final bool isSelected = selected?.id == address.id;
                      return _AddressCard(
                        address: address,
                        language: language,
                        l10n: l10n,
                        selectMode: selectMode,
                        selected: isSelected,
                        onTap: () {
                          if (selectMode) {
                            context
                                .read<AccountCubit>()
                                .selectAddress(address.id);
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go(AppRoutes.checkout);
                            }
                          } else {
                            context.push(
                              AppRoutes.editAddress,
                              extra: address,
                            );
                          }
                        },
                        onEdit: () => context.push(
                          AppRoutes.editAddress,
                          extra: address,
                        ),
                        onDelete: () => _confirmDelete(context, address, l10n),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: selectMode
          ? null
          : Container(
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: PrimaryButton(
                    label: l10n.t('addresses.new'),
                    onPressed: () => context.push(AppRoutes.newAddress),
                  ),
                ),
              ),
            ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.language,
    required this.l10n,
    required this.selectMode,
    required this.selected,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Address address;
  final String language;
  final AppLocalizations l10n;
  final bool selectMode;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final String secondLine = address.lineTwo(language);
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(12),
      selected: selectMode && selected,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: Text(
                  l10n.t(address.labelKey),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
              if (address.isDefault) ...<Widget>[
                const SizedBox(width: 8),
                StatusPill(
                  label: l10n.t('addresses.default'),
                  fill: AppColors.accentTint,
                  foreground: AppColors.accentInk,
                ),
              ],
              const Spacer(),
              if (selectMode)
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? AppColors.accent : AppColors.card,
                    border: Border.all(
                      color: selected ? AppColors.accent : AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: Colors.white,
                        )
                      : null,
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${address.lineOne(language)}\n$secondLine',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            address.phone,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Text(
                    l10n.t('addresses.edit'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.accent,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              InkWell(
                onTap: onDelete,
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Text(
                    l10n.t('addresses.delete'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
