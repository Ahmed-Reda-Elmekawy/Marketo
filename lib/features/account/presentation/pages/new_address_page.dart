import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/data/egypt_governorates.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_fields.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/address.dart';
import '../cubit/account_cubit.dart';
import 'pick_on_map_page.dart';

/// New / edit address (frame 28): country, governorate and city cascade from
/// the bundled Egypt list, building/floor/street/landmark/phone fields, the
/// map row and the sticky save button.
class NewAddressPage extends StatefulWidget {
  const NewAddressPage({this.address, super.key});

  /// Existing address in edit mode; null when adding a new one.
  final Address? address;

  @override
  State<NewAddressPage> createState() => _NewAddressPageState();
}

class _NewAddressPageState extends State<NewAddressPage> {
  final TextEditingController _building = TextEditingController();
  final TextEditingController _floor = TextEditingController();
  final TextEditingController _street = TextEditingController();
  final TextEditingController _landmark = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  Governorate? _governorate;
  City? _city;
  bool _saving = false;
  String? _resolvedText;
  String? _streetError;
  String? _buildingError;
  String? _cityError;
  String? _phoneError;

  bool get _isEdit => widget.address != null;

  @override
  void initState() {
    super.initState();
    final Address? existing = widget.address;
    if (existing != null) {
      _building.text = existing.building;
      _floor.text = existing.floor;
      _street.text = existing.street;
      _landmark.text = existing.landmark;
      _phone.text = existing.phone;
      for (final Governorate gov in kEgyptGovernorates) {
        if (gov.ar == existing.governorateAr ||
            gov.en == existing.governorateEn) {
          _governorate = gov;
          for (final City city in gov.cities) {
            if (city.ar == existing.cityAr || city.en == existing.cityEn) {
              _city = city;
              break;
            }
          }
          if (_city == null && existing.cityAr.isNotEmpty) {
            _city = City(existing.cityAr, existing.cityEn);
          }
          break;
        }
      }
    } else {
      _phone.text = context.read<AccountCubit>().state.profile?.phone ?? '';
    }
  }

  @override
  void dispose() {
    _building.dispose();
    _floor.dispose();
    _street.dispose();
    _landmark.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _pickGovernorate(AppLocalizations l10n) async {
    final Governorate? picked = await showAppSheet<Governorate>(
      context: context,
      builder: (BuildContext sheetContext) => _OptionSheet<Governorate>(
        title: l10n.t('new-address.governorate'),
        options: kEgyptGovernorates,
        labelOf: (Governorate g) => l10n.languageCode == 'ar' ? g.ar : g.en,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _governorate = picked;
        _city = null;
        _cityError = null;
      });
    }
  }

  Future<void> _pickCity(AppLocalizations l10n) async {
    final Governorate? gov = _governorate;
    if (gov == null) {
      return;
    }
    final List<City> options = <City>[
      ...gov.cities,
      if (_city != null && !gov.cities.contains(_city)) _city!,
    ];
    final City? picked = await showAppSheet<City>(
      context: context,
      builder: (BuildContext sheetContext) => _OptionSheet<City>(
        title: l10n.t('new-address.city'),
        options: options,
        labelOf: (City c) => l10n.languageCode == 'ar' ? c.ar : c.en,
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _city = picked;
        _cityError = null;
      });
    }
  }

  Future<void> _openMap() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MapLocation? result = await context.push<MapLocation>(
      AppRoutes.pickOnMap,
    );
    if (result == null || !mounted) {
      return;
    }
    setState(() {
      if (result.street.isNotEmpty) {
        _street.text = result.building.isNotEmpty &&
                !result.street.contains(result.building)
            ? '${result.street} ${result.building}'
            : result.street;
      }
      if (result.building.isNotEmpty) {
        _building.text = result.building;
      }
      if (result.landmark.isNotEmpty) {
        _landmark.text = result.landmark;
      }
      if (result.governorateAr.isNotEmpty) {
        Governorate? matched;
        for (final Governorate gov in kEgyptGovernorates) {
          if (gov.ar == result.governorateAr ||
              gov.en == result.governorateEn) {
            matched = gov;
            break;
          }
        }
        matched ??= Governorate(
          result.governorateAr,
          result.governorateEn.isNotEmpty
              ? result.governorateEn
              : result.governorateAr,
          <City>[],
        );
        _governorate = matched;
        final String cityAr =
            result.cityAr.isNotEmpty ? result.cityAr : result.cityEn;
        final String cityEn =
            result.cityEn.isNotEmpty ? result.cityEn : result.cityAr;
        City? city;
        for (final City option in matched.cities) {
          if (option.ar == cityAr || option.en == cityEn) {
            city = option;
            break;
          }
        }
        city ??= City(cityAr, cityEn);
        _city = city;
      }
      _resolvedText = result.display(l10n);
      _streetError = null;
      _buildingError = null;
      _cityError = null;
    });
  }

  bool _validate(AppLocalizations l10n) {
    final String phone = AccountCubit.normalizePhone(_phone.text);
    setState(() {
      _streetError = _street.text.trim().isEmpty
          ? l10n.t('new-address.streetRequired')
          : null;
      _buildingError = _building.text.trim().isEmpty
          ? l10n.t('new-address.buildingRequired')
          : null;
      _cityError = _city == null ? l10n.t('new-address.cityRequired') : null;
      _phoneError = !RegExp(r'^01[0-9]{9}$').hasMatch(phone)
          ? l10n.t('new-address.phoneRequired')
          : null;
    });
    return _streetError == null &&
        _buildingError == null &&
        _cityError == null &&
        _phoneError == null &&
        _governorate != null;
  }

  Future<void> _save() async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    if (_saving || !_validate(l10n)) {
      return;
    }
    setState(() => _saving = true);
    final Governorate gov = _governorate!;
    final City city = _city!;
    final Address address = Address(
      id: widget.address?.id ??
          'addr-${DateTime.now().microsecondsSinceEpoch}',
      labelKey: widget.address?.labelKey ?? 'addresses.address',
      governorateAr: gov.ar,
      governorateEn: gov.en,
      cityAr: city.ar,
      cityEn: city.en,
      street: _street.text.trim(),
      building: _building.text.trim(),
      floor: _floor.text.trim(),
      landmark: _landmark.text.trim(),
      phone: AccountCubit.normalizePhone(_phone.text),
      isDefault: widget.address?.isDefault ?? false,
    );
    final AccountCubit account = context.read<AccountCubit>();
    if (_isEdit) {
      await account.updateAddress(address);
    } else {
      await account.addAddress(
        address.copyWith(isDefault: account.state.addresses.isEmpty),
      );
      await account.selectAddress(address.id);
    }
    if (!mounted) {
      return;
    }
    setState(() => _saving = false);
    if (context.canPop()) {
      context.pop(true);
    } else {
      context.go(AppRoutes.addresses);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;
    final Governorate? gov = _governorate;
    final City? city = _city;
    final String govValue = gov == null
        ? l10n.t('new-address.chooseGov')
        : (language == 'ar' ? gov.ar : gov.en);
    final String cityValue = city == null
        ? l10n.t('new-address.chooseCity')
        : (language == 'ar' ? city.ar : city.en);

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
                  context.go(AppRoutes.addresses);
                }
              },
              title: l10n.t('new-address.title'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  4,
                  AppSpacing.xl,
                  24,
                ),
                children: <Widget>[
                  Text(
                    l10n.t('new-address.intro'),
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SelectField(
                    label: l10n.t('new-address.country'),
                    value: l10n.t('new-address.egypt'),
                    onTap: null,
                  ),
                  const SizedBox(height: 8),
                  _SelectField(
                    label: l10n.t('new-address.governorate'),
                    value: govValue,
                    muted: gov == null,
                    onTap: () => _pickGovernorate(l10n),
                  ),
                  const SizedBox(height: 8),
                  _SelectField(
                    label: l10n.t('new-address.city'),
                    value: cityValue,
                    muted: city == null,
                    error: _cityError,
                    onTap: gov == null ? null : () => _pickCity(l10n),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: AppTextField(
                          controller: _building,
                          label: l10n.t('new-address.building'),
                          error: _buildingError,
                          ltr: true,
                          keyboardType: TextInputType.number,
                          formatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9]'),
                            ),
                            LengthLimitingTextInputFormatter(6),
                          ],
                          onChanged: (_) => setState(() => _buildingError = null),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AppTextField(
                          controller: _floor,
                          label: l10n.t('new-address.floor'),
                          ltr: true,
                          keyboardType: TextInputType.number,
                          formatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9]'),
                            ),
                            LengthLimitingTextInputFormatter(4),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _street,
                    label: l10n.t('new-address.street'),
                    error: _streetError,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() => _streetError = null),
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _landmark,
                    label: l10n.t('new-address.landmark'),
                    hint: l10n.t('new-address.17'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: _phone,
                    label: l10n.t('new-address.phone'),
                    ltr: true,
                    prefixText: '+20 ',
                    keyboardType: TextInputType.phone,
                    error: _phoneError,
                    textInputAction: TextInputAction.done,
                    formatters: <TextInputFormatter>[
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    onChanged: (_) => setState(() => _phoneError = null),
                  ),
                  const SizedBox(height: 14),
                  Material(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: _openMap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 12,
                        ),
                        child: Row(
                          children: <Widget>[
                            const IconTile(
                              icon: Icons.map_outlined,
                              size: 30,
                              fill: AppColors.ink,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _resolvedText ?? l10n.t('new-address.mapHint'),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inkSoft,
                                  height: 1.55,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.t('new-address.open'),
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: PrimaryButton(
              label: l10n.t('new-address.save'),
              loading: _saving,
              onPressed: _save,
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectField extends StatelessWidget {
  const _SelectField({
    required this.label,
    required this.value,
    this.onTap,
    this.muted = false,
    this.error,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;
  final bool muted;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final bool hasError = error != null && error!.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        FieldLabel(label),
        Material(
          color: onTap == null ? AppColors.soft : AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
            side: BorderSide(
              color: hasError ? AppColors.error : AppColors.border,
              width: hasError ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              height: AppSpacing.inputHeight,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: muted ? AppColors.subtle : AppColors.ink,
                      ),
                    ),
                  ),
                  Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.keyboard_arrow_down_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: onTap == null ? AppColors.subtle : AppColors.muted,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: 4),
          Text(
            error!,
            style: const TextStyle(
              color: AppColors.error,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionSheet<T> extends StatelessWidget {
  const _OptionSheet({
    required this.title,
    required this.options,
    required this.labelOf,
  });

  final String title;
  final List<T> options;
  final String Function(T) labelOf;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SheetTitle(title: title),
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: options.length,
            separatorBuilder: (_, _) => const Divider(
              height: 1,
              indent: AppSpacing.xl,
              endIndent: AppSpacing.xl,
              color: Color(0xFFF1F5F9),
            ),
            itemBuilder: (BuildContext context, int index) {
              final T option = options[index];
              return InkWell(
                onTap: () => Navigator.of(context).pop(option),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 52),
                  alignment: AlignmentDirectional.centerStart,
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                  child: Text(
                    labelOf(option),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
